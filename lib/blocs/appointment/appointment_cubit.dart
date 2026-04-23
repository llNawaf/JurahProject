import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/appointment_model.dart';
import '../../services/appointment_service.dart';
import '../../services/notification_service.dart';

class AppointmentState {
  final List<AppointmentModel> appointments;
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final bool saved;

  const AppointmentState({
    this.appointments = const [],
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.saved = false,
  });

  List<AppointmentModel> get upcoming =>
      appointments.where((a) => a.isUpcoming).toList();

  List<AppointmentModel> get past =>
      appointments.where((a) => !a.isUpcoming).toList();

  AppointmentState copyWith({
    List<AppointmentModel>? appointments,
    bool? isLoading,
    bool? isSaving,
    String? error,
    bool? saved,
    bool clearError = false,
  }) {
    return AppointmentState(
      appointments: appointments ?? this.appointments,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : (error ?? this.error),
      saved: saved ?? this.saved,
    );
  }
}

class AppointmentCubit extends Cubit<AppointmentState> {
  final AppointmentService _appointmentService;

  AppointmentCubit(this._appointmentService) : super(const AppointmentState());

  Future<void> loadForPatient(String patientId) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final appointments =
          await _appointmentService.getAppointmentsForPatient(patientId);
      emit(state.copyWith(appointments: appointments, isLoading: false));
      NotificationService.schedulePatientApptReminders(appointments).ignore();
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> loadForProvider(String providerId) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final appointments =
          await _appointmentService.getAppointmentsForProvider(providerId);
      emit(state.copyWith(appointments: appointments, isLoading: false));
      NotificationService.scheduleProviderApptReminders(appointments).ignore();
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> scheduleAppointment({
    required String patientId,
    required String providerId,
    required String appointmentType,
    required DateTime dateTime,
    String? notes,
  }) async {
    emit(state.copyWith(isSaving: true, saved: false, clearError: true));
    try {
      final appt = await _appointmentService.createAppointment(
        patientId: patientId,
        providerId: providerId,
        appointmentType: appointmentType,
        dateTime: dateTime,
        notes: notes,
      );
      emit(state.copyWith(
        appointments: [...state.appointments, appt]
          ..sort((a, b) => a.dateTime.compareTo(b.dateTime)),
        isSaving: false,
        saved: true,
      ));
    } catch (e) {
      emit(state.copyWith(isSaving: false, error: e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> deleteAppointmentForPatient({
    required String appointmentId,
  }) async {
    try {
      await _appointmentService.deleteAppointmentByPatient(appointmentId);
      final updated = state.appointments.where((a) => a.id != appointmentId).toList();
      emit(state.copyWith(appointments: updated));
    } catch (e) {
      emit(state.copyWith(error: e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> deleteAppointment({
    required String appointmentId,
    required String providerId,
  }) async {
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      await _appointmentService.deleteAppointment(appointmentId);
      await loadForProvider(providerId);
      emit(state.copyWith(isSaving: false, saved: true));
    } catch (e) {
      emit(state.copyWith(
          isSaving: false,
          error: e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> updateAppointment({
    required String appointmentId,
    required String appointmentType,
    required DateTime dateTime,
    String? notes,
    required String providerId,
  }) async {
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      await _appointmentService.updateAppointment(
        appointmentId: appointmentId,
        appointmentType: appointmentType,
        dateTime: dateTime,
        notes: notes,
      );
      await loadForProvider(providerId);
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
