import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/prefs.dart';
import '../core/theme.dart';
import '../logic/board_path.dart';
import '../logic/game_controller.dart';
import '../models/enums.dart';
import '../models/player.dart';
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

  Widget _buildCornerSlot(GameController controller, PlayerColor color, {required bool alignRight, required double cellSize}) {
    PlayerModel? player;
    for (final p in controller.players) {
      if (p.color == color) {
        player = p;
        break;
      }
    }

    if (player == null) {
      return const SizedBox(width: 154, height: 54);
    }

    final bool isActiveTurn = controller.currentPlayer.color == color;
    final int finishedTokens = controller.tokens.where((t) => t.playerColor == color && t.isFinished).length;

    final bool isRollable = controller.phase == GamePhase.waitingRoll && !controller.currentPlayer.isComputer;
    final bool isRolling = controller.phase == GamePhase.rolling;

    // Square Dice Face size matching PlayerCard slot (42 dp)
    const double diceSize = 38.0;

    Widget? diceWidget;
    if (isActiveTurn && controller.phase != GamePhase.startingRoll) {
      diceWidget = AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
        child: DiceWidget(
          key: ValueKey("dice_${color.name}_${controller.diceValue}_${isRollable}_$isRolling"),
          value: controller.diceValue,
          playerColor: color,
          isRollable: isRollable,
          isRolling: isRolling,
          size: diceSize,
          onTap: () => controller.rollDice(),
        ),
      );
    }

    return PlayerCard(
      playerName: player.name,
      playerColor: color,
      isAI: player.isComputer,
      isActiveTurn: isActiveTurn,
      finishedTokens: finishedTokens,
      score: player.score,
      diceWidget: diceWidget,
      alignRight: alignRight,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameController>(
      builder: (context, controller, child) {
        if (controller.phase == GamePhase.gameOver) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const ResultsScreen()),
            );
          });
        }

        // Spec §1: Dynamic Board Sizing Formula
        // padding = 12; available = min(screenW - 24, screenH - topPanel - bottomPanel); cap at 600dp on tablets
        final double screenW = MediaQuery.of(context).size.width;
        final double screenH = MediaQuery.of(context).size.height;
        final double safeTop = MediaQuery.of(context).padding.top;
        final double safeBottom = MediaQuery.of(context).padding.bottom;
        const double padding = 12.0;

        final double availableW = screenW - (padding * 2);
        final double availableH = screenH - safeTop - safeBottom - 210.0; // Subtract panels & header space
        final double rawBoardSize = min(availableW, availableH);

        // Cap board at 600 dp on tablets (Spec §1)
        final double boardSize = min(rawBoardSize, 600.0).floorToDouble();
        final double cellSize = boardSize / 15.0; // CELL = BOARD / 15

        final activeColors = controller.players.map((p) => p.color).toList();
        final currentPlayer = controller.currentPlayer;

        // Group stationary tokens (excluding animatingToken) by cell position for stable stacking
        final Map<GridCell, List<TokenModel>> stationaryCellMap = {};
        for (final token in controller.tokens) {
          if (token == controller.animatingToken) continue;
          final cell = BoardPath.getCellPosition(
            token.playerColor,
            token.state,
            token.stepCount,
            token.tokenIndex,
          );
          stationaryCellMap.putIfAbsent(cell, () => []).add(token);
        }

        // Sort stationary tokens on each cell deterministically so layout slots remain fixed
        stationaryCellMap.forEach((cell, tokenList) {
          tokenList.sort((a, b) {
            int cmp = a.playerColor.index.compareTo(b.playerColor.index);
            if (cmp != 0) return cmp;
            return a.tokenIndex.compareTo(b.tokenIndex);
          });
        });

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
                    // Top Bar Header
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.pause_circle_filled_rounded, color: AppTheme.accent, size: 34),
                            onPressed: _openPauseDialog,
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppTheme.surface.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppTheme.accent.withOpacity(0.4), width: 1.5),
                              boxShadow: AppTheme.goldGlow,
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.military_tech_rounded, color: AppTheme.accent, size: 20),
                                SizedBox(width: 6),
                                Text(
                                  "LUDO ROYALE",
                                  style: TextStyle(
                                    color: AppTheme.accent,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              AppPrefs.soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                              color: AppTheme.accent,
                              size: 30,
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

                    // Turn Timer Progress Bar
                    if (controller.turnSecondsRemaining > 0 && controller.rulesConfig.turnTimeLimitSeconds > 0)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 2.0),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.timer_rounded, color: AppTheme.accent, size: 14),
                                const SizedBox(width: 4),
                                Text(
                                  "${controller.turnSecondsRemaining}s",
                                  style: const TextStyle(
                                    color: AppTheme.accent,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: controller.turnSecondsRemaining / controller.rulesConfig.turnTimeLimitSeconds,
                                backgroundColor: AppTheme.surfaceLight,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  controller.turnSecondsRemaining <= 5 ? Colors.redAccent : AppTheme.accent,
                                ),
                                minHeight: 4,
                              ),
                            ),
                          ],
                        ),
                      ),

                    // High Roll Starting Phase Banner
                    if (controller.phase == GamePhase.startingRoll)
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.accent, width: 1.5),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.casino_rounded, color: AppTheme.accent, size: 22),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                "High-Roll: ${controller.players[controller.startingRollIndex].name}'s turn",
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ),
                            if (!controller.players[controller.startingRollIndex].isComputer)
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.accent,
                                  foregroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                onPressed: () => controller.rollStartingDice(),
                                child: const Text("ROLL", style: TextStyle(fontWeight: FontWeight.bold)),
                              ),
                          ],
                        ),
                      ),

                    const Spacer(),

                    // Top Player Row: Red (Top-Left) & Green (Top-Right)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildCornerSlot(controller, PlayerColor.red, alignRight: false, cellSize: cellSize),
                          _buildCornerSlot(controller, PlayerColor.green, alignRight: true, cellSize: cellSize),
                        ],
                      ),
                    ),

                    const SizedBox(height: 4),

                    // Centered Runtime-Scaled 15x15 Ludo Board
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
                            CustomPaint(
                              size: Size(boardSize, boardSize),
                              painter: BoardPainter(activeColors: activeColors),
                            ),

                            // Compute legal moves for current player to highlight only truly movable tokens
                            final List<TokenModel> legalMoves =
                                (controller.phase == GamePhase.waitingMove && !currentPlayer.isComputer)
                                    ? GameRules.getLegalMoves(
                                        player: currentPlayer,
                                        diceValue: controller.diceValue,
                                        allTokens: controller.tokens,
                                        config: controller.rulesConfig,
                                      )
                                    : const [];

                            // Render Stationary Tokens (stable positions, no shuffling when opponent passes)
                            return stationaryCellMap.entries.expand((entry) {
                              final cell = entry.key;
                              final tokensOnCell = entry.value;

                              // Assign stable layout offset to each token based on deterministic index
                              final List<_TokenRenderSpec> renderSpecs = [];
                              for (int idx = 0; idx < tokensOnCell.length; idx++) {
                                final token = tokensOnCell[idx];
                                double offsetX = 0;
                                double offsetY = 0;

                                if (tokensOnCell.length > 1) {
                                  double angle = (2 * pi / tokensOnCell.length) * idx;
                                  offsetX = cos(angle) * (cellSize * 0.12);
                                  offsetY = sin(angle) * (cellSize * 0.12);
                                }

                                final int sameColorCount =
                                    tokensOnCell.where((t) => t.playerColor == token.playerColor).length;

                                final bool isMovable = controller.phase == GamePhase.waitingMove &&
                                    token.playerColor == currentPlayer.color &&
                                    !currentPlayer.isComputer &&
                                    legalMoves.any((m) => m.id == token.id);

                                renderSpecs.add(_TokenRenderSpec(
                                  token: token,
                                  offsetX: offsetX,
                                  offsetY: offsetY,
                                  sameColorCount: sameColorCount,
                                  isMovable: isMovable,
                                ));
                              }

                              // Sort renderSpecs so movable tokens are drawn LAST (ON TOP of Stack for hit testing & glow)
                              renderSpecs.sort((a, b) {
                                if (a.isMovable != b.isMovable) {
                                  return a.isMovable ? 1 : -1;
                                }
                                int cmp = a.token.playerColor.index.compareTo(b.token.playerColor.index);
                                if (cmp != 0) return cmp;
                                return a.token.tokenIndex.compareTo(b.token.tokenIndex);
                              });

                              return renderSpecs.map((spec) {
                                final token = spec.token;
                                final double cellCenterX = (cell.col + 0.5) * cellSize + spec.offsetX;
                                final double cellCenterY = (cell.row + 0.5) * cellSize + spec.offsetY;

                                final double tokenVisualSize = cellSize * 0.88;
                                final double hitBoxSize = max(cellSize, 44.0);
                                final double hitBoxLeft = cellCenterX - (hitBoxSize / 2.0);
                                final double hitBoxTop = cellCenterY - (hitBoxSize / 2.0);

                                return AnimatedPositioned(
                                  key: ValueKey("token_${token.id}"),
                                  duration: const Duration(milliseconds: 100),
                                  curve: Curves.easeInOut,
                                  left: hitBoxLeft,
                                  top: hitBoxTop,
                                  width: hitBoxSize,
                                  height: hitBoxSize,
                                  child: TokenWidget(
                                    color: token.playerColor,
                                    isMovable: spec.isMovable,
                                    stackCount: spec.sameColorCount,
                                    enableColorblindSymbols: controller.rulesConfig.enableColorblindSymbols,
                                    size: tokenVisualSize,
                                    onTap: spec.isMovable ? () => controller.moveToken(token) : null,
                                  ),
                                );
                              });
                            }),

                            // Render Active Animating Token on top layer (glides smoothly over resting tokens)
                            if (controller.animatingToken != null) ...[
                              () {
                                final token = controller.animatingToken!;
                                final cell = BoardPath.getCellPosition(
                                  token.playerColor,
                                  token.state,
                                  token.stepCount,
                                  token.tokenIndex,
                                );

                                final double cellCenterX = (cell.col + 0.5) * cellSize;
                                final double cellCenterY = (cell.row + 0.5) * cellSize;

                                final double tokenVisualSize = cellSize * 0.88;
                                final double hitBoxSize = max(cellSize, 44.0);
                                final double hitBoxLeft = cellCenterX - (hitBoxSize / 2.0);
                                final double hitBoxTop = cellCenterY - (hitBoxSize / 2.0);

                                return AnimatedPositioned(
                                  key: ValueKey("token_${token.id}"),
                                  duration: const Duration(milliseconds: 100),
                                  curve: Curves.easeInOut,
                                  left: hitBoxLeft,
                                  top: hitBoxTop,
                                  width: hitBoxSize,
                                  height: hitBoxSize,
                                  child: TokenWidget(
                                    color: token.playerColor,
                                    isMovable: false,
                                    stackCount: 1,
                                    enableColorblindSymbols: controller.rulesConfig.enableColorblindSymbols,
                                    size: tokenVisualSize,
                                  ),
                                );
                              }(),
                            ],
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 4),

                    // Bottom Player Row: Blue (Bottom-Left) & Yellow (Bottom-Right)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildCornerSlot(controller, PlayerColor.blue, alignRight: false, cellSize: cellSize),
                          _buildCornerSlot(controller, PlayerColor.yellow, alignRight: true, cellSize: cellSize),
                        ],
                      ),
                    ),

                    const Spacer(),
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

class _TokenRenderSpec {
  final TokenModel token;
  final double offsetX;
  final double offsetY;
  final int sameColorCount;
  final bool isMovable;

  const _TokenRenderSpec({
    required this.token,
    required this.offsetX,
    required this.offsetY,
    required this.sameColorCount,
    required this.isMovable,
  });
}
