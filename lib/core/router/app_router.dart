import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

// Splash & Entry
import '../../features/splash/splash_screen.dart';
import '../../features/role_selection/role_selection_screen.dart';
import '../../features/language/language_selection_screen.dart';

// Auth
import '../../features/auth/patient_login_screen.dart';
import '../../features/auth/patient_register_screen.dart';
import '../../features/auth/provider_login_screen.dart';
import '../../features/auth/provider_register_screen.dart';
import '../../features/auth/otp_verification_screen.dart';
import '../../features/auth/multi_role_screen.dart';

// Verification
import '../../features/verification/under_review_screen.dart';
import '../../features/verification/rejected_screen.dart';

// Patient Flow
import '../../features/patient/navigation/patient_nav_shell.dart';
import '../../features/patient/home/patient_home_screen.dart';
import '../../features/patient/report/patient_report_screen.dart';
import '../../features/patient/appointments/patient_appointments_screen.dart';
import '../../features/patient/health/patient_health_screen.dart';
import '../../features/patient/settings/patient_settings_screen.dart';
import '../../features/patient/settings/patient_personal_info_screen.dart';
import '../../features/patient/settings/patient_security_screen.dart';
import '../../features/patient/settings/patient_notifications_screen.dart';
import '../../features/patient/settings/patient_manage_caregiver_screen.dart';
import '../../features/patient/caregiver/caregiver_patient_summary_screen.dart';
import '../../features/patient/medications/patient_medications_screen.dart';
import '../../models/caregiver_link_model.dart';

// Provider Flow
import '../../features/provider/navigation/provider_nav_shell.dart';
import '../../features/provider/dashboard/provider_dashboard_screen.dart';
import '../../features/provider/patients/provider_patients_screen.dart';
import '../../features/provider/patients/provider_patient_details_screen.dart';
import '../../features/provider/medications/provider_add_medication_screen.dart';
import '../../features/provider/appointments/provider_appointments_screen.dart';
import '../../features/provider/appointments/provider_add_appointment_screen.dart';
import '../../models/appointment_model.dart';
import '../../features/provider/alerts/provider_alerts_screen.dart';
import '../../features/provider/profile/provider_profile_screen.dart';
import '../../features/shared/help_screen.dart';
import '../../features/shared/privacy_policy_screen.dart';
import '../../features/shared/terms_screen.dart';

// Password Recovery
import '../../features/auth/forgot_password_screen.dart';
import '../../features/auth/reset_password_screen.dart';

// Patient complete profile
import '../../features/patient/complete_profile/patient_complete_profile_screen.dart';

import '../../blocs/alerts/provider_alerts_cubit.dart';
import '../../blocs/appointment/appointment_cubit.dart';
import '../../blocs/auth/auth_cubit.dart';
import '../../blocs/caregiver/caregiver_cubit.dart';
import '../../blocs/dose/dose_cubit.dart';
import '../../blocs/health/health_cubit.dart';
import '../../blocs/medication/medication_cubit.dart';
import '../../blocs/provider/provider_patients_cubit.dart';
import '../../blocs/role/role_cubit.dart';
import '../../blocs/weekly_summary/weekly_summary_cubit.dart';
import '../../services/appointment_service.dart';
import '../../services/caregiver_service.dart';
import '../../services/dose_service.dart';
import '../../services/health_service.dart';
import '../../services/medication_service.dart';
import '../../services/provider_alerts_service.dart';
import '../../services/provider_service.dart';
import '../../services/weekly_summary_service.dart';

// Helper class to convert a Stream into a Listenable for GoRouter
class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((dynamic _) => notifyListeners());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class AppRouter {
  final AuthCubit authCubit;
  final RoleCubit roleCubit;

  AppRouter(this.authCubit, this.roleCubit) {
    // When the user logs out (user becomes null) clear any stale role so that
    // the next login always resolves a fresh role from the new user's profile.
    authCubit.stream.listen((authState) {
      if (authState.user == null && roleCubit.state != ActiveRole.none) {
        roleCubit.clearRole();
      }
    });
  }

