import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/report.dart';
import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/report_provider.dart';
import '../providers/settings_controller.dart';
import '../widgets/ui_kit.dart';
import 'login_page.dart';

/// Conta + configurações: aparência (tema), idioma (PT/EN/ES/FR),
/// acessibilidade (tamanho de texto, modo daltônico), perfil e reportes.
class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  bool _loadedMine = false;

  void _maybeLoadMine() {
    final auth = context.read<AuthProvider>();
    if (auth.status == AuthStatus.authenticated &&
        !auth.isCivilDefense &&
        !_loadedMine) {
      _loadedMine = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.read<ReportProvider>().loadMine();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final auth = context.watch<AuthProvider>();
    _maybeLoadMine();

    return Scaffold(
      appBar: AppBar(title: Text(s.t('account_title'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
        children: [
          if (auth.status == AuthStatus.authenticated)
            _profile(context, s, auth)
          else
            _loginCta(context, s),
          const SizedBox(height: 16),
          SectionTitle(s.t('appearance'), icon: LucideIcons.palette),
          _appearance(context, s),
          const SizedBox(height: 8),
          SectionTitle(s.t('language'), icon: LucideIcons.globe),
          _language(context),
          const SizedBox(height: 8),
          SectionTitle(s.t('accessibility'), icon: LucideIcons.settings),
          _accessibility(context, s),
          if (auth.status == AuthStatus.authenticated && !auth.isCivilDefense) ...[
            const SizedBox(height: 8),
            SectionTitle(s.t('my_reports'), icon: LucideIcons.fileText),
            const _MyReports(),
          ],
          const SizedBox(height: 8),
          SectionTitle(s.t('data_sources'), icon: LucideIcons.database),
          GlassCard(
            child: Text(
              'NASA FIRMS · EONET · GIBS · Open-Meteo · OpenStreetMap\n'
              'International Charter — Space & Major Disasters',
              style: TextStyle(
                  fontSize: 12,
                  height: 1.7,
                  color: Theme.of(context).hintColor),
            ),
          ),
          if (auth.status == AuthStatus.authenticated) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () {
                _loadedMine = false;
                context.read<AuthProvider>().logout();
              },
              icon: const Icon(LucideIcons.logOut, size: 18),
              label: Text(s.t('logout')),
            ),
          ],
        ],
      ),
    );
  }

  Widget _profile(BuildContext context, S s, AuthProvider auth) {
    final u = auth.user!;
    return GlassCard(
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primary2]),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(u.isCivilDefense ? LucideIcons.shield : LucideIcons.user,
                color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(u.name,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800)),
                Text(
                  u.isCivilDefense
                      ? s.t('civil_defense_agent')
                      : s.t('citizen_contributor'),
                  style: const TextStyle(fontSize: 12, color: AppColors.accent),
                ),
              ],
            ),
          ),
          if (!u.isCivilDefense)
            Column(
              children: [
                Text('${u.points}',
                    style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppColors.sevLow)),
                Text(s.t('points'),
                    style: TextStyle(
                        fontSize: 10, color: Theme.of(context).hintColor)),
              ],
            ),
        ],
      ),
    );
  }

  Widget _loginCta(BuildContext context, S s) => GlassCard(
        child: Column(
          children: [
            const Icon(LucideIcons.user, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const LoginPage()),
              ),
              child: Text(s.t('login_cta')),
            ),
          ],
        ),
      );

  Widget _appearance(BuildContext context, S s) {
    final settings = context.watch<SettingsController>();
    Widget chip(String label, IconData ic, ThemeMode mode) => ChoiceChip(
          label: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(ic, size: 15),
            const SizedBox(width: 6),
            Text(label),
          ]),
          selected: settings.themeMode == mode,
          onSelected: (_) => context.read<SettingsController>().setThemeMode(mode),
        );
    return GlassCard(
      child: Wrap(
        spacing: 8,
        children: [
          chip(s.t('theme_light'), LucideIcons.sun, ThemeMode.light),
          chip(s.t('theme_dark'), LucideIcons.moon, ThemeMode.dark),
          chip(s.t('theme_system'), LucideIcons.smartphone, ThemeMode.system),
        ],
      ),
    );
  }

  Widget _language(BuildContext context) {
    final locale = context.watch<LocaleController>();
    return GlassCard(
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final code in kLanguageNames.keys)
            ChoiceChip(
              label: Text(kLanguageNames[code]!),
              selected: locale.locale.languageCode == code,
              onSelected: (_) =>
                  context.read<LocaleController>().setLocale(code),
            ),
        ],
      ),
    );
  }

  Widget _accessibility(BuildContext context, S s) {
    final settings = context.watch<SettingsController>();
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.type, size: 16),
              const SizedBox(width: 8),
              Text(s.t('text_size')),
              const Spacer(),
              Text('${(settings.textScale * 100).round()}%',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
          Slider(
            value: settings.textScale,
            min: 0.85,
            max: 1.4,
            divisions: 11,
            onChanged: (v) =>
                context.read<SettingsController>().setTextScale(v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: settings.colorBlind,
            onChanged: (v) =>
                context.read<SettingsController>().setColorBlind(v),
            secondary: const Icon(LucideIcons.eye, size: 18),
            title: Text(s.t('colorblind_mode')),
          ),
        ],
      ),
    );
  }
}

class _MyReports extends StatelessWidget {
  const _MyReports();

  Color _c(ReportStatus s) => switch (s) {
        ReportStatus.validated => AppColors.safe,
        ReportStatus.rejected => AppColors.sevCrit,
        ReportStatus.pending => AppColors.sevLow,
      };

  String _label(BuildContext c, ReportStatus s) => switch (s) {
        ReportStatus.validated => S.of(c).t('status_controlled'),
        ReportStatus.rejected => S.of(c).t('reject'),
        ReportStatus.pending => S.of(c).t('status_analysis'),
      };

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ReportProvider>();
    if (prov.busy && prov.items.isEmpty) {
      return const Column(children: [SkeletonBox(height: 54, radius: 16)]);
    }
    if (prov.items.isEmpty) {
      return GlassCard(
        child: Text(S.of(context).t('no_pending_reports'),
            style: TextStyle(color: Theme.of(context).hintColor)),
      );
    }
    return Column(
      children: [
        for (final r in prov.items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GlassCard(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Icon(LucideIcons.flame, color: _c(r.status)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${r.latitude.toStringAsFixed(2)}, ${r.longitude.toStringAsFixed(2)}',
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text(_label(context, r.status),
                      style: TextStyle(
                          color: _c(r.status),
                          fontWeight: FontWeight.w700,
                          fontSize: 12)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
