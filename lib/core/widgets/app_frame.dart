import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Centers the phone-first web app in a max-width 480px column on wide screens.
class AppFrame extends StatelessWidget {
  const AppFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFFE7E7E7),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.background,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
