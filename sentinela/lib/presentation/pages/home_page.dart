import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/location_provider.dart';
import 'account_page.dart';
import 'alerts_page.dart';
import 'dashboard_page.dart';
import 'home_tab.dart';
import 'incidents_page.dart';
import 'login_page.dart';
import 'map_page.dart';
import 'report_page.dart';

/// Casca principal com navegação inferior. A 4ª aba muda conforme o perfil:
/// cidadão → Reportar; defesa civil → Ocorrências; anônimo → convite a login.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;
  bool? _lastAuthed;
  bool? _lastDefense;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LocationProvider>().resolve();
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final auth = context.watch<AuthProvider>();
    final isDefense = auth.isCivilDefense;
    final isAuthed = auth.status == AuthStatus.authenticated;

    if (_lastAuthed != null &&
        (_lastAuthed != isAuthed || _lastDefense != isDefense) &&
        _index == 3) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _index = 0);
      });
    }
    _lastAuthed = isAuthed;
    _lastDefense = isDefense;

    final Widget dynamicPage = !isAuthed
        ? const _LoginPrompt()
        : (isDefense ? const IncidentsPage() : const ReportPage());

    final pages = <Widget>[
      HomeTab(
        onOpenMap: () => setState(() => _index = 1),
        onReport: () => setState(() => _index = 3),
      ),
      const MapPage(),
      const AlertsPage(),
      dynamicPage,
      const DashboardPage(),
      const AccountPage(),
    ];

    final dynDest = isDefense
        ? NavigationDestination(
            icon: const Icon(LucideIcons.clipboardList),
            label: s.t('nav_incidents'),
          )
        : NavigationDestination(
            icon: const Icon(LucideIcons.camera),
            label: s.t('nav_report'),
          );

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(LucideIcons.home),
            label: s.t('nav_home'),
          ),
          NavigationDestination(
            icon: const Icon(LucideIcons.map),
            label: s.t('nav_map'),
          ),
          NavigationDestination(
            icon: const Icon(LucideIcons.bell),
            label: s.t('nav_alerts'),
          ),
          dynDest,
          NavigationDestination(
            icon: const Icon(Icons.bar_chart),
            label: s.t('nav_panel'),
          ),
          NavigationDestination(
            icon: const Icon(LucideIcons.user),
            label: s.t('nav_account'),
          ),
        ],
      ),
    );
  }
}

class _LoginPrompt extends StatelessWidget {
  const _LoginPrompt();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.t('nav_report'))),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(LucideIcons.lock, size: 52, color: Colors.grey),
              const SizedBox(height: 16),
              Text(
                s.t('login_cta'),
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).hintColor),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                ),
                child: Text(s.t('sign_in')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
