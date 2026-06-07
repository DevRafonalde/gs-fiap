import '../../core/config/app_config.dart';
import '../../domain/entities/fire_hotspot.dart';
import '../../domain/repositories/fire_repository.dart';
import '../datasources/firms_remote_datasource.dart';
import '../mock/mock_fires.dart';
import '../models/fire_hotspot_model.dart';

/// Implementacao do [FireRepository].
///
/// Estrategia de resiliencia:
/// 1. Sem MAP_KEY real -> retorna dados simulados (modo demonstracao).
/// 2. Com MAP_KEY -> consome a API real; se falhar, propaga a excecao
///    para a camada de apresentacao tratar (com opcao de fallback no app).
class FireRepositoryImpl implements FireRepository {
  final FirmsRemoteDataSource remote;
  FireRepositoryImpl({required this.remote});

  String? _lastSource;

  @override
  String? get lastSource => _lastSource;

  @override
  Future<List<FireHotspot>> getHotspots({
    required String area,
    required int dayRange,
  }) async {
    if (AppConfig.isDemoMode) {
      // Pequena latencia simulada para a UI exibir o estado de loading.
      await Future.delayed(const Duration(milliseconds: 700));
      _lastSource = 'simulated';
      return MockFires.generate();
    }

    final csv = await remote.fetchAreaCsv(area: area, dayRange: dayRange);
    final hotspots = FireHotspotModel.parseCsv(csv);
    _lastSource = 'realtime_public';
    return hotspots;
  }
}
