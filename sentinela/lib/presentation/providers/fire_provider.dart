import 'package:flutter/foundation.dart';

import '../../core/config/app_config.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/fire_utils.dart';
import '../../domain/entities/fire_hotspot.dart';
import '../../domain/repositories/fire_repository.dart';

enum LoadState { idle, loading, success, error }

/// Estado central dos focos de calor. Orquestra busca, filtros e estatisticas.
class FireProvider extends ChangeNotifier {
  final FireRepository repository;
  FireProvider({required this.repository});

  LoadState _state = LoadState.idle;
  LoadState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<FireHotspot> _all = [];
  List<FireHotspot> get all => List.unmodifiable(_all);

  // ---- Filtros ----
  final Set<FireSeverity> _activeSeverities = {...FireSeverity.values};
  Set<FireSeverity> get activeSeverities => _activeSeverities;

  int _dayRange = AppConfig.defaultDayRange;
  int get dayRange => _dayRange;

  String _area = AppConfig.defaultAreaBrazil;
  String get area => _area;

  /// Origem real dos dados, reportada pelo backend/repositorio:
  /// `firms_api` | `realtime_public` | `simulated` (ou null antes da 1a carga).
  String? _source;
  String? get source => _source;

  /// So e "demonstracao" quando os dados sao simulados. `realtime_public`
  /// (CSV publico da NASA) continua sendo dado REAL.
  bool get isDemoMode => _source == 'simulated';

  /// Focos apos aplicar o filtro de severidade.
  List<FireHotspot> get filtered =>
      _all.where((f) => _activeSeverities.contains(f.severity)).toList();

  /// Carrega/atualiza os focos a partir do repositorio.
  Future<void> load() async {
    _state = LoadState.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      final data = await repository.getHotspots(area: _area, dayRange: _dayRange);
      // Ordena por intensidade (FRP) decrescente.
      data.sort((a, b) => b.frp.compareTo(a.frp));
      _all = data;
      _source = repository.lastSource;
      _state = LoadState.success;
    } on FireDataException catch (e) {
      _errorMessage = e.message;
      _state = LoadState.error;
    } catch (e) {
      _errorMessage = 'Erro inesperado: $e';
      _state = LoadState.error;
    }
    notifyListeners();
  }

  void toggleSeverity(FireSeverity s) {
    if (_activeSeverities.contains(s)) {
      _activeSeverities.remove(s);
    } else {
      _activeSeverities.add(s);
    }
    notifyListeners();
  }

  void setDayRange(int days) {
    // Backend aceita 1..10 dias; mantemos o mesmo limite aqui.
    _dayRange = days.clamp(1, 10);
    notifyListeners();
    load();
  }

  void setArea(String area) {
    _area = area;
    notifyListeners();
    load();
  }

  // ---- Estatisticas para o dashboard ----
  int get total => _all.length;

  int countBy(FireSeverity s) => _all.where((f) => f.severity == s).length;

  double get totalFrp =>
      _all.fold(0.0, (sum, f) => sum + f.frp);

  int get criticalCount => countBy(FireSeverity.critica);

  /// Foco mais proximo de uma coordenada (para alertas de proximidade).
  ({FireHotspot hotspot, double km})? nearestTo(double lat, double lon) {
    if (_all.isEmpty) return null;
    FireHotspot? best;
    double bestKm = double.infinity;
    for (final f in _all) {
      final d = FireUtils.haversineKm(lat, lon, f.latitude, f.longitude);
      if (d < bestKm) {
        bestKm = d;
        best = f;
      }
    }
    if (best == null) return null;
    return (hotspot: best, km: bestKm);
  }

  /// Quantidade de focos dentro de [radiusKm] de um ponto.
  int countWithin(double lat, double lon, double radiusKm) {
    return _all
        .where((f) =>
            FireUtils.haversineKm(lat, lon, f.latitude, f.longitude) <=
            radiusKm)
        .length;
  }
}
