import 'dart:math';
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/enums.dart';

class TokenWidget extends StatefulWidget {
  final PlayerColor color;
  final bool isMovable;
  final int stackCount;
  final bool enableColorblindSymbols;
  final double? size;
  final VoidCallback? onTap;

  const TokenWidget({
    super.key,
    required this.color,
    this.isMovable = false,
    this.stackCount = 1,
    this.enableColorblindSymbols = true,
    this.size,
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

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.12).animate(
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

  IconData _getAccessibilitySymbol(PlayerColor color) {
    switch (color) {
      case PlayerColor.red:
        return Icons.circle;
      case PlayerColor.green:
        return Icons.change_history_rounded; // Triangle
      case PlayerColor.yellow:
        return Icons.square_rounded;
      case PlayerColor.blue:
        return Icons.star_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = AppTheme.getPlayerColor(widget.color);
    final bool isBlockade = widget.stackCount >= 2;
    final double visualSize = widget.size ?? 22.0;

    final double borderWidth = isBlockade ? max(2.0, visualSize * 0.10) : max(1.5, visualSize * 0.08);
    final double innerDotSize = isBlockade ? (visualSize * 0.52) : (visualSize * 0.44);
    final double symbolSize = max(6.0, visualSize * 0.28);
    final double fontSize = max(8.0, visualSize * 0.26);
    final double shieldSize = max(8.0, visualSize * 0.32);

    return GestureDetector(
      onTap: widget.onTap,
      behavior: widget.onTap != null ? HitTestBehavior.opaque : HitTestBehavior.deferToChild,
      child: Center(
        child: AnimatedBuilder(
          animation: _pulseController,
          builder: (context, child) {
            final scale = widget.isMovable ? _scaleAnimation.value : 1.0;

            return Transform.scale(
              scale: scale,
              child: SizedBox(
                width: visualSize,
                height: visualSize,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.4),
                        blurRadius: visualSize * 0.18,
                        offset: Offset(visualSize * 0.06, visualSize * 0.12),
                      ),
                      if (widget.isMovable)
                        BoxShadow(
                          color: AppTheme.accent.withOpacity(0.85),
                          blurRadius: visualSize * 0.4,
                          spreadRadius: visualSize * 0.12,
                        ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isBlockade
                                ? AppTheme.accent
                                : (widget.isMovable ? AppTheme.accent : Colors.white),
                            width: borderWidth,
                          ),
                          gradient: RadialGradient(
                            center: const Alignment(-0.35, -0.35),
                            radius: 0.85,
                            colors: [
                              Color.alphaBlend(Colors.white.withOpacity(0.55), baseColor),
                              baseColor,
                              Color.alphaBlend(Colors.black.withOpacity(0.4), baseColor),
                            ],
                          ),
                        ),
                        child: Center(
                          child: Container(
                            width: innerDotSize,
                            height: innerDotSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isBlockade ? AppTheme.surface : Colors.white.withOpacity(0.88),
                              border: isBlockade ? Border.all(color: AppTheme.accent, width: 1.0) : null,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.25),
                                  blurRadius: 2,
                                  offset: const Offset(1, 1),
                                ),
                              ],
                            ),
                            child: isBlockade
                                ? Center(
                                    child: Text(
                                      "${widget.stackCount}",
                                      style: TextStyle(
                                        color: AppTheme.accent,
                                        fontSize: fontSize,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  )
                                : (widget.enableColorblindSymbols
                                    ? Center(
                                        child: Icon(
                                          _getAccessibilitySymbol(widget.color),
                                          size: symbolSize,
                                          color: baseColor,
                                        ),
                                      )
                                    : null),
                          ),
                        ),
                      ),
                      if (isBlockade)
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            padding: const EdgeInsets.all(1.5),
                            decoration: const BoxDecoration(
                              color: AppTheme.accent,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.shield_rounded,
                              size: shieldSize,
                              color: Colors.black,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
