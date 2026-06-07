import '../../domain/entities/fire_hotspot.dart';
import '../../domain/repositories/fire_repository.dart';
import '../datasources/sentinela_api.dart';

/// Implementacao que obtem focos via backend (/api/fires), que por sua vez
/// faz o proxy da NASA FIRMS (escondendo a MAP_KEY).
///
/// Resiliencia: se o backend estiver indisponivel, delega para um
/// repositorio de fallback (acesso direto / modo demonstracao), garantindo
/// que o app continue util mesmo offline ou sem servidor.
class FireRepositoryApiImpl implements FireRepository {
  final SentinelaApi api;
  final FireRepository fallback;

  FireRepositoryApiImpl({required this.api, required this.fallback});

  String? _lastSource;

  @override
  String? get lastSource => _lastSource;

  @override
  Future<List<FireHotspot>> getHotspots({
    required String area,
    required int dayRange,
  }) async {
    try {
      final hotspots = await api.fires(area: area, dayRange: dayRange);
      _lastSource = api.lastFiresSource;
      return hotspots;
    } catch (_) {
      // Backend fora do ar -> usa fonte de fallback (direto/mock).
      final hotspots =
          await fallback.getHotspots(area: area, dayRange: dayRange);
      _lastSource = fallback.lastSource;
      return hotspots;
    }
  }
}
