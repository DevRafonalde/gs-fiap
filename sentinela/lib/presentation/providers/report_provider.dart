import 'package:flutter/foundation.dart';

import '../../data/datasources/sentinela_api.dart';
import '../../domain/entities/report.dart';

/// Gerencia reportes colaborativos (cidadao) e a fila de moderacao
/// (defesa civil).
class ReportProvider extends ChangeNotifier {
  final SentinelaApi api;
  ReportProvider({required this.api});

  bool _busy = false;
  bool get busy => _busy;
  String? error;

  List<Report> _items = [];
  List<Report> get items => List.unmodifiable(_items);

  Future<void> loadPending() async => _load(() => api.listReports(status: 'pending'));
  Future<void> loadMine() async => _load(api.myReports);

  Future<void> _load(Future<List<Report>> Function() fetch) async {
    _busy = true;
    error = null;
    notifyListeners();
    try {
      _items = await fetch();
    } catch (e) {
      error = '$e';
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<bool> submit({
    required double latitude,
    required double longitude,
    required ReportType type,
    String? description,
  }) async {
    _busy = true;
    error = null;
    notifyListeners();
    try {
      await api.createReport(
        latitude: latitude,
        longitude: longitude,
        type: type,
        description: description,
      );
      return true;
    } catch (e) {
      error = '$e';
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> moderate(int id, {required bool approve}) async {
    try {
      await api.moderateReport(id, approve: approve);
      _items.removeWhere((r) => r.id == id);
      notifyListeners();
    } catch (e) {
      error = '$e';
      notifyListeners();
    }
  }
}
