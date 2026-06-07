import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/sentinela_api.dart';
import '../../domain/entities/env_models.dart';
import '../../domain/entities/fire_hotspot.dart';
import '../../l10n/app_localizations.dart';
import '../providers/fire_provider.dart';
import '../widgets/ui_kit.dart';
import 'fire_detail_page.dart';

/// Mapa interativo de focos (NASA FIRMS) com camadas de satélite (GIBS),
/// filtros por severidade e marcador pulsante para focos críticos.
class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController _mapController = MapController();
  List<MapLayer> _layers = const [];
  MapLayer? _selectedLayer;
  double _zoom = AppConfig.defaultZoom;

  @override
  void initState() {
    super.initState();
    _loadLayers();
  }

  Future<void> _loadLayers() async {
    try {
      final l = await context.read<SentinelaApi>().layers();
      if (mounted) setState(() => _layers = l);
    } catch (_) {}
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _showLayers() {
    final s = S.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(s.t('satellite_layers'),
                    style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
            RadioGroup<String?>(
              groupValue: _selectedLayer?.id,
              onChanged: (val) {
                setState(() => _selectedLayer =
                    val == null ? null : _layers.firstWhere((l) => l.id == val));
                Navigator.pop(context);
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RadioListTile<String?>(
                    value: null,
                    title: Text(s.t('layer_base_only')),
                  ),
                  for (final l in _layers)
                    RadioListTile<String?>(
                      value: l.id,
                      title: Text(l.name),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openSearch() {
    final s = S.of(context);
    final ctrl = TextEditingController();
    List<({String name, double lat, double lon})> results = const [];
    bool loading = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setSheet) {
          Future<void> doSearch() async {
            if (ctrl.text.trim().length < 2) return;
            setSheet(() => loading = true);
            try {
              final r = await context.read<SentinelaApi>().geocode(ctrl.text.trim());
              setSheet(() {
                results = r;
                loading = false;
              });
            } catch (_) {
              setSheet(() => loading = false);
            }
          }

          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 4,
              bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: ctrl,
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => doSearch(),
                  decoration: InputDecoration(
                    hintText: s.t('map_search'),
                    prefixIcon: const Icon(LucideIcons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(LucideIcons.arrowRight),
                      onPressed: doSearch,
                    ),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                if (loading)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  ),
                ...results.take(6).map(
                      (r) => ListTile(
                        leading: const Icon(LucideIcons.mapPin),
                        title: Text(r.name,
                            maxLines: 2, overflow: TextOverflow.ellipsis),
                        onTap: () {
                          _mapController.move(LatLng(r.lat, r.lon), 9);
                          Navigator.pop(sheetCtx);
                        },
                      ),
                    ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final provider = context.watch<FireProvider>();
    return Scaffold(
      body: Stack(
        children: [
          _buildMap(provider),
          _topBar(context, s, provider),
          if (provider.state == LoadState.loading)
            const IgnorePointer(child: Center(child: CircularProgressIndicator())),
          _legend(context, s),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.small(
            heroTag: 'layers',
            onPressed: _showLayers,
            backgroundColor: Theme.of(context).cardColor,
            foregroundColor:
                _selectedLayer != null ? AppColors.primary : null,
            child: const Icon(LucideIcons.layers),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'refresh',
            onPressed: () => context.read<FireProvider>().load(),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            child: const Icon(LucideIcons.refreshCw),
          ),
        ],
      ),
    );
  }

  Widget _buildMap(FireProvider provider) {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter:
            const LatLng(AppConfig.defaultLat, AppConfig.defaultLng),
        initialZoom: AppConfig.defaultZoom,
        minZoom: 2,
        maxZoom: 16,
        onPositionChanged: (camera, _) {
          // Reagrupa apenas quando muda a faixa de zoom (evita rebuild a
          // cada micro-gesto de pan/zoom).
          if (camera.zoom.round() != _zoom.round()) {
            setState(() => _zoom = camera.zoom);
          }
        },
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.fiap.sentinela',
        ),
        if (_selectedLayer != null)
          Opacity(
            opacity: 0.55,
            child: TileLayer(
              urlTemplate: _selectedLayer!.url,
              userAgentPackageName: 'com.fiap.sentinela',
              maxNativeZoom: _selectedLayer!.maxZoom,
            ),
          ),
        MarkerLayer(
          markers: _buildMarkers(context, provider.filtered),
        ),
      ],
    );
  }

  /// Tamanho da celula de agrupamento (em graus) por faixa de zoom.
  /// 0 = sem agrupamento (marcadores individuais, ja com poucos pontos visiveis).
  double _clusterCellDeg(double zoom) {
    if (zoom >= 9) return 0;
    if (zoom >= 7) return 0.15;
    if (zoom >= 5) return 0.5;
    if (zoom >= 4) return 1.0;
    return 2.0;
  }

  /// Agrupa focos em uma grade para o mapa nao travar com ~1500 pontos
  /// (e para nao animar centenas de marcadores criticos ao mesmo tempo).
  /// Celula com 1 foco -> marcador individual; com varios -> cluster com contagem.
  List<Marker> _buildMarkers(BuildContext context, List<FireHotspot> fires) {
    final cell = _clusterCellDeg(_zoom);
    if (cell <= 0) {
      return [for (final f in fires) _marker(context, f)];
    }
    final groups = <String, List<FireHotspot>>{};
    for (final f in fires) {
      final gx = (f.longitude / cell).floor();
      final gy = (f.latitude / cell).floor();
      (groups['$gx:$gy'] ??= <FireHotspot>[]).add(f);
    }
    final markers = <Marker>[];
    for (final group in groups.values) {
      if (group.length == 1) {
        markers.add(_marker(context, group.first));
      } else {
        markers.add(_clusterMarker(context, group));
      }
    }
    return markers;
  }

  Marker _clusterMarker(BuildContext context, List<FireHotspot> group) {
    var lat = 0.0;
    var lon = 0.0;
    var worst = FireSeverity.baixa;
    for (final f in group) {
      lat += f.latitude;
      lon += f.longitude;
      if (f.severity.index > worst.index) worst = f.severity;
    }
    lat /= group.length;
    lon /= group.length;
    final color = severityColor(context, worst);
    final size = 34.0 + (group.length.clamp(0, 200) / 200) * 22.0;
    return Marker(
      point: LatLng(lat, lon),
      width: size,
      height: size,
      alignment: Alignment.center,
      child: GestureDetector(
        onTap: () {
          final z = (_mapController.camera.zoom + 2).clamp(2.0, 16.0).toDouble();
          _mapController.move(LatLng(lat, lon), z);
        },
        child: Container(
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.9),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 8),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            '${group.length}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  Marker _marker(BuildContext context, FireHotspot f) {
    final color = severityColor(context, f.severity);
    final size = 12.0 + (f.frp.clamp(0, 120) / 120) * 14.0;
    return Marker(
      point: LatLng(f.latitude, f.longitude),
      width: 46,
      height: 46,
      alignment: Alignment.center,
      child: GestureDetector(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => FireDetailPage(hotspot: f)),
        ),
        child: f.severity == FireSeverity.critica
            ? _PulseDot(color: color, size: size)
            : _dot(color, size),
      ),
    );
  }

  Widget _dot(Color color, double size) => Center(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 1.4),
            boxShadow: [
              BoxShadow(color: color.withValues(alpha: 0.7), blurRadius: 8),
            ],
          ),
        ),
      );

  Widget _topBar(BuildContext context, S s, FireProvider provider) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 8,
          left: 12,
          right: 12,
          bottom: 8,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GlassCard(
              onTap: _openSearch,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  const Icon(LucideIcons.search, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(s.t('map_search'),
                        style: TextStyle(
                            color: Theme.of(context).hintColor, fontSize: 13.5)),
                  ),
                  Text('${provider.filtered.length} ${s.t('map_count')}',
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final sev in FireSeverity.values) ...[
                    _filterChip(context, sev, provider),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(BuildContext context, FireSeverity sev, FireProvider p) {
    final on = p.activeSeverities.contains(sev);
    final c = severityColor(context, sev);
    return GestureDetector(
      onTap: () => context.read<FireProvider>().toggleSeverity(sev),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: on ? c.withValues(alpha: 0.18) : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: on ? c : Theme.of(context).dividerColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.flame, size: 13, color: c),
            const SizedBox(width: 6),
            Text(_sevLabel(context, sev),
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: on ? null : Theme.of(context).hintColor)),
          ],
        ),
      ),
    );
  }

  String _sevLabel(BuildContext c, FireSeverity s) => switch (s) {
        FireSeverity.baixa => S.of(c).t('sev_low'),
        FireSeverity.moderada => S.of(c).t('sev_moderate'),
        FireSeverity.alta => S.of(c).t('sev_high'),
        FireSeverity.critica => S.of(c).t('sev_critical'),
      };

  Widget _legend(BuildContext context, S s) {
    return Positioned(
      bottom: 16,
      left: 16,
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(s.t('legend_intensity'),
                style: TextStyle(
                    fontSize: 10.5, color: Theme.of(context).hintColor)),
            const SizedBox(height: 6),
            for (final sev in FireSeverity.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                        color: severityColor(context, sev),
                        shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Text(_sevLabel(context, sev),
                      style: const TextStyle(fontSize: 11)),
                ]),
              ),
          ],
        ),
      ),
    );
  }
}

/// Marcador com anel pulsante (focos críticos).
class _PulseDot extends StatefulWidget {
  final Color color;
  final double size;
  const _PulseDot({required this.color, required this.size});
  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: widget.size * 2.6,
        height: widget.size * 2.6,
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, child) {
            return Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: widget.size + widget.size * 1.6 * _c.value,
                  height: widget.size + widget.size * 1.6 * _c.value,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.color.withValues(alpha: 0.35 * (1 - _c.value)),
                  ),
                ),
                child!,
              ],
            );
          },
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: widget.color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.4),
            ),
          ),
        ),
      ),
    );
  }
}
