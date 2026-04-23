class ProviderModel {
  final String id;
  final String userId;
  final String firstName;
  final String lastName;
  final String? specialty;

  ProviderModel({
    required this.id,
    required this.userId,
    required this.firstName,
    required this.lastName,
    this.specialty,
  });

  String get fullName => '$firstName $lastName';

  factory ProviderModel.fromMap(Map<String, dynamic> map) {
    return ProviderModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      firstName: map['first_name'] as String? ?? '',
      lastName: map['last_name'] as String? ?? '',
      specialty: map['specialty'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'first_name': firstName,
      'last_name': lastName,
      if (specialty != null) 'specialty': specialty,
    };
  }
}
