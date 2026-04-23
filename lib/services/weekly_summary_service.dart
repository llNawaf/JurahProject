import '../models/dose_model.dart';
import '../models/weekly_summary_model.dart';
import 'dose_service.dart';

class WeeklySummaryService {
  final DoseService _doseService;

  WeeklySummaryService(this._doseService);

  /// Compute the 7-day adherence summary for a patient.
  /// [anchorDate] defaults to today; summary covers anchorDate-6 through anchorDate.
  Future<WeeklySummaryModel> getSummary(
    String patientId, {
    DateTime? anchorDate,
    String? medicationPlanId,
  }) async {
    final end = anchorDate ?? DateTime.now();
    final endOfDay = DateTime(end.year, end.month, end.day, 23, 59, 59);
    final startOfDay = DateTime(end.year, end.month, end.day)
        .subtract(const Duration(days: 6));

    final doses = await _doseService.getDosesInRange(
      patientId,
      startOfDay,
      endOfDay,
      medicationPlanId: medicationPlanId,
    );

    return _compute(patientId, startOfDay, endOfDay, doses);
  }

  WeeklySummaryModel _compute(
    String patientId,
    DateTime start,
    DateTime end,
    List<DoseModel> doses,
  ) {
    final now = DateTime.now();
    int total = 0;
    int taken = 0;
    int skipped = 0;
    int missed = 0;
    final reasons = <String>[];

    for (final dose in doses) {
      // Future doses that haven't elapsed yet don't count toward total
      if (dose.scheduledTime.isAfter(now)) continue;

      total++;

      switch (dose.status) {
        case 'taken':
          taken++;
          break;
        case 'skipped':
          skipped++;
          if (dose.skipReason != null && dose.skipReason!.isNotEmpty) {
            reasons.add(dose.skipReason!);
          }
          break;
        case 'missed':
          missed++;
          break;
        default:
          // pending but time has passed — count as missed
          if (dose.scheduledTime.isBefore(now)) {
            missed++;
          }
      }
    }

    final percentage = total > 0 ? (taken / total) * 100 : 100.0;
    final status = WeeklySummaryModel.computeStatus(percentage);

    return WeeklySummaryModel(
      patientId: patientId,
      startDate: start,
      endDate: end,
      totalDoses: total,
      takenCount: taken,
      skippedCount: skipped,
      missedCount: missed,
      skippedReasons: reasons,
      adherenceStatus: status,
      adherencePercentage: percentage,
    );
  }
}
