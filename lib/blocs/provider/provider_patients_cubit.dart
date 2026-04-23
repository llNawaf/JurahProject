import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/patient_model.dart';
import '../../services/provider_service.dart';

class ProviderPatientsState {
  final List<PatientModel> patients;
  final bool isLoading;
  final String? error;

  const ProviderPatientsState({
    this.patients = const [],
    this.isLoading = false,
    this.error,
  });

  ProviderPatientsState copyWith({
    List<PatientModel>? patients,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return ProviderPatientsState(
      patients: patients ?? this.patients,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class ProviderPatientsCubit extends Cubit<ProviderPatientsState> {
  final ProviderService _providerService;

  ProviderPatientsCubit(this._providerService)
      : super(const ProviderPatientsState());

  Future<void> loadPatients(String providerId) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final patients =
          await _providerService.getPatientsForProvider(providerId);
      emit(state.copyWith(patients: patients, isLoading: false));
    } catch (_) {
      emit(state.copyWith(isLoading: false, error: 'Failed to load patients.'));
    }
  }

  Future<void> linkPatient({
    required String providerId,
    required String patientIdentifier,
  }) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      await _providerService.linkPatient(
          providerId: providerId, patientIdentifier: patientIdentifier);
      await loadPatients(providerId);
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      emit(state.copyWith(isLoading: false, error: msg));
    }
  }

  /// Removes only the provider-patient link, then reloads the list.
  /// Does not delete the patient account or any patient data.
  Future<void> unlinkPatient({
    required String providerId,
    required String patientUserId,
  }) async {
    try {
      await _providerService.unlinkPatient(patientUserId: patientUserId);
      await loadPatients(providerId);
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      emit(state.copyWith(error: msg));
    }
  }
}
