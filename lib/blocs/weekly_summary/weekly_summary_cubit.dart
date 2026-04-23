import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/weekly_summary_model.dart';
import '../../services/weekly_summary_service.dart';

class WeeklySummaryState {
  final WeeklySummaryModel? summary;
  final bool isLoading;
  final String? error;

  const WeeklySummaryState({
    this.summary,
    this.isLoading = false,
    this.error,
  });

  WeeklySummaryState copyWith({
    WeeklySummaryModel? summary,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return WeeklySummaryState(
      summary: summary ?? this.summary,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class WeeklySummaryCubit extends Cubit<WeeklySummaryState> {
  final WeeklySummaryService _summaryService;

  WeeklySummaryCubit(this._summaryService) : super(const WeeklySummaryState());

  Future<void> load(
    String patientId, {
    DateTime? anchorDate,
    String? planId,
  }) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final summary = await _summaryService.getSummary(
        patientId,
        anchorDate: anchorDate,
        medicationPlanId: planId,
      );
      emit(state.copyWith(summary: summary, isLoading: false));
    } catch (_) {
      emit(state.copyWith(
        isLoading: false,
        error: 'Failed to load weekly summary.',
      ));
    }
  }
}
