import '../entities/fire_hotspot.dart';

/// Contrato de acesso a focos de calor. A camada de apresentacao depende
/// desta abstracao, nao da implementacao concreta (inversao de dependencia).
abstract class FireRepository {
  /// Busca focos de calor em uma area (bounding box "oeste,sul,leste,norte")
  /// para uma janela de [dayRange] dias.
  ///
  /// Lanca [FireDataException] em caso de falha de rede ou parsing.
  Future<List<FireHotspot>> getHotspots({
    required String area,
    required int dayRange,
  });

  /// Origem dos dados do ultimo [getHotspots]:
  /// `firms_api` / `realtime_public` (dados reais) ou `simulated` (demo).
  /// `null` antes da primeira carga.
  String? get lastSource;
}

/// Excecao de dominio para falhas de obtencao de dados.
class FireDataException implements Exception {
  final String message;
  const FireDataException(this.message);
  @override
  String toString() => 'FireDataException: $message';
}
