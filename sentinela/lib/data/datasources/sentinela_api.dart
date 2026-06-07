import '../../domain/entities/app_user.dart';
import '../../domain/entities/env_models.dart';
import '../../domain/entities/fire_hotspot.dart';
import '../../domain/entities/incident.dart';
import '../../domain/entities/report.dart';
import '../models/fire_hotspot_model.dart';
import 'api_client.dart';

/// Fachada tipada sobre o backend Sentinela.
class SentinelaApi {
  final ApiClient client;
  SentinelaApi(this.client);

  /// Origem reportada pelo backend na ultima chamada a [fires]:
  /// `firms_api` | `realtime_public` | `simulated`.
  String? lastFiresSource;

  // ---- Auth ----
  Future<(String token, AppUser user)> login(String email, String pass) async {
    final data = await client.postForm('/api/auth/login', {
      'username': email,
      'password': pass,
    });
    final token = data['access_token'] as String;
    client.setToken(token);
    return (token, AppUser.fromJson(data['user'] as Map<String, dynamic>));
  }

  /// Cadastro publico: cria sempre um cidadao (o backend ignora qualquer
  /// papel enviado pelo cliente). Contas de Defesa Civil sao provisionadas.
  Future<(String token, AppUser user)> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final data = await client.postJson('/api/auth/register', {
      'name': name,
      'email': email,
      'password': password,
    });
    final token = data['access_token'] as String;
    client.setToken(token);
    return (token, AppUser.fromJson(data['user'] as Map<String, dynamic>));
  }

  Future<AppUser> me() async {
    final data = await client.get('/api/auth/me');
    return AppUser.fromJson(data as Map<String, dynamic>);
  }

  // ---- Reports ----
  Future<Report> createReport({
    required double latitude,
    required double longitude,
    required ReportType type,
    String? description,
  }) async {
    final data = await client.postJson('/api/reports', {
      'latitude': latitude,
      'longitude': longitude,
      'type': reportTypeToApi(type),
      'description': description,
    });
    return Report.fromJson(data as Map<String, dynamic>);
  }

  Future<List<Report>> listReports({String? status}) async {
    final data = await client.get(
      '/api/reports',
      query: status != null ? {'status': status} : null,
    );
    return (data as List).map((e) => Report.fromJson(e)).toList();
  }

  Future<List<Report>> myReports() async {
    final data = await client.get('/api/reports/mine');
    return (data as List).map((e) => Report.fromJson(e)).toList();
  }

  Future<Report> moderateReport(int id, {required bool approve}) async {
    final data = await client.postJson('/api/reports/$id/moderate', {
      'status': approve ? 'validated' : 'rejected',
    });
    return Report.fromJson(data as Map<String, dynamic>);
  }

  // ---- Incidents ----
  Future<List<Incident>> listIncidents({String? status}) async {
    final data = await client.get(
      '/api/incidents',
      query: status != null ? {'status': status} : null,
    );
    return (data as List).map((e) => Incident.fromJson(e)).toList();
  }

  Future<Incident> updateIncidentStatus(int id, IncidentStatus status) async {
    final data = await client.patchJson('/api/incidents/$id/status', {
      'status': incidentStatusToApi(status),
    });
    return Incident.fromJson(data as Map<String, dynamic>);
  }

  // ---- Fires (proxy FIRMS no backend) ----
  Future<List<FireHotspot>> fires({
    required String area,
    required int dayRange,
  }) async {
    final data = await client.get('/api/fires', query: {
      'area': area,
      'day_range': dayRange,
    }) as Map<String, dynamic>;
    lastFiresSource = data['source'] as String?;
    final list = data['hotspots'] as List<dynamic>;
    return FireHotspotModel.fromBackendList(list);
  }

  // ---- Stats ----
  Future<Map<String, dynamic>> stats() async {
    final data = await client.get('/api/stats');
    return data as Map<String, dynamic>;
  }

  // ---- Camadas de satelite (NASA GIBS) ----
  Future<List<MapLayer>> layers() async {
    final data = await client.get('/api/layers');
    final list = (data as Map<String, dynamic>)['layers'] as List<dynamic>;
    return list.map((e) => MapLayer.fromJson(e as Map<String, dynamic>)).toList();
  }

  // ---- Serie temporal (historico / replay) ----
  Future<List<TimeseriesPoint>> timeseries({
    required String area,
    int days = 7,
  }) async {
    final data = await client.get('/api/fires/timeseries', query: {
      'area': area,
      'day_range': days,
    });
    final list = (data as Map<String, dynamic>)['series'] as List<dynamic>;
    return list
        .map((e) => TimeseriesPoint.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ---- Qualidade do ar (Open-Meteo) ----
  Future<AirQuality> airQuality(double lat, double lon) async {
    final data = await client.get('/api/air-quality', query: {
      'lat': lat,
      'lon': lon,
    });
    return AirQuality.fromJson(data as Map<String, dynamic>);
  }

  // ---- Eventos naturais (NASA EONET) ----
  Future<List<NaturalEvent>> events({
    String category = 'wildfires',
    int limit = 30,
  }) async {
    final data = await client.get('/api/events', query: {
      'category': category,
      'limit': limit,
    });
    final list = (data as Map<String, dynamic>)['events'] as List<dynamic>;
    return list
        .map((e) => NaturalEvent.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ---- Geocoding (OpenStreetMap/Nominatim) ----
  Future<List<({String name, double lat, double lon})>> geocode(
    String query,
  ) async {
    final data = await client.get('/api/geo/search', query: {'q': query});
    final list = (data as Map<String, dynamic>)['results'] as List<dynamic>;
    return [
      for (final e in list)
        (
          name: '${(e as Map<String, dynamic>)['name']}',
          lat: (e['latitude'] as num).toDouble(),
          lon: (e['longitude'] as num).toDouble(),
        ),
    ];
  }

  // ---- Abrigos/hospitais/bombeiros (OpenStreetMap/Overpass) ----
  Future<List<Facility>> facilities(
    double lat,
    double lon, {
    int radiusM = 15000,
  }) async {
    final data = await client.get('/api/geo/facilities', query: {
      'lat': lat,
      'lon': lon,
      'radius_m': radiusM,
    });
    final list = (data as Map<String, dynamic>)['facilities'] as List<dynamic>;
    return list
        .map((e) => Facility.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
