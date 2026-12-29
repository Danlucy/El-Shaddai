import 'package:constants/constants.dart';
import 'package:flutter/material.dart';

/// Marks a booking that may share its time with other clashing bookings.
class ClashingBadge extends StatelessWidget {
  const ClashingBadge({super.key, this.iconOnly = false});

  /// Drops the label where there is little room, such as calendar cells.
  final bool iconOnly;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.tertiary;

    if (iconOnly) {
      return Icon(
        Icons.layers_outlined,
        size: 14,
        color: color,
        semanticLabel: 'Clashing',
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpac(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.layers_outlined, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            'Clashing',
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
