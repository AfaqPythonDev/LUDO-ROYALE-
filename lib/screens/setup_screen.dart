import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../logic/game_controller.dart';
import '../models/enums.dart';
import '../widgets/gold_button.dart';
import 'game_screen.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  int _playerCount = 4;

  final Map<PlayerColor, TextEditingController> _nameControllers = {
    PlayerColor.red: TextEditingController(text: "Red Player"),
    PlayerColor.green: TextEditingController(text: "Green Player"),
    PlayerColor.yellow: TextEditingController(text: "Yellow Player"),
    PlayerColor.blue: TextEditingController(text: "Blue Player"),
  };

  final Map<PlayerColor, PlayerType> _playerTypes = {
    PlayerColor.red: PlayerType.human,
    PlayerColor.green: PlayerType.computer,
    PlayerColor.yellow: PlayerType.human,
    PlayerColor.blue: PlayerType.computer,
  };

  List<PlayerColor> get _activeColors {
    if (_playerCount == 2) {
      return [PlayerColor.red, PlayerColor.yellow];
    } else if (_playerCount == 3) {
      return [PlayerColor.red, PlayerColor.green, PlayerColor.yellow];
    } else {
      return [PlayerColor.red, PlayerColor.green, PlayerColor.yellow, PlayerColor.blue];
    }
  }

  void _startGame() {
    // Check at least 1 human player exists
    bool hasHuman = _activeColors.any((c) => _playerTypes[c] == PlayerType.human);
    if (!hasHuman) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.surface,
          content: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: AppTheme.accent),
              SizedBox(width: 12),
              Text(
                "Please select at least 1 Human player!",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
      return;
    }

    final controller = Provider.of<GameController>(context, listen: false);
    controller.selectedPlayerCount = _playerCount;
    for (final c in _activeColors) {
      controller.customNames[c] = _nameControllers[c]!.text.trim().isEmpty
          ? AppTheme.getPlayerNameDefault(c)
          : _nameControllers[c]!.text.trim();
      controller.playerTypes[c] = _playerTypes[c]!;
    }

    controller.initGame();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const GameScreen()),
    );
  }

  @override
  void dispose() {
    for (final c in _nameControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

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
          "Who's Playing?",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 12),

              // Player Count Segmented Selector Cards (2 / 3 / 4 Players)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Row(
                  children: [2, 3, 4].map((count) {
                    final bool isSelected = _playerCount == count;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _playerCount = count),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: isSelected ? AppTheme.surfaceLight : AppTheme.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected ? AppTheme.accent : Colors.transparent,
                              width: 2,
                            ),
                            boxShadow: isSelected ? AppTheme.goldGlow : null,
                          ),
                          child: Column(
                            children: [
                              Text(
                                "$count",
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected ? AppTheme.accent : AppTheme.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "PLAYERS",
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1,
                                  color: isSelected ? Colors.white : AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 20),

              // Dynamic List of Active Player Slots
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _activeColors.length,
                  itemBuilder: (context, index) {
                    final color = _activeColors[index];
                    final pColor = AppTheme.getPlayerColor(color);
                    final isHuman = _playerTypes[color] == PlayerType.human;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: pColor.withOpacity(0.6), width: 1.5),
                      ),
                      child: Row(
                        children: [
                          // Color Chip Icon
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: pColor,
                              boxShadow: AppTheme.playerGlow(color),
                            ),
                            child: Center(
                              child: Icon(
                                isHuman ? Icons.person : Icons.smart_toy,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),

                          // Player Name TextField
                          Expanded(
                            child: TextField(
                              controller: _nameControllers[color],
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              decoration: InputDecoration(
                                hintText: AppTheme.getPlayerNameDefault(color),
                                hintStyle: TextStyle(color: AppTheme.textSecondary.withOpacity(0.5)),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),

                          // Human / Computer Segmented Toggle
                          Container(
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                _typeToggleItem(
                                  label: "Human",
                                  icon: Icons.person,
                                  isSelected: isHuman,
                                  onTap: () => setState(() => _playerTypes[color] = PlayerType.human),
                                ),
                                _typeToggleItem(
                                  label: "BOT",
                                  icon: Icons.smart_toy,
                                  isSelected: !isHuman,
                                  onTap: () => setState(() => _playerTypes[color] = PlayerType.computer),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // Pinned Gold START GAME Button
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: GoldButton(
                  label: "START GAME",
                  icon: Icons.play_circle_fill_rounded,
                  onPressed: _startGame,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _typeToggleItem({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? Colors.black : AppTheme.textSecondary,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.black : AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
