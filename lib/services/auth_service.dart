import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supa;
import '../models/user_model.dart';

/// Thrown by [AuthService] on all auth/profile errors.
class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  @override
  String toString() => message;
}

class AuthService {
  static supa.SupabaseClient get _client => supa.Supabase.instance.client;

  // ──────────────────────────────────────────────────────────────
  // SESSION RESTORE
  // ──────────────────────────────────────────────────────────────

  Future<UserModel?> getSessionUser() async {
    final session = _client.auth.currentSession;
    if (session == null) return null;
    try {
      return await _fetchProfile(session.user.id);
    } catch (_) {
      return null;
    }
  }

  // ──────────────────────────────────────────────────────────────
  // LOGIN
  // ──────────────────────────────────────────────────────────────

  Future<UserModel> loginAsPatient(String email, String password) =>
      _login(email, password, expectedRole: 'patient');

  Future<UserModel> loginAsProvider(String email, String password) =>
      _login(email, password, expectedRole: 'provider');

  Future<UserModel> loginAsCaregiver(String email, String password) =>
      _login(email, password, expectedRole: 'caregiver');

  Future<UserModel> _login(
    String email,
    String password, {
    required String? expectedRole,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      final authUser = response.user;
      if (authUser == null) {
        throw AuthException('Login failed. Please try again.');
      }

      // Always sign out before throwing so the caller is never left with a
      // dangling Supabase session that has no matching app profile.
      final UserModel profile;
      try {
        profile = await _fetchProfile(authUser.id);
      } on AuthException {
        await _client.auth.signOut();
        rethrow;
      }

      if (expectedRole != null && !profile.roles.contains(expectedRole)) {
        await _client.auth.signOut();
        throw AuthException(
          'This account is not registered as a $expectedRole.',
        );
      }

      return profile;
    } on AuthException {
      rethrow;
    } on supa.AuthException catch (e) {
      throw AuthException(_mapSupabaseError(e.message));
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Login failed. Please try again.');
    }
  }

  // ──────────────────────────────────────────────────────────────
  // REGISTRATION — STEP 1: initiate (sends OTP email)
  // ──────────────────────────────────────────────────────────────

  /// Calls Supabase signUp which sends a 6-digit OTP to the user's email.
  /// Does NOT create profile rows yet — those are created after OTP verification.
  Future<void> initiateSignUp(String email, String password) async {
    try {
      final response = await _client.auth.signUp(
        email: email.trim().toLowerCase(),
        password: password,
      );
      if (response.user == null) {
        throw AuthException('Registration failed. Please try again.');
      }
      // If a session is immediately returned, email confirmation is disabled
      // in Supabase Dashboard → no OTP email will ever be sent.
      if (response.session != null) {
        await _client.auth.signOut();
        throw AuthException(
          'Email verification is not configured. '
          'Please enable "Confirm email" in Supabase Dashboard → '
          'Authentication → Providers → Email.',
        );
      }
    } on AuthException {
      rethrow;
    } on supa.AuthException catch (e) {
      throw AuthException(_mapSupabaseError(e.message));
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Registration failed. Please try again.');
    }
  }

  // ──────────────────────────────────────────────────────────────
  // REGISTRATION — STEP 2: verify OTP
  // ──────────────────────────────────────────────────────────────

  /// Verifies the 6-digit OTP sent during [initiateSignUp].
  /// Returns the authenticated user's ID on success.
  Future<String> verifySignUpOtp(String email, String otp) async {
    try {
      final response = await _client.auth.verifyOTP(
        email: email.trim().toLowerCase(),
        token: otp.trim(),
        type: supa.OtpType.signup,
      );
      final user = response.user;
      if (user == null) {
        throw AuthException('Verification failed. Please try again.');
      }
      return user.id;
    } on AuthException {
      rethrow;
    } on supa.AuthException catch (e) {
      final msg = e.message.toLowerCase();
      if (msg.contains('expired') ||
          msg.contains('invalid') ||
          msg.contains('otp')) {
        throw AuthException(
            'Invalid or expired code. Please request a new one.');
      }
      throw AuthException(_mapSupabaseError(e.message));
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Verification failed. Please try again.');
    }
  }

  /// Resends the OTP email for a pending signup.
  Future<void> resendSignUpOtp(String email) async {
    try {
      await _client.auth.resend(
        type: supa.OtpType.signup,
        email: email.trim().toLowerCase(),
      );
    } on supa.AuthException catch (e) {
      throw AuthException(_mapSupabaseError(e.message));
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Failed to resend code. Please try again.');
    }
  }

