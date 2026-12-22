import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

/// Logo shown while the saved session is restored.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppColors.primaryDark : AppColors.surface,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              isDark
                  ? 'assets/images/icon_tagline/KapokIcon_Dark_Tagline_Wordmark.png'
                  : 'assets/images/icon_tagline/Kapok_Icon_Light_Tagline_Wordmark.png',
              width: 250,
              errorBuilder: (context, error, stackTrace) => Icon(
                Icons.nature,
                size: 80,
                color: isDark ? Colors.white : AppColors.primary,
              ),
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  isDark
                      ? Colors.white70
                      : AppColors.primary.withValues(alpha: 0.7),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
