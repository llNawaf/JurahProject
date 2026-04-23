import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/appointment_model.dart';

class AppointmentService {
  static SupabaseClient get _client => Supabase.instance.client;

  // ──────────────────────────────────────────────────────────────
  // READ
  // ──────────────────────────────────────────────────────────────

  Future<List<AppointmentModel>> getAppointmentsForPatient(
    String patientId,
  ) async {
    final patientRow = await _client
        .from('patients')
        .select('id')
        .eq('user_id', patientId)
        .maybeSingle();
    if (patientRow == null) return [];
    final internalPatientId = patientRow['id'] as String;

    final rows = await _client
        .from('appointments')
        .select()
        .eq('patient_id', internalPatientId)
        .order('scheduled_time');

    return _enrichWithProviderNames(rows as List);
  }

  Future<List<AppointmentModel>> getUpcomingAppointments(
    String patientId,
  ) async {
    final patientRow = await _client
        .from('patients')
        .select('id')
        .eq('user_id', patientId)
        .maybeSingle();
    if (patientRow == null) return [];
    final internalPatientId = patientRow['id'] as String;

    final rows = await _client
        .from('appointments')
        .select()
        .eq('patient_id', internalPatientId)
        .gte('scheduled_time', DateTime.now().toUtc().toIso8601String())
        .order('scheduled_time')
        .limit(10);

    return _enrichWithProviderNames(rows as List);
  }

  Future<List<AppointmentModel>> getAppointmentsForProvider(
    String providerId,
  ) async {
    final rows = await _client
        .from('appointments')
        .select()
        .eq('created_by_provider_user_id', providerId)
        .order('scheduled_time');

    return _enrichWithProviderNames(rows as List);
  }

  // ──────────────────────────────────────────────────────────────
  // CREATE / DELETE
  // ──────────────────────────────────────────────────────────────

  Future<AppointmentModel> createAppointment({
    required String patientId,
    required String providerId,
    required String appointmentType,
    required DateTime dateTime,
    String? notes,
  }) async {
    final patientRow = await _client
        .from('patients')
        .select('id')
        .eq('user_id', patientId)
        .maybeSingle();
    if (patientRow == null) throw Exception('Patient record not found');
    final internalPatientId = patientRow['id'] as String;

    final profileRow = await _client
        .from('profiles')
        .select('full_name')
        .eq('id', providerId)
        .maybeSingle();

    final rawName      = profileRow?['full_name'] as String? ?? '';
    final providerName = rawName.isNotEmpty ? 'Dr. $rawName'.trim() : 'Provider';

    final inserted = await _client
        .from('appointments')
        .insert({
          'patient_id':                   internalPatientId,
          'created_by_provider_user_id':  providerId,
          'title':                        appointmentType,
          'scheduled_time':               dateTime.toUtc().toIso8601String(),
          'status':                       'scheduled',
          if (notes != null && notes.isNotEmpty) 'notes': notes,
        })
        .select()
        .single();

    final enriched = Map<String, dynamic>.from(inserted);
    enriched['provider_name'] = providerName;
    return AppointmentModel.fromMap(enriched);
  }

  /// Deletes a past appointment as the patient (relies on Supabase RLS).
  Future<void> deleteAppointmentByPatient(String appointmentId) async {
    try {
      await _client.from('appointments').delete().eq('id', appointmentId);
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('An unexpected error occurred while deleting the appointment.');
    }
  }

  /// Deletes an appointment. The RPC enforces that only the creating
  /// provider can delete — not a blind delete by ID.
  Future<void> deleteAppointment(String appointmentId) async {
    try {
      await _client.rpc('delete_appointment_by_provider', params: {
        'p_appointment_id': appointmentId,
      });
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('An unexpected error occurred while deleting the appointment.');
    }
  }

  /// Updates an appointment. The RPC enforces ownership.
  Future<void> updateAppointment({
    required String appointmentId,
    required String appointmentType,
    required DateTime dateTime,
    String? notes,
  }) async {
    try {
      await _client.rpc('update_appointment_by_provider', params: {
        'p_appointment_id': appointmentId,
        'p_title':          appointmentType,
        'p_scheduled_time': dateTime.toUtc().toIso8601String(),
        'p_notes':          notes,
      });
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('An unexpected error occurred while updating the appointment.');
    }
  }

  // ──────────────────────────────────────────────────────────────
  // HELPERS
  // ──────────────────────────────────────────────────────────────

  Future<List<AppointmentModel>> _enrichWithProviderNames(
    List<dynamic> rows,
  ) async {
    if (rows.isEmpty) return [];

    final providerIds = rows
        .map<String>((r) => r['created_by_provider_user_id'] as String)
        .toSet()
        .toList();

    final profiles = await _client
        .from('profiles')
        .select('id, full_name')
        .inFilter('id', providerIds);

    final nameMap = <String, String>{
      for (final p in (profiles as List))
        p['id'] as String: p['full_name'] as String? ?? '',
    };

    return rows.map<AppointmentModel>((row) {
      final pid  = row['created_by_provider_user_id'] as String;
      final raw  = nameMap[pid] ?? '';
      final enriched = Map<String, dynamic>.from(row as Map<String, dynamic>);
      enriched['provider_name'] = raw.isNotEmpty ? 'Dr. $raw'.trim() : 'Provider';
      return AppointmentModel.fromMap(enriched);
    }).toList();
  }
}
