import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/dose_model.dart';

class DoseService {
  static SupabaseClient get _client => Supabase.instance.client;

  // ──────────────────────────────────────────────────────────────
  // INTERNAL HELPERS
  // ──────────────────────────────────────────────────────────────

  /// Resolves the internal patients.id from a Supabase auth user_id.
  /// dose_schedules.patient_id stores this internal UUID — not the auth UUID.
  Future<String?> _resolveInternalPatientId(String userAuthId) async {
    final row = await _client
        .from('patients')
        .select('id')
        .eq('user_id', userAuthId)
        .maybeSingle();
    return row?['id'] as String?;
  }

  // ──────────────────────────────────────────────────────────────
  // READ
  // ──────────────────────────────────────────────────────────────

  Future<List<DoseModel>> getDosesForDate(
    String patientAuthId,
    DateTime date,
  ) async {
    final internalId = await _resolveInternalPatientId(patientAuthId);
    if (internalId == null) return [];

    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay   = startOfDay.add(const Duration(days: 1));

    final rows = await _client
        .from('dose_schedules')
        .select('*, medication_plans(medication_name, amount, unit, condition)')
        .eq('patient_id', internalId)
        .gte('scheduled_time', startOfDay.toUtc().toIso8601String())
        .lt('scheduled_time', endOfDay.toUtc().toIso8601String())
        .order('scheduled_time');

    return (rows as List)
        .map<DoseModel>((r) => DoseModel.fromMap(r as Map<String, dynamic>))
        .toList();
  }

  Future<List<DoseModel>> getDosesInRange(
    String patientAuthId,
    DateTime start,
    DateTime end, {
    String? medicationPlanId,
  }) async {
    final internalId = await _resolveInternalPatientId(patientAuthId);
    if (internalId == null) return [];

    var query = _client
        .from('dose_schedules')
        .select('*, medication_plans(medication_name, amount, unit, condition)')
        .eq('patient_id', internalId)
        .gte('scheduled_time', start.toUtc().toIso8601String())
        .lte('scheduled_time', end.toUtc().toIso8601String());

    if (medicationPlanId != null) {
      query = query.eq('medication_plan_id', medicationPlanId);
    }

    final rows = await query.order('scheduled_time');

    return (rows as List)
        .map<DoseModel>((r) => DoseModel.fromMap(r as Map<String, dynamic>))
        .toList();
  }

  // ──────────────────────────────────────────────────────────────
  // UPDATE
  // ──────────────────────────────────────────────────────────────

  Future<DoseModel> updateDoseStatus(
    String doseId, {
    required String status,
    String? skippedReason,
  }) async {
    assert(
      ['taken', 'skipped', 'missed'].contains(status),
      'Invalid status: $status',
    );
    if (status == 'skipped' &&
        (skippedReason == null || skippedReason.isEmpty)) {
      throw Exception('A reason is required when skipping a dose.');
    }

    await _client.from('dose_schedules').update({
      'status':            status,
      'status_updated_at': DateTime.now().toUtc().toIso8601String(),
      'skip_reason':       status == 'skipped' ? skippedReason : null,
    }).eq('id', doseId);

    final rows = await _client
        .from('dose_schedules')
        .select('*, medication_plans(medication_name, amount, unit, condition)')
        .eq('id', doseId);

    return DoseModel.fromMap((rows as List).first as Map<String, dynamic>);
  }

  Future<void> autoMarkMissed(String patientAuthId) async {
    final internalId = await _resolveInternalPatientId(patientAuthId);
    if (internalId == null) return;

    await _client
        .from('dose_schedules')
        .update({'status': 'missed'})
        .eq('patient_id', internalId)
        .eq('status', 'pending')
        .lt('scheduled_time', DateTime.now().toUtc().toIso8601String());
  }
}
