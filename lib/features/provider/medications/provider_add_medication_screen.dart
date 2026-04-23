import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../blocs/auth/auth_cubit.dart';
import '../../../blocs/medication/medication_cubit.dart';
import '../../../core/localization/l10n/generated/app_localizations.dart';
import '../../../core/utils/app_error_mapper.dart';
import '../../../widgets/jurah_button.dart';
import '../../../widgets/jurah_text_field.dart';

enum MedicationType { injection, liquid, pills, inhaler }
enum DeliveryCondition { none, beforeMeal, afterMeal, beforeSleep, morning, evening }
enum DurationPreset { days7, weeks2, month1, custom }
enum DurationUnit { days, weeks, months }
enum InjectionSite { rightArm, leftArm, rightLeg, leftLeg, abdomen }

class ProviderAddMedicationScreen extends StatefulWidget {
  final String patientId;

  const ProviderAddMedicationScreen({super.key, required this.patientId});

  @override
  State<ProviderAddMedicationScreen> createState() => _ProviderAddMedicationScreenState();
}

class _ProviderAddMedicationScreenState extends State<ProviderAddMedicationScreen> {
  int _currentStep = 0;

  final _nameController = TextEditingController();
  MedicationType? _selectedType;

  final _amountController = TextEditingController();
  String _selectedUnit = 'mg';
  int _frequencyPerDay = 1;
  final List<TimeOfDay?> _selectedTimes = [null];

  DeliveryCondition _selectedCondition = DeliveryCondition.none;

  final _notesController = TextEditingController();

  DurationPreset _selectedDurationPreset = DurationPreset.days7;
  final _customDurationController = TextEditingController();
  DurationUnit _customDurationUnit = DurationUnit.days;

  final List<InjectionSite> _selectedInjectionSites = [];

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _customDurationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _updateFrequency(int value) {
    setState(() {
      _frequencyPerDay = value;
      if (_selectedTimes.length < value) {
        for (int i = _selectedTimes.length; i < value; i++) {
          _selectedTimes.add(null);
        }
      } else if (_selectedTimes.length > value) {
        _selectedTimes.removeRange(value, _selectedTimes.length);
      }
    });
  }

  String? _nameError;
  String? _typeError;
  String? _amountError;
  String? _customDurationError;

  bool _validateStep1(AppLocalizations l10n) {
    final nameErr = _nameController.text.trim().isEmpty ? l10n.validNameRequired : null;
    final typeErr = _selectedType == null ? l10n.validValueRequired : null;
    setState(() {
      _nameError = nameErr;
      _typeError = typeErr;
    });
    return nameErr == null && typeErr == null;
  }

  bool _validateStep2(AppLocalizations l10n) {
    final amtErr = _amountController.text.trim().isEmpty ? l10n.validValueRequired : null;
    String? durErr;
    if (_selectedDurationPreset == DurationPreset.custom &&
        _customDurationController.text.trim().isEmpty) {
      durErr = l10n.validValueRequired;
    }
    // Injection sites are intentionally optional — never block saving here.
    setState(() {
      _amountError = amtErr;
      _customDurationError = durErr;
    });
    return amtErr == null && durErr == null;
  }

  int get _durationInDays {
    switch (_selectedDurationPreset) {
      case DurationPreset.days7:
        return 7;
      case DurationPreset.weeks2:
        return 14;
      case DurationPreset.month1:
        return 30;
      case DurationPreset.custom:
        final val = int.tryParse(_customDurationController.text) ?? 7;
        switch (_customDurationUnit) {
          case DurationUnit.days:
            return val;
          case DurationUnit.weeks:
            return val * 7;
          case DurationUnit.months:
            return val * 30;
        }
    }
  }

  String _doseTypeToString(MedicationType? t) {
    switch (t) {
      case MedicationType.injection:
        return 'injection';
      case MedicationType.liquid:
        return 'liquid';
      case MedicationType.pills:
        return 'tablet';
      case MedicationType.inhaler:
        return 'spray_inhaler';
      case null:
        return 'tablet';
    }
  }

