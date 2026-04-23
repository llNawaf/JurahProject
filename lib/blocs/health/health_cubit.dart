import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/blood_pressure_entry_model.dart';
import '../../models/blood_sugar_entry_model.dart';
import '../../models/weight_entry_model.dart';
import '../../services/health_service.dart';
import '../../services/notification_service.dart';

class HealthState {
  final List<BloodSugarEntryModel> bloodSugarHistory;
  final List<WeightEntryModel> weightHistory;
  final List<BloodPressureEntryModel> bloodPressureHistory;
  final bool isLoadingBloodSugar;
  final bool isLoadingWeight;
  final bool isLoadingBloodPressure;
  final bool isSavingBloodSugar;
  final bool isSavingWeight;
  final bool isSavingBloodPressure;
  final double? weightGoal;
  final String weightGoalUnit;
  final bool isLoadingWeightGoal;
  final bool isSavingWeightGoal;
  final String? error;

  const HealthState({
    this.bloodSugarHistory = const [],
    this.weightHistory = const [],
    this.bloodPressureHistory = const [],
    this.isLoadingBloodSugar = false,
    this.isLoadingWeight = false,
    this.isLoadingBloodPressure = false,
    this.isSavingBloodSugar = false,
    this.isSavingWeight = false,
    this.isSavingBloodPressure = false,
    this.weightGoal,
    this.weightGoalUnit = 'kg',
    this.isLoadingWeightGoal = false,
    this.isSavingWeightGoal = false,
    this.error,
  });

