import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/localization/l10n/generated/app_localizations.dart';

class ProviderNavShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const ProviderNavShell({super.key, required this.navigationShell});

  void _onItemTapped(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // We use NavigationBar for Material 3 standard bottom nav
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onItemTapped,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.people_rounded),
            label: l10n.provNavPatients,
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_rounded),
            label: l10n.patientNavAppointments,
          ),
          NavigationDestination(
            icon: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.dashboard_rounded,
                color: Theme.of(context).colorScheme.onPrimary,
                size: 28,
              ),
            ),
            label: l10n.provNavDashboard,
          ),
          NavigationDestination(
            icon: const Icon(Icons.notifications_rounded),
            label: l10n.provNavAlerts,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_rounded),
            label: l10n.provNavProfile,
          ),
        ],
      ),
    );
  }
}
