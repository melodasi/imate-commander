import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/imate_state.dart';
import '../widgets/status_card.dart';

class PowerScreen extends StatefulWidget {
  const PowerScreen({super.key});

  @override
  State<PowerScreen> createState() => _PowerScreenState();
}

class _PowerScreenState extends State<PowerScreen> {
  int? _localDewA;
  int? _localDewB;

  Future<void> _cmd(Future<void> Function() action) async {
    final err = await context.read<ImateState>().run(action);
    if (err != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(err),
          backgroundColor: Colors.redAccent,
          duration: const Duration(seconds: 3)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ImateState>(builder: (context, state, child) {
      final ppb = state.ppb;
      final ports = state.ports;
      final dewA = _localDewA ?? (ppb?.dewA ?? 0);
      final dewB = _localDewB ?? (ppb?.dewB ?? 0);

      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          StatusCard(
            title: 'GPIO POWER PORTS',
            icon: Icons.power,
            child: Column(children: [
              _PortTile(
                label: 'Port 1',
                isOn: ports['port_1'] == 'on',
                onChanged: (v) => _cmd(() => ApiService.setPort(1, v)),
              ),
              const Divider(color: Colors.white12),
              _PortTile(
                label: 'Port 2',
                isOn: ports['port_2'] == 'on',
                onChanged: (v) => _cmd(() => ApiService.setPort(2, v)),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _cmd(ApiService.allOff),
                  icon: const Icon(Icons.power_off, color: Colors.redAccent),
                  label: const Text('All Off',
                      style: TextStyle(color: Colors.redAccent)),
                  style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.redAccent)),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 16),

          StatusCard(
            title: 'DEW HEATERS',
            icon: Icons.thermostat,
            child: ppb == null
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('PPB not connected',
                        style: TextStyle(color: Colors.white38),
                        textAlign: TextAlign.center))
                : Column(children: [
                    // Environment readings
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF12121E),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _EnvStat('Temp', ppb.temperature != null
                              ? '${ppb.temperature!.toStringAsFixed(1)}°C' : '--'),
                          _EnvStat('Humidity', ppb.humidity != null
                              ? '${ppb.humidity!.toStringAsFixed(0)}%' : '--'),
                          _EnvStat('Dewpoint', ppb.dewpoint != null
                              ? '${ppb.dewpoint!.toStringAsFixed(1)}°C' : '--'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Auto-dew toggle
                    Row(children: [
                      const Text('Auto-Dew',
                          style: TextStyle(color: Colors.white, fontSize: 14)),
                      const Spacer(),
                      Switch(
                        value: ppb.autoDew,
                        activeTrackColor: Colors.blueAccent,
                        onChanged: (v) => _cmd(() => ApiService.setAutoDew(v)),
                      ),
                    ]),
                    const SizedBox(height: 12),

                    if (!ppb.autoDew) ...[
                      Row(children: [
                        const SizedBox(width: 4),
                        const Text('Dew A',
                            style: TextStyle(color: Colors.white70, fontSize: 13)),
                        const Spacer(),
                        Text('$dewA%',
                            style: const TextStyle(
                                color: Colors.blueAccent, fontSize: 13)),
                      ]),
                      Slider(
                        value: dewA.toDouble(),
                        min: 0, max: 100, divisions: 20,
                        activeColor: Colors.blueAccent,
                        inactiveColor: Colors.white12,
                        onChanged: (v) => setState(() => _localDewA = v.round()),
                        onChangeEnd: (v) {
                          final a = v.round();
                          setState(() => _localDewA = null);
                          _cmd(() => ApiService.setDew(a, dewB));
                        },
                      ),
                      Row(children: [
                        const SizedBox(width: 4),
                        const Text('Dew B',
                            style: TextStyle(color: Colors.white70, fontSize: 13)),
                        const Spacer(),
                        Text('$dewB%',
                            style: const TextStyle(
                                color: Colors.blueAccent, fontSize: 13)),
                      ]),
                      Slider(
                        value: dewB.toDouble(),
                        min: 0, max: 100, divisions: 20,
                        activeColor: Colors.blueAccent,
                        inactiveColor: Colors.white12,
                        onChanged: (v) => setState(() => _localDewB = v.round()),
                        onChangeEnd: (v) {
                          final b = v.round();
                          setState(() => _localDewB = null);
                          _cmd(() => ApiService.setDew(dewA, b));
                        },
                      ),
                    ] else
                      const Padding(
                        padding: EdgeInsets.all(8),
                        child: Text('Auto-dew managing heaters automatically',
                            style: TextStyle(color: Colors.white38, fontSize: 13),
                            textAlign: TextAlign.center),
                      ),
                  ]),
          ),
        ],
      );
    });
  }
}

class _PortTile extends StatelessWidget {
  final String label;
  final bool isOn;
  final ValueChanged<bool> onChanged;

  const _PortTile(
      {required this.label, required this.isOn, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
        width: 10, height: 10,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isOn ? Colors.greenAccent : Colors.white24,
          boxShadow: isOn
              ? [BoxShadow(
                  color: Colors.greenAccent.withValues(alpha: 0.5), blurRadius: 6)]
              : [],
        ),
      ),
      const SizedBox(width: 12),
      Text(label, style: const TextStyle(color: Colors.white, fontSize: 14)),
      const Spacer(),
      Switch(
        value: isOn,
        activeTrackColor: Colors.greenAccent,
        onChanged: onChanged,
      ),
    ]);
  }
}

class _EnvStat extends StatelessWidget {
  final String label;
  final String value;
  const _EnvStat(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Text(value,
          style: const TextStyle(
              color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
      Text(label, style: const TextStyle(color: Colors.white38, fontSize: 11)),
    ]);
  }
}
