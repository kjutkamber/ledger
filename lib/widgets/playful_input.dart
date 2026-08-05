import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PlayfulInput extends StatefulWidget {
  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final TextInputType? keyboardType;
  final int? maxLines;
  final Widget? suffix;
  final VoidCallback? onSubmitted;
  final FocusNode? focusNode;

  const PlayfulInput({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.keyboardType,
    this.maxLines = 1,
    this.suffix,
    this.onSubmitted,
    this.focusNode,
  });

  @override
  State<PlayfulInput> createState() => _PlayfulInputState();
}

class _PlayfulInputState extends State<PlayfulInput> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6, left: 4),
            child: Text(
              widget.label!.toUpperCase(),
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.mutedForeground,
                    fontSize: 11,
                  ),
            ),
          ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: _focused
                ? [const BoxShadow(color: AppColors.accent, offset: Offset(4, 4), blurRadius: 0)]
                : [],
          ),
          child: TextField(
            controller: widget.controller,
            keyboardType: widget.keyboardType,
            maxLines: widget.maxLines,
            focusNode: widget.focusNode,
            onSubmitted: widget.onSubmitted != null ? (_) => widget.onSubmitted!() : null,
            onTap: () => setState(() => _focused = true),
            onTapOutside: (_) => setState(() => _focused = false),
            onEditingComplete: () => setState(() => _focused = false),
            style: Theme.of(context).textTheme.bodyLarge,
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.mutedForeground),
              filled: true,
              fillColor: AppColors.input,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.foreground, width: 2),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.foreground, width: 2),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.accent, width: 2),
              ),
              suffixIcon: widget.suffix,
            ),
          ),
        ),
      ],
    );
  }
}
