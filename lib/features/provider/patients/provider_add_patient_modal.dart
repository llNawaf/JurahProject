import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../blocs/auth/auth_cubit.dart';
import '../../../blocs/provider/provider_patients_cubit.dart';
import '../../../core/localization/l10n/generated/app_localizations.dart';
import '../../../widgets/jurah_button.dart';
import '../../../widgets/jurah_text_field.dart';

class ProviderAddPatientModal extends StatefulWidget {
  const ProviderAddPatientModal({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ProviderAddPatientModal(),
    );
  }

  @override
  State<ProviderAddPatientModal> createState() => _ProviderAddPatientModalState();
}

class _ProviderAddPatientModalState extends State<ProviderAddPatientModal> {
  final _idController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _idController.dispose();
    super.dispose();
  }

  Future<void> _handleAddPatient() async {
    final id = _idController.text.trim();
    if (id.isEmpty) {
      setState(() => _errorMessage = 'Patient ID cannot be empty');
      return;
    }

    setState(() {
      _errorMessage = null;
      _isLoading = true;
    });

    final cubit = context.read<ProviderPatientsCubit>();
    final providerId = context.read<AuthCubit>().currentUser?.id ?? '';

    if (cubit.state.patients.any((p) => p.patientIdentifier == id)) {
      setState(() {
         _isLoading = false;
         _errorMessage = 'Patient is already in your list';
      });
      return;
    }

    await cubit.linkPatient(providerId: providerId, patientIdentifier: id);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (cubit.state.error != null) {
      setState(() => _errorMessage = cubit.state.error);
      return;
    }

    context.pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Patient #$id added successfully!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    // Dynamic padding for keyboard
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          Text(
            l10n.provAddNewPatient,
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.provEnterPatientIdDesc,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 24),

          JurahTextField(
            label: l10n.provPatientIdLabel,
            hint: l10n.provEnterPatientIdHint,
            controller: _idController,
            onChanged: (val) {
              if (_errorMessage != null) setState(() => _errorMessage = null);
            },
          ),
          
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: _errorMessage != null
               ? Padding(
                   padding: const EdgeInsets.only(top: 8.0),
                   child: Text(
                     _errorMessage!,
                     style: TextStyle(color: theme.colorScheme.error, fontSize: 13, fontWeight: FontWeight.bold),
                   ),
                 )
               : const SizedBox.shrink(),
          ),
          
          const SizedBox(height: 32),
          
          JurahButton(
            text: l10n.provAddPatient,
            isLoading: _isLoading,
            onPressed: _handleAddPatient,
          ),
        ],
      ),
    );
  }
}
