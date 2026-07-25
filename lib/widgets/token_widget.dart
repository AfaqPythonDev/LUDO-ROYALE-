import 'dart:math';
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/enums.dart';

class TokenWidget extends StatefulWidget {
  final PlayerColor color;
  final bool isMovable;
  final int stackCount;
  final bool enableColorblindSymbols;
  final VoidCallback? onTap;

  const TokenWidget({
    super.key,
    required this.color,
    this.isMovable = false,
    this.stackCount = 1,
    this.enableColorblindSymbols = true,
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

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.18).animate(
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

    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: ConstrainedBox(
        // Spec §3: Minimum accessible touch target is 48 pt / 48 dp
        constraints: const BoxConstraints(
          minWidth: 48.0,
          minHeight: 48.0,
        ),
        child: Center(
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
                            width: isBlockade ? 3.0 : 2.5,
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
                            width: isBlockade ? 14 : 10,
                            height: isBlockade ? 14 : 10,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isBlockade ? AppTheme.surface : Colors.white.withOpacity(0.85),
                              border: isBlockade ? Border.all(color: AppTheme.accent, width: 1.2) : null,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 2,
                                  offset: const Offset(1, 1),
                                ),
                              ],
                            ),
                            child: isBlockade
                                ? Center(
                                    child: Text(
                                      "${widget.stackCount}",
                                      style: const TextStyle(
                                        color: AppTheme.accent,
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  )
                                : (widget.enableColorblindSymbols
                                    ? Center(
                                        child: Icon(
                                          _getAccessibilitySymbol(widget.color),
                                          size: 7,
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
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: AppTheme.accent,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.shield_rounded,
                              size: 10,
                              color: Colors.black,
                            ),
                          ),
                        ),
                    ],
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
