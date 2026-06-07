import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/sentinela_api.dart';
import '../../domain/entities/env_models.dart';
import '../../domain/entities/fire_hotspot.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/ui_kit.dart';

class FireDetailPage extends StatelessWidget {
  final FireHotspot hotspot;
  const FireDetailPage({super.key, required this.hotspot});

  String _sevLabel(BuildContext c) => switch (hotspot.severity) {
        FireSeverity.baixa => S.of(c).t('sev_low'),
        FireSeverity.moderada => S.of(c).t('sev_moderate'),
        FireSeverity.alta => S.of(c).t('sev_high'),
        FireSeverity.critica => S.of(c).t('sev_critical'),
      };

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final color = severityColor(context, hotspot.severity);
    final fmt = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(title: Text('${s.t('detail_severity')}: ${_sevLabel(context)}')),
      body: ListView(
        children: [
          SizedBox(
            height: 200,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: LatLng(hotspot.latitude, hotspot.longitude),
                initialZoom: 9,
                interactionOptions:
                    const InteractionOptions(flags: InteractiveFlag.none),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.fiap.sentinela',
                ),
                MarkerLayer(markers: [
                  Marker(
                    point: LatLng(hotspot.latitude, hotspot.longitude),
                    width: 44,
                    height: 44,
                    child: Icon(LucideIcons.mapPin, color: color, size: 40),
                  ),
                ]),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: color),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(LucideIcons.flame, color: color, size: 18),
                    const SizedBox(width: 8),
                    Text('${s.t('detail_severity')} ${_sevLabel(context)}',
                        style: TextStyle(
                            color: color, fontWeight: FontWeight.w700)),
                  ]),
                ),
                const SizedBox(height: 16),
                _row(context, LucideIcons.flame, s.t('detail_frp'),
                    '${hotspot.frp.toStringAsFixed(1)} MW'),
                _row(context, LucideIcons.gauge, s.t('detail_confidence'),
                    '${(hotspot.confidence * 100).toStringAsFixed(0)}%'),
                _row(context, LucideIcons.wind, s.t('detail_spread'),
                    'NE 18 km/h · 6h ≈ 3,2 km'),
                _row(context, LucideIcons.users, s.t('detail_communities'),
                    '3'),
                _row(context, LucideIcons.mapPin, s.t('detail_coords'),
                    '${hotspot.latitude.toStringAsFixed(4)}, ${hotspot.longitude.toStringAsFixed(4)}'),
                _row(context, LucideIcons.clock, 'UTC',
                    fmt.format(hotspot.acquiredAt.toLocal())),
                const SizedBox(height: 16),
                _AirQualityCard(lat: hotspot.latitude, lon: hotspot.longitude),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => _openRoute(context),
                  icon: const Icon(LucideIcons.navigation, size: 18),
                  label: Text(s.t('open_route')),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.safe,
                    side: const BorderSide(color: AppColors.safe),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () => _reportDialog(context, s),
                  icon: const Icon(LucideIcons.megaphone, size: 18),
                  label: Text(s.t('report_to_civil_defense')),
                ),
                const SizedBox(height: 14),
                Text(AppStrings.dataCredit,
                    style: TextStyle(
                        fontSize: 11, color: Theme.of(context).hintColor)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext c, IconData ic, String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(children: [
          Icon(ic, size: 17, color: Theme.of(c).hintColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(k,
                style: TextStyle(
                    color: Theme.of(c).hintColor, fontSize: 13.5)),
          ),
          Text(v,
              style: const TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 13.5)),
        ]),
      );

  Future<void> _openRoute(BuildContext context) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${hotspot.latitude},${hotspot.longitude}',
    );
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
        context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('—')),
      );
    }
  }

  void _reportDialog(BuildContext context, S s) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(s.t('report_to_civil_defense')),
        content: Text(
            '${hotspot.latitude.toStringAsFixed(3)}, ${hotspot.longitude.toStringAsFixed(3)}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class _AirQualityCard extends StatefulWidget {
  final double lat;
  final double lon;
  const _AirQualityCard({required this.lat, required this.lon});
  @override
  State<_AirQualityCard> createState() => _AirQualityCardState();
}

class _AirQualityCardState extends State<_AirQualityCard> {
  late final Future<AirQuality> _future =
      context.read<SentinelaApi>().airQuality(widget.lat, widget.lon);

  Color _c(double aqi) {
    if (aqi <= 50) return AppColors.safe;
    if (aqi <= 100) return AppColors.sevLow;
    if (aqi <= 150) return AppColors.sevMod;
    if (aqi <= 200) return AppColors.sevHigh;
    return AppColors.sevCrit;
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return FutureBuilder<AirQuality>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const SkeletonBox(height: 56, radius: 16);
        }
        if (!snap.hasData) {
          return GlassCard(
            child: Row(children: [
              const Icon(LucideIcons.wind, color: Colors.grey),
              const SizedBox(width: 12),
              Expanded(child: Text(s.t('backend_offline'))),
            ]),
          );
        }
        final aq = snap.data!;
        final c = _c(aq.aqi);
        return GlassCard(
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: c.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(LucideIcons.wind, color: c),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${s.t('detail_air')}: ${aq.categoryLabel}',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(
                    'AQI ${aq.aqi.toStringAsFixed(0)}'
                    '${aq.pm25 != null ? ' · PM2.5 ${aq.pm25!.toStringAsFixed(0)}' : ''}',
                    style: TextStyle(
                        fontSize: 12.5, color: Theme.of(context).hintColor),
                  ),
                ],
              ),
            ),
          ]),
        );
      },
    );
  }
}
