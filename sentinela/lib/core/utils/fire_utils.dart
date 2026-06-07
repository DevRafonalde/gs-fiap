import 'dart:math' as math;
import '../constants/app_constants.dart';

/// Regras de negocio puras (sem dependencia de Flutter) para classificar
/// e medir focos de calor. Mantidas isoladas para facilitar testes.
class FireUtils {
  FireUtils._();

  /// Classifica a severidade combinando FRP (potencia radiativa do fogo,
  /// em MW) e a confianca da deteccao.
  ///
  /// FRP e o melhor proxy de intensidade do fogo disponivel no dado de
  /// satelite. Os limiares abaixo seguem faixas usuais em literatura de
  /// sensoriamento remoto e foram calibrados para o contexto do app.
  static FireSeverity classify({
    required double frp,
    required String confidence,
  }) {
    final conf = normalizeConfidence(confidence);

    if (frp >= 100 || (frp >= 50 && conf >= 0.8)) {
      return FireSeverity.critica;
    }
    if (frp >= 30) return FireSeverity.alta;
    if (frp >= 10) return FireSeverity.moderada;
    return FireSeverity.baixa;
  }

  /// Normaliza o campo "confidence" para uma escala 0..1.
  ///
  /// - VIIRS usa valores categoricos: l (low), n (nominal), h (high).
  /// - MODIS usa valores numericos 0..100.
  static double normalizeConfidence(String raw) {
    final v = raw.trim().toLowerCase();
    switch (v) {
      case 'l':
      case 'low':
        return 0.3;
      case 'n':
      case 'nominal':
        return 0.6;
      case 'h':
      case 'high':
        return 0.9;
    }
    final numeric = double.tryParse(v);
    if (numeric != null) return (numeric / 100).clamp(0.0, 1.0);
    return 0.5;
  }

  /// Distancia aproximada (km) entre dois pontos via formula de Haversine.
  static double haversineKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadiusKm = 6371.0;
    final dLat = _deg2rad(lat2 - lat1);
    final dLon = _deg2rad(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_deg2rad(lat1)) *
            math.cos(_deg2rad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _deg2rad(double deg) => deg * (math.pi / 180.0);
}
