import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/blood_pressure_entry_model.dart';
import '../models/blood_sugar_entry_model.dart';
import '../models/weight_entry_model.dart';

class HealthService {
  static SupabaseClient get _client => Supabase.instance.client;

  // ──────────────────────────────────────────────────────────────
  // INTERNAL HELPERS
  // ──────────────────────────────────────────────────────────────

  /// Resolves the internal `patients.id` UUID from an auth UID.
  Future<String?> _resolveInternalPatientId(String authUid) async {
    final row = await _client
        .from('patients')
        .select('id')
        .eq('user_id', authUid)
        .maybeSingle();
    return row?['id'] as String?;
  }

  // ──────────────────────────────────────────────────────────────
  // BLOOD SUGAR
  // ──────────────────────────────────────────────────────────────

  Future<List<BloodSugarEntryModel>> getBloodSugarHistory(
    String patientId, {
    int limit = 20,
  }) async {
    final internalId = await _resolveInternalPatientId(patientId);
    if (internalId == null) return [];

    final rows = await _client
        .from('blood_sugar_entries')
        .select()
        .eq('patient_id', internalId)
        .order('timestamp', ascending: false)
        .limit(limit);

    return (rows as List)
        .map<BloodSugarEntryModel>(
          (r) => BloodSugarEntryModel.fromMap(r as Map<String, dynamic>),
        )
        .toList();
  }

  Future<BloodSugarEntryModel> addBloodSugar({
    required String patientId,
    required double value,
    required String unit,
    String? method,
    String? contextTag,
    DateTime? recordedAt,
    DateTime? nextMeasurement,
    String? notes,
  }) async {
    final internalId = await _resolveInternalPatientId(patientId);
    if (internalId == null) {
      throw Exception('Patient profile not found. Cannot save blood sugar reading.');
    }

    final inserted = await _client
        .from('blood_sugar_entries')
        .insert({
          'patient_id': internalId,
          'value': value,
          'unit': unit,
          'timestamp': (recordedAt ?? DateTime.now()).toUtc().toIso8601String(),
          if (method != null && method.isNotEmpty) 'method': method,
          if (contextTag != null && contextTag.isNotEmpty) 'context_tag': contextTag,
          if (nextMeasurement != null)
            'next_measurement': nextMeasurement.toUtc().toIso8601String(),
          if (notes != null && notes.isNotEmpty) 'notes': notes,
        })
        .select()
        .single();

    return BloodSugarEntryModel.fromMap(inserted);
  }

  Future<void> deleteBloodSugar(String entryId) async {
    await _client.from('blood_sugar_entries').delete().eq('id', entryId);
  }

  // ──────────────────────────────────────────────────────────────
  // WEIGHT
  // ──────────────────────────────────────────────────────────────

  Future<List<WeightEntryModel>> getWeightHistory(
    String patientId, {
    int limit = 20,
  }) async {
    final internalId = await _resolveInternalPatientId(patientId);
    if (internalId == null) return [];

    final rows = await _client
        .from('weight_entries')
        .select()
        .eq('patient_id', internalId)
        .order('timestamp', ascending: false)
        .limit(limit);

    return (rows as List)
        .map<WeightEntryModel>(
          (r) => WeightEntryModel.fromMap(r as Map<String, dynamic>),
        )
        .toList();
  }

  Future<WeightEntryModel> addWeight({
    required String patientId,
    required double value,
    required String unit,
    DateTime? recordedAt,
    DateTime? nextMeasurement,
    String? notes,
  }) async {
    final internalId = await _resolveInternalPatientId(patientId);
    if (internalId == null) {
      throw Exception('Patient profile not found. Cannot save weight reading.');
    }

    final inserted = await _client
        .from('weight_entries')
        .insert({
          'patient_id': internalId,
          'value': value,
          'unit': unit,
          'timestamp': (recordedAt ?? DateTime.now()).toUtc().toIso8601String(),
          if (nextMeasurement != null)
            'next_measurement': nextMeasurement.toUtc().toIso8601String(),
          if (notes != null && notes.isNotEmpty) 'notes': notes,
        })
        .select()
        .single();

    return WeightEntryModel.fromMap(inserted);
  }

  Future<void> deleteWeight(String entryId) async {
    await _client.from('weight_entries').delete().eq('id', entryId);
  }

  // ──────────────────────────────────────────────────────────────
  // WEIGHT GOAL
  // ──────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>?> getWeightGoal(String patientId) async {
    final internalId = await _resolveInternalPatientId(patientId);
    if (internalId == null) return null;

