import 'package:material_ui/material_ui.dart';
import 'package:flutter_greetd/components/action_buttons.dart';
import 'package:flutter_greetd/services/control_service.dart';

class Leftpanel extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'POWER',
          style: TextStyle(
            color: Colors.white.withAlpha(130),
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.4,
          ),
        ),
        const Spacer(),
        ActionButtons(
          name: 'Sleep',
          icon: Icons.bedtime_outlined,
          color: const Color(0xFF9BB8E8),
          onTap: () => ControlService().controlServiceHelper('Sleep'),
        ),
        const SizedBox(width: 8),
        ActionButtons(
          name: 'Hibernate',
          icon: Icons.ac_unit,
          color: const Color(0xFF8FD4C2),
          onTap: () => ControlService().controlServiceHelper('Hibernate'),
        ),
        const SizedBox(width: 8),
        ActionButtons(
          name: 'Restart',
          icon: Icons.restart_alt,
          color: const Color(0xFFE7C98B),
          onTap: () => ControlService().controlServiceHelper('restart'),
        ),
        const SizedBox(width: 8),
        ActionButtons(
          name: 'Shutdown',
          icon: Icons.power_settings_new,
          color: const Color(0xFFE58F8F),
          onTap: () => ControlService().controlServiceHelper('Shutdown'),
        ),
      ],
    );
  }
}