  String _conditionToString(DeliveryCondition c) {
    switch (c) {
      case DeliveryCondition.none:
        return 'none';
      case DeliveryCondition.beforeMeal:
        return 'before_meal';
      case DeliveryCondition.afterMeal:
        return 'after_meal';
      case DeliveryCondition.beforeSleep:
        return 'before_sleep';
      case DeliveryCondition.morning:
        return 'morning';
      case DeliveryCondition.evening:
        return 'evening';
    }
  }

  String _injectionSiteToString(InjectionSite site) {
    switch (site) {
      case InjectionSite.rightArm:  return 'right_arm';
      case InjectionSite.leftArm:   return 'left_arm';
      case InjectionSite.rightLeg:  return 'right_leg';
      case InjectionSite.leftLeg:   return 'left_leg';
      case InjectionSite.abdomen:   return 'abdomen';
    }
  }

  void _savePlan(BuildContext context) {
    final providerId = context.read<AuthCubit>().currentUser?.id ?? '';
    final times = _selectedTimes
        .whereType<TimeOfDay>()
        .map(
          (t) =>
              '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}',
        )
        .toList();

    final notesText = _notesController.text.trim();
    context.read<MedicationCubit>().createPlan(
          patientId: widget.patientId,
          providerId: providerId,
          medicationName: _nameController.text.trim(),
          amount: _amountController.text.trim(),
          unit: _selectedUnit,
          doseType: _doseTypeToString(_selectedType),
          condition: _conditionToString(_selectedCondition),
          frequencyPerDay: _frequencyPerDay,
          scheduleTimes: times,
          durationDays: _durationInDays,
          injectionSites: _selectedInjectionSites.map(_injectionSiteToString).toList(),
          notes: notesText.isNotEmpty ? notesText : null,
        );
  }

