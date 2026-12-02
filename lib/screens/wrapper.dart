import 'package:flutter/services.dart';
import 'package:flutter_greetd/screens/login/loginwrapper.dart';
import 'package:flutter_greetd/screens/screensaver.dart';
import 'package:material_ui/material_ui.dart';

class Wrapper extends StatefulWidget {
  const new({super.key});

  @override
  State<Wrapper> createState() => _WrapperState();
}

class _WrapperState extends State<Wrapper> {
  bool isUnlocked = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Focus(
        autofocus: true,
        onKeyEvent: (node, event) {
          if (event is! KeyDownEvent) {
            return KeyEventResult.ignored;
          }
          if (event.logicalKey == LogicalKeyboardKey.escape) {
            setState(() {
              isUnlocked = false;
            });
            return KeyEventResult.handled;
          }
          if (!isUnlocked) {
            setState(() {
              isUnlocked = true;
            });
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: Stack(
          children: [
            const Screensaver(),
            IgnorePointer(
              ignoring: !isUnlocked,
              child: AnimatedOpacity(
                opacity: isUnlocked ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 360),
                curve: Curves.easeOut,
                child: AnimatedSlide(
                  offset: isUnlocked ? Offset.zero : const Offset(0, 0.035),
                  duration: const Duration(milliseconds: 420),
                  curve: Curves.easeOutCubic,
                  child: const Center(child: Loginscreen()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
