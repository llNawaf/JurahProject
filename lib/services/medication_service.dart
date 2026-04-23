import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/dose_model.dart';
import '../models/medication_plan_model.dart';

class MedicationService {
  static SupabaseClient get _client => Supabase.instance.client;

  // ──────────────────────────────────────────────────────────────
  // PLANS
  // ──────────────────────────────────────────────────────────────

  Future<List<MedicationPlanModel>> getPlansForPatient(String patientId) async {
    final patientRow = await _client
        .from('patients')
        .select('id')
        .eq('user_id', patientId)
        .maybeSingle();
    if (patientRow == null) return [];
    final internalPatientId = patientRow['id'] as String;

    final rows = await _client
        .from('medication_plans')
        .select()
        .eq('patient_id', internalPatientId)
        .order('created_at', ascending: false);

    if ((rows as List).isEmpty) return [];

    final planIds = rows.map<String>((r) => r['id'] as String).toList();

    // Batch-fetch provider names from profiles.
    final providerIds = rows
        .map<String?>((r) => r['created_by_provider_user_id'] as String?)
        .whereType<String>()
        .toSet()
        .toList();

    final providerNames = <String, String>{};
    if (providerIds.isNotEmpty) {
      final profiles = await _client
          .from('profiles')
          .select('id, full_name')
          .inFilter('id', providerIds);
      for (final p in (profiles as List)) {
        final raw = (p['full_name'] as String? ?? '').trim();
        providerNames[p['id'] as String] =
            raw.isNotEmpty ? 'Dr. $raw' : 'Provider';
      }
    }

    // Fetch schedule times from dose_schedules for all plans.
    // dose_schedules stores one row per day × per time, so we deduplicate by
    // HH:mm time-of-day to recover the original schedule pattern.
    // Plans with no dose_schedules rows will have an empty set → "Flexible time".
    final timesPerPlan = <String, Set<String>>{};
    final doseRows = await _client
        .from('dose_schedules')
        .select('medication_plan_id, scheduled_time')
        .inFilter('medication_plan_id', planIds)
        .order('scheduled_time');
    for (final row in (doseRows as List)) {
      final planId = row['medication_plan_id'] as String;
      final dt = DateTime.parse(row['scheduled_time'] as String).toLocal();
      final hhmm =
          '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
      timesPerPlan.putIfAbsent(planId, () => <String>{}).add(hhmm);
    }

    return rows.map<MedicationPlanModel>((r) {
      final map = Map<String, dynamic>.from(r as Map<String, dynamic>);

      final pid = map['created_by_provider_user_id'] as String?;
      if (pid != null && providerNames.containsKey(pid)) {
        map['provider_name'] = providerNames[pid];
      }

      final planId = map['id'] as String;
      final times = (timesPerPlan[planId] ?? <String>{}).toList()..sort();
      map['schedule_times'] = times;

      return MedicationPlanModel.fromMap(map);
    }).toList();
  }

  Future<MedicationPlanModel> createPlan({
    required String patientId,
    required String providerId,
    required String medicationName,
    required String amount,
    required String unit,
    required String doseType,
    required String condition,
    required int frequencyPerDay,
    required List<String> scheduleTimes,
    required int durationDays,
    List<String> injectionSites = const [],
    String? notes,
  }) async {
    final patientRow = await _client
        .from('patients')
        .select('id')
        .eq('user_id', patientId)
        .maybeSingle();
    if (patientRow == null) throw Exception('Patient record not found');
    final internalPatientId = patientRow['id'] as String;

    final startDate = DateTime.now();
    final endDate = startDate.add(Duration(days: durationDays));

    final inserted = await _client
        .from('medication_plans')
        .insert({
          'patient_id': internalPatientId,
          'created_by_provider_user_id': providerId,
          'medication_name': medicationName,
          'dose_type': doseType,
          'condition': condition,
          'amount': amount,
          'unit': unit,
          'frequency_per_day': frequencyPerDay,
          'start_date': startDate.toUtc().toIso8601String(),
          'end_date': endDate.toUtc().toIso8601String(),
          if (notes != null && notes.isNotEmpty) 'notes': notes,
        })
        .select()
        .single();

    // Look up provider name to inject into the returned model.
    final profileRow = await _client
        .from('profiles')
        .select('full_name')
        .eq('id', providerId)
        .maybeSingle();
    final rawName = (profileRow?['full_name'] as String? ?? '').trim();
    final providerName = rawName.isNotEmpty ? 'Dr. $rawName' : 'Provider';

    final map = Map<String, dynamic>.from(inserted as Map<String, dynamic>);
    map['provider_name'] = providerName;
    // Inject the input scheduleTimes so the model returned to the cubit is
    // accurate immediately — no round-trip to dose_schedules needed here.
    map['schedule_times'] = List<String>.from(scheduleTimes)..sort();

    final plan = MedicationPlanModel.fromMap(map);
    await _generateDoseSchedules(plan, internalPatientId, scheduleTimes, injectionSites);
    return plan;
  }

