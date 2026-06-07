import 'package:http/http.dart' as http;

import '../../core/config/app_config.dart';
import '../../domain/repositories/fire_repository.dart';

/// Fonte de dados remota: consome a API "Area" (CSV) da NASA FIRMS.
///
/// Formato da URL:
/// {base}/{MAP_KEY}/{SOURCE}/{oeste,sul,leste,norte}/{dias}
class FirmsRemoteDataSource {
  final http.Client _client;
  FirmsRemoteDataSource({http.Client? client})
      : _client = client ?? http.Client();

  Future<String> fetchAreaCsv({
    required String area,
    required int dayRange,
    String source = AppConfig.defaultSource,
  }) async {
    final url = Uri.parse(
      '${AppConfig.firmsBaseUrl}/${AppConfig.mapKey}/$source/$area/$dayRange',
    );

    final http.Response response;
    try {
      response = await _client.get(url).timeout(const Duration(seconds: 20));
    } catch (e) {
      throw FireDataException('Falha de rede ao acessar a NASA FIRMS: $e');
    }

    if (response.statusCode != 200) {
      throw FireDataException(
        'NASA FIRMS retornou status ${response.statusCode}.',
      );
    }

    final body = response.body;
    // A API responde texto puro tambem em caso de erro de chave/parametro.
    if (body.toLowerCase().contains('invalid') ||
        body.toLowerCase().contains('error')) {
      throw FireDataException('Resposta invalida da NASA FIRMS: '
          '${body.substring(0, body.length.clamp(0, 120))}');
    }
    return body;
  }

  void dispose() => _client.close();
}
