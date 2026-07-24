import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../logic/game_controller.dart';
import '../widgets/gold_button.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 4));
    _confettiController.play();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<GameController>(context);
    final winnerColor = controller.rankings.isNotEmpty ? controller.rankings.first : null;
    final winnerPlayer = winnerColor != null
        ? controller.players.firstWhere((p) => p.color == winnerColor)
        : controller.players.first;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: Stack(
          children: [
            // Confetti Cannon
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                colors: const [
                  AppTheme.accent,
                  AppTheme.playerRed,
                  AppTheme.playerGreen,
                  AppTheme.playerYellow,
                  AppTheme.playerBlue,
                  Colors.white,
                ],
              ),
            ),

            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: Column(
                  children: [
                    const SizedBox(height: 30),

                    // Winner Trophy & Headline
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.surface,
                        border: Border.all(color: AppTheme.accent, width: 3),
                        boxShadow: AppTheme.goldGlow,
                      ),
                      child: const Icon(
                        Icons.emoji_events_rounded,
                        size: 72,
                        color: AppTheme.accent,
                      ),
                    ),
                    const SizedBox(height: 20),

                    Text(
                      "VICTORY!",
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            letterSpacing: 2,
                            color: AppTheme.textSecondary,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 6),

                    ShaderMask(
                      shaderCallback: (bounds) => AppTheme.goldGradient.createShader(bounds),
                      child: Text(
                        "${winnerPlayer.name} Wins!",
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Leaderboard / Ranking Cards
                    Text(
                      "FINAL STANDINGS",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textSecondary,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                    ),
                    const SizedBox(height: 12),

                    Expanded(
                      child: ListView.builder(
                        itemCount: controller.players.length,
                        itemBuilder: (context, index) {
                          // Sort players by rank
                          final sortedPlayers = List.from(controller.players)
                            ..sort((a, b) => (a.rank ?? 99).compareTo(b.rank ?? 99));
                          final player = sortedPlayers[index];
                          final color = AppTheme.getPlayerColor(player.color);

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: AppTheme.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: index == 0 ? AppTheme.accent : AppTheme.surfaceLight,
                                width: index == 0 ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                // Rank Badge
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: index == 0 ? AppTheme.accent : AppTheme.surfaceLight,
                                  ),
                                  child: Center(
                                    child: Text(
                                      "#${player.rank ?? (index + 1)}",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: index == 0 ? Colors.black : Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),

                                // Player Color Chip & Name
                                Container(
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: color,
                                  ),
                                ),
                                const SizedBox(width: 12),

                                Expanded(
                                  child: Text(
                                    player.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),

                                if (index == 0)
                                  const Icon(Icons.star_rounded, color: AppTheme.accent),
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                    // Action Buttons: PLAY AGAIN & HOME
                    GoldButton(
                      label: "PLAY AGAIN",
                      icon: Icons.replay_rounded,
                      onPressed: () {
                        controller.initGame();
                        Navigator.of(context).pop();
                      },
                    ),
                    const SizedBox(height: 12),

                    GoldButton(
                      label: "HOME MENU",
                      icon: Icons.home_rounded,
                      isSecondary: true,
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
