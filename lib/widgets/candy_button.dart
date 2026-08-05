import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CandyButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color? color;
  final Color? textColor;
  final IconData? icon;
  final bool isSecondary;
  final double? width;

  const CandyButton({
    super.key,
    required this.text,
    this.onPressed,
    this.color,
    this.textColor,
    this.icon,
    this.isSecondary = false,
    this.width,
  });

  @override
  State<CandyButton> createState() => _CandyButtonState();
}

class _CandyButtonState extends State<CandyButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bg = widget.color ?? (widget.isSecondary ? Colors.transparent : AppColors.accent);
    final fg = widget.textColor ?? (widget.isSecondary ? AppColors.foreground : AppColors.accentForeground);

    return GestureDetector(
      onTapDown: widget.onPressed != null ? (_) => setState(() => _pressed = true) : null,
      onTapUp: widget.onPressed != null
          ? (_) {
              setState(() => _pressed = false);
              widget.onPressed!();
            }
          : null,
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        width: widget.width,
        transform: Matrix4.translationValues(
          _pressed ? 2.0 : 0,
          _pressed ? 2.0 : 0,
          0,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(color: AppColors.foreground, width: 2),
          boxShadow: widget.isSecondary
              ? []
              : [
                  BoxShadow(
                    color: AppColors.foreground,
                    offset: Offset(_pressed ? 2 : 4, _pressed ? 2 : 4),
                    blurRadius: 0,
                  ),
                ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.icon != null) ...[
              Icon(widget.icon, size: 18, color: fg),
              const SizedBox(width: 8),
            ],
            Text(
              widget.text,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: fg,
                    fontSize: 13,
                    letterSpacing: 0.06,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
