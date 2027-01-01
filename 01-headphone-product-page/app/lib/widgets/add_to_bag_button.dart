import 'package:material_ui/material_ui.dart';

/// Turns from a soft rectangle into a pill while it says "Added to bag".
class AddToBagButton extends StatelessWidget {
  const AddToBagButton({
    super.key,
    required this.isAdded,
    required this.color,
    required this.textColor,
    required this.onPressed,
  });

  final bool isAdded;
  final Color color;
  final Color textColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
      tween: Tween<double>(end: isAdded ? 29 : 14),
      builder: (context, radius, _) => _buildButton(radius),
    );
  }

  Widget _buildButton(double radius) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: textColor,
        fixedSize: const Size.fromHeight(58),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
        textStyle: const TextStyle(
          fontFamily: 'Onest',
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
        animationDuration: Duration.zero,
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: Text(
          isAdded ? 'Added to bag' : 'Add to bag',
          key: ValueKey(isAdded),
        ),
      ),
    );
  }
}
