import 'dart:async';
import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../models/health.dart';
import '../models/mount_status.dart';
import '../models/ppb_status.dart';

enum ConnState { connected, connecting, disconnected }

class ImateState extends ChangeNotifier {
  HealthStatus? health;
  MountStatus? mount;
  PpbStatus? ppb;
  Map<String, dynamic> ports = {};
  List<String> profiles = [];
  List<Map<String, dynamic>> targets = [];

  ConnState connState = ConnState.connecting;
  String? lastError;
  DateTime? lastSuccess;

  bool _polling = false;
  bool _commandInFlight = false;
  Timer? _timer;

  ImateState() {
    _poll();
    // Poll every 4 seconds; if a poll is still in flight it's skipped
    _timer = Timer.periodic(const Duration(seconds: 4), (_) => _poll());
    _loadStatic();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _poll() async {
    if (_polling) return; // skip if previous poll not done yet
    _polling = true;
    try {
      health = await ApiService.getHealth();
      mount = await ApiService.getMountStatus();

      try {
        ppb = await ApiService.getPpbStatus();
      } catch (_) {
        ppb = null;
      }

      try {
        ports = await ApiService.getPortStatus();
      } catch (_) {
        ports = {};
      }

      connState = ConnState.connected;
      lastError = null;
      lastSuccess = DateTime.now();
    } catch (e) {
      lastError = _friendly(e.toString());
      // Only go to disconnected after 2 consecutive failures (lastSuccess > 8s ago)
      if (lastSuccess == null ||
          DateTime.now().difference(lastSuccess!) >
              const Duration(seconds: 8)) {
        connState = ConnState.disconnected;
      }
    } finally {
      _polling = false;
      notifyListeners();
    }
  }

  Future<void> _loadStatic() async {
    try {
      profiles = await ApiService.getProfiles();
      targets = await ApiService.getTargets();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> refresh() => _poll();

  bool get commandInFlight => _commandInFlight;

  // Run a mount/power command then immediately re-poll
  Future<String?> run(Future<void> Function() action) async {
    if (_commandInFlight) {
      return 'Another command is already running';
    }

    _commandInFlight = true;
    notifyListeners();
    try {
      await action();
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await _poll();
      return null;
    } catch (e) {
      return _friendly(e.toString());
    } finally {
      _commandInFlight = false;
      notifyListeners();
    }
  }

  String _friendly(String e) {
    if (e.contains('TimeoutException') || e.contains('timed out')) {
      return 'Request timed out — mount may be busy';
    }
    if (e.contains('SocketException') || e.contains('Connection refused')) {
      return 'Cannot reach iMate (192.168.3.62)';
    }
    if (e.contains('HTTP 409')) {
      return 'Action already in progress on iMate';
    }
    if (e.contains('HTTP 4') || e.contains('HTTP 5')) {
      return 'iMate returned an error';
    }
    return e.length > 80 ? '${e.substring(0, 80)}…' : e;
  }
}
