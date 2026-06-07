import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/fire_utils.dart';
import '../../data/datasources/sentinela_api.dart';
import '../../domain/entities/env_models.dart';
import '../../domain/entities/fire_hotspot.dart';
import '../../l10n/app_localizations.dart';
import '../providers/fire_provider.dart';
import '../providers/location_provider.dart';
import '../widgets/ui_kit.dart';
import 'fire_detail_page.dart';

class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(s.t('alerts_title')),
          actions: [
            IconButton(
              icon: const Icon(LucideIcons.refreshCw),
              onPressed: () => context.read<FireProvider>().load(),
            ),
          ],
          bottom: TabBar(tabs: [
            Tab(text: s.t('alerts_tab_active')),
            Tab(text: s.t('alerts_tab_evac')),
          ]),
        ),
        body: const TabBarView(children: [_FiresTab(), _EvacTab()]),
      ),
    );
  }
}

class _FiresTab extends StatelessWidget {
  const _FiresTab();
  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final fire = context.watch<FireProvider>();
    final loc = context.watch<LocationProvider>();
    if (fire.state == LoadState.loading && fire.all.isEmpty) {
      return const SkeletonList();
    }
    final items = fire.filtered;
    return RefreshIndicator(
      onRefresh: () => context.read<FireProvider>().load(),
      child: items.isEmpty
          ? ListView(children: [
              const SizedBox(height: 120),
              Center(
                child: Text(s.t('alerts_empty'),
                    style: TextStyle(color: Theme.of(context).hintColor)),
              ),
            ])
          : ListView.separated(
              padding: const EdgeInsets.all(14),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 9),
              itemBuilder: (_, i) {
                final f = items[i];
                double? km;
                if (loc.hasLocation) {
                  km = FireUtils.haversineKm(
                      loc.latitude!, loc.longitude!, f.latitude, f.longitude);
                }
                return _FireRow(hotspot: f, km: km);
              },
            ),
    );
  }
}

class _FireRow extends StatelessWidget {
  final FireHotspot hotspot;
  final double? km;
  const _FireRow({required this.hotspot, this.km});

  String _label(BuildContext c) => switch (hotspot.severity) {
        FireSeverity.baixa => S.of(c).t('sev_low'),
        FireSeverity.moderada => S.of(c).t('sev_moderate'),
        FireSeverity.alta => S.of(c).t('sev_high'),
        FireSeverity.critica => S.of(c).t('sev_critical'),
      };

  @override
  Widget build(BuildContext context) {
    final color = severityColor(context, hotspot.severity);
    final fmt = DateFormat('dd/MM HH:mm');
    return GlassCard(
      padding: const EdgeInsets.all(12),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => FireDetailPage(hotspot: hotspot)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(LucideIcons.flame, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${_label(context)} · FRP ${hotspot.frp.toStringAsFixed(1)} MW',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13.5)),
                const SizedBox(height: 2),
                Text(
                  '${hotspot.latitude.toStringAsFixed(3)}, ${hotspot.longitude.toStringAsFixed(3)} · ${fmt.format(hotspot.acquiredAt.toLocal())}',
                  style: TextStyle(
                      fontSize: 11.5, color: Theme.of(context).hintColor),
                ),
                if (km != null)
                  Text('${km!.toStringAsFixed(0)} ${S.of(context).t('km_from_you')}',
                      style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: km! < 50 ? AppColors.primary : Theme.of(context).hintColor)),
              ],
            ),
          ),
          const Icon(LucideIcons.chevronRight, color: Colors.grey),
        ],
      ),
    );
  }
}

class _EvacTab extends StatefulWidget {
  const _EvacTab();
  @override
  State<_EvacTab> createState() => _EvacTabState();
}

class _EvacTabState extends State<_EvacTab> {
  Future<List<Facility>>? _facilities;
  Future<List<NaturalEvent>>? _events;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    final api = context.read<SentinelaApi>();
    final loc = context.read<LocationProvider>();
    setState(() {
      _facilities = api.facilities(
          loc.latitude ?? AppConfig.defaultLat,
          loc.longitude ?? AppConfig.defaultLng);
      _events = api.events();
    });
  }

  IconData _icon(String t) => switch (t) {
        'hospital' => LucideIcons.cross,
        'bombeiros' => LucideIcons.truck,
        _ => LucideIcons.home,
      };

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return RefreshIndicator(
      onRefresh: () async => _load(),
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          SectionTitle(s.t('shelters_nearby'), icon: LucideIcons.lifeBuoy),
          FutureBuilder<List<Facility>>(
            future: _facilities,
            builder: (_, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const SkeletonBox(height: 54, radius: 16);
              }
              final list = snap.data ?? const [];
              if (list.isEmpty) return _offline(context, s);
              return Column(children: [
                for (final f in list.take(12))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GlassCard(
                      padding: const EdgeInsets.all(12),
                      child: Row(children: [
                        Icon(_icon(f.type), color: AppColors.safe),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(f.name,
                                  style: const TextStyle(
                                      fontSize: 13, fontWeight: FontWeight.w600)),
                              Text(f.type,
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: Theme.of(context).hintColor)),
                            ],
                          ),
                        ),
                      ]),
                    ),
                  ),
              ]);
            },
          ),
          const SizedBox(height: 10),
          SectionTitle(s.t('global_events'), icon: LucideIcons.globe),
          FutureBuilder<List<NaturalEvent>>(
            future: _events,
            builder: (_, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const SkeletonBox(height: 54, radius: 16);
              }
              final list = snap.data ?? const [];
              if (list.isEmpty) return _offline(context, s);
              return Column(children: [
                for (final ev in list.take(20))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GlassCard(
                      padding: const EdgeInsets.all(12),
                      child: Row(children: [
                        const Icon(LucideIcons.flame, color: AppColors.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(ev.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 12.5, fontWeight: FontWeight.w600)),
                        ),
                      ]),
                    ),
                  ),
              ]);
            },
          ),
        ],
      ),
    );
  }

  Widget _offline(BuildContext context, S s) => GlassCard(
        child: Row(children: [
          const Icon(LucideIcons.cloudOff, color: Colors.grey),
          const SizedBox(width: 12),
          Expanded(child: Text(s.t('backend_offline'))),
        ]),
      );
}
