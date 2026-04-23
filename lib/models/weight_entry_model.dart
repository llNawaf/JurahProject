class WeightEntryModel {
  final String id;
  final String patientId;
  final double value;
  final String unit; // kg or lbs
  final DateTime timestamp;
  final DateTime? nextMeasurement;
  final String? notes;

  WeightEntryModel({
    required this.id,
    required this.patientId,
    required this.value,
    required this.unit,
    required this.timestamp,
    this.nextMeasurement,
    this.notes,
  });

  factory WeightEntryModel.fromMap(Map<String, dynamic> map) {
    return WeightEntryModel(
      id: map['id'] as String,
      patientId: map['patient_id'] as String,
      value: (map['value'] as num).toDouble(),
      unit: map['unit'] as String? ?? 'kg',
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
      'value': value,
      'unit': unit,
      'timestamp': timestamp.toUtc().toIso8601String(),
      if (nextMeasurement != null)
        'next_measurement': nextMeasurement!.toUtc().toIso8601String(),
      if (notes != null) 'notes': notes,
    };
  }
}