  // ──────────────────────────────────────────────────────────────
  // REGISTRATION — STEP 3: create profile rows after OTP success
  // ──────────────────────────────────────────────────────────────

  Future<UserModel> createPatientProfile({
    required String userId,
    required String fullName,
    DateTime? dateOfBirth,
  }) async {
    try {
      // upsert on PK (id) so a re-registration after a partial failure doesn't
      // throw a duplicate-key error.
      await _client
          .from('profiles')
          .upsert({'id': userId, 'full_name': fullName});

      // Check-then-insert for tables whose PK may be a separate auto-UUID column.
      final existingRole = await _client
          .from('user_roles')
          .select('user_id')
          .eq('user_id', userId)
          .eq('role', 'patient')
          .maybeSingle();
      if (existingRole == null) {
        await _client.from('user_roles').insert({
          'user_id': userId,
          'role': 'patient',
          'status': 'approved',
        });
      }

      final existingPatient = await _client
          .from('patients')
          .select('user_id')
          .eq('user_id', userId)
          .maybeSingle();
      if (existingPatient == null) {
        await _client.from('patients').insert({
          'user_id': userId,
          if (dateOfBirth != null)
            'date_of_birth': dateOfBirth.toIso8601String().substring(0, 10),
        });
      }

      return _fetchProfile(userId);
    } on AuthException {
      rethrow;
    } on supa.AuthException catch (e) {
      throw AuthException(_mapSupabaseError(e.message));
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Patient profile setup failed: ${e.toString()}');
    }
  }

  Future<UserModel> createProviderProfile({
    required String userId,
    required String fullName,
    String? licenseNumber,
  }) async {
    try {
      await _client
          .from('profiles')
          .upsert({'id': userId, 'full_name': fullName});

      final existingRole = await _client
          .from('user_roles')
          .select('user_id')
          .eq('user_id', userId)
          .eq('role', 'provider')
          .maybeSingle();
      if (existingRole == null) {
        await _client.from('user_roles').insert({
          'user_id': userId,
          'role': 'provider',
          'status': 'pending',
        });
      }

      final existingProvider = await _client
          .from('providers')
          .select('user_id')
          .eq('user_id', userId)
          .maybeSingle();
      if (existingProvider == null) {
        await _client.from('providers').insert({
          'user_id': userId,
          if (licenseNumber != null && licenseNumber.isNotEmpty)
            'license_number': licenseNumber,
        });
      }

      return _fetchProfile(userId);
    } on AuthException {
      rethrow;
    } on supa.AuthException catch (e) {
      throw AuthException(_mapSupabaseError(e.message));
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Provider profile setup failed: ${e.toString()}');
    }
  }

  Future<UserModel> createCaregiverProfile({
    required String userId,
    required String fullName,
  }) async {
    try {
      await _client
          .from('profiles')
          .upsert({'id': userId, 'full_name': fullName});

      final existingRole = await _client
          .from('user_roles')
          .select('user_id')
          .eq('user_id', userId)
          .eq('role', 'caregiver')
          .maybeSingle();
      if (existingRole == null) {
        await _client.from('user_roles').insert({
          'user_id': userId,
          'role': 'caregiver',
          'status': 'approved',
        });
      }

      return _fetchProfile(userId);
    } on AuthException {
      rethrow;
    } on supa.AuthException catch (e) {
      throw AuthException(_mapSupabaseError(e.message));
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Caregiver profile setup failed: ${e.toString()}');
    }
  }

  // ──────────────────────────────────────────────────────────────
  // LOGOUT
  // ──────────────────────────────────────────────────────────────

  Future<void> logout() async {
    await _client.auth.signOut();
  }

  // ──────────────────────────────────────────────────────────────
  // PROFILE UPDATES
  // ──────────────────────────────────────────────────────────────

  Future<UserModel> updateProfile(
    String userId, {
    String? fullName,
    String? phone,
  }) async {
    final updates = <String, dynamic>{};
    if (fullName != null && fullName.isNotEmpty) {
      updates['full_name'] = fullName;
    }
    if (phone != null) updates['phone'] = phone;
    if (updates.isNotEmpty) {
      await _client.from('profiles').update(updates).eq('id', userId);
    }
    return _fetchProfile(userId);
  }

