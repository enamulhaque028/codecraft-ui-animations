import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// The bag in the corner. Its number pops each time it changes.
class BagCounter extends StatelessWidget {
  const BagCounter({super.key, required this.count, required this.color});

  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Bag, $count ${count == 1 ? 'item' : 'items'}',
      liveRegion: true,
      excludeSemantics: true,
      child: Row(
        children: [
          Icon(Icons.shopping_bag_outlined, color: color, size: 24),
          const SizedBox(width: 6),
          TweenAnimationBuilder(
            key: ValueKey(count), // a new number starts a new pop
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOut,
            tween: Tween<double>(begin: count == 0 ? 1 : 0, end: 1),
            builder: (context, t, child) => Transform.scale(
              scale: 1 + .5 * sin(pi * t),
              child: child,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 12),
              child: Text(
                '$count',
                style: TextStyle(
                  color: color,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
