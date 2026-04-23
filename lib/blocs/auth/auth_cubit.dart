import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';

class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? error;
  /// True after [AuthCubit.initiateRegistration] succeeds — signals that an
  /// OTP was sent and the caller should navigate to the OTP screen.
  final bool otpSent;

  // Pending registration data — stored here so GoRouter rebuilds don't lose
  // the values that were originally passed as route extras.
  final String? pendingEmail;
  final String? pendingRole;
  final String? pendingFullName;
  final String? pendingLicenseNumber;

  // Password recovery flow flags.
  /// True when [AuthChangeEvent.passwordRecovery] has fired and the user
  /// has not yet completed (or cancelled) the reset. The router uses this
  /// to redirect to /reset_password with the highest priority.
  final bool passwordRecoveryPending;

  /// True after [sendPasswordReset] succeeds — signals the forgot-password
  /// screen to show its confirmation state.
  final bool passwordResetSent;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.error,
    this.otpSent = false,
    this.pendingEmail,
    this.pendingRole,
    this.pendingFullName,
    this.pendingLicenseNumber,
    this.passwordRecoveryPending = false,
    this.passwordResetSent = false,
  });

  AuthState copyWith({
    UserModel? user,
    bool clearUser = false,
    bool? isLoading,
    String? error,
    bool clearError = false,
    bool? otpSent,
    String? pendingEmail,
    String? pendingRole,
    String? pendingFullName,
    String? pendingLicenseNumber,
    bool clearPending = false,
    bool? passwordRecoveryPending,
    bool? passwordResetSent,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      otpSent: otpSent ?? this.otpSent,
      pendingEmail: clearPending ? null : (pendingEmail ?? this.pendingEmail),
      pendingRole: clearPending ? null : (pendingRole ?? this.pendingRole),
      pendingFullName: clearPending ? null : (pendingFullName ?? this.pendingFullName),
      pendingLicenseNumber: clearPending ? null : (pendingLicenseNumber ?? this.pendingLicenseNumber),
      passwordRecoveryPending: passwordRecoveryPending ?? this.passwordRecoveryPending,
      passwordResetSent: passwordResetSent ?? this.passwordResetSent,
    );
  }
}

class AuthCubit extends Cubit<AuthState> {
  final AuthService _authService;

  AuthCubit(this._authService) : super(const AuthState()) {
    _restoreSession();
  }

  UserModel? get currentUser => state.user;
  bool get isAuthenticated => state.user != null;

  // ──────────────────────────────────────────────────────────────
  // SESSION
  // ──────────────────────────────────────────────────────────────

