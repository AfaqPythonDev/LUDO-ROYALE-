import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/enums.dart';

class PlayerCard extends StatefulWidget {
  final String playerName;
  final PlayerColor playerColor;
  final bool isAI;
  final bool isActiveTurn;
  final int finishedTokens;
  final int score;
  final Widget? diceWidget;
  final bool alignRight; // true for top-right and bottom-right corners

  const PlayerCard({
    super.key,
    required this.playerName,
    required this.playerColor,
    this.isAI = false,
    this.isActiveTurn = false,
    this.finishedTokens = 0,
    this.score = 0,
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

    _glowAnimation = Tween<double>(begin: 3.0, end: 12.0).animate(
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

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final double blurRadius = widget.isActiveTurn ? _glowAnimation.value : 4.0;

        // Player Info section (Avatar Pin + Name + Home Dots & Score)
        final infoSection = Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Avatar Pin Icon
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppTheme.getPlayerGradient(widget.playerColor),
                    boxShadow: [
                      BoxShadow(
                        color: themeColor.withOpacity(0.5),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(
                      widget.isAI ? Icons.smart_toy_rounded : Icons.location_on_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 6),

                // Player Name & Finished Tokens + Score
                Flexible(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.playerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: widget.isActiveTurn ? Colors.white : AppTheme.textSecondary,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          if (widget.score > 0)
                            Text(
                              "${widget.score}p",
                              style: const TextStyle(
                                color: AppTheme.accent,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(4, (index) {
                          final bool isHome = index < widget.finishedTokens;
                          return Container(
                            margin: const EdgeInsets.only(right: 2),
                            width: 6,
                            height: 6,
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
                ),
              ],
            ),
          ),
        );

        // Integrated Square Dice Slot inside the box container
        final diceSlot = SizedBox.square(
          dimension: 42,
          child: Container(
            margin: const EdgeInsets.all(1),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: widget.isActiveTurn ? Colors.transparent : const Color(0xFFFAF0E6).withOpacity(0.15),
              border: widget.isActiveTurn
                  ? null
                  : Border.all(
                      color: themeColor.withOpacity(0.35),
                      width: 1.2,
                    ),
            ),
            child: Center(
              child: widget.isActiveTurn && widget.diceWidget != null
                  ? widget.diceWidget!
                  : Icon(
                      Icons.casino_outlined,
                      size: 20,
                      color: themeColor.withOpacity(0.4),
                    ),
            ),
          ),
        );

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 154,
          height: 54,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: widget.isActiveTurn ? AppTheme.surfaceLight : AppTheme.surface.withOpacity(0.85),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: widget.isActiveTurn ? AppTheme.accent : themeColor.withOpacity(0.4),
              width: widget.isActiveTurn ? 2.5 : 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.isActiveTurn ? themeColor.withOpacity(0.6) : Colors.black.withOpacity(0.3),
                blurRadius: blurRadius,
                spreadRadius: widget.isActiveTurn ? 2 : 0,
              ),
            ],
          ),
          child: Row(
            children: widget.alignRight
                ? [diceSlot, infoSection]
                : [infoSection, diceSlot],
          ),
        );
      },
    );
  }
}
