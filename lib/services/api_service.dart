import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../models/mount_status.dart';
import '../models/ppb_status.dart';
import '../models/health.dart';

class ApiService {
  static const _base = kImateBase;

  static Future<T> _post<T>(String path, Map<String, dynamic> body) async {
    final res = await http
        .post(
          Uri.parse('$_base$path'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 10));
    if (res.statusCode >= 400) {
      throw Exception('HTTP ${res.statusCode}: ${res.body}');
    }
    return jsonDecode(res.body) as T;
  }

  static Future<Map<String, dynamic>> _get(String path) async {
    final res = await http
        .get(Uri.parse('$_base$path'))
        .timeout(const Duration(seconds: 10));
    if (res.statusCode >= 400) {
      throw Exception('HTTP ${res.statusCode}');
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> getState() => _get('/api/state');

  // Health & Status
  static Future<HealthStatus> getHealth() async =>
      HealthStatus.fromStateJson(await getState());

  static Future<MountStatus> getMountStatus() async =>
      MountStatus.fromJson(await _get('/api/mount/status'));

  static Future<PpbStatus> getPpbStatus() async =>
      PpbStatus.fromJson(await _get('/api/ppb/status'));

  static Future<Map<String, dynamic>> getPortStatus() async {
    final data = await _get('/api/status');
    final ports = (data['ports'] as Map?)?.cast<String, dynamic>() ?? const {};
    return {
      'port_1': ports['1']?['state'] ?? 'off',
      'port_2': ports['2']?['state'] ?? 'off',
    };
  }

  // Mount control
  static Future<void> mountPark() => _post('/api/mount/park', {});
  static Future<void> mountUnpark() => _post('/api/mount/unpark', {});
  static Future<void> mountHome() => _post('/api/mount/home', {});
  static Future<void> mountAbort() => _post('/api/mount/abort', {});

  static Future<void> mountTrack(bool enabled) =>
      _post('/api/mount/track', {'enabled': enabled});

  static Future<void> mountSlewRate(int rate) =>
      _post('/api/mount/slew_rate', {'rate': rate});

  static Future<void> mountMotionStart(String direction) =>
      _post('/api/mount/motion', {'direction': direction, 'state': 'start'});

  static Future<void> mountMotionStop(String direction) =>
      _post('/api/mount/motion', {'direction': direction, 'state': 'stop'});

  static Future<void> mountGoto(double raHours, double decDegs, String name) =>
      _post('/api/mount/goto', {
        'ra_hours': raHours,
        'dec_degs': decDegs,
        'target_name': name,
        'auto_unpark': true,
      });

  // Power ports
  static Future<void> setPort(int port, bool on) =>
      _post('/api/port/$port', {'state': on ? 'on' : 'off'});

  static Future<void> allOff() => _post('/api/all_off', {});

  // PPB dew heaters
  static Future<void> setDew(int a, int b) =>
      _post('/api/ppb/dew', {'a': a, 'b': b});

  static Future<void> setAutoDew(bool enabled) =>
      _post('/api/ppb/auto_dew', {'enabled': enabled});

  // Ekos profiles
  static Future<List<String>> getProfiles() async {
    final data = await _get('/api/ekos/profiles');
    final list = data['profiles'] as List? ?? [];
    return list.map((p) => p['name']?.toString() ?? '').toList();
  }

  static Future<void> startProfile(String profileName) =>
      _post('/api/ekos/start', {'profile_name': profileName});

  static Future<void> stopEkos() => _post('/api/ekos/stop', {});

  // Sequences
  static Future<void> runStartup(String profileName) =>
      _post('/api/sequence/startup', {
        'profile_name': profileName,
        'slew_rate': 7,
        'unpark': true,
        'enable_tracking': true,
      });

  static Future<void> runShutdown() => _post('/api/sequence/shutdown', {
    'park_mount': true,
    'disable_tracking': true,
    'dew_off': true,
    'stop_indi': true,
  });

  // DSO catalog
  static Future<List<Map<String, dynamic>>> getTargets() async {
    final data = await _get('/api/targets/kstars');
    final list = data['targets'] as List? ?? [];
    return list.cast<Map>().map((target) {
      final map = Map<String, dynamic>.from(target.cast<String, dynamic>());
      map['type'] ??= map['common_name'] ?? '';
      map['ra_hours'] ??= map['ra'];
      map['dec_degs'] ??= map['dec'];
      return map;
    }).toList();
  }
}
