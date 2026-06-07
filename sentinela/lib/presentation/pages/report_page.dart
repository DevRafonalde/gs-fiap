import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/report.dart';
import '../../l10n/app_localizations.dart';
import '../providers/location_provider.dart';
import '../providers/report_provider.dart';
import '../widgets/ui_kit.dart';

/// Formulário de reporte colaborativo (cidadão), i18n + feedback háptico.
class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  ReportType _type = ReportType.fire;
  final _desc = TextEditingController();

  @override
  void dispose() {
    _desc.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    HapticFeedback.mediumImpact();
    final loc = context.read<LocationProvider>();
    final reports = context.read<ReportProvider>();
    final s = S.of(context);
    final ok = await reports.submit(
      latitude: loc.latitude ?? AppConfig.defaultLat,
      longitude: loc.longitude ?? AppConfig.defaultLng,
      type: _type,
      description: _desc.text.trim().isEmpty ? null : _desc.text.trim(),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? s.t('report_sent') : (reports.error ?? '—'))),
    );
    if (ok) _desc.clear();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final loc = context.watch<LocationProvider>();
    final reports = context.watch<ReportProvider>();

    final types = [
      (ReportType.fire, s.t('type_fire'), LucideIcons.flame),
      (ReportType.smoke, s.t('type_smoke'), LucideIcons.cloud),
      (ReportType.denseSmoke, s.t('type_dense_smoke'), LucideIcons.cloudFog),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(s.t('report_title'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GlassCard(
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Column(
              children: [
                const Icon(LucideIcons.camera,
                    size: 32, color: AppColors.primary),
                const SizedBox(height: 8),
                Text(s.t('report_photo'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Theme.of(context).hintColor)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SectionTitle(s.t('report_type'), icon: LucideIcons.flame),
          Wrap(
            spacing: 8,
            children: [
              for (final t in types)
                ChoiceChip(
                  avatar: Icon(t.$3,
                      size: 16,
                      color: _type == t.$1 ? Colors.white : null),
                  label: Text(t.$2),
                  selected: _type == t.$1,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                      color: _type == t.$1 ? Colors.white : null,
                      fontWeight: FontWeight.w600),
                  onSelected: (_) => setState(() => _type = t.$1),
                ),
            ],
          ),
          const SizedBox(height: 16),
          SectionTitle(s.t('location'), icon: LucideIcons.mapPin),
          GlassCard(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Icon(LucideIcons.locate, color: AppColors.accent),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    loc.hasLocation
                        ? '${loc.latitude!.toStringAsFixed(4)}, ${loc.longitude!.toStringAsFixed(4)}'
                        : '${AppConfig.defaultLat}, ${AppConfig.defaultLng}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                TextButton(
                  onPressed: () => context.read<LocationProvider>().resolve(),
                  child: Text(s.t('gps_active')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionTitle(s.t('description_optional'), icon: LucideIcons.fileText),
          TextField(
            controller: _desc,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: s.t('report_hint'),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: AppColors.accent),
            onPressed: reports.busy ? null : _submit,
            icon: const Icon(LucideIcons.send, size: 18),
            label: Text(s.t('send_report')),
          ),
        ],
      ),
    );
  }
}
