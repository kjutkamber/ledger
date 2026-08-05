import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PlayfulCard extends StatefulWidget {
  final Widget child;
  final Color? shadowColor;
  final double shadowOffset;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;

  const PlayfulCard({
    super.key,
    required this.child,
    this.shadowColor,
    this.shadowOffset = 4,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.backgroundColor,
  });

  @override
  State<PlayfulCard> createState() => _PlayfulCardState();
}

class _PlayfulCardState extends State<PlayfulCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotation;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _rotation = Tween<double>(begin: 0, end: 0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _wiggle() {
    _rotation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -0.02), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -0.02, end: 0.02), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 0.02, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final shadowCol = widget.shadowColor ?? const Color(0xFFE2E8F0);
    final bg = widget.backgroundColor ?? AppColors.card;

    Widget card = AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      transform: Matrix4.translationValues(
        _pressed ? widget.shadowOffset / 2 : 0,
        _pressed ? widget.shadowOffset / 2 : 0,
        0,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.foreground, width: 2),
        boxShadow: [
          BoxShadow(
            color: shadowCol,
            offset: Offset(
              _pressed ? widget.shadowOffset / 2 : widget.shadowOffset,
              _pressed ? widget.shadowOffset / 2 : widget.shadowOffset,
            ),
            blurRadius: 0,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Padding(padding: widget.padding, child: widget.child),
      ),
    );

    if (widget.onTap != null) {
      card = GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) {
          setState(() => _pressed = false);
          _wiggle();
          widget.onTap!();
        },
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedBuilder(
          animation: _rotation,
          builder: (context, child) {
            return Transform.rotate(angle: _rotation.value, child: child);
          },
          child: card,
        ),
      );
    }

    return card;
  }
}
