/// Configuracao central do aplicativo Sentinela.
///
/// A MAP_KEY da NASA FIRMS e gratuita e pode ser obtida em:
/// https://firms.modaps.eosdis.nasa.gov/api/map_key/
///
/// Em producao, NUNCA versione a chave real. Passe via --dart-define:
///   flutter run --dart-define=FIRMS_MAP_KEY=sua_chave_aqui
///
/// O app funciona mesmo sem chave: cai automaticamente no modo
/// demonstracao (dados simulados) para a banca conseguir avaliar a UI.
class AppConfig {
  AppConfig._();

  /// Chave lida em tempo de compilacao. Se vazia, usa [demoMapKey].
  static const String _envMapKey = String.fromEnvironment('FIRMS_MAP_KEY');

  /// Chave de demonstracao (placeholder). Substitua pela sua chave real
  /// ou prefira o --dart-define acima.
  static const String demoMapKey = 'DEMO_KEY';

  /// Retorna a chave efetiva.
  static String get mapKey => _envMapKey.isNotEmpty ? _envMapKey : demoMapKey;

  /// Indica se estamos sem chave real -> liga o modo demonstracao.
  static bool get isDemoMode => mapKey == demoMapKey;

  /// Base do backend Sentinela (FastAPI).
  ///
  /// Passe via --dart-define=API_BASE_URL=... ao rodar.
  /// Padroes uteis:
  ///   - Web/Desktop:        http://localhost:8000
  ///   - Emulador Android:   http://10.0.2.2:8000
  static const String _envApiBase = String.fromEnvironment('API_BASE_URL');
  static String get apiBaseUrl =>
      _envApiBase.isNotEmpty ? _envApiBase : 'http://localhost:8000';

  /// Base da API "Area" da NASA FIRMS (download em CSV) - acesso direto
  /// opcional (o caminho recomendado e via backend, que esconde a MAP_KEY).
  static const String firmsBaseUrl =
      'https://firms.modaps.eosdis.nasa.gov/api/area/csv';

  /// Fonte de dados padrao: VIIRS Suomi-NPP Near Real-Time.
  /// Boa resolucao (375 m) e cobertura global.
  static const String defaultSource = 'VIIRS_SNPP_NRT';

  /// Janela de consulta padrao em dias (1 a 10). Usamos 2 porque a fonte
  /// NRT da API oficial pode ainda nao ter ingerido o dia corrente.
  static const int defaultDayRange = 2;

  /// Bounding box padrao: Brasil (oeste, sul, leste, norte).
  static const String defaultAreaBrazil = '-74,-34,-34,6';

  /// Centro aproximado do Brasil para o mapa inicial.
  static const double defaultLat = -14.2350;
  static const double defaultLng = -51.9253;
  static const double defaultZoom = 4.2;
}
