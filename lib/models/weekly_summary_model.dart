class WeeklySummaryModel {
  final String patientId;
  final DateTime startDate;
  final DateTime endDate;
  final int totalDoses;
  final int takenCount;
  final int skippedCount;
  final int missedCount;
  final List<String> skippedReasons;
  final String adherenceStatus; // "On Track", "Needs Attention", "Poor Adherence"
  final double adherencePercentage;

  WeeklySummaryModel({
    required this.patientId,
    required this.startDate,
    required this.endDate,
    required this.totalDoses,
    required this.takenCount,
    required this.skippedCount,
    required this.missedCount,
    required this.skippedReasons,
    required this.adherenceStatus,
    required this.adherencePercentage,
  });

  /// Compute adherence status string from percentage
  static String computeStatus(double percentage) {
    if (percentage >= 80) return 'On Track';
    if (percentage >= 50) return 'Needs Attention';
    return 'Poor Adherence';
  }

  factory WeeklySummaryModel.empty(String patientId) {
    final now = DateTime.now();
    return WeeklySummaryModel(
      patientId: patientId,
      startDate: now.subtract(const Duration(days: 6)),
      endDate: now,
      totalDoses: 0,
      takenCount: 0,
      skippedCount: 0,
      missedCount: 0,
      skippedReasons: [],
      adherenceStatus: 'On Track',
      adherencePercentage: 100.0,
    );
  }
}
