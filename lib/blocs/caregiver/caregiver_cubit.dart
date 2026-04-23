import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/caregiver_link_model.dart';
import '../../services/caregiver_service.dart';

class CaregiverState {
  /// Requests sent TO me that require my response (approve/reject).
  final List<CaregiverLinkModel> incomingPending;

  /// Requests I sent that are waiting for the other party to respond.
  final List<CaregiverLinkModel> outgoingPending;

  /// Active links where I am the patient (my caregivers).
  final List<CaregiverLinkModel> myActiveLinks;

  /// Active links where I am the caregiver (patients I monitor).
  final List<CaregiverLinkModel> caringForLinks;

  final bool isLoading;
  final bool isSaving;
  final String? error;
  final String? successMessage;

  // Opaque codes used by the UI to map to localized strings.
  // Format: 'success.<key>' — the screen maps these via AppLocalizations.
  static const successRequestSentCaregiver = 'success.requestSentCaregiver';
  static const successRequestSentPatient   = 'success.requestSentPatient';
  static const successCaregiverApproved    = 'success.caregiverApproved';
  static const successRequestRejected      = 'success.requestRejected';
  static const successLinkRemoved          = 'success.linkRemoved';

  const CaregiverState({
    this.incomingPending = const [],
    this.outgoingPending = const [],
    this.myActiveLinks   = const [],
    this.caringForLinks  = const [],
    this.isLoading  = false,
    this.isSaving   = false,
    this.error,
    this.successMessage,
  });

  CaregiverState copyWith({
    List<CaregiverLinkModel>? incomingPending,
    List<CaregiverLinkModel>? outgoingPending,
    List<CaregiverLinkModel>? myActiveLinks,
    List<CaregiverLinkModel>? caringForLinks,
    bool? isLoading,
    bool? isSaving,
    String? error,
    bool clearError = false,
    String? successMessage,
    bool clearSuccess = false,
  }) {
    return CaregiverState(
      incomingPending: incomingPending ?? this.incomingPending,
      outgoingPending: outgoingPending ?? this.outgoingPending,
      myActiveLinks:   myActiveLinks   ?? this.myActiveLinks,
      caringForLinks:  caringForLinks  ?? this.caringForLinks,
      isLoading:       isLoading   ?? this.isLoading,
      isSaving:        isSaving    ?? this.isSaving,
      error:           clearError  ? null : (error ?? this.error),
      successMessage:  clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }

  bool get hasAnyPending =>
      incomingPending.isNotEmpty || outgoingPending.isNotEmpty;
}

class CaregiverCubit extends Cubit<CaregiverState> {
  final CaregiverService _service;

  CaregiverCubit(this._service) : super(const CaregiverState());

  String? _userAuthId;

  // ─────────────────────────────────────────────────────────────
  // LOAD ALL STATUS
  // ─────────────────────────────────────────────────────────────

  Future<void> loadStatus(String userAuthId) async {
    _userAuthId = userAuthId;
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final internalPatientId =
          await _service.resolveInternalPatientId(userAuthId);

      final empty = <CaregiverLinkModel>[];
      final results = await Future.wait([
        internalPatientId != null
            ? _service.getIncomingPendingAsPatient(internalPatientId)
            : Future.value(empty),
        _service.getIncomingPendingAsCaregiver(userAuthId),
        internalPatientId != null
            ? _service.getOutgoingPendingAsPatient(internalPatientId)
            : Future.value(empty),
        _service.getOutgoingPendingAsCaregiver(userAuthId),
        internalPatientId != null
            ? _service.getActiveLinksAsPatient(internalPatientId)
            : Future.value(empty),
        _service.getActiveLinksAsCaregiver(userAuthId),
      ]);

      emit(state.copyWith(
        incomingPending: [...results[0], ...results[1]],
        outgoingPending: [...results[2], ...results[3]],
        myActiveLinks:   results[4],
        caringForLinks:  results[5],
        isLoading:       false,
      ));
    } catch (_) {
      emit(state.copyWith(isLoading: false));
    }
  }

