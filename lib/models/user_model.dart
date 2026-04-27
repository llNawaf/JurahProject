class UserModel {
  final String _id;
  final String _fullName;
  final String? _email;
  final String? phone; // not in UML private list
  final List<String> _roles;
  final String? _verificationStatus;
  final String? _patientIdentifier;
  final DateTime? _dateOfBirth;
  final double? _weightKg;

  String get id => _id;
  String get fullName => _fullName;
  String? get email => _email;
  List<String> get roles => _roles;
  String? get verificationStatus => _verificationStatus;
  String? get patientIdentifier => _patientIdentifier;
  DateTime? get dateOfBirth => _dateOfBirth;
  double? get weightKg => _weightKg;

  UserModel({
    required String id,
    required String fullName,
    String? email,
    this.phone,
    required List<String> roles,
    String? verificationStatus,
    String? patientIdentifier,
    DateTime? dateOfBirth,
    double? weightKg,
  })  : _id = id,
        _fullName = fullName,
        _email = email,
        _roles = roles,
        _verificationStatus = verificationStatus,
        _patientIdentifier = patientIdentifier,
        _dateOfBirth = dateOfBirth,
        _weightKg = weightKg;

  bool get isProvider => _roles.contains('provider');
  bool get isPatient => _roles.contains('patient');
  bool get isCaregiver => _roles.contains('caregiver');
  bool get hasMultipleRoles => _roles.length > 1;

  /// Computed from dateOfBirth; null when dateOfBirth is unknown.
  int? get age {
    if (_dateOfBirth == null) return null;
    final now = DateTime.now();
    int a = now.year - _dateOfBirth!.year;
    if (now.month < _dateOfBirth!.month ||
        (now.month == _dateOfBirth!.month && now.day < _dateOfBirth!.day)) {
      a--;
    }
    return a;
  }

  /// True when this user is not a patient, or when both dateOfBirth and
  /// weightKg are filled. Used to gate the complete-profile redirect.
  bool get isPatientProfileComplete =>
      !isPatient || (_dateOfBirth != null && _weightKg != null);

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
      'id': _id,
      'full_name': _fullName,
      'email': _email,
      'phone': phone,
      'roles': _roles,
      'verification_status': _verificationStatus,
      'patient_identifier': _patientIdentifier,
    };
  }
}
