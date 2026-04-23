class DoseModel {
  final String id;
  final String medicationPlanId;
  final String medicationName;
  final String dosage;
  final String condition;
  final DateTime scheduledTime;
  final String status; // pending, taken, skipped, missed
  final String? skipReason;
  final DateTime? statusUpdatedAt;
  final String? injectionSite;

  DoseModel({
    required this.id,
    required this.medicationPlanId,
    required this.medicationName,
    required this.dosage,
    required this.condition,
    required this.scheduledTime,
    required this.status,
    this.skipReason,
    this.statusUpdatedAt,
    this.injectionSite,
  });

  bool get isPending => status == 'pending';
  bool get isTaken => status == 'taken';
  bool get isSkipped => status == 'skipped';
  bool get isMissed => status == 'missed';
  bool get isHandled => status != 'pending';

  factory DoseModel.fromMap(Map<String, dynamic> map) {
    final plan   = map['medication_plans'] as Map<String, dynamic>?;
    final amount = (plan?['amount'] ?? plan?['dosage'] ?? map['amount'] ?? '').toString();
    final unit   = (plan?['unit']   ?? map['unit']   ?? '').toString();
    final dosage = unit.isNotEmpty ? '$amount $unit'.trim() : amount;
    return DoseModel(
      id:               map['id'] as String,
      medicationPlanId: map['medication_plan_id'] as String,
      medicationName:   plan?['medication_name'] as String? ??
                        map['medication_name'] as String? ?? '',
      dosage:           dosage,
      condition:        plan?['condition'] as String? ?? map['condition'] as String? ?? 'none',
      scheduledTime:    DateTime.parse(map['scheduled_time'] as String).toLocal(),
      status:           map['status'] as String? ?? 'pending',
      skipReason:       map['skip_reason'] as String?,
      statusUpdatedAt:  map['status_updated_at'] != null
                        ? DateTime.tryParse(map['status_updated_at'] as String)?.toLocal()
                        : null,
      injectionSite:    map['injection_site'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'medication_plan_id': medicationPlanId,
      'scheduled_time':     scheduledTime.toUtc().toIso8601String(),
      'status':             status,
      if (skipReason != null) 'skip_reason': skipReason,
      if (statusUpdatedAt != null)
        'status_updated_at': statusUpdatedAt!.toUtc().toIso8601String(),
    };
  }
}
