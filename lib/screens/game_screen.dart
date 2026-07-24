import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/prefs.dart';
import '../core/theme.dart';
import '../logic/board_path.dart';
import '../logic/game_controller.dart';
import '../models/enums.dart';
import '../models/token.dart';
import '../widgets/board_painter.dart';
import '../widgets/dice_widget.dart';
import '../widgets/gold_button.dart';
import '../widgets/player_banner.dart';
import '../widgets/token_widget.dart';
import 'home_screen.dart';
import 'results_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  void _openPauseDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: AppTheme.accent, width: 2),
          ),
          title: const Center(
            child: Text(
              "GAME PAUSED",
              style: TextStyle(
                color: AppTheme.accent,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GoldButton(
                label: "RESUME",
                icon: Icons.play_arrow_rounded,
                onPressed: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 12),
              GoldButton(
                label: "RESTART GAME",
                icon: Icons.refresh_rounded,
                isSecondary: true,
                onPressed: () {
                  Navigator.of(context).pop();
                  final controller = Provider.of<GameController>(context, listen: false);
                  controller.initGame();
                },
              ),
              const SizedBox(height: 12),
              GoldButton(
                label: "QUIT TO HOME",
                icon: Icons.home_rounded,
                isSecondary: true,
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameController>(
      builder: (context, controller, child) {
        // Navigate to results screen on game over
        if (controller.phase == GamePhase.gameOver) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const ResultsScreen()),
            );
          });
        }

        final double screenWidth = MediaQuery.of(context).size.width;
        final double boardSize = screenWidth - 32.0;
        final double cellSize = boardSize / 15.0;

        final activeColors = controller.players.map((p) => p.color).toList();
        final currentPlayer = controller.currentPlayer;

        // Group tokens by cell position to handle stacking
        final Map<GridCell, List<TokenModel>> cellTokenMap = {};
        for (final token in controller.tokens) {
          final cell = BoardPath.getCellPosition(
            token.playerColor,
            token.state,
            token.stepCount,
            token.tokenIndex,
          );
          cellTokenMap.putIfAbsent(cell, () => []).add(token);
        }

        return WillPopScope(
          onWillPop: () async {
            _openPauseDialog();
            return false;
          },
          child: Scaffold(
            body: Container(
              decoration: const BoxDecoration(
                gradient: AppTheme.backgroundGradient,
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    // Top Bar: Pause (Left), Turn Banner (Center), Sound Toggle (Right)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Pause Button
                          IconButton(
                            icon: const Icon(Icons.pause_circle_filled_rounded, color: AppTheme.accent, size: 36),
                            onPressed: _openPauseDialog,
                          ),

                          // Active Player Turn Banner
                          PlayerBanner(
                            playerName: currentPlayer.name,
                            playerColor: currentPlayer.color,
                            isAI: currentPlayer.isComputer,
                          ),

                          // Sound Toggle Button
                          IconButton(
                            icon: Icon(
                              AppPrefs.soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                              color: AppTheme.accent,
                              size: 32,
                            ),
                            onPressed: () {
                              setState(() {
                                AppPrefs.setSoundEnabled(!AppPrefs.soundEnabled);
                              });
                            },
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),

                    // Toast Notification Overlay
                    if (controller.toastMessage != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceLight,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.accent, width: 1.5),
                          boxShadow: AppTheme.goldGlow,
                        ),
                        child: Text(
                          controller.toastMessage!,
                          style: const TextStyle(
                            color: AppTheme.accent,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),

                    // Centered Square 15x15 Ludo Board
                    Center(
                      child: Container(
                        width: boardSize,
                        height: boardSize,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.5),
                              blurRadius: 20,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            // CustomPainter Board Base
                            CustomPaint(
                              size: Size(boardSize, boardSize),
                              painter: BoardPainter(activeColors: activeColors),
                            ),

                            // Render Tokens on top of board
                            ...cellTokenMap.entries.expand((entry) {
                              final cell = entry.key;
                              final tokensOnCell = entry.value;

                              return List.generate(tokensOnCell.length, (idx) {
                                final token = tokensOnCell[idx];
                                final bool isMovable = controller.phase == GamePhase.waitingMove &&
                                    token.playerColor == currentPlayer.color &&
                                    !currentPlayer.isComputer;

                                // Offset multiple stacked tokens slightly
                                double offsetX = 0;
                                double offsetY = 0;
                                if (tokensOnCell.length > 1) {
                                  double angle = (2 * pi / tokensOnCell.length) * idx;
                                  offsetX = cos(angle) * (cellSize * 0.18);
                                  offsetY = sin(angle) * (cellSize * 0.18);
                                }

                                final double left = (cell.col * cellSize) + (cellSize * 0.05) + offsetX;
                                final double top = (cell.row * cellSize) + (cellSize * 0.05) + offsetY;
                                final double tokenSize = cellSize * 0.9;

                                return AnimatedPositioned(
                                  duration: const Duration(milliseconds: 120),
                                  curve: Curves.easeInOut,
                                  left: left,
                                  top: top,
                                  width: tokenSize,
                                  height: tokenSize,
                                  child: TokenWidget(
                                    color: token.playerColor,
                                    isMovable: isMovable,
                                    stackCount: tokensOnCell.length > 2 ? tokensOnCell.length : 1,
                                    onTap: isMovable ? () => controller.moveToken(token) : null,
                                  ),
                                );
                              });
                            }),
                          ],
                        ),
                      ),
                    ),

                    const Spacer(),

                    // Dice Section at Bottom
                    Padding(
                      padding: const EdgeInsets.only(bottom: 24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          DiceWidget(
                            value: controller.diceValue,
                            playerColor: currentPlayer.color,
                            isRollable: controller.phase == GamePhase.waitingRoll &&
                                !currentPlayer.isComputer,
                            isRolling: controller.phase == GamePhase.rolling,
                            onTap: () => controller.rollDice(),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            controller.phase == GamePhase.waitingRoll
                                ? (currentPlayer.isComputer ? "BOT IS THINKING..." : "TAP DICE TO ROLL!")
                                : (controller.phase == GamePhase.waitingMove ? "SELECT TOKEN TO MOVE" : ""),
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
