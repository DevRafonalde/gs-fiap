import 'dart:math';
import '../../domain/entities/fire_hotspot.dart';

/// Gera focos de calor simulados, porem realistas, para o MODO DEMONSTRACAO
/// (quando nao ha MAP_KEY real). Os focos sao agrupados em biomas
/// historicamente afetados por queimadas no Brasil: Amazonia, Cerrado e
/// Pantanal. Isso garante que a banca avalie toda a UI mesmo offline.
class MockFires {
  MockFires._();

  static List<FireHotspot> generate({int seed = 42}) {
    final rnd = Random(seed);
    final now = DateTime.now().toUtc();

    // Centros de cluster (lat, lon) por bioma.
    const clusters = <List<double>>[
      [-5.5, -60.0], // Amazonia (AM)
      [-9.0, -56.0], // Amazonia/MT
      [-15.6, -47.8], // Cerrado (DF/GO)
      [-12.6, -55.7], // Cerrado (MT)
      [-18.0, -56.6], // Pantanal (MS)
      [-3.1, -50.5], // Para
    ];

    final list = <FireHotspot>[];
    for (final c in clusters) {
      final count = 8 + rnd.nextInt(10); // 8..17 focos por cluster
      for (var i = 0; i < count; i++) {
        final lat = c[0] + (rnd.nextDouble() - 0.5) * 2.2;
        final lon = c[1] + (rnd.nextDouble() - 0.5) * 2.2;
        // FRP com cauda longa: maioria baixa, alguns extremos.
        final base = rnd.nextDouble();
        final frp = base < 0.6
            ? rnd.nextDouble() * 15 // baixa/moderada
            : base < 0.9
                ? 15 + rnd.nextDouble() * 40 // alta
                : 60 + rnd.nextDouble() * 90; // critica
        final confRoll = rnd.nextDouble();
        final conf = confRoll < 0.25 ? 'l' : (confRoll < 0.7 ? 'n' : 'h');
        final minutesAgo = rnd.nextInt(24 * 60);
        list.add(
          FireHotspot(
            latitude: double.parse(lat.toStringAsFixed(4)),
            longitude: double.parse(lon.toStringAsFixed(4)),
            brightness: 300 + rnd.nextDouble() * 70,
            frp: double.parse(frp.toStringAsFixed(1)),
            confidenceRaw: conf,
            acquiredAt: now.subtract(Duration(minutes: minutesAgo)),
            satellite: 'N',
            dayNight: rnd.nextBool() ? 'D' : 'N',
          ),
        );
      }
    }
    return list;
  }
}
