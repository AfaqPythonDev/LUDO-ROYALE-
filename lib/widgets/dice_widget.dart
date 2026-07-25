import 'dart:math';
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/enums.dart';

class DiceWidget extends StatefulWidget {
  final int value;
  final PlayerColor playerColor;
  final bool isRollable;
  final bool isRolling;
  final double size;
  final VoidCallback? onTap;

  const DiceWidget({
    super.key,
    required this.value,
    required this.playerColor,
    this.isRollable = false,
    this.isRolling = false,
    this.size = 56.0,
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
      duration: const Duration(milliseconds: 650),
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
    final playerGradient = AppTheme.getPlayerGradient(widget.playerColor);

    // Spec §3: Dice corner radius = 0.18 * dice size (~10dp)
    final double cornerRadius = widget.size * 0.18;

    return GestureDetector(
      onTap: widget.isRollable ? widget.onTap : null,
      behavior: HitTestBehavior.opaque,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: 48.0,
          minHeight: 48.0,
        ),
        child: Center(
          child: AnimatedBuilder(
            animation: _animController,
            builder: (context, child) {
              final rotation = widget.isRolling ? _rotationAnim.value : 0.0;
              final scale = widget.isRolling ? _scaleAnim.value : (widget.isRollable ? 1.08 : 1.0);

              return Transform.scale(
                scale: scale,
                child: Transform.rotate(
                  angle: rotation,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: widget.size,
                    height: widget.size,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(cornerRadius),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.5),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                        BoxShadow(
                          color: playerColor.withOpacity(0.6),
                          blurRadius: widget.isRollable ? 16 : 8,
                          spreadRadius: widget.isRollable ? 2 : 1,
                        ),
                        if (widget.isRollable)
                          BoxShadow(
                            color: AppTheme.accent.withOpacity(0.8),
                            blurRadius: 20,
                            spreadRadius: 3,
                          ),
                      ],
                      gradient: playerGradient,
                      border: Border.all(
                        color: widget.isRollable ? AppTheme.accent : Colors.white.withOpacity(0.9),
                        width: widget.isRollable ? 3.0 : 2.0,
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
        ),
      ),
    );
  }
}

class _DicePipsPainter extends CustomPainter {
  final int value;
  final Color themeColor;

  _DicePipsPainter(this.value, this.themeColor);

  @override
  void paint(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double cy = size.height / 2;
    final double r = size.width * 0.10;
    final double offset = size.width * 0.25;

    final Paint pipPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final Paint pipShadow = Paint()
      ..color = Colors.black.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    void drawPip(double x, double y) {
      canvas.drawCircle(Offset(x, y), r, pipPaint);
      canvas.drawCircle(Offset(x, y), r, pipShadow);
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
      oldDelegate.value != value || oldDelegate.themeColor != themeColor;
}
