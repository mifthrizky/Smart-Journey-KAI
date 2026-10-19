import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppGradients {
  static const header = LinearGradient(
    colors: [Color(0xFF4F34D1), AppColors.violet, AppColors.magenta],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const promotional = LinearGradient(
    colors: [Color(0xFF4A5FF6), Color(0xFF8C4BEF), Color(0xFFD84BD7)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const primaryButton = LinearGradient(
    colors: [AppColors.kaiBlue, Color(0xFF4D8CFF), AppColors.royalPurple],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const achievement = LinearGradient(
    colors: [Color(0xFF101A67), AppColors.deepPurple, AppColors.royalPurple],
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
  );
}
