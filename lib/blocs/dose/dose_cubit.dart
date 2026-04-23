import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/dose_model.dart';
import '../../services/dose_service.dart';
import '../../services/notification_service.dart';

class DoseState {
  final List<DoseModel> doses;
  final bool isLoading;
  final String? error;

  const DoseState({
    this.doses = const [],
    this.isLoading = false,
    this.error,
  });

  DoseState copyWith({
    List<DoseModel>? doses,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return DoseState(
      doses: doses ?? this.doses,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class DoseCubit extends Cubit<DoseState> {
  final DoseService _doseService;

  DoseCubit(this._doseService) : super(const DoseState());

  Future<void> loadDosesForToday(String patientId) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      await _doseService.autoMarkMissed(patientId);
      final doses = await _doseService.getDosesForDate(patientId, DateTime.now());
      doses.sort((a, b) {
        final aGroup = a.isPending ? 0 : 1;
        final bGroup = b.isPending ? 0 : 1;
        if (aGroup != bGroup) return aGroup.compareTo(bGroup);
        return a.scheduledTime.compareTo(b.scheduledTime);
      });
      emit(state.copyWith(doses: doses, isLoading: false));
      NotificationService.scheduleDoseReminders(doses).ignore();
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: 'Failed to load today\'s doses.'));
    }
  }

  Future<void> markTaken(String doseId) async {
    try {
      final updated = await _doseService.updateDoseStatus(doseId, status: 'taken');
      _replaceDose(updated);
    } catch (e) {
      emit(state.copyWith(error: 'Failed to update dose status.'));
    }
  }

  Future<void> markSkipped(String doseId, String reason) async {
    try {
      final updated = await _doseService.updateDoseStatus(
        doseId,
        status: 'skipped',
        skippedReason: reason,
      );
      _replaceDose(updated);
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> markMissed(String doseId) async {
    try {
      final updated = await _doseService.updateDoseStatus(doseId, status: 'missed');
      _replaceDose(updated);
    } catch (e) {
      emit(state.copyWith(error: 'Failed to update dose status.'));
    }
  }

  void _replaceDose(DoseModel updated) {
    final list = state.doses.map((d) => d.id == updated.id ? updated : d).toList();
    emit(state.copyWith(doses: list));
  }
}