  Future<UserModel> updatePatientProfile(
    String userId, {
    required DateTime dateOfBirth,
    required double weightKg,
  }) async {
    await _client.from('patients').update({
      'date_of_birth': dateOfBirth.toIso8601String().substring(0, 10),
      'weight_kg': weightKg,
    }).eq('user_id', userId);
    return _fetchProfile(userId);
  }

  // ──────────────────────────────────────────────────────────────
  // PASSWORD RECOVERY (OTP-based, no deep-link)
  // ──────────────────────────────────────────────────────────────

  /// Sends a 6-digit password-reset OTP to [email].
  /// No redirectTo — the Supabase "Reset Password" email template must use
  /// {{ .Token }} so that Supabase sends a code rather than a magic link.
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(
        email.trim().toLowerCase(),
      );
    } on supa.AuthException catch (e) {
      debugPrint('[AuthService] sendPasswordResetEmail Supabase error: ${e.message}');
      throw AuthException(_mapSupabaseError(e.message));
    } catch (e) {
      if (e is AuthException) rethrow;
      debugPrint('[AuthService] sendPasswordResetEmail unexpected error: $e');
      throw AuthException('Failed to send reset code. Please try again.');
    }
  }

  /// Verifies the 6-digit recovery OTP sent by [sendPasswordResetEmail].
  /// On success a Supabase recovery session is established — the caller must
  /// immediately call [resetPassword] to set the new password.
  Future<void> verifyRecoveryOtp(String email, String otp) async {
    try {
      final response = await _client.auth.verifyOTP(
        email: email.trim().toLowerCase(),
        token: otp.trim(),
        type: supa.OtpType.recovery,
      );
      if (response.user == null) {
        throw AuthException('Verification failed. Please try again.');
      }
    } on supa.AuthException catch (e) {
      final msg = e.message.toLowerCase();
      if (msg.contains('expired') ||
          msg.contains('invalid') ||
          msg.contains('otp')) {
        throw AuthException(
            'Invalid or expired code. Please request a new one.');
      }
      throw AuthException(_mapSupabaseError(e.message));
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Verification failed. Please try again.');
    }
  }

  /// Updates the authenticated user's password.
  /// Must only be called while a valid Supabase recovery session is active
  /// (established by [verifyRecoveryOtp]).
  Future<void> resetPassword(String newPassword) async {
    try {
      await _client.auth.updateUser(supa.UserAttributes(password: newPassword));
    } on supa.AuthException catch (e) {
      throw AuthException(_mapSupabaseError(e.message));
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Failed to reset password. Please try again.');
    }
  }

  // ──────────────────────────────────────────────────────────────
  // PASSWORD CHANGE
  // ──────────────────────────────────────────────────────────────

  Future<void> changePassword(
    String email,
    String currentPassword,
    String newPassword,
  ) async {
    try {
      await _client.auth.signInWithPassword(
        email: email.trim().toLowerCase(),
        password: currentPassword,
      );
    } on supa.AuthException {
      throw AuthException('Current password is incorrect.');
    }
    try {
      await _client.auth.updateUser(supa.UserAttributes(password: newPassword));
    } on supa.AuthException catch (e) {
      throw AuthException(_mapSupabaseError(e.message));
    }
  }

  // ──────────────────────────────────────────────────────────────
  // EMAIL CHANGE
  // ──────────────────────────────────────────────────────────────

  /// Initiates an email change: Supabase sends a 6-digit OTP to [newEmail].
  /// Does NOT update the email yet — that happens after [verifyEmailChange].
  Future<void> initiateEmailChange(String newEmail) async {
    try {
      await _client.auth.updateUser(
        supa.UserAttributes(email: newEmail.trim().toLowerCase()),
        emailRedirectTo: 'io.jurah.app://email-change',
      );
    } on supa.AuthException catch (e) {
      throw AuthException(_mapSupabaseError(e.message));
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException(
          'Failed to send verification code. Please try again.');
    }
  }

  // ──────────────────────────────────────────────────────────────
  // ACCOUNT DELETION
  // ──────────────────────────────────────────────────────────────

  /// Re-authenticates with [password], calls the `delete_user_account` RPC
  /// which removes all app data and the auth.users row, then signs out.
  Future<void> deleteAccount(String email, String password) async {
    // Re-auth to confirm identity.
    try {
      await _client.auth.signInWithPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
    } on supa.AuthException {
      throw AuthException('Incorrect password. Please try again.');
    }
    // Delete all data via RPC (SECURITY DEFINER, deletes auth.users row too).
    try {
      await _client.rpc('delete_user_account');
    } on supa.AuthException catch (e) {
      throw AuthException(_mapSupabaseError(e.message));
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Failed to delete account. Please try again.');
    }
    // Sign out — session is likely already invalidated by the RPC but call
    // defensively; ignore errors since the account no longer exists.
    try {
      await _client.auth.signOut();
    } catch (_) {}
  }

  // ──────────────────────────────────────────────────────────────
  // INTERNAL HELPERS
  // ──────────────────────────────────────────────────────────────

  Future<UserModel> _fetchProfile(String userId) async {
    try {
      final profileRow = await _client
          .from('profiles')
          .select('id, full_name, phone')
          .eq('id', userId)
          .maybeSingle();

      if (profileRow == null) {
        // The Supabase auth record exists but the app profile rows were never
        // created (registration started but OTP flow or profile creation
        // failed). Tell the user to register again — our create*Profile methods
        // are now idempotent so re-registration will complete cleanly.
        throw AuthException(
          'Account setup is incomplete. Please register again to finish setting up your profile.',
        );
      }

      final roleRows = await _client
          .from('user_roles')
          .select('role, status')
          .eq('user_id', userId);

      final roles =
          (roleRows as List).map<String>((r) => r['role'] as String).toList();

      // No roles means the user_roles rows weren't created — treat the same as
      // an incomplete profile rather than returning an unusable empty-role model.
      if (roles.isEmpty) {
        throw AuthException(
          'Account setup is incomplete. Please register again to finish setting up your profile.',
        );
      }

      String? verificationStatus;
      if (roleRows.isNotEmpty) {
        final providerEntry = roleRows.firstWhere(
          (r) => r['role'] == 'provider',
          orElse: () => roleRows.first,
        );
        verificationStatus = providerEntry['status'] as String?;
      }

      final email = _client.auth.currentUser?.email;
      debugPrint('[AuthService] _fetchProfile — currentUser.email=$email '
          'newEmail=${_client.auth.currentUser?.newEmail}');

      String? patientIdentifier;
      DateTime? dateOfBirth;
      double? weightKg;
      if (roles.contains('patient')) {
        final patientRow = await _client
            .from('patients')
            .select('patient_identifier, date_of_birth, weight_kg')
            .eq('user_id', userId)
            .maybeSingle();
        patientIdentifier = patientRow?['patient_identifier'] as String?;
        final dobStr = patientRow?['date_of_birth'] as String?;
        dateOfBirth = dobStr != null ? DateTime.tryParse(dobStr) : null;
        final rawWeight = patientRow?['weight_kg'];
        if (rawWeight != null) weightKg = (rawWeight as num).toDouble();
      }

      return UserModel(
        id: userId,
        fullName: profileRow['full_name'] as String? ?? '',
        email: email,
        phone: profileRow['phone'] as String?,
        roles: roles,
        verificationStatus: verificationStatus,
        patientIdentifier: patientIdentifier,
        dateOfBirth: dateOfBirth,
        weightKg: weightKg,
      );
    } on AuthException {
      rethrow;
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Failed to load profile. Please try again.');
    }
  }

  String _mapSupabaseError(String? message) {
    if (message == null) return 'An unexpected error occurred.';
    final m = message.toLowerCase();
    if (m.contains('invalid login credentials') ||
        m.contains('invalid credentials')) {
      return 'Incorrect email or password.';
    }
    if (m.contains('email not confirmed')) {
      return 'Please verify your email before logging in.';
    }
    if (m.contains('user already registered') ||
        m.contains('already been registered') ||
        m.contains('already registered')) {
      return 'An account with this email already exists.';
    }
    if (m.contains('password should be') || m.contains('weak password')) {
      return 'Password must be at least 6 characters.';
    }
    if (m.contains('over_email_send_rate_limit') ||
        m.contains('email rate limit exceeded') ||
        m.contains('email send rate limit') ||
        m.contains('for security purposes') ||
        m.contains('you can only request this')) {
      return 'Email limit reached. Supabase free tier allows 3 emails per hour. Please wait before trying again, or use a custom SMTP provider in your Supabase project settings.';
    }
    if (m.contains('rate limit') || m.contains('too many requests')) {
      return 'Too many attempts. Please wait at least 1 hour before requesting another email, or check your Supabase Auth rate limit settings.';
    }
    return message;
  }
}
