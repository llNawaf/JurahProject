import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/provider_alert_model.dart';
import '../../services/provider_alerts_service.dart';

class ProviderAlertsState {
  final List<ProviderAlertModel> alerts;
  final bool isLoading;
  final String? error;

  const ProviderAlertsState({
    this.alerts = const [],
    this.isLoading = false,
    this.error,
  });

  ProviderAlertsState copyWith({
    List<ProviderAlertModel>? alerts,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return ProviderAlertsState(
      alerts:    alerts ?? this.alerts,
      isLoading: isLoading ?? this.isLoading,
      error:     clearError ? null : (error ?? this.error),
    );
  }
}

class ProviderAlertsCubit extends Cubit<ProviderAlertsState> {
  final ProviderAlertsService _service;

  ProviderAlertsCubit(this._service) : super(const ProviderAlertsState());

  Future<void> load(String providerUserId) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final alerts = await _service.getSkip3Alerts(providerUserId);
      emit(state.copyWith(alerts: alerts, isLoading: false));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }
}
