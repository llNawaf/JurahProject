class BloodSugarEntryModel {
  final String id;
  final String patientId;
  final double value;
  final String unit; // mg/dL or mmol/L
  final DateTime timestamp;
  final DateTime? nextMeasurement;
  final String? notes;
  final String? method;     // e.g. 'Fingerstick', 'CGM', 'Lab Test'
  final String? contextTag; // e.g. 'Fasting', 'Before Breakfast'

  BloodSugarEntryModel({
    required this.id,
    required this.patientId,
    required this.value,
    required this.unit,
    required this.timestamp,
    this.nextMeasurement,
    this.notes,
    this.method,
    this.contextTag,
  });

  factory BloodSugarEntryModel.fromMap(Map<String, dynamic> map) {
    return BloodSugarEntryModel(
      id: map['id'] as String,
      patientId: map['patient_id'] as String,
      value: (map['value'] as num).toDouble(),
      unit: map['unit'] as String? ?? 'mg/dL',
      timestamp: DateTime.parse(map['timestamp'] as String).toLocal(),
      nextMeasurement: map['next_measurement'] != null
          ? DateTime.tryParse(map['next_measurement'] as String)?.toLocal()
          : null,
      notes: map['notes'] as String?,
      method: map['method'] as String?,
      contextTag: map['context_tag'] as String?,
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
      if (method != null) 'method': method,
      if (contextTag != null) 'context_tag': contextTag,
    };
  }
}