  // ─────────────────────────────────────────────────────────────
  // ADD / JOIN
  // ─────────────────────────────────────────────────────────────

  Future<void> addCaregiverById(String identifier) async {
    debugPrint('[Caregiver] addCaregiverById → identifier=$identifier');
    emit(state.copyWith(isSaving: true, clearError: true, clearSuccess: true));
    try {
      await _service.addCaregiverByIdentifier(identifier);
      await _reload();
      emit(state.copyWith(
          isSaving: false,
          successMessage: CaregiverState.successRequestSentCaregiver));
    } catch (e) {
      debugPrint('[Caregiver] addCaregiverById error: $e');
      emit(state.copyWith(isSaving: false, error: _friendlyError(e)));
    }
  }

  Future<void> joinAsCaregiverById(String identifier) async {
    debugPrint('[Caregiver] joinAsCaregiverById → identifier=$identifier');
    emit(state.copyWith(isSaving: true, clearError: true, clearSuccess: true));
    try {
      await _service.joinAsCaregiverByIdentifier(identifier);
      await _reload();
      emit(state.copyWith(
          isSaving: false,
          successMessage: CaregiverState.successRequestSentPatient));
    } catch (e) {
      debugPrint('[Caregiver] joinAsCaregiverById error: $e');
      emit(state.copyWith(isSaving: false, error: _friendlyError(e)));
    }
  }

  // ─────────────────────────────────────────────────────────────
  // APPROVE / REJECT
  // ─────────────────────────────────────────────────────────────

  Future<void> approveLink(String linkId) async {
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      await _service.updateLinkStatus(linkId, 'active');
      await _reload();
      emit(state.copyWith(
          isSaving: false,
          successMessage: CaregiverState.successCaregiverApproved));
    } catch (e) {
      debugPrint('[Caregiver] approveLink error: $e');
      emit(state.copyWith(isSaving: false, error: _friendlyError(e)));
    }
  }

  Future<void> rejectLink(String linkId) async {
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      await _service.updateLinkStatus(linkId, 'rejected');
      await _reload();
      emit(state.copyWith(
          isSaving: false,
          successMessage: CaregiverState.successRequestRejected));
    } catch (e) {
      debugPrint('[Caregiver] rejectLink error: $e');
      emit(state.copyWith(isSaving: false, error: _friendlyError(e)));
    }
  }

  Future<void> removeLink(String linkId) async {
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      await _service.updateLinkStatus(linkId, 'rejected');
      await _reload();
      emit(state.copyWith(
          isSaving: false,
          successMessage: CaregiverState.successLinkRemoved));
    } catch (e) {
      debugPrint('[Caregiver] removeLink error: $e');
      emit(state.copyWith(isSaving: false, error: _friendlyError(e)));
    }
  }

  // ─────────────────────────────────────────────────────────────
  // HELPERS
  // ─────────────────────────────────────────────────────────────

  void clearMessages() {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }

  Future<void> _reload() async {
    if (_userAuthId != null) await loadStatus(_userAuthId!);
  }

  /// Maps raw exceptions to stable English strings that [AppErrorMapper] can
  /// recognise and convert to the user's language.
  String _friendlyError(Object e) {
    final raw = e.toString().toLowerCase();

    if (e is PostgrestException) {
      debugPrint('[Caregiver] PostgrestException code=${e.code} '
          'message=${e.message} hint=${e.hint}');
      final code = e.code ?? '';
      if (code == '23505' || raw.contains('duplicate') || raw.contains('already exists')) {
        return 'This link already exists.';
      }
      if (code == 'PGRST116' || raw.contains('no rows') || raw.contains('not found')) {
        return 'Identifier not found. Please check and try again.';
      }
    }

    if (raw.contains('socket') || raw.contains('network') ||
        raw.contains('connection')) {
      return 'No internet connection. Please check your connection.';
    }

    return 'Failed to send request. Please try again.';
  }
}
