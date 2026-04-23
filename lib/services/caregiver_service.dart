import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/caregiver_link_model.dart';
import '../models/dose_model.dart';

class CaregiverService {
  static SupabaseClient get _client => Supabase.instance.client;

  // ──────────────────────────────────────────────────────────────
  // HELPERS
  // ──────────────────────────────────────────────────────────────

  /// Resolves the internal patients.id (UUID) from a Supabase auth user_id.
  /// Returns null if the caller has no patient profile (e.g. pure caregiver).
  /// Call this once per load and pass the result to patient-side query methods.
  Future<String?> resolveInternalPatientId(String userAuthId) async {
    final row = await _client
        .from('patients')
        .select('id')
        .eq('user_id', userAuthId)
        .maybeSingle();
    return row?['id'] as String?;
  }

  // ──────────────────────────────────────────────────────────────
  // ADDING / JOINING — BOTH USE NUMERIC PATIENT IDENTIFIER
  // ──────────────────────────────────────────────────────────────

  /// I am the patient. I want person [identifier] to be my caregiver.
  /// Creates a pending caregiver_links row: patient_id=me, caregiver=them.
  Future<void> addCaregiverByIdentifier(String identifier) async {
    await _client.rpc('add_caregiver_by_identifier', params: {
      'p_identifier': identifier.trim(),
    });
  }

  /// I want to be a caregiver for patient [identifier].
  /// Creates a pending caregiver_links row: patient_id=them, caregiver=me.
  Future<void> joinAsCaregiverByIdentifier(String identifier) async {
    await _client.rpc('join_as_caregiver_by_identifier', params: {
      'p_identifier': identifier.trim(),
    });
  }

  // ──────────────────────────────────────────────────────────────
  // PENDING REQUESTS
  // ──────────────────────────────────────────────────────────────

  // ── Incoming pending (require a response from the current user) ──────────

  /// A caregiver sent a join request → I am the patient → I respond.
  /// [internalPatientId] must be pre-resolved via [resolveInternalPatientId].
  Future<List<CaregiverLinkModel>> getIncomingPendingAsPatient(
      String internalPatientId) async {
    final rows = await _client
        .from('caregiver_patient_links')
        .select('*, profiles!caregiver_user_id(full_name)')
        .eq('patient_id', internalPatientId)
        .eq('status', 'pending')
        .eq('initiated_by', 'caregiver')
        .order('created_at', ascending: false);

    return (rows as List)
        .map((r) => CaregiverLinkModel.fromMap(r as Map<String, dynamic>))
        .toList();
  }

  /// A patient invited me to be their caregiver → I respond.
  Future<List<CaregiverLinkModel>> getIncomingPendingAsCaregiver(
      String userAuthId) async {
    final rows = await _client
        .from('caregiver_patient_links')
        .select('*, patients!patient_id(patient_identifier)')
        .eq('caregiver_user_id', userAuthId)
        .eq('status', 'pending')
        .eq('initiated_by', 'patient')
        .order('created_at', ascending: false);

    return (rows as List)
        .map((r) => CaregiverLinkModel.fromMap(r as Map<String, dynamic>))
        .toList();
  }

  // ── Outgoing pending (I sent this; waiting for the other party) ───────────

  /// I (the patient) invited someone to be my caregiver → waiting for them.
  /// [internalPatientId] must be pre-resolved via [resolveInternalPatientId].
  Future<List<CaregiverLinkModel>> getOutgoingPendingAsPatient(
      String internalPatientId) async {
    final rows = await _client
        .from('caregiver_patient_links')
        .select('*, profiles!caregiver_user_id(full_name)')
        .eq('patient_id', internalPatientId)
        .eq('status', 'pending')
        .eq('initiated_by', 'patient')
        .order('created_at', ascending: false);

    return (rows as List)
        .map((r) => CaregiverLinkModel.fromMap(r as Map<String, dynamic>))
        .toList();
  }

  /// I (the caregiver) asked to care for a patient → waiting for them.
  Future<List<CaregiverLinkModel>> getOutgoingPendingAsCaregiver(
      String userAuthId) async {
    final rows = await _client
        .from('caregiver_patient_links')
        .select('*, patients!patient_id(patient_identifier)')
        .eq('caregiver_user_id', userAuthId)
        .eq('status', 'pending')
        .eq('initiated_by', 'caregiver')
        .order('created_at', ascending: false);

    return (rows as List)
        .map((r) => CaregiverLinkModel.fromMap(r as Map<String, dynamic>))
        .toList();
  }

  // ──────────────────────────────────────────────────────────────
  // ACTIVE LINKS
  // ──────────────────────────────────────────────────────────────

  /// Active links where the current user is the patient (their caregivers).
  /// [internalPatientId] must be pre-resolved via [resolveInternalPatientId].
  Future<List<CaregiverLinkModel>> getActiveLinksAsPatient(
      String internalPatientId) async {
    final rows = await _client
        .from('caregiver_patient_links')
        .select('*, profiles!caregiver_user_id(full_name)')
        .eq('patient_id', internalPatientId)
        .eq('status', 'active')
        .order('created_at', ascending: false);

    return (rows as List)
        .map((r) => CaregiverLinkModel.fromMap(r as Map<String, dynamic>))
        .toList();
  }

  /// Active links where the current user is the caregiver (patients they monitor).
  Future<List<CaregiverLinkModel>> getActiveLinksAsCaregiver(
      String userAuthId) async {
    final rows = await _client
        .from('caregiver_patient_links')
        .select('*, patients!patient_id(patient_identifier)')
        .eq('caregiver_user_id', userAuthId)
        .eq('status', 'active')
        .order('created_at', ascending: false);

    return (rows as List)
        .map((r) => CaregiverLinkModel.fromMap(r as Map<String, dynamic>))
        .toList();
  }

  // ──────────────────────────────────────────────────────────────
  // STATUS UPDATE
  // ──────────────────────────────────────────────────────────────

  /// Approve or reject a caregiver link. [status] must be 'active' or 'rejected'.
  Future<void> updateLinkStatus(String linkId, String status) async {
    assert(status == 'active' || status == 'rejected');
    await _client.rpc('update_caregiver_link_status', params: {
      'p_link_id': linkId,
      'p_status':  status,
    });
  }

  // ──────────────────────────────────────────────────────────────
  // CAREGIVER VIEW-ONLY — PATIENT DATA
  // ──────────────────────────────────────────────────────────────

  /// Loads today's doses for a patient identified by their internal patients.id.
  /// Read-only; no status changes are performed here.
  Future<List<DoseModel>> getTodaysDosesForPatient(
      String internalPatientId) async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final rows = await _client
        .from('dose_schedules')
        .select('*, medication_plans(medication_name, amount, unit, condition)')
        .eq('patient_id', internalPatientId)
        .gte('scheduled_time', startOfDay.toUtc().toIso8601String())
        .lt('scheduled_time', endOfDay.toUtc().toIso8601String())
        .order('scheduled_time');

    return (rows as List)
        .map((r) => DoseModel.fromMap(r as Map<String, dynamic>))
        .toList();
  }
}