  HealthState copyWith({
    List<BloodSugarEntryModel>? bloodSugarHistory,
    List<WeightEntryModel>? weightHistory,
    List<BloodPressureEntryModel>? bloodPressureHistory,
    bool? isLoadingBloodSugar,
    bool? isLoadingWeight,
    bool? isLoadingBloodPressure,
    bool? isSavingBloodSugar,
    bool? isSavingWeight,
    bool? isSavingBloodPressure,
    double? weightGoal,
    bool clearWeightGoal = false,
    String? weightGoalUnit,
    bool? isLoadingWeightGoal,
    bool? isSavingWeightGoal,
    String? error,
    bool clearError = false,
  }) {
    return HealthState(
      bloodSugarHistory: bloodSugarHistory ?? this.bloodSugarHistory,
      weightHistory: weightHistory ?? this.weightHistory,
      bloodPressureHistory: bloodPressureHistory ?? this.bloodPressureHistory,
      isLoadingBloodSugar: isLoadingBloodSugar ?? this.isLoadingBloodSugar,
      isLoadingWeight: isLoadingWeight ?? this.isLoadingWeight,
      isLoadingBloodPressure:
          isLoadingBloodPressure ?? this.isLoadingBloodPressure,
      isSavingBloodSugar: isSavingBloodSugar ?? this.isSavingBloodSugar,
      isSavingWeight: isSavingWeight ?? this.isSavingWeight,
      isSavingBloodPressure:
          isSavingBloodPressure ?? this.isSavingBloodPressure,
      weightGoal: clearWeightGoal ? null : (weightGoal ?? this.weightGoal),
      weightGoalUnit: weightGoalUnit ?? this.weightGoalUnit,
      isLoadingWeightGoal: isLoadingWeightGoal ?? this.isLoadingWeightGoal,
      isSavingWeightGoal: isSavingWeightGoal ?? this.isSavingWeightGoal,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class HealthCubit extends Cubit<HealthState> {
  final HealthService _healthService;

  HealthCubit(this._healthService) : super(const HealthState());

  Future<void> loadAll(String patientId) async {
    loadBloodSugar(patientId);
    loadWeight(patientId);
    loadWeightGoal(patientId);
    loadBloodPressure(patientId);
  }

  // ──────────────────────────────────────────────────────────────
  // BLOOD SUGAR
  // ──────────────────────────────────────────────────────────────

  Future<void> loadBloodSugar(String patientId) async {
    emit(state.copyWith(isLoadingBloodSugar: true, clearError: true));
    try {
      final history = await _healthService.getBloodSugarHistory(patientId);
      emit(state.copyWith(bloodSugarHistory: history, isLoadingBloodSugar: false));
    } catch (e) {
      emit(state.copyWith(
        isLoadingBloodSugar: false,
        error: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  Future<void> saveBloodSugar({
    required String patientId,
    required double value,
    required String unit,
    String? method,
    String? contextTag,
    DateTime? recordedAt,
    DateTime? nextMeasurement,
    String? notes,
  }) async {
    emit(state.copyWith(isSavingBloodSugar: true, clearError: true));
    try {
      final entry = await _healthService.addBloodSugar(
        patientId: patientId,
        value: value,
        unit: unit,
        method: method,
        contextTag: contextTag,
        recordedAt: recordedAt,
        nextMeasurement: nextMeasurement,
        notes: notes,
      );
      emit(state.copyWith(
        bloodSugarHistory: [entry, ...state.bloodSugarHistory],
        isSavingBloodSugar: false,
      ));
      if (nextMeasurement != null) {
        NotificationService.scheduleMeasurementReminder(
                nextMeasurement, 'bloodSugar')
            .ignore();
      }
    } catch (e) {
      emit(state.copyWith(
        isSavingBloodSugar: false,
        error: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  // ──────────────────────────────────────────────────────────────
  // WEIGHT
  // ──────────────────────────────────────────────────────────────

  Future<void> loadWeight(String patientId) async {
    emit(state.copyWith(isLoadingWeight: true));
    try {
      final history = await _healthService.getWeightHistory(patientId);
      emit(state.copyWith(weightHistory: history, isLoadingWeight: false));
    } catch (e) {
      emit(state.copyWith(
        isLoadingWeight: false,
        error: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  Future<void> saveWeight({
    required String patientId,
    required double value,
    required String unit,
    DateTime? recordedAt,
    DateTime? nextMeasurement,
    String? notes,
  }) async {
    emit(state.copyWith(isSavingWeight: true, clearError: true));
    try {
      final entry = await _healthService.addWeight(
        patientId: patientId,
        value: value,
        unit: unit,
        recordedAt: recordedAt,
        nextMeasurement: nextMeasurement,
        notes: notes,
      );
      emit(state.copyWith(
        weightHistory: [entry, ...state.weightHistory],
        isSavingWeight: false,
      ));
      if (nextMeasurement != null) {
        NotificationService.scheduleMeasurementReminder(
                nextMeasurement, 'weight')
            .ignore();
      }
    } catch (e) {
      emit(state.copyWith(
        isSavingWeight: false,
        error: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  // ──────────────────────────────────────────────────────────────
  // BLOOD PRESSURE
  // ──────────────────────────────────────────────────────────────

  Future<void> loadBloodPressure(String patientId) async {
    emit(state.copyWith(isLoadingBloodPressure: true, clearError: true));
    try {
      final history =
          await _healthService.getBloodPressureHistory(patientId);
      emit(state.copyWith(
          bloodPressureHistory: history, isLoadingBloodPressure: false));
    } catch (e) {
      emit(state.copyWith(
        isLoadingBloodPressure: false,
        error: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  Future<void> saveBloodPressure({
    required String patientId,
    required int systolic,
    required int diastolic,
    String unit = 'mmHg',
    DateTime? recordedAt,
    DateTime? nextMeasurement,
    String? notes,
  }) async {
    emit(state.copyWith(isSavingBloodPressure: true, clearError: true));
    try {
      final entry = await _healthService.addBloodPressure(
        patientId: patientId,
        systolic: systolic,
        diastolic: diastolic,
        unit: unit,
        recordedAt: recordedAt,
        nextMeasurement: nextMeasurement,
        notes: notes,
      );
      emit(state.copyWith(
        bloodPressureHistory: [entry, ...state.bloodPressureHistory],
        isSavingBloodPressure: false,
      ));
      if (nextMeasurement != null) {
        NotificationService.scheduleMeasurementReminder(
                nextMeasurement, 'bloodPressure')
            .ignore();
      }
    } catch (e) {
      emit(state.copyWith(
        isSavingBloodPressure: false,
        error: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  Future<void> deleteBloodPressure(String entryId) async {
    try {
      await _healthService.deleteBloodPressure(entryId);
      emit(state.copyWith(
        bloodPressureHistory: state.bloodPressureHistory
            .where((e) => e.id != entryId)
            .toList(),
      ));
    } catch (e) {
      emit(state.copyWith(
        error: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  // ──────────────────────────────────────────────────────────────
  // WEIGHT GOAL
  // ──────────────────────────────────────────────────────────────

  Future<void> loadWeightGoal(String patientId) async {
    emit(state.copyWith(isLoadingWeightGoal: true));
    try {
      final row = await _healthService.getWeightGoal(patientId);
      if (row != null) {
        emit(state.copyWith(
          weightGoal: (row['goal_value'] as num).toDouble(),
          weightGoalUnit: row['goal_unit'] as String? ?? 'kg',
          isLoadingWeightGoal: false,
        ));
      } else {
        emit(state.copyWith(clearWeightGoal: true, isLoadingWeightGoal: false));
      }
    } catch (e) {
      emit(state.copyWith(
        isLoadingWeightGoal: false,
        error: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  Future<void> saveWeightGoal({
    required String patientId,
    required double goalValue,
    required String unit,
  }) async {
    emit(state.copyWith(isSavingWeightGoal: true, clearError: true));
    try {
      await _healthService.setWeightGoal(
        patientId: patientId,
        goalValue: goalValue,
        unit: unit,
      );
      emit(state.copyWith(
        weightGoal: goalValue,
        weightGoalUnit: unit,
        isSavingWeightGoal: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isSavingWeightGoal: false,
        error: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }
}
