class BloodPressureEntryModel {
  final String id;
  final String patientId;
  final int systolic;
  final int diastolic;
  final String unit; // mmHg
  final DateTime timestamp;
  final DateTime? nextMeasurement;
  final String? notes;

  BloodPressureEntryModel({
    required this.id,
    required this.patientId,
    required this.systolic,
    required this.diastolic,
    required this.unit,
    required this.timestamp,
    this.nextMeasurement,
    this.notes,
  });

  factory BloodPressureEntryModel.fromMap(Map<String, dynamic> map) {
    return BloodPressureEntryModel(
      id: map['id'] as String,
      patientId: map['patient_id'] as String,
      systolic: (map['systolic'] as num).toInt(),
      diastolic: (map['diastolic'] as num).toInt(),
      unit: map['unit'] as String? ?? 'mmHg',
      timestamp: DateTime.parse(map['timestamp'] as String).toLocal(),
      nextMeasurement: map['next_measurement'] != null
          ? DateTime.tryParse(map['next_measurement'] as String)?.toLocal()
          : null,
      notes: map['notes'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'patient_id': patientId,
      'systolic': systolic,
      'diastolic': diastolic,
      'unit': unit,
      'timestamp': timestamp.toUtc().toIso8601String(),
      if (nextMeasurement != null)
        'next_measurement': nextMeasurement!.toUtc().toIso8601String(),
      if (notes != null) 'notes': notes,
    };
  }
}
