import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/enums.dart';

class TokenWidget extends StatefulWidget {
  final PlayerColor color;
  final bool isMovable;
  final int stackCount;
  final VoidCallback? onTap;

  const TokenWidget({
    super.key,
    required this.color,
    this.isMovable = false,
    this.stackCount = 1,
    this.onTap,
  });

  @override
  State<TokenWidget> createState() => _TokenWidgetState();
}

class _TokenWidgetState extends State<TokenWidget> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    if (widget.isMovable) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant TokenWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isMovable && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.isMovable && _pulseController.isAnimating) {
      _pulseController.stop();
      _pulseController.reset();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = AppTheme.getPlayerColor(widget.color);

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          final scale = widget.isMovable ? _scaleAnimation.value : 1.0;

          return Transform.scale(
            scale: scale,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  // Dark drop shadow beneath token
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 6,
                    offset: const Offset(2, 4),
                  ),
                  if (widget.isMovable)
                    BoxShadow(
                      color: AppTheme.accent.withOpacity(0.8),
                      blurRadius: 14,
                      spreadRadius: 3,
                    ),
                ],
              ),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: widget.isMovable ? AppTheme.accent : Colors.white,
                    width: 2.5,
                  ),
                  gradient: RadialGradient(
                    center: const Alignment(-0.35, -0.35),
                    radius: 0.85,
                    colors: [
                      Color.alphaBlend(Colors.white.withOpacity(0.5), baseColor),
                      baseColor,
                      Color.alphaBlend(Colors.black.withOpacity(0.35), baseColor),
                    ],
                  ),
                ),
                child: Center(
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.85),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 2,
                          offset: const Offset(1, 1),
                        ),
                      ],
                    ),
                    child: widget.stackCount > 1
                        ? Center(
                            child: Text(
                              "${widget.stackCount}",
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          )
                        : null,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
