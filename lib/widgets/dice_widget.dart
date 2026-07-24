import 'dart:math';
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/enums.dart';

class DiceWidget extends StatefulWidget {
  final int value;
  final PlayerColor playerColor;
  final bool isRollable;
  final bool isRolling;
  final VoidCallback? onTap;

  const DiceWidget({
    super.key,
    required this.value,
    required this.playerColor,
    this.isRollable = false,
    this.isRolling = false,
    this.onTap,
  });

  @override
  State<DiceWidget> createState() => _DiceWidgetState();
}

class _DiceWidgetState extends State<DiceWidget> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _rotationAnim;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _rotationAnim = Tween<double>(begin: 0, end: 4 * pi).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOutBack),
    );

    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.25), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.25, end: 1.0), weight: 50),
    ]).animate(_animController);
  }

  @override
  void didUpdateWidget(covariant DiceWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRolling && !oldWidget.isRolling) {
      _animController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final playerColor = AppTheme.getPlayerColor(widget.playerColor);

    return GestureDetector(
      onTap: widget.isRollable ? widget.onTap : null,
      child: AnimatedBuilder(
        animation: _animController,
        builder: (context, child) {
          final rotation = widget.isRolling ? _rotationAnim.value : 0.0;
          final scale = widget.isRolling ? _scaleAnim.value : (widget.isRollable ? 1.05 : 1.0);

          return Transform.scale(
            scale: scale,
            child: Transform.rotate(
              angle: rotation,
              child: Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                    if (widget.isRollable)
                      BoxShadow(
                        color: AppTheme.accent.withOpacity(0.7),
                        blurRadius: 18,
                        spreadRadius: 2,
                      ),
                    BoxShadow(
                      color: playerColor.withOpacity(0.5),
                      blurRadius: 14,
                      spreadRadius: 1,
                    ),
                  ],
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFFFFFFF),
                      Color(0xFFF0F0F5),
                      Color(0xFFD8D9E5),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color: widget.isRollable ? AppTheme.accent : playerColor,
                    width: 3,
                  ),
                ),
                child: CustomPaint(
                  painter: _DicePipsPainter(widget.value, playerColor),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DicePipsPainter extends CustomPainter {
  final int value;
  final Color pipsColor;

  _DicePipsPainter(this.value, this.pipsColor);

  @override
  void paint(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double cy = size.height / 2;
    final double r = size.width * 0.11;
    final double offset = size.width * 0.25;

    final Paint pipPaint = Paint()
      ..color = AppTheme.surface
      ..style = PaintingStyle.fill;

    final Paint pipInnerGlow = Paint()
      ..color = pipsColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    void drawPip(double x, double y) {
      canvas.drawCircle(Offset(x, y), r, pipPaint);
      canvas.drawCircle(Offset(x, y), r, pipInnerGlow);
    }

    if (value == 1) {
      drawPip(cx, cy);
    } else if (value == 2) {
      drawPip(cx - offset, cy - offset);
      drawPip(cx + offset, cy + offset);
    } else if (value == 3) {
      drawPip(cx - offset, cy - offset);
      drawPip(cx, cy);
      drawPip(cx + offset, cy + offset);
    } else if (value == 4) {
      drawPip(cx - offset, cy - offset);
      drawPip(cx + offset, cy - offset);
      drawPip(cx - offset, cy + offset);
      drawPip(cx + offset, cy + offset);
    } else if (value == 5) {
      drawPip(cx - offset, cy - offset);
      drawPip(cx + offset, cy - offset);
      drawPip(cx, cy);
      drawPip(cx - offset, cy + offset);
      drawPip(cx + offset, cy + offset);
    } else if (value == 6) {
      drawPip(cx - offset, cy - offset);
      drawPip(cx + offset, cy - offset);
      drawPip(cx - offset, cy);
      drawPip(cx + offset, cy);
      drawPip(cx - offset, cy + offset);
      drawPip(cx + offset, cy + offset);
    }
  }

  @override
  bool shouldRepaint(covariant _DicePipsPainter oldDelegate) =>
      oldDelegate.value != value || oldDelegate.pipsColor != pipsColor;
}
