import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/imate_state.dart';
import '../widgets/status_card.dart';
import '../widgets/joystick_pad.dart';

class MountScreen extends StatefulWidget {
  const MountScreen({super.key});

  @override
  State<MountScreen> createState() => _MountScreenState();
}

class _MountScreenState extends State<MountScreen> {
  String _targetFilter = '';
  int? _localSlewRate;

  Future<void> _cmd(Future<void> Function() action) async {
    final err = await context.read<ImateState>().run(action);
    if (err != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(err),
          backgroundColor: Colors.redAccent,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _showGotoDialog(Map<String, dynamic> target) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        title: Text(
          target['name'] ?? 'Unknown',
          style: const TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'RA: ${target['ra'] ?? '-'}',
              style: const TextStyle(color: Colors.white70),
            ),
            Text(
              'DEC: ${target['dec'] ?? '-'}',
              style: const TextStyle(color: Colors.white70),
            ),
            if (target['type'] != null)
              Text(
                'Type: ${target['type']}',
                style: const TextStyle(color: Colors.white54),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              final ra = (target['ra_hours'] as num?)?.toDouble() ?? 0;
              final dec = (target['dec_degs'] as num?)?.toDouble() ?? 0;
              _cmd(() => ApiService.mountGoto(ra, dec, target['name'] ?? ''));
            },
            child: const Text('GoTo'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ImateState>(
      builder: (context, state, child) {
        final s = state.mount;
        final commandInFlight = state.commandInFlight;
        final targets = state.targets.where((t) {
          if (_targetFilter.isEmpty) return true;
          final q = _targetFilter.toLowerCase();
          return (t['name'] ?? '').toLowerCase().contains(q) ||
              (t['type'] ?? '').toLowerCase().contains(q);
        }).toList();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Status bar
            if (s != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E2E),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: s.parked
                            ? Colors.orangeAccent
                            : Colors.greenAccent,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      s.parked ? 'Parked' : 'Active',
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    const Spacer(),
                    Icon(
                      s.tracking
                          ? Icons.radio_button_on
                          : Icons.radio_button_off,
                      color: s.tracking ? Colors.blueAccent : Colors.white38,
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Tracking',
                      style: TextStyle(
                        color: s.tracking ? Colors.blueAccent : Colors.white38,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),

            if (commandInFlight)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blueAccent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.blueAccent.withValues(alpha: 0.35),
                    ),
                  ),
                  child: const Row(
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.blueAccent,
                        ),
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Command in progress…',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),

            // Control buttons
            StatusCard(
              title: 'MOUNT CONTROL',
              icon: Icons.tune,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _ActionBtn(
                          label: 'Unpark',
                          icon: Icons.lock_open,
                          color: Colors.greenAccent,
                          enabled: !commandInFlight,
                          onTap: () => _cmd(ApiService.mountUnpark),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ActionBtn(
                          label: 'Park',
                          icon: Icons.lock,
                          color: Colors.orangeAccent,
                          enabled: !commandInFlight,
                          onTap: () => _cmd(ApiService.mountPark),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ActionBtn(
                          label: 'Home',
                          icon: Icons.home,
                          color: Colors.blueAccent,
                          enabled: !commandInFlight,
                          onTap: () => _cmd(ApiService.mountHome),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _ActionBtn(
                          label: s?.tracking == true
                              ? 'Stop Track'
                              : 'Start Track',
                          icon: s?.tracking == true
                              ? Icons.pause_circle
                              : Icons.play_circle,
                          color: s?.tracking == true
                              ? Colors.redAccent
                              : Colors.blueAccent,
                          enabled: !commandInFlight,
                          onTap: () => _cmd(
                            () =>
                                ApiService.mountTrack(!(s?.tracking ?? false)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Slew rate — onChangeEnd prevents API flood
            if (s != null)
              StatusCard(
                title: 'SLEW RATE',
                icon: Icons.speed,
                child: Row(
                  children: [
                    const Text(
                      'Slow',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                    Expanded(
                      child: Slider(
                        value: (_localSlewRate ?? s.slewRate).toDouble(),
                        min: 1,
                        max: 9,
                        divisions: 8,
                        activeColor: Colors.blueAccent,
                        inactiveColor: Colors.white12,
                        label: '${_localSlewRate ?? s.slewRate}',
                        onChanged: commandInFlight
                            ? null
                            : (v) => setState(() => _localSlewRate = v.round()),
                        onChangeEnd: commandInFlight
                            ? null
                            : (v) {
                                final rate = v.round();
                                _cmd(() => ApiService.mountSlewRate(rate));
                                setState(() => _localSlewRate = null);
                              },
                      ),
                    ),
                    const Text(
                      'Fast',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),

            // Joystick
            StatusCard(
              title: 'DIRECTIONAL CONTROL',
              icon: Icons.gamepad,
              child: Center(child: JoystickPad(state: state)),
            ),
            const SizedBox(height: 16),

            // Target catalog
            StatusCard(
              title: 'GOTO TARGET',
              icon: Icons.my_location,
              child: Column(
                children: [
                  TextField(
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Search Messier / NGC...',
                      hintStyle: TextStyle(color: Colors.white38),
                      prefixIcon: Icon(Icons.search, color: Colors.white38),
                      filled: true,
                      fillColor: Color(0xFF12121E),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(8)),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (v) => setState(() => _targetFilter = v),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 260,
                    child: targets.isEmpty
                        ? const Center(
                            child: Text(
                              'No targets',
                              style: TextStyle(color: Colors.white38),
                            ),
                          )
                        : ListView.builder(
                            itemCount: targets.length,
                            itemBuilder: (ctx, i) {
                              final t = targets[i];
                              return ListTile(
                                dense: true,
                                title: Text(
                                  t['name'] ?? '-',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                ),
                                subtitle: Text(
                                  t['type'] ?? '',
                                  style: const TextStyle(
                                    color: Colors.white38,
                                    fontSize: 12,
                                  ),
                                ),
                                trailing: const Icon(
                                  Icons.arrow_forward_ios,
                                  color: Colors.blueAccent,
                                  size: 14,
                                ),
                                onTap: () => _showGotoDialog(t),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.label,
    required this.icon,
    required this.color,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !enabled,
      child: AnimatedOpacity(
        opacity: enabled ? 1 : 0.45,
        duration: const Duration(milliseconds: 150),
        child: GestureDetector(
          onTap: enabled ? onTap : null,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withValues(alpha: 0.4)),
            ),
            child: Column(
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(height: 4),
                Text(label, style: TextStyle(color: color, fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
