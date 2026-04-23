class AppointmentModel {
  final String id;
  final String patientId;
  final String providerId;
  final String providerName;
  /// Mapped from `title` column in DB.
  final String appointmentType;
  /// Mapped from `scheduled_time` column in DB.
  final DateTime dateTime;
  final String? notes;
  final String status;
  final DateTime createdAt;

  AppointmentModel({
    required this.id,
    required this.patientId,
    required this.providerId,
    required this.providerName,
    required this.appointmentType,
    required this.dateTime,
    this.notes,
    this.status = 'scheduled',
    required this.createdAt,
  });

  bool get isUpcoming => dateTime.isAfter(DateTime.now());

  factory AppointmentModel.fromMap(Map<String, dynamic> map) {
    // Provider name is injected by the service layer after a profiles lookup.
    final providerName = map['provider_name'] as String? ?? 'Provider';

    return AppointmentModel(
      id:              map['id'] as String,
      patientId:       map['patient_id'] as String,
      providerId:      (map['created_by_provider_user_id'] ?? map['provider_id']) as String,
      providerName:    providerName,
      appointmentType: (map['title'] ?? map['appointment_type']) as String? ?? 'Appointment',
      dateTime:        DateTime.parse((map['scheduled_time'] ?? map['date_time']) as String).toLocal(),
      notes:           map['notes'] as String?,
      status:          map['status'] as String? ?? 'scheduled',
      createdAt:       DateTime.parse(map['created_at'] as String).toLocal(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'patient_id':                    patientId,
      'created_by_provider_user_id':   providerId,
      'title':                         appointmentType,
      'scheduled_time':                dateTime.toUtc().toIso8601String(),
      if (notes != null) 'notes':      notes,
    };
  }
}
