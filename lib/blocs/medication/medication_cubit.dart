import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/medication_plan_model.dart';
import '../../services/medication_service.dart';

class MedicationState {
  final List<MedicationPlanModel> plans;
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final bool saved;

  const MedicationState({
    this.plans = const [],
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.saved = false,
  });

  MedicationState copyWith({
    List<MedicationPlanModel>? plans,
    bool? isLoading,
    bool? isSaving,
    String? error,
    bool? saved,
    bool clearError = false,
  }) {
    return MedicationState(
      plans: plans ?? this.plans,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : (error ?? this.error),
      saved: saved ?? this.saved,
    );
  }
}

class MedicationCubit extends Cubit<MedicationState> {
  final MedicationService _medicationService;

  MedicationCubit(this._medicationService) : super(const MedicationState());

  Future<void> loadPlansForPatient(String patientId) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final plans = await _medicationService.getPlansForPatient(patientId);
      emit(state.copyWith(plans: plans, isLoading: false));
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: 'Failed to load medication plans: ${e.toString().replaceFirst('Exception: ', '')}'));
    }
  }

  Future<void> createPlan({
    required String patientId,
    required String providerId,
    required String medicationName,
    required String amount,
    required String unit,
    required String doseType,
    required String condition,
    required int frequencyPerDay,
    required List<String> scheduleTimes,
    required int durationDays,
    List<String> injectionSites = const [],
    String? notes,
  }) async {
    emit(state.copyWith(isSaving: true, saved: false, clearError: true));
    try {
      final plan = await _medicationService.createPlan(
        patientId: patientId,
        providerId: providerId,
        medicationName: medicationName,
        amount: amount,
        unit: unit,
        doseType: doseType,
        condition: condition,
        frequencyPerDay: frequencyPerDay,
        scheduleTimes: scheduleTimes,
        durationDays: durationDays,
        injectionSites: injectionSites,
        notes: notes,
      );
      emit(state.copyWith(
        plans: [plan, ...state.plans],
        isSaving: false,
        saved: true,
      ));
    } catch (e) {
      emit(state.copyWith(isSaving: false, error: e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> deletePlan({
    required String planId,
    required String patientId,
  }) async {
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      await _medicationService.deletePlan(planId);
      await loadPlansForPatient(patientId);
      emit(state.copyWith(isSaving: false, saved: true));
    } catch (e) {
      emit(state.copyWith(
          isSaving: false,
          error: e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> updatePlan({
    required String planId,
    required String medicationName,
    required String amount,
    required String unit,
    required String condition,
    required String patientId,
  }) async {
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      await _medicationService.updatePlan(
        planId: planId,
        medicationName: medicationName,
        amount: amount,
        unit: unit,
        condition: condition,
      );
      await loadPlansForPatient(patientId);
      emit(state.copyWith(isSaving: false, saved: true));
    } catch (e) {
      emit(state.copyWith(
          isSaving: false,
          error: e.toString().replaceFirst('Exception: ', '')));
    }
  }

  void resetSaved() {
    emit(state.copyWith(saved: false));
  }
}