  // ──────────────────────────────────────────────────────────────
  // DOSE SCHEDULE GENERATION
  // ──────────────────────────────────────────────────────────────

  Future<void> _generateDoseSchedules(
    MedicationPlanModel plan,
    String patientId,
    List<String> scheduleTimes,
    List<String> injectionSites,
  ) async {
    if (scheduleTimes.isEmpty) return;

    final doses = <Map<String, dynamic>>[];
    int siteIndex = 0;

    for (int day = 0; day < plan.durationDays; day++) {
      final date = plan.startDate.add(Duration(days: day));
      for (final timeStr in scheduleTimes) {
        final parts = timeStr.split(':');
        final hour = int.tryParse(parts[0]) ?? 8;
        final minute = int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0;
        final doseRow = <String, dynamic>{
          'medication_plan_id': plan.id,
          'patient_id': patientId,
          'scheduled_time': DateTime(
            date.year,
            date.month,
            date.day,
            hour,
            minute,
          ).toUtc().toIso8601String(),
          'status': 'pending',
        };
        doseRow['injection_site'] = injectionSites.isNotEmpty
            ? injectionSites[siteIndex++ % injectionSites.length]
            : null;
        doses.add(doseRow);
      }
    }

    if (doses.isEmpty) return;

    const batchSize = 500;
    for (int i = 0; i < doses.length; i += batchSize) {
      final end = (i + batchSize) > doses.length ? doses.length : i + batchSize;
      await _client.from('dose_schedules').insert(doses.sublist(i, end));
    }
  }

  // ──────────────────────────────────────────────────────────────
  // DELETE / UPDATE
  // ──────────────────────────────────────────────────────────────

  /// Deletes a medication plan and all its dose_schedules.
  /// The RPC enforces that only the creating provider can delete.
  Future<void> deletePlan(String planId) async {
    try {
      await _client.rpc('delete_medication_plan', params: {
        'p_plan_id': planId,
      });
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('An unexpected error occurred while deleting the plan.');
    }
  }

  /// Updates editable metadata on a medication plan.
  /// The RPC enforces that only the creating provider can update.
  Future<void> updatePlan({
    required String planId,
    required String medicationName,
    required String amount,
    required String unit,
    required String condition,
  }) async {
    try {
      await _client.rpc('update_medication_plan_by_provider', params: {
        'p_plan_id': planId,
        'p_name': medicationName,
        'p_amount': amount,
        'p_unit': unit,
        'p_condition': condition,
      });
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('An unexpected error occurred while updating the plan.');
    }
  }

  // ──────────────────────────────────────────────────────────────
  // DOSE READ
  // ──────────────────────────────────────────────────────────────

  Future<List<DoseModel>> getDosesForPlan(String planId) async {
    final rows = await _client
        .from('dose_schedules')
        .select('*, medication_plans(medication_name, amount, unit, condition)')
        .eq('medication_plan_id', planId)
        .order('scheduled_time');

    return (rows as List)
        .map<DoseModel>((r) => DoseModel.fromMap(r as Map<String, dynamic>))
        .toList();
  }
}
