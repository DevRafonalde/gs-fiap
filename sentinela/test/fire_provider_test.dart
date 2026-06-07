import 'package:flutter_test/flutter_test.dart';
import 'package:sentinela/core/constants/app_constants.dart';
import 'package:sentinela/domain/entities/fire_hotspot.dart';
import 'package:sentinela/domain/repositories/fire_repository.dart';
import 'package:sentinela/presentation/providers/fire_provider.dart';

/// Repositorio falso para isolar o provider da rede/backend.
class _FakeRepo implements FireRepository {
  _FakeRepo(this._data, {String? source}) : _src = source;
  final List<FireHotspot> _data;
  final String? _src;

  @override
  String? get lastSource => _src;

  @override
  Future<List<FireHotspot>> getHotspots({
    required String area,
    required int dayRange,
  }) async =>
      _data;
}

FireHotspot _hs(double lat, double lon, double frp, [String conf = 'n']) =>
    FireHotspot(
      latitude: lat,
      longitude: lon,
      brightness: 320,
      frp: frp,
      confidenceRaw: conf,
      acquiredAt: DateTime.utc(2026, 1, 1),
      satellite: 'N',
      dayNight: 'D',
    );

void main() {
  test('estatisticas, filtro de severidade e fonte real', () async {
    final provider = FireProvider(
      repository: _FakeRepo(
        [
          _hs(-15, -47, 120, 'h'), // critica
          _hs(-16, -48, 40, 'n'), // alta
          _hs(-17, -49, 5, 'l'), // baixa
        ],
        source: 'firms_api',
      ),
    );

    await provider.load();

    expect(provider.state, LoadState.success);
    expect(provider.total, 3);
    expect(provider.criticalCount, 1);
    expect(provider.countBy(FireSeverity.alta), 1);
    expect(provider.totalFrp, closeTo(165, 1e-6));
    expect(provider.isDemoMode, isFalse); // firms_api = dado real

    provider.toggleSeverity(FireSeverity.critica);
    expect(provider.filtered.length, 2);
    expect(
      provider.filtered.any((f) => f.severity == FireSeverity.critica),
      isFalse,
    );
  });

  test('isDemoMode reflete source=simulated', () async {
    final provider = FireProvider(
      repository: _FakeRepo([_hs(-15, -47, 10)], source: 'simulated'),
    );
    await provider.load();
    expect(provider.isDemoMode, isTrue);
  });

  test('nearestTo e countWithin usam distancia geografica', () async {
    final provider = FireProvider(
      repository: _FakeRepo(
        [_hs(-15.0, -47.0, 50), _hs(-15.1, -47.0, 20)],
        source: 'firms_api',
      ),
    );
    await provider.load();

    final near = provider.nearestTo(-15.0, -47.0);
    expect(near, isNotNull);
    expect(near!.km, closeTo(0, 1.0));
    expect(provider.countWithin(-15.0, -47.0, 50), greaterThanOrEqualTo(1));
  });
}
