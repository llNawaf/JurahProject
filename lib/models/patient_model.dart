class PatientModel {
  /// In Supabase this equals the patient's auth user_id.
  final String _id;
  final String _userId;
  final String? _patientIdentifier;
  final String _fullName;
  final DateTime? _dateOfBirth;
  final double? _weightKg;

  String get id => _id;
  String get userId => _userId;
  String? get patientIdentifier => _patientIdentifier;
  String get fullName => _fullName;
  DateTime? get dateOfBirth => _dateOfBirth;
  double? get weightKg => _weightKg;

  PatientModel({
    required String id,
    required String userId,
    String? patientIdentifier,
    required String fullName,
    DateTime? dateOfBirth,
    double? weightKg,
  })  : _id = id,
        _userId = userId,
        _patientIdentifier = patientIdentifier,
        _fullName = fullName,
        _dateOfBirth = dateOfBirth,
        _weightKg = weightKg;

  /// First word of fullName — used for avatar initials.
  String get firstName {
    final parts = _fullName.trim().split(' ');
    return parts.isNotEmpty ? parts.first : '';
  }

  String get lastName {
    final parts = _fullName.trim().split(' ');
    return parts.length > 1 ? parts.sublist(1).join(' ') : '';
  }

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

  factory PatientModel.fromMap(Map<String, dynamic> map) {
    final full = map['full_name'] as String?;
    final firstName = map['first_name'] as String? ?? '';
    final lastName = map['last_name'] as String? ?? '';
    final rawWeight = map['weight_kg'];
    return PatientModel(
      id: (map['id'] ?? map['user_id']) as String,
      userId: map['user_id'] as String,
      patientIdentifier: map['patient_identifier']?.toString(),
      fullName: full ?? '$firstName $lastName'.trim(),
      dateOfBirth: map['date_of_birth'] != null
          ? DateTime.tryParse(map['date_of_birth'] as String)
          : null,
      weightKg: rawWeight != null ? (rawWeight as num).toDouble() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': _id,
      'user_id': _userId,
      if (_patientIdentifier != null) 'patient_identifier': _patientIdentifier,
      'full_name': _fullName,
      if (_dateOfBirth != null) 'date_of_birth': _dateOfBirth!.toIso8601String(),
      if (_weightKg != null) 'weight_kg': _weightKg,
    };
  }
}
