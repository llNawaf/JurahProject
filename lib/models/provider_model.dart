class ProviderModel {
  final String _id;
  final String _userId;
  final String _firstName;
  final String _lastName;
  final String? _specialty;

  String get id => _id;
  String get userId => _userId;
  String get firstName => _firstName;
  String get lastName => _lastName;
  String? get specialty => _specialty;

  ProviderModel({
    required String id,
    required String userId,
    required String firstName,
    required String lastName,
    String? specialty,
  })  : _id = id,
        _userId = userId,
        _firstName = firstName,
        _lastName = lastName,
        _specialty = specialty;

  String get fullName => '$_firstName $_lastName';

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
      'id': _id,
      'user_id': _userId,
      'first_name': _firstName,
      'last_name': _lastName,
      if (_specialty != null) 'specialty': _specialty,
    };
  }
}
