class ProviderAlertModel {
  final String patientId;
  final String patientName;
  final int skipCount;
  /// Comma-separated unique skip reasons; null/empty if all reasons were blank.
  final String? skipReasons;

  const ProviderAlertModel({
    required this.patientId,
    required this.patientName,
    required this.skipCount,
    this.skipReasons,
  });

  factory ProviderAlertModel.fromMap(Map<String, dynamic> map) {
    final reasons = map['skip_reasons'] as String?;
    return ProviderAlertModel(
      patientId:   map['patient_user_id'] as String,
      patientName: map['patient_name'] as String? ?? 'Patient',
      skipCount:   (map['skip_count'] as num).toInt(),
      skipReasons: (reasons != null && reasons.trim().isNotEmpty)
          ? reasons.trim()
          : null,
    );
  }
}
