import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/sentinela_api.dart';
import '../../domain/entities/env_models.dart';
import '../../l10n/app_localizations.dart';
import '../providers/fire_provider.dart';
import '../providers/location_provider.dart';
import '../widgets/stat_card.dart';

/// Painel analitico: visao agregada dos focos para apoio a decisao.
/// Theme-aware (claro/escuro) e internacionalizado (PT/EN/ES/FR).
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final fire = context.watch<FireProvider>();
    final loc = context.watch<LocationProvider>();
    final hint = Theme.of(context).hintColor;

    final nearby = loc.hasLocation
        ? fire.countWithin(loc.latitude!, loc.longitude!, 100)
        : null;

    return Scaffold(
      appBar: AppBar(title: Text(s.t('panel_title'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.35,
            children: [
              StatCard(
                label: s.t('panel_active'),
                value: '${fire.total}',
                icon: Icons.local_fire_department,
                color: AppTheme.primary,
              ),
              StatCard(
                label: s.t('panel_critical'),
                value: '${fire.criticalCount}',
                icon: Icons.warning_amber_rounded,
                color: FireSeverity.critica.color,
                subtitle:
                    fire.criticalCount > 0 ? s.t('panel_immediate') : null,
              ),
              StatCard(
                label: s.t('panel_frp'),
                value: '${fire.totalFrp.toStringAsFixed(0)} MW',
                icon: Icons.bolt,
                color: AppTheme.secondary,
              ),
              StatCard(
                label: s.t('panel_within'),
                value: nearby != null ? '$nearby' : '--',
                icon: Icons.my_location,
                color: const Color(0xFF42A5F5),
                subtitle: nearby == null
                    ? s.t('panel_no_location')
                    : s.t('panel_from_pos'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _sectionTitle(s.t('panel_severity_dist')),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 20, 16, 12),
              child: SizedBox(height: 200, child: _BarChart(fire: fire)),
            ),
          ),
          const SizedBox(height: 20),
          _sectionTitle(s.t('panel_proportion')),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(height: 200, child: _Pie(fire: fire)),
            ),
          ),
          const SizedBox(height: 20),
          _sectionTitle(s.t('panel_history')),
          const SizedBox(height: 12),
          const _HistoryCard(),
          const SizedBox(height: 16),
          Text(
            AppStrings.dataCredit,
            style: TextStyle(fontSize: 11, color: hint),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String t) => Text(
        t,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      );
}

class _BarChart extends StatelessWidget {
  final FireProvider fire;
  const _BarChart({required this.fire});

  @override
  Widget build(BuildContext context) {
    final hint = Theme.of(context).hintColor;
    final values = FireSeverity.values.map((s) => fire.countBy(s)).toList();
    final maxV =
        (values.isEmpty ? 0 : values.reduce((a, b) => a > b ? a : b)).toDouble();

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: (maxV == 0 ? 1 : maxV) * 1.2,
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: false),
        titlesData: FlTitlesData(
          leftTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= FireSeverity.values.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    FireSeverity.values[i].label,
                    style: TextStyle(fontSize: 10, color: hint),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: [
          for (var i = 0; i < FireSeverity.values.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: values[i].toDouble(),
                  color: FireSeverity.values[i].color,
                  width: 26,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Pie extends StatelessWidget {
  final FireProvider fire;
  const _Pie({required this.fire});

  @override
  Widget build(BuildContext context) {
    final total = fire.total;
    if (total == 0) {
      return Center(
        child: Text(
          S.of(context).t('panel_no_data'),
          style: TextStyle(color: Theme.of(context).hintColor),
        ),
      );
    }
    return Row(
      children: [
        Expanded(
          child: PieChart(
            PieChartData(
              centerSpaceRadius: 36,
              sectionsSpace: 2,
              sections: [
                for (final s in FireSeverity.values)
                  if (fire.countBy(s) > 0)
                    PieChartSectionData(
                      value: fire.countBy(s).toDouble(),
                      color: s.color,
                      radius: 46,
                      title:
                          '${(fire.countBy(s) / total * 100).toStringAsFixed(0)}%',
                      titleStyle: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final s in FireSeverity.values)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: s.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${s.label} (${fire.countBy(s)})',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Historico de focos por dia (NASA FIRMS via backend) com "replay":
/// o slider revela os dias progressivamente, simulando a evolucao da crise.
class _HistoryCard extends StatefulWidget {
  const _HistoryCard();

  @override
  State<_HistoryCard> createState() => _HistoryCardState();
}

class _HistoryCardState extends State<_HistoryCard> {
  late Future<List<TimeseriesPoint>> _future;
  double _day = 7; // quantos dias revelar (1..7)

  @override
  void initState() {
    super.initState();
    _future = context
        .read<SentinelaApi>()
        .timeseries(area: AppConfig.defaultAreaBrazil, days: 7)
        .timeout(
          const Duration(seconds: 8),
          onTimeout: () => <TimeseriesPoint>[],
        );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final hint = theme.hintColor;
    final muted = theme.disabledColor;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<List<TimeseriesPoint>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 120,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final series = snap.data ?? const [];
            if (series.isEmpty) {
              return SizedBox(
                height: 80,
                child: Center(
                  child: Text(
                    s.t('panel_history_unavailable'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: hint, fontSize: 12),
                  ),
                ),
              );
            }
            final maxC = series
                .map((p) => p.count)
                .fold<int>(1, (a, b) => a > b ? a : b);
            final reveal = _day.round().clamp(1, series.length);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 120,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var i = 0; i < series.length; i++)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  '${series[i].count}',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: i < reveal ? hint : muted,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Container(
                                  height: 8 + (series[i].count / maxC) * 80,
                                  decoration: BoxDecoration(
                                    color: i < reveal
                                        ? AppTheme.primary
                                        : theme.dividerColor,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(4),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.history, size: 16, color: hint),
                    const SizedBox(width: 6),
                    Text(
                      '${s.t('panel_revealing')} $reveal ${s.t('panel_of')} ${series.length} ${s.t('panel_days')}',
                      style: TextStyle(fontSize: 12, color: hint),
                    ),
                  ],
                ),
                Slider(
                  value: _day.clamp(1, series.length.toDouble()),
                  min: 1,
                  max: series.length.toDouble(),
                  divisions: series.length > 1 ? series.length - 1 : 1,
                  activeColor: AppTheme.primary,
                  label: '$reveal',
                  onChanged: (v) => setState(() => _day = v),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
