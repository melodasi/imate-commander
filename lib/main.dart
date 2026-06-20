import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'services/imate_state.dart';
import 'screens/dashboard_screen.dart';
import 'screens/mount_screen.dart';
import 'screens/power_screen.dart';
import 'screens/sequence_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(
    ChangeNotifierProvider(
      create: (_) => ImateState(),
      child: const ImateCommanderApp(),
    ),
  );
}

class ImateCommanderApp extends StatelessWidget {
  const ImateCommanderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'iMate Commander',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF12121E),
        colorScheme: const ColorScheme.dark(
          primary: Colors.blueAccent,
          surface: Color(0xFF1E1E2E),
        ),
        useMaterial3: true,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blueAccent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ),
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _screens = [
    DashboardScreen(),
    MountScreen(),
    PowerScreen(),
    SequenceScreen(),
  ];

  static const _tabs = [
    NavigationDestination(
        icon: Icon(Icons.dashboard_outlined),
        selectedIcon: Icon(Icons.dashboard),
        label: 'Dashboard'),
    NavigationDestination(
        icon: Icon(Icons.adjust_outlined),
        selectedIcon: Icon(Icons.adjust),
        label: 'Mount'),
    NavigationDestination(
        icon: Icon(Icons.bolt_outlined),
        selectedIcon: Icon(Icons.bolt),
        label: 'Power'),
    NavigationDestination(
        icon: Icon(Icons.play_circle_outline),
        selectedIcon: Icon(Icons.play_circle),
        label: 'Sequence'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Row(children: [
          Icon(Icons.star, color: Colors.blueAccent, size: 20),
          SizedBox(width: 8),
          Text('iMate Commander',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600)),
        ]),
        actions: [
          Consumer<ImateState>(
            builder: (context, state, child) => _ConnBadge(state: state),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _screens[_index],
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF1A1A2E),
        indicatorColor: Colors.blueAccent.withValues(alpha: 0.2),
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: _tabs,
      ),
    );
  }
}

class _ConnBadge extends StatelessWidget {
  final ImateState state;
  const _ConnBadge({required this.state});

  @override
  Widget build(BuildContext context) {
    final Color dot;
    final String label;
    switch (state.connState) {
      case ConnState.connected:
        dot = Colors.greenAccent;
        label = '192.168.3.62';
      case ConnState.connecting:
        dot = Colors.orangeAccent;
        label = 'Connecting…';
      case ConnState.disconnected:
        dot = Colors.redAccent;
        label = 'Offline';
    }
    return GestureDetector(
      onTap: () => state.refresh(),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: dot.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: dot.withValues(alpha: 0.5)),
        ),
        child: Row(children: [
          Icon(Icons.circle, color: dot, size: 8),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: dot, fontSize: 11)),
        ]),
      ),
    );
  }
}
