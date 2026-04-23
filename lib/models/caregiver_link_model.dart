class CaregiverLinkModel {
  final String id;
  final String patientId;
  final String caregiverUserId;
  final String caregiverName;
  final String? patientIdentifier;
  final String? initiatedBy; // 'patient' | 'caregiver'
  final String status; // pending, active, rejected
  final DateTime createdAt;

  CaregiverLinkModel({
    required this.id,
    required this.patientId,
    required this.caregiverUserId,
    required this.caregiverName,
    this.patientIdentifier,
    this.initiatedBy,
    required this.status,
    required this.createdAt,
  });

  bool get isActive  => status == 'active';
  bool get isPending => status == 'pending';
  bool get isRejected => status == 'rejected';

  factory CaregiverLinkModel.fromMap(Map<String, dynamic> map) {
    final caregiverProfile = map['profiles'] as Map<String, dynamic>?;
    final derivedName = caregiverProfile?['full_name'] as String? ??
        map['caregiver_name'] as String? ?? 'Caregiver';
    final patientData = map['patients'] as Map<String, dynamic>?;
    return CaregiverLinkModel(
      id:                map['id'] as String,
      patientId:         map['patient_id'] as String,
      caregiverUserId:   map['caregiver_user_id'] as String,
      caregiverName:     derivedName,
      patientIdentifier: patientData?['patient_identifier'] as String?,
      initiatedBy:       map['initiated_by'] as String?,
      status:            map['status'] as String? ?? 'pending',
      createdAt:         DateTime.parse(map['created_at'] as String).toLocal(),
    );
  }
}


