import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

/// Gerencia a localizacao do usuario (para alertas de proximidade).
/// Trata permissoes de forma defensiva; em web/desktop sem GPS, apenas
/// mantem a localizacao nula sem quebrar o app.
class LocationProvider extends ChangeNotifier {
  double? _lat;
  double? _lng;
  bool _loading = false;
  String? _error;

  double? get latitude => _lat;
  double? get longitude => _lng;
  bool get loading => _loading;
  String? get error => _error;
  bool get hasLocation => _lat != null && _lng != null;

  Future<void> resolve() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _error = 'Servico de localizacao desativado.';
        _loading = false;
        notifyListeners();
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _error = 'Permissao de localizacao negada.';
        _loading = false;
        notifyListeners();
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
        ),
      );
      _lat = pos.latitude;
      _lng = pos.longitude;
    } catch (e) {
      _error = 'Nao foi possivel obter a localizacao: $e';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
