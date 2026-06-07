enum ReportType { fire, smoke, denseSmoke }
enum ReportStatus { pending, validated, rejected }

ReportType reportTypeFromApi(String v) => switch (v) {
      'smoke' => ReportType.smoke,
      'dense_smoke' => ReportType.denseSmoke,
      _ => ReportType.fire,
    };

String reportTypeToApi(ReportType t) => switch (t) {
      ReportType.smoke => 'smoke',
      ReportType.denseSmoke => 'dense_smoke',
      ReportType.fire => 'fire',
    };

String reportTypeLabel(ReportType t) => switch (t) {
      ReportType.smoke => 'Fumaca',
      ReportType.denseSmoke => 'Fumaca densa',
      ReportType.fire => 'Fogo ativo',
    };

ReportStatus reportStatusFromApi(String v) => switch (v) {
      'validated' => ReportStatus.validated,
      'rejected' => ReportStatus.rejected,
      _ => ReportStatus.pending,
    };

class Report {
  final int id;
  final int userId;
  final double latitude;
  final double longitude;
  final ReportType type;
  final String? description;
  final ReportStatus status;
  final DateTime createdAt;

  const Report({
    required this.id,
    required this.userId,
    required this.latitude,
    required this.longitude,
    required this.type,
    required this.description,
    required this.status,
    required this.createdAt,
  });

  factory Report.fromJson(Map<String, dynamic> j) => Report(
        id: j['id'] as int,
        userId: j['user_id'] as int,
        latitude: (j['latitude'] as num).toDouble(),
        longitude: (j['longitude'] as num).toDouble(),
        type: reportTypeFromApi(j['type'] as String),
        description: j['description'] as String?,
        status: reportStatusFromApi(j['status'] as String),
        createdAt:
            DateTime.tryParse('${j['created_at']}')?.toUtc() ?? DateTime.now(),
      );
}
