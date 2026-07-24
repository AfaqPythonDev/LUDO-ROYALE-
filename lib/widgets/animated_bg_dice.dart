import 'dart:math';
import 'package:flutter/material.dart';

class AnimatedBgDice extends StatefulWidget {
  const AnimatedBgDice({super.key});

  @override
  State<AnimatedBgDice> createState() => _AnimatedBgDiceState();
}

class _AnimatedBgDiceState extends State<AnimatedBgDice> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        return Stack(
          children: [
            // Floating Dice 1 Top-Left
            Positioned(
              left: 30 + sin(t * 2 * pi) * 20,
              top: 80 + cos(t * 2 * pi) * 30,
              child: Transform.rotate(
                angle: t * 2 * pi,
                child: Opacity(
                  opacity: 0.08,
                  child: Icon(
                    Icons.casino,
                    size: 140,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            // Floating Dice 2 Bottom-Right
            Positioned(
              right: 20 + cos(t * 2 * pi) * 25,
              bottom: 120 + sin(t * 2 * pi) * 25,
              child: Transform.rotate(
                angle: -t * 2 * pi * 0.8,
                child: Opacity(
                  opacity: 0.07,
                  child: Icon(
                    Icons.casino,
                    size: 180,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