  late final GoRouter router = GoRouter(
    initialLocation: '/',
    refreshListenable: GoRouterRefreshStream(authCubit.stream),
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/language_selection',
        builder: (context, state) => const LanguageSelectionScreen(),
      ),
      GoRoute(
        path: '/role_selection',
        builder: (context, state) => const RoleSelectionScreen(),
      ),
      GoRoute(
        path: '/patient/login',
        builder: (context, state) => const PatientLoginScreen(),
      ),
      GoRoute(
        path: '/patient/register',
        builder: (context, state) => const PatientRegisterScreen(),
      ),
      GoRoute(
        path: '/provider/login',
        builder: (context, state) => const ProviderLoginScreen(),
      ),
      GoRoute(
        path: '/provider/register',
        builder: (context, state) => const ProviderRegisterScreen(),
      ),
      GoRoute(
        path: '/otp_verification',
        builder: (context, state) {
          final authState = context.read<AuthCubit>().state;
          final email = authState.pendingEmail;
          final role = authState.pendingRole;
          final fullName = authState.pendingFullName;
          // If cubit has no pending data (e.g. refresh before data is set),
          // the global redirect will navigate away; return empty scaffold to
          // avoid a null-cast crash in the meantime.
          if (email == null || role == null || fullName == null) {
            return const Scaffold(body: SizedBox.shrink());
          }
          return OtpVerificationScreen(
            args: OtpRegistrationArgs(
              email: email,
              role: role,
              fullName: fullName,
              licenseNumber: authState.pendingLicenseNumber,
            ),
          );
        },
      ),
      GoRoute(
        path: '/multi_role',
        builder: (context, state) => const MultiRoleScreen(),
      ),
      GoRoute(
        path: '/forgot_password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/reset_password',
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: '/verification/pending',
        builder: (context, state) => const UnderReviewScreen(),
      ),
      GoRoute(
        path: '/verification/rejected',
        builder: (context, state) => const RejectedScreen(),
      ),
      GoRoute(
        path: '/patient/complete_profile',
        builder: (context, state) => const PatientCompleteProfileScreen(),
      ),