    return await _client
        .from('patient_weight_goals')
        .select('goal_value, goal_unit')
        .eq('patient_id', internalId)
        .maybeSingle();
  }

  Future<void> setWeightGoal({
    required String patientId,
    required double goalValue,
    required String unit,
  }) async {
    final internalId = await _resolveInternalPatientId(patientId);
    if (internalId == null) {
      throw Exception('Patient profile not found. Cannot save weight goal.');
    }

    await _client.from('patient_weight_goals').upsert(
      {
        'patient_id': internalId,
        'goal_value': goalValue,
        'goal_unit': unit,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      onConflict: 'patient_id',
    );
  }

  // ──────────────────────────────────────────────────────────────
  // BLOOD PRESSURE
  // ──────────────────────────────────────────────────────────────

  Future<List<BloodPressureEntryModel>> getBloodPressureHistory(
    String patientId, {
    int limit = 20,
  }) async {
    final internalId = await _resolveInternalPatientId(patientId);
    if (internalId == null) return [];

    final rows = await _client
        .from('blood_pressure_entries')
        .select()
        .eq('patient_id', internalId)
        .order('timestamp', ascending: false)
        .limit(limit);

    return (rows as List)
        .map<BloodPressureEntryModel>(
          (r) => BloodPressureEntryModel.fromMap(r as Map<String, dynamic>),
        )
        .toList();
  }

  Future<BloodPressureEntryModel> addBloodPressure({
    required String patientId,
    required int systolic,
    required int diastolic,
    String unit = 'mmHg',
    DateTime? recordedAt,
    DateTime? nextMeasurement,
    String? notes,
  }) async {
    final internalId = await _resolveInternalPatientId(patientId);
    if (internalId == null) {
      throw Exception(
          'Patient profile not found. Cannot save blood pressure reading.');
    }

    final inserted = await _client
        .from('blood_pressure_entries')
        .insert({
          'patient_id': internalId,
          'systolic': systolic,
          'diastolic': diastolic,
          'unit': unit,
          'timestamp': (recordedAt ?? DateTime.now()).toUtc().toIso8601String(),
          if (nextMeasurement != null)
            'next_measurement': nextMeasurement.toUtc().toIso8601String(),
          if (notes != null && notes.isNotEmpty) 'notes': notes,
        })
        .select()
        .single();

    return BloodPressureEntryModel.fromMap(inserted);
  }

  Future<void> deleteBloodPressure(String entryId) async {
    await _client.from('blood_pressure_entries').delete().eq('id', entryId);
  }

  // ──────────────────────────────────────────────────────────────
  // READ-ONLY access for Provider / Caregiver
  // ──────────────────────────────────────────────────────────────

  /// For caregiver use only: queries directly by internal patients.id UUID,
  /// skipping the user_id resolution step.
  Future<List<BloodSugarEntryModel>> getBloodSugarByInternalPatientId(
    String internalPatientId, {
    int limit = 20,
  }) async {
    final rows = await _client
        .from('blood_sugar_entries')
        .select()
        .eq('patient_id', internalPatientId)
        .order('timestamp', ascending: false)
        .limit(limit);

    return (rows as List)
        .map<BloodSugarEntryModel>(
          (r) => BloodSugarEntryModel.fromMap(r as Map<String, dynamic>),
        )
        .toList();
  }

  Future<List<BloodSugarEntryModel>> getBloodSugarForPatient(
    String patientId, {
    int limit = 20,
  }) =>
      getBloodSugarHistory(patientId, limit: limit);

  Future<List<WeightEntryModel>> getWeightForPatient(
    String patientId, {
    int limit = 20,
  }) =>
      getWeightHistory(patientId, limit: limit);

  Future<List<BloodPressureEntryModel>> getBloodPressureForPatient(
    String patientId, {
    int limit = 20,
  }) =>
      getBloodPressureHistory(patientId, limit: limit);

  Future<List<BloodPressureEntryModel>> getBloodPressureByInternalPatientId(
    String internalPatientId, {
    int limit = 20,
  }) async {
    final rows = await _client
        .from('blood_pressure_entries')
        .select()
        .eq('patient_id', internalPatientId)
        .order('timestamp', ascending: false)
        .limit(limit);

    return (rows as List)
        .map<BloodPressureEntryModel>(
          (r) => BloodPressureEntryModel.fromMap(r as Map<String, dynamic>),
        )
        .toList();
  }
}
