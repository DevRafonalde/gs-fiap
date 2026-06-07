import 'package:flutter_test/flutter_test.dart';
import 'package:sentinela/core/constants/app_constants.dart';
import 'package:sentinela/core/utils/fire_utils.dart';

void main() {
  group('FireUtils.classify', () {
    test('FRP alto (ou medio com alta confianca) e critica', () {
      expect(
        FireUtils.classify(frp: 120, confidence: 'h'),
        FireSeverity.critica,
      );
      expect(
        FireUtils.classify(frp: 60, confidence: 'h'),
        FireSeverity.critica,
      );
    });

    test('faixas alta / moderada / baixa', () {
      expect(FireUtils.classify(frp: 40, confidence: 'n'), FireSeverity.alta);
      expect(
        FireUtils.classify(frp: 15, confidence: 'l'),
        FireSeverity.moderada,
      );
      expect(FireUtils.classify(frp: 2, confidence: 'l'), FireSeverity.baixa);
    });
  });

  group('FireUtils.normalizeConfidence', () {
    test('categorico (l/n/h)', () {
      expect(FireUtils.normalizeConfidence('l'), 0.3);
      expect(FireUtils.normalizeConfidence('n'), 0.6);
      expect(FireUtils.normalizeConfidence('h'), 0.9);
    });

    test('numerico (0..100) e invalido', () {
      expect(FireUtils.normalizeConfidence('50'), closeTo(0.5, 1e-9));
      expect(FireUtils.normalizeConfidence('xyz'), 0.5);
    });
  });

  group('FireUtils.haversineKm', () {
    test('mesmo ponto = 0 km', () {
      expect(FireUtils.haversineKm(-15, -47, -15, -47), closeTo(0, 1e-6));
    });

    test('~111 km por grau de latitude', () {
      expect(FireUtils.haversineKm(0, 0, 1, 0), closeTo(111.19, 1.0));
    });
  });
}
