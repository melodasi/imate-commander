class PpbStatus {
  final double? voltage;
  final double? current;
  final int dewA;
  final int dewB;
  final bool autoDew;
  final double? temperature;
  final double? humidity;
  final double? dewpoint;

  PpbStatus({
    this.voltage,
    this.current,
    required this.dewA,
    required this.dewB,
    required this.autoDew,
    this.temperature,
    this.humidity,
    this.dewpoint,
  });

  factory PpbStatus.fromJson(Map<String, dynamic> j) => PpbStatus(
        voltage: (j['voltage'] as num?)?.toDouble(),
        current: (j['current'] as num?)?.toDouble(),
        dewA: j['dew_a'] ?? 0,
        dewB: j['dew_b'] ?? 0,
        autoDew: j['auto_dew'] ?? false,
        temperature: (j['temperature'] as num?)?.toDouble(),
        humidity: (j['humidity'] as num?)?.toDouble(),
        dewpoint: (j['dewpoint'] as num?)?.toDouble(),
      );
}
