class PatientModel {
  /// In Supabase this equals the patient's auth user_id.
  final String id;
  final String userId;
  final String? patientIdentifier;
  final String fullName;
  final DateTime? dateOfBirth;
  final double? weightKg;

  PatientModel({
    required this.id,
    required this.userId,
    this.patientIdentifier,
    required this.fullName,
    this.dateOfBirth,
    this.weightKg,
  });

  /// First word of fullName — used for avatar initials.
  String get firstName {
    final parts = fullName.trim().split(' ');
    return parts.isNotEmpty ? parts.first : '';
  }

  String get lastName {
    final parts = fullName.trim().split(' ');
    return parts.length > 1 ? parts.sublist(1).join(' ') : '';
  }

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
      'id': id,
      'user_id': userId,
      if (patientIdentifier != null) 'patient_identifier': patientIdentifier,
      'full_name': fullName,
      if (dateOfBirth != null) 'date_of_birth': dateOfBirth!.toIso8601String(),
      if (weightKg != null) 'weight_kg': weightKg,
    };
  }
}
