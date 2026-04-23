import '../localization/l10n/generated/app_localizations.dart';

/// Maps raw exception messages (English strings from services / Supabase)
/// to user-facing localized strings.  Always call [map] before showing any
/// error from a Cubit state in a SnackBar or dialog.
class AppErrorMapper {
  AppErrorMapper._();

  static String map(String rawError, AppLocalizations l10n) {
    final m = rawError.toLowerCase();

    // ── Network / connectivity ────────────────────────────────────────────
    if (_any(m, [
      'socket',
      'failed host lookup',
      'no route to host',
      'connection refused',
      'connection timed out',
      'network is unreachable',
      'network error',
      'no internet',
      'errno = 7',   // SocketException ENETUNREACH
      'errno = 101', // ENETUNREACH Linux
      'errno = 110', // ETIMEDOUT Linux
    ])) {
      return l10n.errNoInternet;
    }

    // ── Server / Supabase unreachable ─────────────────────────────────────
    if (_any(m, [
      'could not connect to server',
      'connection error',
      'handshake error',
      'tlsexception',
      'server unreachable',
    ])) {
      return l10n.errServerUnreachable;
    }

    // ── Session / auth token ──────────────────────────────────────────────
    if (_any(m, [
      'session expired',
      'jwt expired',
      'invalid jwt',
      'not authenticated',
      'token is expired',
      'refresh token',
      'missing sub claim',
    ])) {
      return l10n.errSessionExpired;
    }

    // ── Wrong credentials ─────────────────────────────────────────────────
    if (_any(m, [
      'incorrect email or password',
      'invalid login credentials',
      'invalid credentials',
      'wrong password',
      'current password is incorrect',
    ])) {
      return l10n.errIncorrectPassword;
    }

    // ── Email already registered ──────────────────────────────────────────
    if (_any(m, [
      'already in use',
      'already registered',
      'already been registered',
      'user already registered',
      'email already',
    ])) {
      return l10n.errEmailAlreadyInUse;
    }

    // ── OTP / verification code ───────────────────────────────────────────
    if (_any(m, [
      'invalid or expired code',
      'otp',
      'token has expired',
      'verification failed',
      'code is invalid',
      'code expired',
    ])) {
      return l10n.errOtpInvalidOrExpired;
    }

    // ── Provider pending / not approved ──────────────────────────────────
    if (_any(m, [
      'pending approval',
      'account is pending',
      'not approved',
      'under review',
    ])) {
      return l10n.errProviderPendingApproval;
    }

    // ── Wrong role (logged in from the wrong screen) ──────────────────────
    if (_any(m, ['not registered as'])) {
      return rawError;
    }

    // ── Auth messages already translated by _mapSupabaseError ─────────────
    // _mapSupabaseError converts Supabase-level errors into English strings
    // before they reach this mapper. These strings won't match the Supabase-
    // level keywords above, so they'd fall through to errUnexpected without
    // this explicit pass-through.
    if (_any(m, [
      'email limit reached',
      'too many attempts',
      'failed to send reset code',
      'for security purposes',
      'you can only request this',
      'account setup is incomplete',
      'please verify your email',
    ])) {
      return rawError;
    }

    // ── Identifier / patient not found ────────────────────────────────────
    if (_any(m, [
      'identifier not found',
      'patient not found',
      'no rows returned',
      'pgrst116', // PostgREST single-row 0 rows
      'not found',
    ])) {
      return l10n.errIdentifierNotFound;
    }

    // ── Duplicate / already linked ────────────────────────────────────────
    if (_any(m, [
      'already exists',
      'duplicate key',
      '23505', // PostgreSQL unique violation
      'link already',
      'already linked',
    ])) {
      return l10n.errLinkAlreadyExists;
    }

    // ── Link / request send failure ───────────────────────────────────────
    if (_any(m, [
      'failed to send request',
      'link failed',
      'request failed',
    ])) {
      return l10n.errLinkFailed;
    }

    // ── Generic load failure ──────────────────────────────────────────────
    if (_any(m, [
      'failed to load',
      'failed to fetch',
      'could not load',
    ])) {
      return l10n.errFailedToLoad;
    }

    // ── Generic save failure ──────────────────────────────────────────────
    if (_any(m, [
      'failed to save',
      'failed to create',
      'failed to update',
      'failed to delete',
      'could not save',
    ])) {
      return l10n.errFailedToSave;
    }

    // ── Fallback ──────────────────────────────────────────────────────────
    return l10n.errUnexpected;
  }

  /// Convenience wrapper that accepts a nullable raw string and returns a
  /// localised message, falling back to [errUnexpected] when null.
  static String mapNullable(String? rawError, AppLocalizations l10n) {
    if (rawError == null || rawError.isEmpty) return l10n.errUnexpected;
    return map(rawError, l10n);
  }

  static bool _any(String m, List<String> patterns) =>
      patterns.any((p) => m.contains(p));
}
