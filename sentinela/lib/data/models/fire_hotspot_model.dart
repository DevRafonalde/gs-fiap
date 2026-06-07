import '../../domain/entities/fire_hotspot.dart';

/// Model responsavel por traduzir uma linha do CSV da NASA FIRMS em uma
/// [FireHotspot] de dominio.
///
/// O CSV varia conforme a fonte:
/// - VIIRS_SNPP_NRT: latitude,longitude,bright_ti4,...,confidence,...,frp,daynight
/// - MODIS_NRT:      latitude,longitude,brightness,...,confidence,...,frp,daynight
///
/// Por isso fazemos o parsing por NOME de coluna (via header), e nao por
/// posicao fixa - mais robusto a mudancas de fonte.
class FireHotspotModel {
  FireHotspotModel._();

  /// Converte um item JSON vindo do backend (/api/fires) em entidade.
  ///
  /// O backend ja entrega `confidence` normalizada (0..1); convertemos de
  /// volta para a categoria (l/n/h) para que a regra de severidade da
  /// entidade permaneca consistente com o restante do app.
  static FireHotspot fromBackendJson(Map<String, dynamic> j) {
    final confNum = (j['confidence'] as num?)?.toDouble() ?? 0.6;
    final confCat = confNum >= 0.8 ? 'h' : (confNum >= 0.5 ? 'n' : 'l');
    return FireHotspot(
      latitude: (j['latitude'] as num).toDouble(),
      longitude: (j['longitude'] as num).toDouble(),
      brightness: (j['brightness'] as num?)?.toDouble() ?? 0,
      frp: (j['frp'] as num?)?.toDouble() ?? 0,
      confidenceRaw: confCat,
      acquiredAt:
          DateTime.tryParse('${j['acquired_at']}')?.toUtc() ?? DateTime.now(),
      satellite: '${j['satellite'] ?? '-'}',
      dayNight: '${j['day_night'] ?? 'D'}',
    );
  }

  static List<FireHotspot> fromBackendList(List<dynamic> items) =>
      items.map((e) => fromBackendJson(e as Map<String, dynamic>)).toList();

  /// Converte o corpo CSV completo (com header) em uma lista de entidades.
  static List<FireHotspot> parseCsv(String csv) {
    final lines = csv
        .split(RegExp(r'\r?\n'))
        .where((l) => l.trim().isNotEmpty)
        .toList();
    if (lines.length < 2) return const [];

    final header = lines.first.split(',').map((h) => h.trim()).toList();
    final idx = <String, int>{
      for (var i = 0; i < header.length; i++) header[i]: i,
    };

    // Resolve nomes alternativos entre VIIRS e MODIS.
    final latI = idx['latitude'];
    final lonI = idx['longitude'];
    final brightI = idx['bright_ti4'] ?? idx['brightness'];
    final confI = idx['confidence'];
    final frpI = idx['frp'];
    final dateI = idx['acq_date'];
    final timeI = idx['acq_time'];
    final satI = idx['satellite'];
    final dnI = idx['daynight'];

    if (latI == null || lonI == null) return const [];

    final result = <FireHotspot>[];
    for (var i = 1; i < lines.length; i++) {
      final cols = lines[i].split(',');
      if (cols.length <= lonI) continue;
      try {
        final hotspot = _rowToEntity(
          cols: cols,
          latI: latI,
          lonI: lonI,
          brightI: brightI,
          confI: confI,
          frpI: frpI,
          dateI: dateI,
          timeI: timeI,
          satI: satI,
          dnI: dnI,
        );
        if (hotspot != null) result.add(hotspot);
      } catch (_) {
        // Ignora linhas malformadas sem derrubar todo o parsing.
        continue;
      }
    }
    return result;
  }

  static FireHotspot? _rowToEntity({
    required List<String> cols,
    required int latI,
    required int lonI,
    int? brightI,
    int? confI,
    int? frpI,
    int? dateI,
    int? timeI,
    int? satI,
    int? dnI,
  }) {
    final lat = double.tryParse(cols[latI].trim());
    final lon = double.tryParse(cols[lonI].trim());
    if (lat == null || lon == null) return null;

    final brightness =
        brightI != null ? (double.tryParse(cols[brightI].trim()) ?? 0) : 0.0;
    final frp = frpI != null ? (double.tryParse(cols[frpI].trim()) ?? 0) : 0.0;
    final conf = confI != null ? cols[confI].trim() : 'n';
    final sat = satI != null ? cols[satI].trim() : '-';
    final dn = dnI != null ? cols[dnI].trim() : 'D';

    return FireHotspot(
      latitude: lat,
      longitude: lon,
      brightness: brightness,
      frp: frp,
      confidenceRaw: conf,
      acquiredAt: _parseDateTime(
        dateI != null && dateI < cols.length ? cols[dateI].trim() : '',
        timeI != null && timeI < cols.length ? cols[timeI].trim() : '',
      ),
      satellite: sat,
      dayNight: dn,
    );
  }

  /// acq_date = "YYYY-MM-DD", acq_time = "HHMM" (ex.: "342" = 03:42 UTC).
  static DateTime _parseDateTime(String date, String time) {
    try {
      final parts = date.split('-');
      if (parts.length != 3) return DateTime.now().toUtc();
      final y = int.parse(parts[0]);
      final m = int.parse(parts[1]);
      final d = int.parse(parts[2]);
      final t = int.tryParse(time) ?? 0;
      final hh = t ~/ 100;
      final mm = t % 100;
      return DateTime.utc(y, m, d, hh, mm);
    } catch (_) {
      return DateTime.now().toUtc();
    }
  }
}
