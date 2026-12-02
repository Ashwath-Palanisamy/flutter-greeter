import 'package:flutter_greetd/screens/login/centerpanel.dart';
import 'package:flutter_greetd/screens/login/leftpanel.dart';
import 'package:flutter_greetd/screens/login/rightpanel.dart';
import 'package:material_ui/material_ui.dart';

class Loginscreen extends StatefulWidget {
  const new({super.key});

  @override
  State<Loginscreen> createState() => _LoginscreenState();
}

class _LoginscreenState extends State<Loginscreen> {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth < 620
            ? constraints.maxWidth * 0.92
            : 540.0;
        final height = constraints.maxHeight < 620
            ? constraints.maxHeight * 0.9
            : 570.0;
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: const Color(0xF016171D),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withAlpha(28)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(110),
                blurRadius: 38,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(26, 24, 26, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Rightpanel(),
              const SizedBox(height: 10),
              Divider(color: Colors.white.withAlpha(20), height: 1),
              const Centerpanel(),
              Divider(color: Colors.white.withAlpha(20), height: 1),
              const SizedBox(height: 16),
              const Leftpanel(),
            ],
          ),
        );
      },
    );
  }
}