      // Patient Flow (Phase 2 UI)
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => DoseCubit(DoseService())),
              BlocProvider(create: (_) => HealthCubit(HealthService())),
              BlocProvider(create: (_) => AppointmentCubit(AppointmentService())),
              BlocProvider(create: (_) => MedicationCubit(MedicationService())),
              BlocProvider(
                create: (_) => WeeklySummaryCubit(
                  WeeklySummaryService(DoseService()),
                ),
              ),
              BlocProvider(create: (_) => CaregiverCubit(CaregiverService())),
            ],
            child: PatientNavShell(navigationShell: navigationShell),
          );
        },
        branches: [
          // Branch 0: Report
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/patient/report',
                builder: (context, state) => const PatientReportScreen(),
              ),
            ],
          ),
          // Branch 1: Appointments
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/patient/appointments',
                builder: (context, state) => const PatientAppointmentsScreen(),
              ),
            ],
          ),
          // Branch 2: Home (Centered)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/patient/home',
                builder: (context, state) => const PatientHomeScreen(),
                routes: [
                  GoRoute(
                    path: 'medications',
                    builder: (context, state) => const PatientMedicationsScreen(),
                  ),
                ],
              ),
            ],
          ),
          // Branch 3: Health
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/patient/health',
                builder: (context, state) => const PatientHealthScreen(),
              ),
            ],
          ),
          // Branch 4: Settings
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/patient/settings',
                builder: (context, state) => const PatientSettingsScreen(),
                routes: [
                  GoRoute(
                    path: 'personal_info',
                    builder: (context, state) => const PatientPersonalInfoScreen(),
                  ),
                  GoRoute(
                    path: 'security',
                    builder: (context, state) => const PatientSecurityScreen(),
                  ),
                  GoRoute(
                    path: 'notifications',
                    builder: (context, state) => const PatientNotificationsScreen(),
                  ),
                  GoRoute(
                    path: 'manage_caregiver',
                    builder: (context, state) => const PatientManageCaregiverScreen(),
                    routes: [
                      GoRoute(
                        path: 'caregiver_summary',
                        builder: (context, state) {
                          final link = state.extra as CaregiverLinkModel;
                          return CaregiverPatientSummaryScreen(link: link);
                        },
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'help',
                    builder: (_, __) => const HelpScreen(isPatient: true),
                  ),
                  GoRoute(
                    path: 'privacy',
                    builder: (_, __) => const PrivacyPolicyScreen(),
                  ),
                  GoRoute(
                    path: 'terms',
                    builder: (_, __) => const TermsScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),

      // Provider Flow (Phase 2 UI)
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => ProviderPatientsCubit(ProviderService())),
              BlocProvider(create: (_) => AppointmentCubit(AppointmentService())),
              BlocProvider(create: (_) => MedicationCubit(MedicationService())),
              BlocProvider(create: (_) => HealthCubit(HealthService())),
              BlocProvider(
                create: (_) => WeeklySummaryCubit(
                  WeeklySummaryService(DoseService()),
                ),
              ),
              BlocProvider(
                create: (_) =>
                    ProviderAlertsCubit(ProviderAlertsService()),
              ),
            ],
            child: ProviderNavShell(navigationShell: navigationShell),
          );
        },
        branches: [
          // Branch 0: Patients & Details
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/provider/patients',
                builder: (context, state) => const ProviderPatientsScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) {
                      final id = state.pathParameters['id']!;
                      return ProviderPatientDetailsScreen(patientId: id);
                    },
                    routes: [
                       GoRoute(
                         path: 'add_medication',
                         builder: (context, state) {
                           final id = state.pathParameters['id']!;
                           return ProviderAddMedicationScreen(patientId: id);
                         },
                       ),
                       GoRoute(
                         path: 'add_appointment',
                         builder: (context, state) {
                           final id = state.pathParameters['id']!;
                           return ProviderAddAppointmentScreen(patientId: id);
                         },
                       ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          // Branch 1: Appointments
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/provider/appointments',
                builder: (context, state) => const ProviderAppointmentsScreen(),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) {
                      final appt = state.extra as AppointmentModel;
                      return ProviderAddAppointmentScreen(
                        patientId: appt.patientId,
                        appointment: appt,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          // Branch 2: Dashboard (Centered)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/provider/dashboard',
                builder: (context, state) => const ProviderDashboardScreen(),
              ),
            ],
          ),
          // Branch 3: Alerts
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/provider/alerts',
                builder: (context, state) => const ProviderAlertsScreen(),
              ),
            ],
          ),
          // Branch 4: Profile
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/provider/profile',
                builder: (context, state) => const ProviderProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'personal_info',
                    builder: (_, __) => const PatientPersonalInfoScreen(),
                  ),
                  GoRoute(
                    path: 'help',
                    builder: (_, __) => const HelpScreen(isPatient: false),
                  ),
                  GoRoute(
                    path: 'privacy',
                    builder: (_, __) => const PrivacyPolicyScreen(),
                  ),
                  GoRoute(
                    path: 'terms',
                    builder: (_, __) => const TermsScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      
    ],
    redirect: (context, state) {
      final authState = authCubit.state;
      final user = authState.user;
      final isLoading = authState.isLoading;
      final isAuth = user != null;
      final loc = state.matchedLocation;

      final isSplash = loc == '/';
      final isAuthRoute = loc == '/patient/login' ||
          loc == '/provider/login' ||
          loc == '/patient/register' ||
          loc == '/provider/register' ||
          loc == '/otp_verification' ||
          loc == '/role_selection' ||
          loc == '/multi_role' ||
          loc == '/language_selection' ||
          loc == '/forgot_password';
      // Verification screens are post-auth blocked screens, NOT auth routes.
      // Keeping them out of isAuthRoute prevents a redundant self-redirect loop
      // and ensures unauthenticated users who land on them get sent to role_selection.
      final isVerificationRoute = loc.startsWith('/verification');

      // While session is being restored, stay on splash
      if (isLoading && isSplash) return null;

      // Password recovery has highest priority: always route to reset screen
      // while a recovery session is active, regardless of auth state.
      if (authState.passwordRecoveryPending) {
        return loc == '/reset_password' ? null : '/reset_password';
      }

      // Guard: /reset_password without an active recovery session is invalid.
      // Redirect away so a user can't reach it manually.
      if (loc == '/reset_password') {
        return '/role_selection';
      }

      // If not authenticated and trying to access a protected route, go to role selection
      if (!isAuth && !isAuthRoute && !isSplash) {
        return '/role_selection';
      }

      // Provider status guard: a pending/rejected provider must never enter
      // the main app flow, even if they navigate directly by URL.
      if (isAuth && user.isProvider) {
        final status = user.verificationStatus;
        if (status == 'pending' && !isVerificationRoute) {
          return '/verification/pending';
        }
        if (status == 'rejected' && !isVerificationRoute) {
          return '/verification/rejected';
        }
      }

      // Patient complete-profile guard: after role is resolved to patient,
      // enforce date_of_birth and weight_kg before entering the main flow.
      // Excluded from check: auth routes, splash, and the completion screen itself.
      if (isAuth &&
          roleCubit.state == ActiveRole.patient &&
          user.isPatientProfileComplete == false &&
          loc != '/patient/complete_profile') {
        return '/patient/complete_profile';
      }

      // If authenticated and on an auth/entry route, redirect to the correct home.
      if (isAuth && (isAuthRoute || isSplash)) {
        // Multi-role users pick a role first.
        if (user.hasMultipleRoles && roleCubit.state == ActiveRole.none) {
          return '/multi_role';
        }

        // Resolve role from the user's profile when none is set yet.
        if (roleCubit.state == ActiveRole.none) {
          if (user.isProvider) {
            roleCubit.setRole(ActiveRole.provider);
          } else if (user.isPatient) {
            roleCubit.setRole(ActiveRole.patient);
          }
        }

        // Route strictly from the resolved role — never fall back to user.isXxx
        // to avoid stale-role cross-contamination across logout/login cycles.
        switch (roleCubit.state) {
          case ActiveRole.provider:
            if (user.verificationStatus == 'pending') return '/verification/pending';
            if (user.verificationStatus == 'rejected') return '/verification/rejected';
            return '/provider/dashboard';
          case ActiveRole.patient:
            return '/patient/home';
          case ActiveRole.caregiver:
            return '/role_selection';
          case ActiveRole.none:
            return '/role_selection';
        }
      }

      return null;
    },
  );
}
