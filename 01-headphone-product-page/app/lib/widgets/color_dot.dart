import 'package:material_ui/material_ui.dart';

/// A round colour button. The chosen one has a ring.
class ColorDot extends StatelessWidget {
  const ColorDot({
    super.key,
    required this.name,
    required this.color,
    required this.ink,
    required this.isSelected,
    required this.onPick,
  });

  final String name;
  final Color color;
  final Color ink;
  final bool isSelected;

  /// Gets the middle of this dot on screen: the new colour starts there.
  final void Function(Offset center) onPick;

  void _pick(BuildContext context) {
    final box = context.findRenderObject()! as RenderBox;
    onPick(box.localToGlobal(box.size.center(Offset.zero)));
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: name,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _pick(context),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 44,
          height: 44,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              width: 2.5,
              color: isSelected ? ink : ink.withValues(alpha: 0),
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              border: Border.all(width: 2, color: ink),
            ),
          ),
        ),
      ),
    );
  }
}
