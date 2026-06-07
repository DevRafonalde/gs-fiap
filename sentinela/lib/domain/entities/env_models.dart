// Modelos de dados ambientais/contextuais vindos do backend.

class MapLayer {
  final String id;
  final String name;
  final String url; // template WMTS com {z}/{y}/{x}
  final int maxZoom;

  const MapLayer({
    required this.id,
    required this.name,
    required this.url,
    required this.maxZoom,
  });

  factory MapLayer.fromJson(Map<String, dynamic> j) => MapLayer(
        id: '${j['id']}',
        name: '${j['name']}',
        url: '${j['url']}',
        maxZoom: (j['max_zoom'] as num?)?.toInt() ?? 8,
      );
}

class TimeseriesPoint {
  final String date;
  final int count;
  const TimeseriesPoint(this.date, this.count);

  factory TimeseriesPoint.fromJson(Map<String, dynamic> j) =>
      TimeseriesPoint('${j['date']}', (j['count'] as num?)?.toInt() ?? 0);
}

class AirQuality {
  final double? pm25;
  final double? pm10;
  final double aqi;
  final String category;

  const AirQuality({
    required this.pm25,
    required this.pm10,
    required this.aqi,
    required this.category,
  });

  factory AirQuality.fromJson(Map<String, dynamic> j) => AirQuality(
        pm25: (j['pm2_5'] as num?)?.toDouble(),
        pm10: (j['pm10'] as num?)?.toDouble(),
        aqi: (j['us_aqi'] as num?)?.toDouble() ?? 0,
        category: '${j['category']}',
      );

  String get categoryLabel => switch (category) {
        'boa' => 'Boa',
        'moderada' => 'Moderada',
        'ruim_grupos_sensiveis' => 'Ruim p/ sensiveis',
        'ruim' => 'Ruim',
        'muito_ruim' => 'Muito ruim',
        'perigosa' => 'Perigosa',
        _ => category,
      };
}

class NaturalEvent {
  final String id;
  final String title;
  final String? date;
  final double? latitude;
  final double? longitude;

  const NaturalEvent({
    required this.id,
    required this.title,
    required this.date,
    required this.latitude,
    required this.longitude,
  });

  factory NaturalEvent.fromJson(Map<String, dynamic> j) => NaturalEvent(
        id: '${j['id']}',
        title: '${j['title']}',
        date: j['date'] as String?,
        latitude: (j['latitude'] as num?)?.toDouble(),
        longitude: (j['longitude'] as num?)?.toDouble(),
      );
}

class Facility {
  final String name;
  final String type; // abrigo, hospital, bombeiros
  final double? latitude;
  final double? longitude;

  const Facility({
    required this.name,
    required this.type,
    required this.latitude,
    required this.longitude,
  });

  factory Facility.fromJson(Map<String, dynamic> j) => Facility(
        name: '${j['name']}',
        type: '${j['type']}',
        latitude: (j['latitude'] as num?)?.toDouble(),
        longitude: (j['longitude'] as num?)?.toDouble(),
      );
}
