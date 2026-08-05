import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class LocationBadge extends StatelessWidget {
  final String code;
  final Color? color;

  const LocationBadge({super.key, required this.code, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color ?? AppColors.accent,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.foreground, width: 1.5),
      ),
      child: Text(
        code,
        style: GoogleFonts.ibmPlexMono(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600, letterSpacing: 0.04),
      ),
    );
  }
}
