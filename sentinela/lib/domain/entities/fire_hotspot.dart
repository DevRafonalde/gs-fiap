import '../../core/constants/app_constants.dart';
import '../../core/utils/fire_utils.dart';

/// Entidade de dominio que representa um foco de calor detectado por
/// satelite. Independente de framework e de formato de origem (CSV).
class FireHotspot {
  final double latitude;
  final double longitude;

  /// Temperatura de brilho (Kelvin) - canal I-4 (VIIRS) ou 21/22 (MODIS).
  final double brightness;

  /// Fire Radiative Power (MW) - proxy de intensidade do fogo.
  final double frp;

  /// Confianca bruta da deteccao (l/n/h no VIIRS; 0..100 no MODIS).
  final String confidenceRaw;

  /// Data da passagem do satelite (UTC).
  final DateTime acquiredAt;

  /// Satelite/sensor de origem (ex.: "N" Suomi-NPP, "1" NOAA-20).
  final String satellite;

  /// "D" (dia) ou "N" (noite).
  final String dayNight;

  const FireHotspot({
    required this.latitude,
    required this.longitude,
    required this.brightness,
    required this.frp,
    required this.confidenceRaw,
    required this.acquiredAt,
    required this.satellite,
    required this.dayNight,
  });

  /// Severidade calculada (regra de negocio).
  FireSeverity get severity =>
      FireUtils.classify(frp: frp, confidence: confidenceRaw);

  /// Confianca normalizada (0..1).
  double get confidence => FireUtils.normalizeConfidence(confidenceRaw);

  bool get isNight => dayNight.toUpperCase().startsWith('N');
}
