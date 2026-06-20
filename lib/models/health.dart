class HealthStatus {
  final bool indiConnected;
  final bool mountConnected;
  final bool ppbConnected;
  final double? cpuTemp;
  final double? cpuPercent;
  final double? ramPercent;

  HealthStatus({
    required this.indiConnected,
    required this.mountConnected,
    required this.ppbConnected,
    this.cpuTemp,
    this.cpuPercent,
    this.ramPercent,
  });

  factory HealthStatus.fromJson(Map<String, dynamic> j) => HealthStatus(
    indiConnected: j['indi_connected'] ?? false,
    mountConnected: j['mount_connected'] ?? false,
    ppbConnected: j['ppb_connected'] ?? false,
    cpuTemp: (j['cpu_temp'] as num?)?.toDouble(),
    cpuPercent: (j['cpu_percent'] as num?)?.toDouble(),
    ramPercent: (j['ram_percent'] as num?)?.toDouble(),
  );

  factory HealthStatus.fromStateJson(Map<String, dynamic> j) {
    final devices = (j['devices'] as List?)?.cast<Map>() ?? const [];
    bool deviceConnected(String name) => devices.any((device) {
      final driver = (device['driver'] ?? '').toString().toLowerCase();
      final deviceName = (device['name'] ?? '').toString().toLowerCase();
      final connected = device['connected'] == true;
      return connected &&
          (driver.contains(name.toLowerCase()) ||
              deviceName.contains(name.toLowerCase()));
    });

    return HealthStatus(
      indiConnected:
          j['indiConnected'] == true || j['indi']?['connected'] == true,
      mountConnected: deviceConnected('ioptron') || deviceConnected('mount'),
      ppbConnected: deviceConnected('pegasus') || deviceConnected('ppb'),
      cpuTemp: (j['cpu_temp'] as num?)?.toDouble(),
      cpuPercent: (j['cpu_percent'] as num?)?.toDouble(),
      ramPercent: (j['ram_percent'] as num?)?.toDouble(),
    );
  }
}
