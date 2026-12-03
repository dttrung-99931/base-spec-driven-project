import 'package:flutter/material.dart';

/// Shared page-indicator dots used by Overview carousels.
class CarouselDots extends StatelessWidget {
  const CarouselDots({
    super.key,
    required this.itemCount,
    required this.currentIndex,
    required this.colorForIndex,
    required this.onDotTap,
    this.trailing,
  });

  final int itemCount;
  final int currentIndex;
  final Color Function(int index, {required bool active}) colorForIndex;
  final ValueChanged<int> onDotTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final showDots = itemCount > 1;
    return SizedBox(
      height: 22,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (showDots)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(itemCount, (index) {
                final active = index == currentIndex;
                return GestureDetector(
                  onTap: () => onDotTap(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    width: active ? 8 : 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: colorForIndex(index, active: active),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                );
              }),
            ),
          if (trailing != null)
            Align(
              alignment: Alignment.centerRight,
              child: trailing!,
            ),
        ],
      ),
    );
  }
}
