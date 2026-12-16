import 'package:material_ui/material_ui.dart';

const ink = Color(0xFF13192A);
const muted = Color(0xFF535E71);
const green = Color(0xFF0D8548);
const mint = Color(0xFFE0F6E6);
const line = Color(0xFFEDF0F5);
const pale = Color(0xFFF1F3F8);

BoxDecoration surface({double radius = 18, Color color = Colors.white}) =>
    BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: line),
      boxShadow: const [
        BoxShadow(
          color: Color(0x071C3048),
          blurRadius: 12,
          offset: Offset(0, 3),
        ),
      ],
    );

class GreenButton extends StatelessWidget {
  const GreenButton(this.label, this.icon, this.onPressed, {super.key});
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      gradient: const LinearGradient(
        colors: [Color(0xFF2CB55E), green],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      boxShadow: const [
        BoxShadow(
          color: Color(0x23158748),
          blurRadius: 12,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 21),
      label: Text(label),
      style: TextButton.styleFrom(
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 19),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
  );
}

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.active, {super.key});
  final bool active;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: active ? mint : const Color(0xFFF0F1F4),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 9, color: active ? green : muted),
        const SizedBox(width: 5),
        Text(
          active ? 'Active' : 'Inactive',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 12,
            color: active ? green : muted,
          ),
        ),
      ],
    ),
  );
}
