import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/patient_model.dart';

class ProviderService {
  static SupabaseClient get _client => Supabase.instance.client;

  // ──────────────────────────────────────────────────────────────
  // PATIENTS LIST
  // ──────────────────────────────────────────────────────────────

  /// Returns all patients linked to [providerUserId] via provider_patient_links.
  Future<List<PatientModel>> getPatientsForProvider(String providerUserId) async {
    // Step 1: get linked patient user IDs.
    // Step 1: Get the internal provider ID
    final providerRow = await _client
        .from('providers')
        .select('id')
        .eq('user_id', providerUserId)
        .maybeSingle();

    if (providerRow == null) return [];
    final internalProviderId = providerRow['id'] as String;

    // Step 2: Fetch linked patient internal IDs
    final links = await _client
        .from('provider_patient_links')
        .select('patient_id')
        .eq('provider_id', internalProviderId);

    if ((links as List).isEmpty) return [];

    final patientInternalIds =
        links.map<String>((l) => l['patient_id'] as String).toList();

    // Step 3: Fetch patients rows to get their user_id, patient_identifier, and health fields
    final patientsData = await _client
        .from('patients')
        .select('user_id, patient_identifier, date_of_birth, weight_kg')
        .inFilter('id', patientInternalIds);

    final userIds = (patientsData as List)
        .map<String>((p) => p['user_id'] as String)
        .toList();

    // Step 4: Fetch display names from profiles using user_ids
    final profilesData = await _client
        .from('profiles')
        .select('id, full_name')
        .inFilter('id', userIds);

    final profileMap = {
      for (final p in (profilesData as List))
        p['id'] as String: p['full_name'] as String? ?? '',
    };

    return (patientsData as List).map<PatientModel>((row) {
      final uid = row['user_id'] as String;
      final dobStr = row['date_of_birth'] as String?;
      final rawWeight = row['weight_kg'];
      return PatientModel(
        id: uid,
        userId: uid,
        patientIdentifier: row['patient_identifier']?.toString(),
        fullName: profileMap[uid] ?? '',
        dateOfBirth: dobStr != null ? DateTime.tryParse(dobStr) : null,
        weightKg: rawWeight != null ? (rawWeight as num).toDouble() : null,
      );
    }).toList();
  }

  // ──────────────────────────────────────────────────────────────
  // SINGLE PATIENT LOOKUP
  // ──────────────────────────────────────────────────────────────

  // Direct single patient lookup is restricted by RLS.
  // We use the `link_patient_by_identifier` RPC for secure lookup-and-link.


  // ──────────────────────────────────────────────────────────────
  // LINK PATIENT
  // ──────────────────────────────────────────────────────────────

  /// Calls the secure RPC to link a patient by their text identifier.
  /// Throws user-friendly errors returned by the RPC or Supabase.
  Future<void> linkPatient({
    required String providerId,
    required String patientIdentifier,
  }) async {
    try {
      await _client.rpc('link_patient_by_identifier', params: {
        'p_identifier': patientIdentifier,
      });
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('An unexpected error occurred while linking the patient.');
    }
  }

  // ──────────────────────────────────────────────────────────────
  // UNLINK PATIENT
  // ──────────────────────────────────────────────────────────────

  /// Removes only the provider-patient link. Does not touch the patient's
  /// account, profile, medications, or any other data.
  Future<void> unlinkPatient({required String patientUserId}) async {
    try {
      await _client.rpc('unlink_patient', params: {
        'p_patient_user_id': patientUserId,
      });
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('An unexpected error occurred while removing the patient.');
    }
  }
}
