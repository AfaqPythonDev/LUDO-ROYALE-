import 'package:flutter/material.dart';
import '../core/audio.dart';
import '../core/prefs.dart';
import '../core/theme.dart';
import '../widgets/animated_bg_dice.dart';
import '../widgets/gold_button.dart';
import 'how_to_play_screen.dart';
import 'setup_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void _openSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppTheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: const BorderSide(color: AppTheme.accent, width: 1.5),
              ),
              title: const Center(
                child: Text(
                  "SETTINGS",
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
                  // Sound Toggle
                  SwitchListTile(
                    activeColor: AppTheme.accent,
                    title: const Text("Sound FX"),
                    secondary: const Icon(Icons.volume_up, color: AppTheme.accent),
                    value: AppPrefs.soundEnabled,
                    onChanged: (val) async {
                      await AppPrefs.setSoundEnabled(val);
                      setDialogState(() {});
                      setState(() {});
                    },
                  ),
                  const Divider(color: AppTheme.surfaceLight),

                  // Vibration Toggle
                  SwitchListTile(
                    activeColor: AppTheme.accent,
                    title: const Text("Vibration"),
                    secondary: const Icon(Icons.vibration, color: AppTheme.accent),
                    value: AppPrefs.vibrationEnabled,
                    onChanged: (val) async {
                      await AppPrefs.setVibrationEnabled(val);
                      setDialogState(() {});
                      setState(() {});
                    },
                  ),
                ],
              ),
              actions: [
                Center(
                  child: GoldButton(
                    label: "CLOSE",
                    width: 140,
                    height: 44,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: Stack(
          children: [
            // Background Animated Floating Dice
            const AnimatedBgDice(),

            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: Column(
                  children: [
                    const SizedBox(height: 30),

                    // App Logo Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppTheme.accent, width: 2),
                            boxShadow: AppTheme.goldGlow,
                            image: const DecorationImage(
                              image: AssetImage('assets/images/app_logo.png'),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        ShaderMask(
                          shaderCallback: (bounds) => AppTheme.goldGradient.createShader(bounds),
                          child: Text(
                            "LUDO ROYALE",
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2,
                                  color: Colors.white,
                                ),
                          ),
                        ),
                      ],
                    ),

                    const Spacer(),

                    // Main Action Buttons
                    GoldButton(
                      label: "PLAY GAME",
                      icon: Icons.play_arrow_rounded,
                      onPressed: () {
                        AudioManager().playTokenMove();
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const SetupScreen()),
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    GoldButton(
                      label: "HOW TO PLAY",
                      icon: Icons.menu_book_rounded,
                      isSecondary: true,
                      onPressed: () {
                        AudioManager().playTokenMove();
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const HowToPlayScreen()),
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    GoldButton(
                      label: "SETTINGS",
                      icon: Icons.settings_rounded,
                      isSecondary: true,
                      onPressed: _openSettingsDialog,
                    ),

                    const Spacer(),

                    // Footer
                    Text(
                      "v1.0 • Made with ♥ for Offline Play",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                    ),
                    const SizedBox(height: 12),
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
