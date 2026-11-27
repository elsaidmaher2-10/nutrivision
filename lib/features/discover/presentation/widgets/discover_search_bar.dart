import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';

class DiscoverSearchBar extends StatelessWidget {
  const DiscoverSearchBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.right,
        style: GoogleFonts.cairo(
          fontSize: 16,
          color: AppColors.onSurface,
        ),
        decoration: InputDecoration(
          hintText: 'ابحث عن وجبة، بديل صحي، أو مكون...',
          hintTextDirection: TextDirection.rtl,
          hintStyle: GoogleFonts.cairo(
            fontSize: 16,
            color: AppColors.onSurfaceVariant.withValues(alpha: 0.5),
          ),
          // Search icon on the left (physical left = leading in RTL)
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.onSurfaceVariant,
            size: 20,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        ),
      ),
    );
  }
}
