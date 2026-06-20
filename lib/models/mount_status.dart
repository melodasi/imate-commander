class MountStatus {
  final double? raHours;
  final double? decDegs;
  final bool parked;
  final bool tracking;
  final int slewRate;
  final String state;

  MountStatus({
    this.raHours,
    this.decDegs,
    required this.parked,
    required this.tracking,
    required this.slewRate,
    required this.state,
  });

  factory MountStatus.fromJson(Map<String, dynamic> j) => MountStatus(
    raHours:
        (j['ra_hours'] as num?)?.toDouble() ?? (j['ra'] as num?)?.toDouble(),
    decDegs:
        (j['dec_degs'] as num?)?.toDouble() ?? (j['dec'] as num?)?.toDouble(),
    parked: j['parked'] ?? false,
    tracking: j['tracking'] ?? false,
    slewRate: j['slew_rate'] ?? 5,
    state: (j['state'] ?? _fallbackState(j)).toString(),
  );

  static String _fallbackState(Map<String, dynamic> j) {
    if (j['connected'] == false) return 'disconnected';
    if (j['parked'] == true) return 'parked';
    if (j['tracking'] == true) return 'tracking';
    return 'idle';
  }
}
