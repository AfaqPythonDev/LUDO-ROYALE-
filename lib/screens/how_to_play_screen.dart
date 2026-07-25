import 'package:flutter/material.dart';
import '../core/theme.dart';

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.accent),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          "Official Ludo Rules",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            children: [
              _buildRuleCard(
                title: "1. Starting & Exiting Base",
                icon: Icons.play_circle_outline_rounded,
                color: AppTheme.playerRed,
                bullets: [
                  "Each player begins with 4 tokens in their coloured base yard.",
                  "Rolling a 6 moves a token out of the base onto your colored start square.",
                  "Rolling a 6 grants an immediate EXTRA TURN!",
                  "Optional High-Roll phase at match start determines who plays first.",
                ],
              ),
              _buildRuleCard(
                title: "2. Movement & Three 6s Rule",
                icon: Icons.casino_outlined,
                color: AppTheme.playerGreen,
                bullets: [
                  "Move tokens clockwise around the 52-square track by the exact dice roll.",
                  "You must move if a legal move exists; otherwise your turn passes.",
                  "Caution: Rolling 3 consecutive 6s forfeits the 3rd turn (or sends the last token back under house rules).",
                ],
              ),
              _buildRuleCard(
                title: "3. Capturing Opponents",
                icon: Icons.sports_kabaddi_rounded,
                color: AppTheme.playerYellow,
                bullets: [
                  "Landing exactly on a square with a single opponent token captures it!",
                  "Captured tokens are sent all the way back to their home base.",
                  "Capturing an opponent token earns an EXTRA TURN bonus (+50 pts).",
                ],
              ),
              _buildRuleCard(
                title: "4. Blocks & Blockades (Barrier Rule)",
                icon: Icons.shield_rounded,
                color: AppTheme.accent,
                bullets: [
                  "When two or more of your tokens end up on the same square of the shared track, they form a block.",
                  "Opposing tokens can neither land on that square nor move past it, and they cannot be captured while the block stands.",
                  "Your own tokens are unaffected and may pass or join freely. A block forms and dissolves automatically as tokens arrive and leave.",
                  "Blocks exist only on the shared track — tokens in your base, in your home column, or at home never form or feel a block, and two tokens of different colours sharing a safe square are not a block.",
                  "If a block leaves you with no legal move, your turn simply passes.",
                ],
              ),
              _buildRuleCard(
                title: "5. Home Column, Finishing & Points",
                icon: Icons.emoji_events_rounded,
                color: AppTheme.playerBlue,
                bullets: [
                  "After a full lap, enter your colored home column (completely safe).",
                  "You must roll the EXACT number needed to land in the center home triangle (step 56).",
                  "Scoring: +1 pt per square moved, +50 pts per capture, +100 pts per home token.",
                  "First to bring all 4 tokens home wins the Royale Trophy! 🏆",
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRuleCard({
    required String title,
    required IconData icon,
    required Color color,
    required List<String> bullets,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withOpacity(0.2),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...bullets.map((b) => Padding(
                padding: const EdgeInsets.only(bottom: 6.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("• ", style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                    Expanded(
                      child: Text(
                        b,
                        style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13.5, height: 1.4),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
