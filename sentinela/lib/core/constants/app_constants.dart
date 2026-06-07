import 'package:flutter/material.dart';

/// Niveis de severidade derivados da FRP (Fire Radiative Power, em MW)
/// e da confianca da deteccao de satelite.
enum FireSeverity { baixa, moderada, alta, critica }

extension FireSeverityX on FireSeverity {
  String get label {
    switch (this) {
      case FireSeverity.baixa:
        return 'Baixa';
      case FireSeverity.moderada:
        return 'Moderada';
      case FireSeverity.alta:
        return 'Alta';
      case FireSeverity.critica:
        return 'Critica';
    }
  }

  Color get color {
    switch (this) {
      case FireSeverity.baixa:
        return const Color(0xFFFFC107); // ambar
      case FireSeverity.moderada:
        return const Color(0xFFFF9800); // laranja
      case FireSeverity.alta:
        return const Color(0xFFF4511E); // laranja escuro
      case FireSeverity.critica:
        return const Color(0xFFD32F2F); // vermelho
    }
  }

  IconData get icon {
    switch (this) {
      case FireSeverity.baixa:
        return Icons.local_fire_department_outlined;
      case FireSeverity.moderada:
        return Icons.local_fire_department;
      case FireSeverity.alta:
        return Icons.whatshot;
      case FireSeverity.critica:
        return Icons.warning_amber_rounded;
    }
  }
}

/// Strings reutilizaveis.
class AppStrings {
  AppStrings._();
  static const String appName = 'Sentinela';
  static const String appTagline = 'Olhos de satelite contra o fogo';
  static const String dataCredit =
      'Dados: NASA FIRMS (VIIRS/MODIS) - LANCE/EOSDIS';
}
