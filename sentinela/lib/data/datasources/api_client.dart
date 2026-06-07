import 'dart:convert';

import 'package:http/http.dart' as http;

/// Cliente HTTP fino para o backend Sentinela. Centraliza headers, token
/// JWT e tratamento de erro.
class ApiClient {
  final String baseUrl;
  final http.Client _client;
  String? _token;

  /// Timeout generoso: servidores gratuitos (ex.: Render) hibernam e a 1a
  /// requisicao pode levar ~30 s ("cold start").
  static const Duration _timeout = Duration(seconds: 45);

  ApiClient(this.baseUrl, {http.Client? client})
      : _client = client ?? http.Client();

  void setToken(String? token) => _token = token;
  String? get token => _token;

  Map<String, String> _headers({bool json = true}) => {
        if (json) 'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final q = query?.map((k, v) => MapEntry(k, '$v'));
    return Uri.parse('$baseUrl$path').replace(queryParameters: q);
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    // GET e idempotente: 1 retry tolera o cold start / instabilidade de rede.
    return _withRetry(() async {
      final resp = await _client
          .get(_uri(path, query), headers: _headers())
          .timeout(_timeout);
      return _decode(resp);
    });
  }

  Future<dynamic> postJson(String path, Map<String, dynamic> body) async {
    final resp = await _client
        .post(_uri(path), headers: _headers(), body: jsonEncode(body))
        .timeout(_timeout);
    return _decode(resp);
  }

  /// Para o endpoint OAuth2 de login (application/x-www-form-urlencoded).
  Future<dynamic> postForm(String path, Map<String, String> form) async {
    // Login nao cria recurso -> seguro repetir uma vez no cold start.
    return _withRetry(() async {
      final resp = await _client
          .post(
            _uri(path),
            headers: {
              'Content-Type': 'application/x-www-form-urlencoded',
              if (_token != null) 'Authorization': 'Bearer $_token',
            },
            body: form,
          )
          .timeout(_timeout);
      return _decode(resp);
    });
  }

  Future<dynamic> patchJson(String path, Map<String, dynamic> body) async {
    final resp = await _client
        .patch(_uri(path), headers: _headers(), body: jsonEncode(body))
        .timeout(_timeout);
    return _decode(resp);
  }

  Future<void> delete(String path) async {
    final resp = await _client
        .delete(_uri(path), headers: _headers())
        .timeout(_timeout);
    if (resp.statusCode >= 400) _throw(resp);
  }

  /// Reexecuta uma acao idempotente uma vez em caso de erro transitorio
  /// (timeout, falha de conexao ou 5xx). Erros 4xx (negocio) nao repetem.
  Future<dynamic> _withRetry(
    Future<dynamic> Function() action, {
    int attempts = 2,
  }) async {
    for (var i = 0; ; i++) {
      try {
        return await action();
      } on ApiException catch (e) {
        if (e.statusCode < 500 || i >= attempts - 1) rethrow;
        await Future<void>.delayed(const Duration(seconds: 2));
      } catch (_) {
        if (i >= attempts - 1) rethrow;
        await Future<void>.delayed(const Duration(seconds: 2));
      }
    }
  }

  dynamic _decode(http.Response resp) {
    if (resp.statusCode >= 400) _throw(resp);
    if (resp.body.isEmpty) return null;
    return jsonDecode(utf8.decode(resp.bodyBytes));
  }

  Never _throw(http.Response resp) {
    String detail = 'Erro ${resp.statusCode}';
    try {
      final body = jsonDecode(utf8.decode(resp.bodyBytes));
      if (body is Map && body['detail'] != null) detail = '${body['detail']}';
    } catch (_) {}
    throw ApiException(detail, resp.statusCode);
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  const ApiException(this.message, this.statusCode);
  @override
  String toString() => message;
}
