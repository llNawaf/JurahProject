import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../widgets/jurah_button.dart';
import '../../../blocs/auth/auth_cubit.dart';

class RejectedScreen extends StatelessWidget {
  const RejectedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Icon(
                Icons.cancel_rounded,
                size: 80,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: 32),
              Text(
                'Application Rejected',
                style: theme.textTheme.displayMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Unfortunately, we were unable to verify your healthcare provider credentials. Please contact support for more information.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.textTheme.labelSmall?.color,
                ),
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              JurahButton(
                text: 'Sign Out',
                type: ButtonType.outline,
                onPressed: () {
                  context.read<AuthCubit>().logout();
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
