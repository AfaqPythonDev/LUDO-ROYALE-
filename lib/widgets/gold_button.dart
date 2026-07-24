import 'package:flutter/material.dart';
import '../core/theme.dart';

class GoldButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final double width;
  final double height;
  final bool isSecondary;

  const GoldButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.width = double.infinity,
    this.height = 54,
    this.isSecondary = false,
  });

  @override
  State<GoldButton> createState() => _GoldButtonState();
}

class _GoldButtonState extends State<GoldButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed?.call();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(27),
            gradient: widget.isSecondary ? null : AppTheme.goldGradient,
            color: widget.isSecondary ? AppTheme.surfaceLight : null,
            border: widget.isSecondary
                ? Border.all(color: AppTheme.accent, width: 1.5)
                : null,
            boxShadow: widget.isSecondary
                ? null
                : [
                    const BoxShadow(
                      color: Color(0x59F5B301),
                      blurRadius: 16,
                      offset: Offset(0, 4),
                    ),
                  ],
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.icon != null) ...[
                  Icon(
                    widget.icon,
                    color: widget.isSecondary ? AppTheme.accent : Colors.black,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                    color: widget.isSecondary ? AppTheme.accent : Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
