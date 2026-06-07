import 'package:flutter/foundation.dart';

import '../../data/datasources/sentinela_api.dart';
import '../../domain/entities/incident.dart';

/// Gerencia o centro de ocorrencias / despacho (defesa civil).
class IncidentProvider extends ChangeNotifier {
  final SentinelaApi api;
  IncidentProvider({required this.api});

  bool _busy = false;
  bool get busy => _busy;
  String? error;

  List<Incident> _items = [];
  List<Incident> get items => List.unmodifiable(_items);

  IncidentStatus? _filter;
  IncidentStatus? get filter => _filter;

  Future<void> load({IncidentStatus? status}) async {
    _filter = status;
    _busy = true;
    error = null;
    notifyListeners();
    try {
      _items = await api.listIncidents(
        status: status != null ? incidentStatusToApi(status) : null,
      );
    } catch (e) {
      error = '$e';
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> advance(Incident inc, IncidentStatus to) async {
    try {
      final updated = await api.updateIncidentStatus(inc.id, to);
      final i = _items.indexWhere((x) => x.id == inc.id);
      if (i >= 0) _items[i] = updated;
      notifyListeners();
    } catch (e) {
      error = '$e';
      notifyListeners();
    }
  }
}
