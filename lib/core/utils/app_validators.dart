import '../localization/l10n/generated/app_localizations.dart';

/// Shared, stateless form-field validators.
/// All methods return `null` when valid and a localized error string when invalid.
class AppValidators {
  AppValidators._();

  static final _emailRegex =
      RegExp(r'^[\w.+\-]+@[a-zA-Z\d\-]+(\.[a-zA-Z\d\-]+)*\.[a-zA-Z]{2,}$');

  // ─── Text / required ──────────────────────────────────────────────────────

  static String? required(String? value, AppLocalizations l10n,
      {String? customMessage}) {
    if (value == null || value.trim().isEmpty) {
      return customMessage ?? l10n.validValueRequired;
    }
    return null;
  }

  static String? name(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) return l10n.validNameRequired;
    return null;
  }

  static String? licenseNumber(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) return l10n.validLicenseRequired;
    return null;
  }

  static String? patientIdentifier(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) {
      return l10n.validIdentifierRequired;
    }
    return null;
  }

  // ─── Email ────────────────────────────────────────────────────────────────

  static String? email(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) return l10n.validEmailRequired;
    if (!_emailRegex.hasMatch(value.trim())) return l10n.validEmailInvalid;
    return null;
  }

  // ─── Password ─────────────────────────────────────────────────────────────

  static String? password(String? value, AppLocalizations l10n) {
    if (value == null || value.isEmpty) return l10n.validPasswordRequired;
    return null;
  }

  /// Validates that a password meets the strength rules used in registration.
  static String? strongPassword(String? value, AppLocalizations l10n) {
    if (value == null || value.isEmpty) return l10n.validPasswordRequired;
    if (value.length < 8 ||
        !RegExp(r'[A-Z]').hasMatch(value) ||
        !RegExp(r'[a-z]').hasMatch(value) ||
        !RegExp(r'[0-9]').hasMatch(value)) {
      return l10n.pwStrengthHint;
    }
    return null;
  }

  // ─── Date / time ──────────────────────────────────────────────────────────

  static String? date(DateTime? value, AppLocalizations l10n) {
    if (value == null) return l10n.validDateRequired;
    return null;
  }

  static String? time(dynamic value, AppLocalizations l10n) {
    if (value == null) return l10n.validTimeRequired;
    return null;
  }

  // ─── Numeric health readings ──────────────────────────────────────────────

  /// Returns `null` if [raw] parses to a double within [min]..[max].
  static String? numericReading(
    String? raw,
    AppLocalizations l10n, {
    double min = 0,
    double max = double.infinity,
  }) {
    if (raw == null || raw.trim().isEmpty) return l10n.validValueRequired;
    final v = double.tryParse(raw.trim());
    if (v == null) return l10n.validInvalidNumber;
    if (v < min) return l10n.validValueTooLow;
    if (v > max) return l10n.validValueTooHigh;
    return null;
  }

  /// Blood pressure: systolic 60–250, diastolic 40–150.
  static String? bloodPressure(
    String? systolicRaw,
    String? diastolicRaw,
    AppLocalizations l10n,
  ) {
    final sys = int.tryParse(systolicRaw?.trim() ?? '');
    final dia = int.tryParse(diastolicRaw?.trim() ?? '');
    if (sys == null || dia == null) return l10n.enterValidBpValues;
    if (sys < 60 || sys > 250 || dia < 40 || dia > 150) {
      return l10n.enterValidBpValues;
    }
    return null;
  }
}