  Future<void> _restoreSession() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final user = await _authService.getSessionUser();
      emit(state.copyWith(user: user, clearUser: user == null, isLoading: false));
    } catch (_) {
      emit(state.copyWith(clearUser: true, isLoading: false));
    }
  }

  // ──────────────────────────────────────────────────────────────
  // LOGIN
  // ──────────────────────────────────────────────────────────────

  Future<void> loginAsPatient(String email, String password) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final user = await _authService.loginAsPatient(email, password);
      emit(state.copyWith(user: user, isLoading: false));
    } on AuthException catch (e) {
      emit(state.copyWith(isLoading: false, error: e.message));
    } catch (_) {
      emit(state.copyWith(isLoading: false, error: 'An unexpected error occurred.'));
    }
  }

  Future<void> loginAsProvider(String email, String password) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final user = await _authService.loginAsProvider(email, password);
      emit(state.copyWith(user: user, isLoading: false));
    } on AuthException catch (e) {
      emit(state.copyWith(isLoading: false, error: e.message));
    } catch (_) {
      emit(state.copyWith(isLoading: false, error: 'An unexpected error occurred.'));
    }
  }

  Future<void> loginAsCaregiver(String email, String password) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final user = await _authService.loginAsCaregiver(email, password);
      emit(state.copyWith(user: user, isLoading: false));
    } on AuthException catch (e) {
      emit(state.copyWith(isLoading: false, error: e.message));
    } catch (_) {
      emit(state.copyWith(isLoading: false, error: 'An unexpected error occurred.'));
    }
  }

  // ──────────────────────────────────────────────────────────────
  // REGISTRATION — STEP 1: initiate (sends OTP email)
  // ──────────────────────────────────────────────────────────────

  /// Calls Supabase signUp which sends a 6-digit OTP to the email.
  /// Stores the pending registration details in state so the OTP route builder
  /// can access them even across GoRouter refresh-triggered rebuilds.
  /// On success emits [otpSent = true] so the screen can navigate to the
  /// OTP verification screen.
  Future<void> initiateRegistration(
    String email,
    String password, {
    required String role,
    required String fullName,
    String? licenseNumber,
  }) async {
    emit(state.copyWith(
      isLoading: true,
      clearError: true,
      otpSent: false,
      pendingEmail: email.trim().toLowerCase(),
      pendingRole: role,
      pendingFullName: fullName.trim(),
      pendingLicenseNumber: licenseNumber?.trim(),
    ));
    try {
      await _authService.initiateSignUp(email, password);
      emit(state.copyWith(isLoading: false, otpSent: true));
    } on AuthException catch (e) {
      emit(state.copyWith(isLoading: false, error: e.message));
    } catch (_) {
      emit(state.copyWith(isLoading: false, error: 'Registration failed. Please try again.'));
    }
  }

  // ──────────────────────────────────────────────────────────────
  // REGISTRATION — STEP 2: verify OTP + complete profile creation
  // ──────────────────────────────────────────────────────────────

  Future<void> verifyAndCompleteRegistration({
    required String email,
    required String otp,
    required String role,
    required String fullName,
    DateTime? dateOfBirth,
    String? licenseNumber,
  }) async {
    emit(state.copyWith(isLoading: true, clearError: true));

    // Step 1: verify the OTP — if this fails the user can try again.
    final String userId;
    try {
      userId = await _authService.verifySignUpOtp(email, otp);
    } on AuthException catch (e) {
      emit(state.copyWith(isLoading: false, error: e.message));
      return;
    } catch (_) {
      emit(state.copyWith(isLoading: false, error: 'Verification failed. Please try again.'));
      return;
    }

    // Step 2: create profile rows. If this fails the OTP has already been
    // consumed and a valid Supabase session exists. Sign out so the user
    // is in a clean state and can re-register (our create*Profile methods
    // are idempotent so the second attempt will succeed).
    try {
      UserModel user;
      switch (role) {
        case 'patient':
          user = await _authService.createPatientProfile(
            userId: userId,
            fullName: fullName,
            dateOfBirth: dateOfBirth,
          );
          break;
        case 'provider':
          user = await _authService.createProviderProfile(
            userId: userId,
            fullName: fullName,
            licenseNumber: licenseNumber,
          );
          break;
        case 'caregiver':
          user = await _authService.createCaregiverProfile(
            userId: userId,
            fullName: fullName,
          );
          break;
        default:
          throw AuthException('Unknown role: $role');
      }

      emit(state.copyWith(user: user, isLoading: false, otpSent: false, clearPending: true));
    } on AuthException catch (e) {
      await _authService.logout();
      emit(state.copyWith(isLoading: false, error: e.message));
    } catch (e) {
      await _authService.logout();
      // Surface the real error so Supabase table/RLS issues are visible.
      emit(state.copyWith(
        isLoading: false,
        error: e.toString(),
      ));
    }
  }

  /// Resets the [otpSent] flag — call this after navigating to the OTP screen
  /// so subsequent builds don't re-trigger navigation.
  void resetOtpSent() {
    emit(state.copyWith(otpSent: false));
  }

  // ──────────────────────────────────────────────────────────────
  // PROFILE
  // ──────────────────────────────────────────────────────────────

  Future<void> updateProfile({String? fullName, String? phone}) async {
    final userId = state.user?.id;
    if (userId == null) return;
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final user = await _authService.updateProfile(userId, fullName: fullName, phone: phone);
      emit(state.copyWith(user: user, isLoading: false));
    } on AuthException catch (e) {
      emit(state.copyWith(isLoading: false, error: e.message));
    } catch (_) {
      emit(state.copyWith(isLoading: false, error: 'An unexpected error occurred.'));
    }
  }

  Future<void> updatePatientProfile({
    required DateTime dateOfBirth,
    required double weightKg,
  }) async {
    final userId = state.user?.id;
    if (userId == null) return;
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final user = await _authService.updatePatientProfile(
        userId,
        dateOfBirth: dateOfBirth,
        weightKg: weightKg,
      );
      emit(state.copyWith(user: user, isLoading: false));
    } on AuthException catch (e) {
      emit(state.copyWith(isLoading: false, error: e.message));
    } catch (_) {
      emit(state.copyWith(isLoading: false, error: 'Failed to save profile. Please try again.'));
    }
  }

  Future<void> changePassword(String currentPassword, String newPassword) async {
    final email = state.user?.email;
    if (email == null) return;
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      await _authService.changePassword(email, currentPassword, newPassword);
      emit(state.copyWith(isLoading: false));
    } on AuthException catch (e) {
      emit(state.copyWith(isLoading: false, error: e.message));
    } catch (_) {
      emit(state.copyWith(isLoading: false, error: 'An unexpected error occurred.'));
    }
  }

  // ──────────────────────────────────────────────────────────────
  // LOGOUT / MISC
  // ──────────────────────────────────────────────────────────────

  Future<void> logout() async {
    await _authService.logout();
    emit(const AuthState());
  }

  void clearError() {
    emit(state.copyWith(clearError: true));
  }

  // ──────────────────────────────────────────────────────────────
  // PASSWORD RECOVERY
  // ──────────────────────────────────────────────────────────────

  /// Called by main.dart when [AuthChangeEvent.passwordRecovery] fires.
  /// Sets the flag that causes the router to redirect to /reset_password.
  void onPasswordRecovery() {
    emit(state.copyWith(passwordRecoveryPending: true));
  }

  /// Called by main.dart when [AuthChangeEvent.userUpdated] or
  /// [AuthChangeEvent.emailChange] fires.
  /// Refreshes the stored profile so the UI reflects the new email immediately.
  Future<void> onUserUpdated() async {
    debugPrint('[AuthCubit] onUserUpdated — refreshing session user');
    try {
      final user = await _authService.getSessionUser();
      debugPrint('[AuthCubit] onUserUpdated — fetched email=${user?.email}');
      if (user != null) emit(state.copyWith(user: user));
    } catch (e) {
      debugPrint('[AuthCubit] onUserUpdated — error: $e');
    }
  }

  /// Sends a 6-digit password-reset OTP to [email].
  /// On success sets [passwordResetSent] so the forgot-password screen
  /// transitions to the code-entry step.
  Future<void> sendPasswordReset(String email) async {
    emit(state.copyWith(
      isLoading: true,
      clearError: true,
      passwordResetSent: false,
    ));
    try {
      await _authService.sendPasswordResetEmail(email);
      emit(state.copyWith(isLoading: false, passwordResetSent: true));
    } on AuthException catch (e) {
      emit(state.copyWith(isLoading: false, error: e.message));
    } catch (_) {
      emit(state.copyWith(
        isLoading: false,
        error: 'Failed to send reset code. Please try again.',
      ));
    }
  }

  /// Verifies the 6-digit recovery OTP entered by the user.
  /// On success a Supabase recovery session is active and
  /// [passwordRecoveryPending] becomes true — the router then navigates to
  /// /reset_password automatically.
  Future<void> verifyPasswordResetCode(String email, String otp) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      await _authService.verifyRecoveryOtp(email, otp);
      emit(state.copyWith(isLoading: false, passwordRecoveryPending: true));
    } on AuthException catch (e) {
      emit(state.copyWith(isLoading: false, error: e.message));
    } catch (_) {
      emit(state.copyWith(isLoading: false, error: 'Verification failed. Please try again.'));
    }
  }

  /// Resets the code-sent flag so the user can re-enter their email.
  void clearPasswordResetSent() {
    emit(state.copyWith(passwordResetSent: false, clearError: true));
  }

  // ──────────────────────────────────────────────────────────────
  // EMAIL CHANGE
  // ──────────────────────────────────────────────────────────────

  /// Sends a 6-digit OTP to [newEmail]. UI transitions to code-entry step on success.
  Future<void> initiateEmailChange(String newEmail) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      await _authService.initiateEmailChange(newEmail);
      emit(state.copyWith(isLoading: false));
    } on AuthException catch (e) {
      emit(state.copyWith(isLoading: false, error: e.message));
    } catch (_) {
      emit(state.copyWith(isLoading: false, error: 'Failed to send code. Please try again.'));
    }
  }


  // ──────────────────────────────────────────────────────────────
  // ACCOUNT DELETION
  // ──────────────────────────────────────────────────────────────

  /// Re-authenticates with [password] then permanently deletes the account.
  /// Emits [const AuthState()] on success so the router navigates to login.
  Future<void> deleteAccount(String password) async {
    final email = state.user?.email;
    if (email == null) return;
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      await _authService.deleteAccount(email, password);
      emit(const AuthState());
    } on AuthException catch (e) {
      emit(state.copyWith(isLoading: false, error: e.message));
    } catch (_) {
      emit(state.copyWith(isLoading: false, error: 'Failed to delete account. Please try again.'));
    }
  }

  /// Resets the current user's password to [newPassword].
  /// Requires an active Supabase recovery session.
  /// Signs the user out on success so the router returns them to login.
  Future<void> resetPassword(String newPassword) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      await _authService.resetPassword(newPassword);
      await _authService.logout();
      // Emit a clean state: clears user, recovery flag, and loading.
      // The router will redirect to /role_selection because user == null.
      emit(const AuthState());
    } on AuthException catch (e) {
      emit(state.copyWith(isLoading: false, error: e.message));
    } catch (_) {
      emit(state.copyWith(
        isLoading: false,
        error: 'Failed to reset password. Please try again.',
      ));
    }
  }
}
