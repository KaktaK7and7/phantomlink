class SmartServer {
  const SmartServer({
    required this.id,
    required this.host,
    required this.label,
    required this.countryCode,
    required this.latencyMs,
    required this.emaLatency,
    required this.trust,
    required this.score,
    required this.isActive,
  });

  final String id;
  final String host;
  final String label;
  final String countryCode;
  final int latencyMs;
  final double emaLatency;
  final double trust;
  final double score;
  final bool isActive;

  SmartServer copyWith({
    String? id,
    String? host,
    String? label,
    String? countryCode,
    int? latencyMs,
    double? emaLatency,
    double? trust,
    double? score,
    bool? isActive,
  }) {
    return SmartServer(
      id: id ?? this.id,
      host: host ?? this.host,
      label: label ?? this.label,
      countryCode: countryCode ?? this.countryCode,
      latencyMs: latencyMs ?? this.latencyMs,
      emaLatency: emaLatency ?? this.emaLatency,
      trust: trust ?? this.trust,
      score: score ?? this.score,
      isActive: isActive ?? this.isActive,
    );
  }
}
