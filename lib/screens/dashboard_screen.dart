import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/imate_state.dart';
import '../widgets/status_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ImateState>(
      builder: (context, state, child) {
        if (state.connState == ConnState.disconnected &&
            state.health == null) {
          return Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.wifi_off, color: Colors.redAccent, size: 48),
              const SizedBox(height: 12),
              const Text('Cannot reach iMate',
                  style: TextStyle(color: Colors.white, fontSize: 16)),
              const SizedBox(height: 6),
              Text(state.lastError ?? '',
                  style: const TextStyle(color: Colors.white38, fontSize: 12)),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: state.refresh,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ]),
          );
        }

        final h = state.health;
        final m = state.mount;
        final p = state.ppb;

        return RefreshIndicator(
          onRefresh: state.refresh,
          color: Colors.blueAccent,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (state.lastError != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.orangeAccent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orangeAccent.withValues(alpha: 0.4)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.warning_amber, color: Colors.orangeAccent, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(state.lastError!,
                          style: const TextStyle(color: Colors.orangeAccent, fontSize: 12)),
                    ),
                  ]),
                ),
              if (h != null)
                StatusCard(
                  title: 'SYSTEM',
                  icon: Icons.developer_board,
                  child: Column(children: [
                    IndicatorRow(label: 'INDI Server', active: h.indiConnected),
                    IndicatorRow(label: 'Mount (HAE29B)', active: h.mountConnected),
                    IndicatorRow(label: 'Pegasus PPB', active: h.ppbConnected),
                    if (h.cpuTemp != null)
                      IndicatorRow(
                          label: 'CPU Temp',
                          active: (h.cpuTemp ?? 0) < 75,
                          value: '${h.cpuTemp!.toStringAsFixed(1)}°C'),
                    if (h.cpuPercent != null)
                      IndicatorRow(
                          label: 'CPU Load',
                          active: (h.cpuPercent ?? 0) < 85,
                          value: '${h.cpuPercent!.toStringAsFixed(0)}%'),
                  ]),
                ),
              if (h != null) const SizedBox(height: 12),
              if (m != null)
                StatusCard(
                  title: 'MOUNT',
                  icon: Icons.adjust,
                  child: Column(children: [
                    IndicatorRow(
                        label: 'State',
                        active: !m.parked,
                        value: m.parked ? 'Parked' : m.state),
                    IndicatorRow(label: 'Tracking', active: m.tracking),
                    if (m.raHours != null)
                      IndicatorRow(
                          label: 'RA', active: true, value: _raToString(m.raHours!)),
                    if (m.decDegs != null)
                      IndicatorRow(
                          label: 'DEC',
                          active: true,
                          value: '${m.decDegs!.toStringAsFixed(4)}°'),
                    IndicatorRow(
                        label: 'Slew Rate', active: true, value: '${m.slewRate}/9'),
                  ]),
                ),
              if (m != null) const SizedBox(height: 12),
              if (p != null)
                StatusCard(
                  title: 'PEGASUS PPB',
                  icon: Icons.bolt,
                  child: Column(children: [
                    if (p.voltage != null)
                      IndicatorRow(
                          label: 'Voltage',
                          active: true,
                          value: '${p.voltage!.toStringAsFixed(1)} V'),
                    if (p.current != null)
                      IndicatorRow(
                          label: 'Current',
                          active: true,
                          value: '${p.current!.toStringAsFixed(2)} A'),
                    IndicatorRow(
                        label: 'Dew A', active: p.dewA > 0, value: '${p.dewA}%'),
                    IndicatorRow(
                        label: 'Dew B', active: p.dewB > 0, value: '${p.dewB}%'),
                    IndicatorRow(label: 'Auto-Dew', active: p.autoDew),
                    if (p.temperature != null)
                      IndicatorRow(
                          label: 'Temperature',
                          active: true,
                          value: '${p.temperature!.toStringAsFixed(1)}°C'),
                    if (p.humidity != null)
                      IndicatorRow(
                          label: 'Humidity',
                          active: true,
                          value: '${p.humidity!.toStringAsFixed(0)}%'),
                    if (p.dewpoint != null)
                      IndicatorRow(
                          label: 'Dewpoint',
                          active: true,
                          value: '${p.dewpoint!.toStringAsFixed(1)}°C'),
                  ]),
                ),
            ],
          ),
        );
      },
    );
  }

  String _raToString(double raHours) {
    final h = raHours.floor();
    final m = ((raHours - h) * 60).floor();
    final s = (((raHours - h) * 60 - m) * 60).round();
    return '${h.toString().padLeft(2, '0')}h ${m.toString().padLeft(2, '0')}m ${s.toString().padLeft(2, '0')}s';
  }
}
