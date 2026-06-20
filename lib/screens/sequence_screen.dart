import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/imate_state.dart';
import '../widgets/status_card.dart';

class SequenceScreen extends StatefulWidget {
  const SequenceScreen({super.key});

  @override
  State<SequenceScreen> createState() => _SequenceScreenState();
}

class _SequenceScreenState extends State<SequenceScreen> {
  String? _selectedProfile;
  bool _running = false;
  String _log = '';

  void _appendLog(String msg) {
    final ts = TimeOfDay.now().format(context);
    setState(() => _log = '[$ts] $msg\n$_log');
  }

  Future<void> _run(Future<void> Function() action, String label) async {
    setState(() => _running = true);
    _appendLog('$label...');
    final err = await context.read<ImateState>().run(action);
    if (err != null) {
      _appendLog('ERROR: $err');
    } else {
      _appendLog('$label complete.');
    }
    setState(() => _running = false);
  }

  Future<void> _runStartup(String profile) =>
      _run(() => ApiService.runStartup(profile), 'Starting session ($profile)');

  Future<void> _runShutdown() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        title: const Text('Shutdown Session?',
            style: TextStyle(color: Colors.white)),
        content: const Text(
            'This will park the mount, turn off dew heaters, and stop INDI.',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Shutdown'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await _run(ApiService.runShutdown, 'Shutdown sequence');
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ImateState>(builder: (context, state, child) {
      final profiles = state.profiles;
      _selectedProfile ??= profiles.isNotEmpty ? profiles.first : null;

      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          StatusCard(
            title: 'EKOS PROFILE',
            icon: Icons.settings_applications,
            child: profiles.isEmpty
                ? const Text('No profiles found',
                    style: TextStyle(color: Colors.white38))
                : DropdownButton<String>(
                    value: _selectedProfile,
                    dropdownColor: const Color(0xFF1E1E2E),
                    isExpanded: true,
                    style: const TextStyle(color: Colors.white),
                    iconEnabledColor: Colors.blueAccent,
                    underline: Container(
                        height: 1,
                        color: Colors.blueAccent.withValues(alpha: 0.3)),
                    items: profiles
                        .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedProfile = v),
                  ),
          ),
          const SizedBox(height: 16),

          StatusCard(
            title: 'SESSION SEQUENCES',
            icon: Icons.play_circle_outline,
            child: Column(children: [
              _SeqButton(
                label: 'Startup Session',
                subtitle: 'Start Ekos → Unpark → Enable tracking',
                icon: Icons.rocket_launch,
                color: Colors.greenAccent,
                enabled: !_running && _selectedProfile != null,
                onTap: () => _runStartup(_selectedProfile!),
              ),
              const SizedBox(height: 12),
              _SeqButton(
                label: 'Shutdown Session',
                subtitle: 'Disable tracking → Park → Dew off → Stop INDI',
                icon: Icons.nights_stay,
                color: Colors.orangeAccent,
                enabled: !_running,
                onTap: _runShutdown,
              ),
            ]),
          ),
          const SizedBox(height: 16),

          StatusCard(
            title: 'EKOS / INDI',
            icon: Icons.hub,
            child: Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: !_running && _selectedProfile != null
                      ? () => _run(
                          () => ApiService.startProfile(_selectedProfile!),
                          'Starting Ekos')
                      : null,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Start'),
                  style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.greenAccent,
                      side: const BorderSide(color: Colors.greenAccent)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: !_running
                      ? () => _run(ApiService.stopEkos, 'Stopping Ekos')
                      : null,
                  icon: const Icon(Icons.stop),
                  label: const Text('Stop'),
                  style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                      side: const BorderSide(color: Colors.redAccent)),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 16),

          if (_running)
            const Center(
                child: Padding(
              padding: EdgeInsets.all(8),
              child: CircularProgressIndicator(color: Colors.blueAccent),
            )),

          if (_log.isNotEmpty)
            StatusCard(
              title: 'ACTIVITY LOG',
              icon: Icons.terminal,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D0D1A),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(_log,
                    style: const TextStyle(
                        color: Colors.greenAccent,
                        fontSize: 12,
                        fontFamily: 'monospace')),
              ),
            ),
        ],
      );
    });
  }
}

class _SeqButton extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;

  const _SeqButton({
    required this.label, required this.subtitle, required this.icon,
    required this.color, required this.enabled, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedOpacity(
        opacity: enabled ? 1.0 : 0.4,
        duration: const Duration(milliseconds: 200),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          child: Row(children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label,
                  style: TextStyle(
                      color: color, fontSize: 15, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: const TextStyle(color: Colors.white38, fontSize: 12)),
            ])),
            Icon(Icons.arrow_forward_ios, color: color.withValues(alpha: 0.5), size: 16),
          ]),
        ),
      ),
    );
  }
}
