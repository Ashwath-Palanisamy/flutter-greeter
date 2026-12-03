import 'package:material_ui/material_ui.dart';

class ActionButtons extends StatefulWidget {
  final String name;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const new({
    super.key,
    required this.name,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  State<ActionButtons> createState() => _ActionButtonsState();
}

class _ActionButtonsState extends State<ActionButtons> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      scale: isHovered ? 1.06 : 1.0,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 74,
        height: 62,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Color.lerp(
            const Color(0xFF22242D),
            const Color(0xFF2A2C36),
            isHovered ? 1 : 0,
          ),
          border: Border.all(
            color: widget.color.withAlpha(isHovered ? 110 : 35),
          ),
          boxShadow: [
            BoxShadow(
              color: widget.color.withAlpha(isHovered ? 28 : 0),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Tooltip(
          message: widget.name,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onHover: (value) {
              setState(() {
                isHovered = value;
              });
            },
            onTap: widget.onTap,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(widget.icon, size: 18, color: widget.color),
                const SizedBox(height: 4),
                Text(
                  widget.name,
                  style: const TextStyle(
                    color: Color(0xFFDBDCE2),
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
