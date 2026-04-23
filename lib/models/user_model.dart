class UserModel {
  final String id;
  final String fullName;
  final String? email;
  final String? phone;
  final List<String> roles; // 'patient', 'provider', 'caregiver'
  final String? verificationStatus; // 'pending', 'approved', 'rejected'
  final String? patientIdentifier;
  final DateTime? dateOfBirth;
  final double? weightKg;

  UserModel({
    required this.id,
    required this.fullName,
    this.email,
    this.phone,
    required this.roles,
    this.verificationStatus,
    this.patientIdentifier,
    this.dateOfBirth,
    this.weightKg,
  });

  bool get isProvider => roles.contains('provider');
  bool get isPatient => roles.contains('patient');
  bool get isCaregiver => roles.contains('caregiver');
  bool get hasMultipleRoles => roles.length > 1;

  /// Computed from dateOfBirth; null when dateOfBirth is unknown.
  int? get age {
    if (dateOfBirth == null) return null;
    final now = DateTime.now();
    int a = now.year - dateOfBirth!.year;
    if (now.month < dateOfBirth!.month ||
        (now.month == dateOfBirth!.month && now.day < dateOfBirth!.day)) {
      a--;
    }
    return a;
  }

  /// True when this user is not a patient, or when both dateOfBirth and
  /// weightKg are filled. Used to gate the complete-profile redirect.
  bool get isPatientProfileComplete =>
      !isPatient || (dateOfBirth != null && weightKg != null);

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String,
      fullName: map['full_name'] as String? ?? '',
      email: map['email'] as String?,
      phone: map['phone'] as String?,
      roles: List<String>.from(map['roles'] as List? ?? []),
      verificationStatus: map['verification_status'] as String?,
      patientIdentifier: map['patient_identifier'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'roles': roles,
      'verification_status': verificationStatus,
      'patient_identifier': patientIdentifier,
    };
  }
}
