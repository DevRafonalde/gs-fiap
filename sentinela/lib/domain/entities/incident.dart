enum IncidentStatus { analysis, field, controlled }

IncidentStatus incidentStatusFromApi(String v) => switch (v) {
      'field' => IncidentStatus.field,
      'controlled' => IncidentStatus.controlled,
      _ => IncidentStatus.analysis,
    };

String incidentStatusToApi(IncidentStatus s) => switch (s) {
      IncidentStatus.field => 'field',
      IncidentStatus.controlled => 'controlled',
      IncidentStatus.analysis => 'analysis',
    };

String incidentStatusLabel(IncidentStatus s) => switch (s) {
      IncidentStatus.field => 'Em campo',
      IncidentStatus.controlled => 'Controlada',
      IncidentStatus.analysis => 'Em analise',
    };

class Incident {
  final int id;
  final String title;
  final double latitude;
  final double longitude;
  final double frp;
  final String severity;
  final IncidentStatus status;
  final String source;
  final String? notes;
  final DateTime updatedAt;

  const Incident({
    required this.id,
    required this.title,
    required this.latitude,
    required this.longitude,
    required this.frp,
    required this.severity,
    required this.status,
    required this.source,
    required this.notes,
    required this.updatedAt,
  });

  factory Incident.fromJson(Map<String, dynamic> j) => Incident(
        id: j['id'] as int,
        title: j['title'] as String,
        latitude: (j['latitude'] as num).toDouble(),
        longitude: (j['longitude'] as num).toDouble(),
        frp: (j['frp'] as num?)?.toDouble() ?? 0,
        severity: '${j['severity']}',
        status: incidentStatusFromApi(j['status'] as String),
        source: '${j['source']}',
        notes: j['notes'] as String?,
        updatedAt:
            DateTime.tryParse('${j['updated_at']}')?.toUtc() ?? DateTime.now(),
      );
}
