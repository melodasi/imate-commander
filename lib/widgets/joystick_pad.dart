import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/imate_state.dart';

class JoystickPad extends StatelessWidget {
  final ImateState state;
  const JoystickPad({super.key, required this.state});

  Widget _btn(IconData icon, String direction) {
    final enabled = !state.commandInFlight;
    return IgnorePointer(
      ignoring: !enabled,
      child: AnimatedOpacity(
        opacity: enabled ? 1 : 0.45,
        duration: const Duration(milliseconds: 150),
        child: GestureDetector(
          onTapDown: (_) => ApiService.mountMotionStart(direction),
          onTapUp: (_) => ApiService.mountMotionStop(direction),
          onTapCancel: () => ApiService.mountMotionStop(direction),
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A3E),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.blueAccent.withValues(alpha: 0.4),
              ),
            ),
            child: Icon(icon, color: Colors.blueAccent, size: 28),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _btn(Icons.keyboard_arrow_up_rounded, 'N'),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _btn(Icons.keyboard_arrow_left_rounded, 'W'),
            const SizedBox(width: 8),
            IgnorePointer(
              ignoring: state.commandInFlight,
              child: AnimatedOpacity(
                opacity: state.commandInFlight ? 0.45 : 1,
                duration: const Duration(milliseconds: 150),
                child: GestureDetector(
                  onTap: ApiService.mountAbort,
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: const Color(0xFF3E2A2A),
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(
                        color: Colors.redAccent.withValues(alpha: 0.5),
                      ),
                    ),
                    child: const Icon(
                      Icons.stop_rounded,
                      color: Colors.redAccent,
                      size: 28,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            _btn(Icons.keyboard_arrow_right_rounded, 'E'),
          ],
        ),
        const SizedBox(height: 8),
        _btn(Icons.keyboard_arrow_down_rounded, 'S'),
      ],
    );
  }
}
