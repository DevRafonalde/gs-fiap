import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sentinela/core/constants/app_constants.dart';

void main() {
  test('FireSeverity expoe rotulo e cor para todos os niveis', () {
    for (final s in FireSeverity.values) {
      expect(s.label.trim(), isNotEmpty);
      expect(s.color, isA<Color>());
    }
  });
}
