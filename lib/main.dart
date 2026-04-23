import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/supabase_config.dart';
import 'services/notification_service.dart';
import 'core/router/app_router.dart';
import 'services/auth_service.dart';
import 'services/provider_service.dart';
import 'blocs/role/role_cubit.dart';
import 'blocs/auth/auth_cubit.dart';
import 'blocs/provider/provider_patients_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load .env before anything else
  await dotenv.load(fileName: '.env');

  // Initialize local notifications (permissions + timezone)
  await NotificationService.initialize();

  // Initialize Supabase
  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );

  final authService = AuthService();
  final authCubit = AuthCubit(authService);
  final roleCubit = RoleCubit();

  // Listen for deep-link auth events (password recovery, email change).
  Supabase.instance.client.auth.onAuthStateChange.listen((data) {
    debugPrint('[AuthEvent] event=${data.event} '
        'email=${data.session?.user.email} '
        'newEmail=${data.session?.user.newEmail}');

    if (data.event == AuthChangeEvent.passwordRecovery) {
      authCubit.onPasswordRecovery();
    } else if (data.event == AuthChangeEvent.userUpdated) {
      // Fires immediately when updateUser() is called (e.g. when the email
      // change request is initiated). Email is still old at this point.
      authCubit.onUserUpdated();
    } else if (data.event == AuthChangeEvent.signedIn) {
      // Only refresh the profile when the user is already authenticated.
      // This handles email-change confirmation deep links: supabase_flutter
      // processes those via getSessionFromUrl() and emits signedIn (not a
      // dedicated emailChange event) while the user is already logged in.
      //
      // IMPORTANT: do NOT call onUserUpdated() for fresh logins. The loginAs*
      // methods sign in, validate the role, then set the user themselves.
      // Calling onUserUpdated() here races with that flow: it sets user in
      // state before role validation completes, the router navigates to the
      // wrong-role home, then loginAs* calls signOut() when the role check
      // fails — producing the "signedIn → onUserUpdated → signOut" log pattern.
      if (authCubit.state.user != null) {
        authCubit.onUserUpdated();
      }
    }
  });

  final providerService = ProviderService();
  final providerPatientsCubit = ProviderPatientsCubit(providerService);
  final appRouter = AppRouter(authCubit, roleCubit);

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: authService),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: authCubit),
          BlocProvider.value(value: roleCubit),
          BlocProvider.value(value: providerPatientsCubit),
        ],
        child: JurahApp(appRouter: appRouter),
      ),
    ),
  );
}
