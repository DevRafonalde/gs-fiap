import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/sentinela_api.dart';
import '../../domain/entities/env_models.dart';
import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/fire_provider.dart';
import '../providers/location_provider.dart';
import '../widgets/ui_kit.dart';

/// Tela inicial (Início): resumo acionável do dia — risco, KPIs, proximidade,
/// ações rápidas e eventos recentes. Inspirada em apps como IQAir.
class HomeTab extends StatelessWidget {
  final VoidCallback onOpenMap;
  final VoidCallback onReport;
  const HomeTab({super.key, required this.onOpenMap, required this.onReport});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final fire = context.watch<FireProvider>();
    final loc = context.watch<LocationProvider>();
    final auth = context.watch<AuthProvider>();

    final total = fire.total;
    final crit = fire.criticalCount;
    // Risco heurístico 0..1 a partir da proporção de focos críticos/altos.
    final risk = total == 0
        ? 0.2
        : ((crit * 2 + fire.countBy(FireSeverity.alta)) / total).clamp(0.0, 1.0);
    final riskPct = (0.35 + risk * 0.6).clamp(0.0, 1.0);
    final near = loc.hasLocation
        ? fire.countWithin(loc.latitude!, loc.longitude!, 40)
        : null;

    final greeting = '${s.t('home_greeting')}'
        '${auth.user != null ? ', ${auth.user!.name.split(' ').first}' : ''}';

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => context.read<FireProvider>().load(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              _header(context, greeting),
              const SizedBox(height: 16),
              _riskCard(context, s, riskPct),
              const SizedBox(height: 14),
              _kpis(context, s, fire, near),
              const SizedBox(height: 14),
              if (near != null && near > 0) _proximity(context, s, near),
              SectionTitle(s.t('home_quick'), icon: LucideIcons.zap),
              _quickActions(context, s),
              const SizedBox(height: 18),
              SectionTitle(s.t('home_events'), icon: LucideIcons.globe),
              const _EventsList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, String greeting) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.primary2],
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(LucideIcons.flame, color: Colors.white, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(greeting,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w800)),
              Row(
                children: [
                  const Icon(LucideIcons.mapPin, size: 13, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text('Brasília, DF',
                      style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).hintColor)),
                ],
              ),
            ],
          ),
        ),
        _iconBtn(context, LucideIcons.bell),
      ],
    );
  }

  Widget _iconBtn(BuildContext context, IconData ic) => Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: Theme.of(context).dividerColor,
          ),
        ),
        child: Icon(ic, size: 20),
      );

  Widget _riskCard(BuildContext context, S s, double pct) {
    final color = pct >= 0.75
        ? AppColors.sevCrit
        : pct >= 0.55
            ? AppColors.sevHigh
            : pct >= 0.35
                ? AppColors.sevMod
                : AppColors.safe;
    final label = pct >= 0.75
        ? s.t('risk_very_high')
        : pct >= 0.55
            ? s.t('risk_high')
            : pct >= 0.35
                ? s.t('risk_medium')
                : s.t('risk_low');
    return GlassCard(
      child: Row(
        children: [
          SizedBox(
            width: 92,
            height: 92,
            child: CustomPaint(
              painter: _GaugePainter(pct, color),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedCounter(
                      (pct * 100).round(),
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                    Text(s.t('risk'),
                        style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                            color: Colors.grey)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.t('home_risk_label').toUpperCase(),
                    style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: Colors.grey)),
                const SizedBox(height: 3),
                Text(label,
                    style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: color)),
                const SizedBox(height: 5),
                Text(s.t('home_risk_desc'),
                    style: TextStyle(
                        fontSize: 12,
                        height: 1.45,
                        color: Theme.of(context).hintColor)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kpis(BuildContext context, S s, FireProvider fire, int? near) {
    Widget mini(IconData ic, Color c, num v, String label, {String suffix = ''}) {
      return Expanded(
        child: GlassCard(
          padding: const EdgeInsets.all(13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: c.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(ic, size: 17, color: c),
              ),
              const SizedBox(height: 10),
              AnimatedCounter(v, suffix: suffix),
              Text(label,
                  style: TextStyle(
                      fontSize: 10.5,
                      color: Theme.of(context).hintColor,
                      fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        mini(LucideIcons.flame, AppColors.primary, fire.total, s.t('kpi_hot24')),
        const SizedBox(width: 11),
        mini(LucideIcons.alertTriangle, AppColors.sevCrit, fire.criticalCount,
            s.t('kpi_critical')),
        const SizedBox(width: 11),
        mini(LucideIcons.mapPin, AppColors.accent, near ?? 0, s.t('kpi_within100')),
      ],
    );
  }

  Widget _proximity(BuildContext context, S s, int near) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        borderRadius: BorderRadius.circular(Tokens.rLg),
        onTap: onOpenMap,
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Tokens.rLg),
            gradient: LinearGradient(colors: [
              AppColors.sevCrit.withValues(alpha: 0.18),
              AppColors.sevCrit.withValues(alpha: 0.05),
            ]),
            border: Border.all(color: AppColors.sevCrit.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              const Icon(LucideIcons.alertTriangle, color: AppColors.sevCrit),
              const SizedBox(width: 12),
              Expanded(
                child: Text('$near ${s.t('home_near').replaceAll('{d}', '40')}',
                    style: const TextStyle(
                        fontSize: 13.5, fontWeight: FontWeight.w800)),
              ),
              const Icon(LucideIcons.chevronRight, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quickActions(BuildContext context, S s) {
    Widget act(IconData ic, Color c, String label, VoidCallback onTap) =>
        Expanded(
          child: GlassCard(
            onTap: onTap,
            padding: const EdgeInsets.symmetric(vertical: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(ic, size: 18, color: c),
                const SizedBox(width: 9),
                Text(label,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        );
    return Row(
      children: [
        act(LucideIcons.camera, AppColors.primary, s.t('nav_report'), onReport),
        const SizedBox(width: 11),
        act(LucideIcons.mapPin, AppColors.safe, s.t('home_my_areas'), onOpenMap),
      ],
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double pct;
  final Color color;
  _GaugePainter(this.pct, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 - 5;
    final bg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..color = const Color(0x33808AA0)
      ..strokeCap = StrokeCap.round;
    final fg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..color = color
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(c, r, bg);
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi / 2,
      2 * math.pi * pct,
      false,
      fg,
    );
  }

  @override
  bool shouldRepaint(covariant _GaugePainter old) =>
      old.pct != pct || old.color != color;
}

/// Lista de eventos naturais (NASA EONET) com skeleton enquanto carrega.
class _EventsList extends StatefulWidget {
  const _EventsList();
  @override
  State<_EventsList> createState() => _EventsListState();
}

class _EventsListState extends State<_EventsList> {
  late final Future<List<NaturalEvent>> _future =
      context.read<SentinelaApi>().events(limit: 5);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<NaturalEvent>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Column(
            children: [
              SkeletonBox(height: 56, radius: 16),
              SizedBox(height: 8),
              SkeletonBox(height: 56, radius: 16),
            ],
          );
        }
        final list = snap.data ?? const [];
        if (list.isEmpty) {
          return GlassCard(
            child: Row(
              children: [
                const Icon(LucideIcons.globe, color: Colors.grey),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(S.of(context).t('backend_offline'),
                      style: TextStyle(color: Theme.of(context).hintColor)),
                ),
              ],
            ),
          );
        }
        return Column(
          children: [
            for (final ev in list.take(4))
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: GlassCard(
                  padding: const EdgeInsets.all(13),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(LucideIcons.flame,
                            color: AppColors.primary, size: 19),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(ev.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w700)),
                            if (ev.date != null)
                              Text(ev.date!.substring(0, 10),
                                  style: TextStyle(
                                      fontSize: 11.5,
                                      color: Theme.of(context).hintColor)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