  Future<void> _selectTime(BuildContext context, int index) async {
    final theme = Theme.of(context);
    final initialTime = _selectedTimes[index] ?? TimeOfDay.now();

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return Theme(
          data: theme.copyWith(
            timePickerTheme: TimePickerThemeData(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedTime != null) {
      setState(() {
        _selectedTimes[index] = pickedTime;
      });
    }
  }

  Widget _buildTypeCard(MedicationType type, String label, IconData icon) {
    final theme = Theme.of(context);
    final isSelected = _selectedType == type;

    return GestureDetector(
      onTap: () => setState(() {
        _selectedType = type;
        if (type != MedicationType.injection) _selectedInjectionSites.clear();
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary.withValues(alpha: 0.1)
              : theme.cardTheme.color,
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface.withValues(alpha: 0.1),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 24,
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  color: isSelected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDurationPill(DurationPreset preset, String label) {
    final theme = Theme.of(context);
    final isSelected = _selectedDurationPreset == preset;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          setState(() => _selectedDurationPreset = preset);
        }
      },
      selectedColor: theme.colorScheme.primary.withValues(alpha: 0.15),
      labelStyle: TextStyle(
        color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurface,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected
              ? theme.colorScheme.primary
              : theme.colorScheme.onSurface.withValues(alpha: 0.1),
          width: isSelected ? 2 : 1,
        ),
      ),
    );
  }

  Widget _buildInjectionSitePill(InjectionSite site, String label) {
    final theme = Theme.of(context);
    final idx = _selectedInjectionSites.indexOf(site);
    final isSelected = idx >= 0;
    final order = idx + 1;

    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            _selectedInjectionSites.remove(site);
          } else {
            _selectedInjectionSites.add(site);
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary.withValues(alpha: 0.12)
              : theme.cardTheme.color ?? theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface.withValues(alpha: 0.15),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSelected) ...[
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$order',
                    style: TextStyle(
                      color: theme.colorScheme.onPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownField<T>({
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    final theme = Theme.of(context);

    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        filled: true,
        fillColor: theme.cardTheme.color,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: theme.colorScheme.primary,
            width: 2,
          ),
        ),
      ),
      items: items,
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return BlocListener<MedicationCubit, MedicationState>(
      listener: (context, state) {
        if (state.saved) {
          context.read<MedicationCubit>().resetSaved();
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context)!.medicationCreatedSuccess),
            ),
          );
        }

        if (state.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppErrorMapper.map(
                  state.error!, AppLocalizations.of(context)!)),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.addMedicationPlanTitle),
        ),
        body: Stepper(
          currentStep: _currentStep,
          type: StepperType.vertical,
          margin: EdgeInsets.zero,
          controlsBuilder: (context, details) {
            final isLastStep = _currentStep == 1;

            return Padding(
              padding: const EdgeInsets.only(top: 32.0),
              child: Row(
                children: [
                  Expanded(
                    child: JurahButton(
                      text: isLastStep ? l10n.savePrescription : l10n.continueAction,
                      isLoading: context.watch<MedicationCubit>().state.isSaving,
                      onPressed: () {
                        if (_currentStep == 0) {
                          if (_validateStep1(l10n)) setState(() => _currentStep++);
                        } else if (_currentStep == 1) {
                          if (_validateStep2(l10n)) _savePlan(context);
                        }
                      },
                    ),
                  ),
                  if (_currentStep > 0) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: JurahButton(
                        text: l10n.backAction,
                        type: ButtonType.outline,
                        onPressed: () {
                          setState(() => _currentStep--);
                        },
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
          steps: [
            Step(
              title: Text(l10n.medBasicInfo),
              isActive: _currentStep >= 0,
              state: _currentStep > 0 ? StepState.complete : StepState.indexed,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  JurahTextField(
                    label: l10n.medMedicationName,
                    hint: l10n.medMedicationNameHint,
                    controller: _nameController,
                    isRequired: true,
                    errorText: _nameError,
                    onChanged: (_) => setState(() => _nameError = null),
                  ),
                  const SizedBox(height: 24),
                  RichText(
                    text: TextSpan(
                      text: l10n.medMedicationType,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                      children: [
                        TextSpan(
                          text: ' *',
                          style: TextStyle(
                              color: theme.colorScheme.error,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  if (_typeError != null) ...[
                    const SizedBox(height: 4),
                    Text(_typeError!,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: theme.colorScheme.error)),
                  ],
                  const SizedBox(height: 12),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 2.8,
                    children: [
                      _buildTypeCard(
                        MedicationType.injection,
                        l10n.medTypeInjection,
                        Icons.vaccines_rounded,
                      ),
                      _buildTypeCard(
                        MedicationType.liquid,
                        l10n.medTypeLiquid,
                        Icons.science_rounded,
                      ),
                      _buildTypeCard(
                        MedicationType.pills,
                        l10n.medTypePills,
                        Icons.medication_rounded,
                      ),
                      _buildTypeCard(
                        MedicationType.inhaler,
                        l10n.medTypeInhaler,
                        Icons.air_rounded,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Step(
              title: Text(l10n.medPlanDetails),
              isActive: _currentStep >= 1,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: JurahTextField(
                          label: l10n.medAmount,
                          hint: l10n.medAmountHint,
                          controller: _amountController,
                          keyboardType: TextInputType.number,
                          isRequired: true,
                          errorText: _amountError,
                          onChanged: (_) => setState(() => _amountError = null),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.medUnit,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _buildDropdownField<String>(
                              value: _selectedUnit,
                              items: ['mg', 'ml', 'unit', 'puff', 'tablet', 'capsule']
                                  .map(
                                    (u) => DropdownMenuItem<String>(
                                      value: u,
                                      child: Text(
                                        u,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedUnit = val);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.medFrequencyPerDay,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildDropdownField<int>(
                    value: _frequencyPerDay,
                    items: [1, 2, 3, 4, 5, 6]
                        .map(
                          (val) => DropdownMenuItem<int>(
                            value: val,
                            child: Text(
                              l10n.medTimesPerDay(val),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        _updateFrequency(val);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  if (_frequencyPerDay > 0) ...[
                    Text(
                      l10n.medScheduleTimesOpt,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: List.generate(_frequencyPerDay, (index) {
                        final time = _selectedTimes[index];
                        final timeString = time?.format(context) ?? l10n.medSelectTime;
                        final isSelected = time != null;

                        return InkWell(
                          onTap: () => _selectTime(context, index),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? theme.colorScheme.primary.withValues(alpha: 0.1)
                                  : theme.cardTheme.color,
                              border: Border.all(
                                color: isSelected
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurface.withValues(alpha: 0.1),
                                width: isSelected ? 2 : 1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.access_time_rounded,
                                  size: 20,
                                  color: isSelected
                                      ? theme.colorScheme.primary
                                      : theme.colorScheme.onSurface.withValues(alpha: 0.5),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  timeString,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight:
                                        isSelected ? FontWeight.bold : FontWeight.w500,
                                    color: isSelected
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 24),
                  ],
                  Text(
                    l10n.medCondition,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildDropdownField<DeliveryCondition>(
                    value: _selectedCondition,
                    items: [
                      DropdownMenuItem(
                        value: DeliveryCondition.none,
                        child: Text(l10n.provConditionNone),
                      ),
                      DropdownMenuItem(
                        value: DeliveryCondition.beforeMeal,
                        child: Text(l10n.provConditionBeforeMeal),
                      ),
                      DropdownMenuItem(
                        value: DeliveryCondition.afterMeal,
                        child: Text(l10n.provConditionAfterMeal),
                      ),
                      DropdownMenuItem(
                        value: DeliveryCondition.beforeSleep,
                        child: Text(l10n.provConditionBeforeSleep),
                      ),
                      DropdownMenuItem(
                        value: DeliveryCondition.morning,
                        child: Text(l10n.provConditionMorning),
                      ),
                      DropdownMenuItem(
                        value: DeliveryCondition.evening,
                        child: Text(l10n.provConditionEvening),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedCondition = val);
                      }
                    },
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.medDuration,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _buildDurationPill(DurationPreset.days7, l10n.medDuration7Days),
                      _buildDurationPill(DurationPreset.weeks2, l10n.medDuration2Weeks),
                      _buildDurationPill(DurationPreset.month1, l10n.medDuration1Month),
                      _buildDurationPill(DurationPreset.custom, l10n.medDurationCustom),
                    ],
                  ),
                  if (_selectedDurationPreset == DurationPreset.custom) ...[
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: JurahTextField(
                            label: '',
                            hint: l10n.medDurationValue,
                            controller: _customDurationController,
                            keyboardType: TextInputType.number,
                            isRequired: true,
                            errorText: _customDurationError,
                            onChanged: (_) =>
                                setState(() => _customDurationError = null),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildDropdownField<DurationUnit>(
                            value: _customDurationUnit,
                            items: [
                              DropdownMenuItem(
                                value: DurationUnit.days,
                                child: Text(l10n.durationDays),
                              ),
                              DropdownMenuItem(
                                value: DurationUnit.weeks,
                                child: Text(l10n.durationWeeks),
                              ),
                              DropdownMenuItem(
                                value: DurationUnit.months,
                                child: Text(l10n.durationMonths),
                              ),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _customDurationUnit = val);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (_selectedType == MedicationType.injection) ...[
                    const SizedBox(height: 24),
                    Text(
                      l10n.medInjectionSiteOpt,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildInjectionSitePill(
                          InjectionSite.rightArm,
                          l10n.medInjRightArm,
                        ),
                        _buildInjectionSitePill(
                          InjectionSite.leftArm,
                          l10n.medInjLeftArm,
                        ),
                        _buildInjectionSitePill(
                          InjectionSite.rightLeg,
                          l10n.medInjRightLeg,
                        ),
                        _buildInjectionSitePill(
                          InjectionSite.leftLeg,
                          l10n.medInjLeftLeg,
                        ),
                        _buildInjectionSitePill(
                          InjectionSite.abdomen,
                          l10n.medInjAbdomen,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.medInjectionSiteHint,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  JurahTextField(
                    label: l10n.medNotesOpt,
                    hint: l10n.medNotesHint,
                    controller: _notesController,
                    maxLines: 3,
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}