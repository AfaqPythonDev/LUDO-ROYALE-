import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/enums.dart';

class PlayerCard extends StatefulWidget {
  final String playerName;
  final PlayerColor playerColor;
  final bool isAI;
  final bool isActiveTurn;
  final int finishedTokens;
  final Widget? diceWidget;
  final bool alignRight; // If true, layout puts dice on left and card on right (for top-right & bottom-right corners)

  const PlayerCard({
    super.key,
    required this.playerName,
    required this.playerColor,
    this.isAI = false,
    this.isActiveTurn = false,
    this.finishedTokens = 0,
    this.diceWidget,
    this.alignRight = false,
  });

  @override
  State<PlayerCard> createState() => _PlayerCardState();
}

class _PlayerCardState extends State<PlayerCard> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 4.0, end: 14.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = AppTheme.getPlayerColor(widget.playerColor);

    final cardChild = AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final double blurRadius = widget.isActiveTurn ? _glowAnimation.value : 4.0;
        final double spreadRadius = widget.isActiveTurn ? 2.0 : 0.0;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: widget.isActiveTurn ? AppTheme.surfaceLight : AppTheme.surface.withOpacity(0.85),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: widget.isActiveTurn ? themeColor : themeColor.withOpacity(0.4),
              width: widget.isActiveTurn ? 2.5 : 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.isActiveTurn ? themeColor.withOpacity(0.6) : Colors.black.withOpacity(0.3),
                blurRadius: blurRadius,
                spreadRadius: spreadRadius,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Avatar Icon
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppTheme.getPlayerGradient(widget.playerColor),
                  boxShadow: [
                    BoxShadow(
                      color: themeColor.withOpacity(0.5),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    widget.isAI ? Icons.smart_toy_rounded : Icons.person_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Player Info
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 80),
                        child: Text(
                          widget.playerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: widget.isActiveTurn ? Colors.white : AppTheme.textSecondary,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      if (widget.isAI) ...[
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                          decoration: BoxDecoration(
                            color: AppTheme.accent.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            "BOT",
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.accent,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),

                  // Home Tokens Progress Dots
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(4, (index) {
                      final bool isHome = index < widget.finishedTokens;
                      return Container(
                        margin: const EdgeInsets.only(right: 3),
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isHome ? themeColor : Colors.white.withOpacity(0.2),
                          border: Border.all(
                            color: isHome ? Colors.white : themeColor.withOpacity(0.5),
                            width: 0.8,
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );

    // Layout arrangement: If alignRight is true, Dice is on left and Card is on right.
    // Otherwise, Card is on left and Dice is on right.
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: widget.alignRight
          ? [
              if (widget.diceWidget != null) ...[
                widget.diceWidget!,
                const SizedBox(width: 8),
              ],
              cardChild,
            ]
          : [
              cardChild,
              if (widget.diceWidget != null) ...[
                const SizedBox(width: 8),
                widget.diceWidget!,
              ],
            ],
    );
  }
}
