import 'package:material_ui/material_ui.dart';

class Rightpanel extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xFFE7C98B).withAlpha(20),
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(
            Icons.nightlight_round,
            color: Color(0xFFE7C98B),
            size: 21,
          ),
        ),
        const SizedBox(width: 13),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'Sign in to continue',
                style: TextStyle(color: Color(0xFF9A9BA5), fontSize: 12),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF9ECCB0).withAlpha(16),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            children: [
              Icon(Icons.circle, size: 7, color: Color(0xFF9ECCB0)),
              SizedBox(width: 6),
              Text(
                'READY',
                style: TextStyle(
                  color: Color(0xFF9ECCB0),
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
