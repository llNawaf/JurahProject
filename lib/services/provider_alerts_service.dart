import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/provider_alert_model.dart';

class SkippedDoseDetail {
  final String medicationName;
  final String? skipReason;
  const SkippedDoseDetail({required this.medicationName, this.skipReason});
}

class ProviderAlertsService {
  static SupabaseClient get _client => Supabase.instance.client;

  /// Returns patients linked to [providerUserId] who have 3+ skipped doses today.
  Future<List<ProviderAlertModel>> getSkip3Alerts(String providerUserId) async {
    final rows = await _client.rpc(
      'get_skip3_alerts_for_provider',
      params: {'p_provider_user_id': providerUserId},
    );
    return (rows as List)
        .map((r) => ProviderAlertModel.fromMap(r as Map<String, dynamic>))
        .toList();
  }

  /// Returns individual skipped dose details for [patientUserId] today,
  /// verified against the provider link. Backed by `get_patient_skipped_doses_today`.
  Future<List<SkippedDoseDetail>> getSkippedDosesToday(
    String providerUserId,
    String patientUserId,
  ) async {
    final rows = await _client.rpc(
      'get_patient_skipped_doses_today',
      params: {
        'p_provider_user_id': providerUserId,
        'p_patient_user_id':  patientUserId,
      },
    );
    return (rows as List).map((r) {
      final reason = r['skip_reason'] as String?;
      return SkippedDoseDetail(
        medicationName: r['medication_name'] as String? ?? '',
        skipReason: (reason != null && reason.trim().isNotEmpty)
            ? reason.trim()
            : null,
      );
    }).toList();
  }
}
