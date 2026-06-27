import 'package:flutter/material.dart';

class StoneWidget extends StatelessWidget {
  final int value;
  final double radius;
  final bool isLastMove;

  const StoneWidget({
    super.key,
    required this.value,
    required this.radius,
    this.isLastMove = false,
  });

  @override
  Widget build(BuildContext context) {
    if (value == 0) return const SizedBox.shrink();

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.3, -0.3),
          colors: value == 1
              ? [Colors.grey[400]!, Colors.black]
              : [Colors.white, Colors.grey[300]!],
          radius: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 3,
            offset: const Offset(1, 1),
          ),
        ],
      ),
      child: isLastMove
          ? Center(
              child: Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.red,
                ),
              ),
            )
          : null,
    );
  }
}
