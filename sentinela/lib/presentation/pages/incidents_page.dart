import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/incident.dart';
import '../../l10n/app_localizations.dart';
import '../providers/incident_provider.dart';
import '../providers/report_provider.dart';
import '../widgets/ui_kit.dart';

class IncidentsPage extends StatefulWidget {
  const IncidentsPage({super.key});

  @override
  State<IncidentsPage> createState() => _IncidentsPageState();
}

class _IncidentsPageState extends State<IncidentsPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<IncidentProvider>().load();
      context.read<ReportProvider>().loadPending();
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Color _statusColor(IncidentStatus s) => switch (s) {
        IncidentStatus.analysis => AppColors.accent,
        IncidentStatus.field => AppColors.primary,
        IncidentStatus.controlled => AppColors.safe,
      };

  String _statusLabel(BuildContext c, IncidentStatus s) => switch (s) {
        IncidentStatus.analysis => S.of(c).t('status_analysis'),
        IncidentStatus.field => S.of(c).t('status_field'),
        IncidentStatus.controlled => S.of(c).t('status_controlled'),
      };

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('incidents_title')),
        bottom: TabBar(controller: _tabs, tabs: [
          Tab(text: s.t('tab_dispatch')),
          Tab(text: s.t('tab_moderation')),
        ]),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [_dispatch(context, s), _moderation(context, s)],
      ),
    );
  }

  Widget _dispatch(BuildContext context, S s) {
    final prov = context.watch<IncidentProvider>();
    if (prov.busy && prov.items.isEmpty) return const SkeletonList();
    if (prov.items.isEmpty) {
      return Center(
        child: Text(s.t('no_incidents'),
            style: TextStyle(color: Theme.of(context).hintColor)),
      );
    }
    return RefreshIndicator(
      onRefresh: () => context.read<IncidentProvider>().load(),
      child: ListView.separated(
        padding: const EdgeInsets.all(14),
        itemCount: prov.items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 9),
        itemBuilder: (_, i) {
          final inc = prov.items[i];
          final c = _statusColor(inc.status);
          return GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(
                    child: Text(inc.title,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 13.5)),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: c.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(_statusLabel(context, inc.status),
                        style: TextStyle(
                            fontSize: 10.5,
                            color: c,
                            fontWeight: FontWeight.w700)),
                  ),
                ]),
                const SizedBox(height: 6),
                Text('FRP ${inc.frp.toStringAsFixed(0)} MW · ${inc.latitude.toStringAsFixed(2)}, ${inc.longitude.toStringAsFixed(2)}',
                    style: TextStyle(
                        fontSize: 12, color: Theme.of(context).hintColor)),
                if (inc.status != IncidentStatus.controlled) ...[
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        context.read<IncidentProvider>().advance(
                              inc,
                              inc.status == IncidentStatus.analysis
                                  ? IncidentStatus.field
                                  : IncidentStatus.controlled,
                            );
                      },
                      icon: Icon(
                          inc.status == IncidentStatus.analysis
                              ? LucideIcons.truck
                              : LucideIcons.checkCircle,
                          size: 16),
                      label: Text(inc.status == IncidentStatus.analysis
                          ? s.t('dispatch_team')
                          : s.t('mark_controlled')),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _moderation(BuildContext context, S s) {
    final prov = context.watch<ReportProvider>();
    if (prov.busy && prov.items.isEmpty) return const SkeletonList();
    if (prov.items.isEmpty) {
      return Center(
        child: Text(s.t('no_pending_reports'),
            style: TextStyle(color: Theme.of(context).hintColor)),
      );
    }
    return RefreshIndicator(
      onRefresh: () => context.read<ReportProvider>().loadPending(),
      child: ListView.separated(
        padding: const EdgeInsets.all(14),
        itemCount: prov.items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 9),
        itemBuilder: (_, i) {
          final r = prov.items[i];
          return Dismissible(
            key: ValueKey(r.id),
            background: _swipeBg(Alignment.centerLeft, LucideIcons.check,
                AppColors.safe, s.t('validate')),
            secondaryBackground: _swipeBg(Alignment.centerRight, LucideIcons.x,
                AppColors.sevCrit, s.t('reject')),
            onDismissed: (dir) {
              final approve = dir == DismissDirection.startToEnd;
              HapticFeedback.mediumImpact();
              context.read<ReportProvider>().moderate(r.id, approve: approve);
              showUndoSnack(
                context,
                message: approve ? s.t('validate') : s.t('reject'),
                undoLabel: s.t('undo'),
                onUndo: () => context.read<ReportProvider>().loadPending(),
              );
            },
            child: GlassCard(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                const Icon(LucideIcons.camera, color: AppColors.accent),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${r.type.name} · ${r.latitude.toStringAsFixed(2)}, ${r.longitude.toStringAsFixed(2)}',
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w700)),
                      if (r.description != null)
                        Text(r.description!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 11.5,
                                color: Theme.of(context).hintColor)),
                    ],
                  ),
                ),
                Icon(LucideIcons.arrowLeftRight,
                    size: 16, color: Theme.of(context).hintColor),
              ]),
            ),
          );
        },
      ),
    );
  }

  Widget _swipeBg(Alignment a, IconData ic, Color c, String label) => Container(
        alignment: a,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(
          color: c.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(Tokens.rLg),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(ic, color: c),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(color: c, fontWeight: FontWeight.w700)),
        ]),
      );
}
