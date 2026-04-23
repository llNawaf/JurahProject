class MedicationPlanModel {
  final String id;
  final String patientId;
  final String? providerId;
  /// Injected by the service layer after a profiles lookup — not stored in medication_plans.
  final String? providerName;
  final String medicationName;
  /// Stored as "amount unit" for display (e.g. "500 mg").
  /// DB stores amount and unit in separate columns.
  final String dosage;
  final String medicationType; // maps to dose_type in DB
  final String condition;
  final int frequencyPerDay;
  /// Not persisted in medication_plans — kept for in-memory dose generation only.
  final List<String> scheduleTimes;
  final int durationDays;
  final DateTime startDate;
  final DateTime? endDate;
  final DateTime createdAt;
  final String? notes;

  MedicationPlanModel({
    required this.id,
    required this.patientId,
    this.providerId,
    this.providerName,
    required this.medicationName,
    required this.dosage,
    required this.medicationType,
    required this.condition,
    required this.frequencyPerDay,
    this.scheduleTimes = const [],
    required this.durationDays,
    required this.startDate,
    this.endDate,
    required this.createdAt,
    this.notes,
  });

  factory MedicationPlanModel.fromMap(Map<String, dynamic> map) {
    final amount = (map['amount'] ?? '').toString();
    final unit   = (map['unit']   ?? '').toString();
    final dosage = unit.isNotEmpty ? '$amount $unit'.trim() : amount;

    final start = DateTime.parse(map['start_date'] as String).toLocal();
    final end   = map['end_date'] != null
        ? DateTime.tryParse(map['end_date'] as String)?.toLocal()
        : null;
    final duration = end != null ? end.difference(start).inDays : 7;

    return MedicationPlanModel(
      id:              map['id'] as String,
      patientId:       map['patient_id'] as String,
      providerId:      (map['created_by_provider_user_id'] ?? map['provider_id']) as String?,
      providerName:    map['provider_name'] as String?,
      medicationName:  map['medication_name'] as String,
      dosage:          dosage,
      medicationType:  (map['dose_type'] ?? map['medication_type']) as String? ?? 'pills',
      condition:       map['condition'] as String? ?? 'no_condition',
      frequencyPerDay: map['frequency_per_day'] as int? ?? 1,
      scheduleTimes:   List<String>.from(map['schedule_times'] as List? ?? []),
      durationDays:    duration,
      startDate:       start,
      endDate:         end,
      createdAt:       DateTime.parse(map['created_at'] as String).toLocal(),
      notes:           map['notes'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    // Split "500 mg" back into amount / unit for DB writes.
    final parts     = dosage.trim().split(' ');
    final amountStr = parts.isNotEmpty ? parts[0] : dosage;
    final unitStr   = parts.length > 1 ? parts.sublist(1).join(' ') : '';
    return {
      'patient_id': patientId,
      if (providerId != null) 'created_by_provider_user_id': providerId,
      'medication_name': medicationName,
      'dose_type':       medicationType,
      'condition':       condition,
      'amount':          amountStr,
      'unit':            unitStr,
      'frequency_per_day': frequencyPerDay,
      'start_date': startDate.toUtc().toIso8601String(),
      if (endDate != null) 'end_date': endDate!.toUtc().toIso8601String(),
      if (notes != null && notes!.isNotEmpty) 'notes': notes,
    };
  }
}
