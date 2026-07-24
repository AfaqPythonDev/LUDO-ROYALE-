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
          "How to Play",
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
                title: "1. Starting the Game",
                icon: Icons.play_circle_outline_rounded,
                color: AppTheme.playerRed,
                bullets: [
                  "Each player has 4 tokens starting in their colored home base.",
                  "Roll a 6 on the dice to move a token out of your base onto your starting cell.",
                ],
              ),
              _buildRuleCard(
                title: "2. Movement & Rolling a 6",
                icon: Icons.casino_outlined,
                color: AppTheme.playerGreen,
                bullets: [
                  "Move tokens forward around the board path by the exact dice value rolled.",
                  "Rolling a 6 grants an extra roll!",
                  "Caution: Rolling three 6s in a row forfeits your turn.",
                ],
              ),
              _buildRuleCard(
                title: "3. Capturing Tokens",
                icon: Icons.sports_kabaddi_rounded,
                color: AppTheme.playerYellow,
                bullets: [
                  "Landing on a cell occupied by a single opponent token captures it!",
                  "Captured tokens are sent back to their home base.",
                  "Capturing an opponent grants you an extra dice roll.",
                ],
              ),
              _buildRuleCard(
                title: "4. Safe Cells (Star Cells)",
                icon: Icons.star_rounded,
                color: AppTheme.accent,
                bullets: [
                  "There are 8 safe cells marked with a Gold Star.",
                  "Tokens on safe cells cannot be captured by opponents.",
                  "Multiple tokens from any player can stack safely on star cells.",
                ],
              ),
              _buildRuleCard(
                title: "5. Reaching Home & Winning",
                icon: Icons.emoji_events_rounded,
                color: AppTheme.playerBlue,
                bullets: [
                  "Complete the 51-cell main loop and enter your colored home column.",
                  "You must roll the exact number needed to land in the center home triangle.",
                  "The first player to bring all 4 tokens home wins the Royale Trophy!",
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
                    fontSize: 18,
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
                        style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14, height: 1.4),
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
