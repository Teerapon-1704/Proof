import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../data/models/enums.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';

class ProvenStamp extends StatelessWidget {
  const ProvenStamp({
    super.key,
    required this.tier,
    this.animate = true,
  });

  final ProofTier tier;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (bg, fg, icon) = switch (tier) {
      ProofTier.gold => (AppColors.gold, AppColors.ink, Icons.workspace_premium_rounded),
      ProofTier.aiVerified => (AppColors.primary, Colors.white, Icons.auto_awesome_rounded),
      ProofTier.verified => (AppColors.primary, Colors.white, Icons.check_circle_rounded),
      ProofTier.self => (AppColors.ink, Colors.white, Icons.check_rounded),
    };

    Widget stamp = Transform.rotate(
      angle: -0.09,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: [
            BoxShadow(
              color: bg.withValues(alpha: 0.35),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: fg, size: 22),
            const SizedBox(width: 8),
            Text(
              '${l10n.provenStamp} ✓',
              style: TextStyle(
                color: fg,
                fontSize: 20,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );

    if (animate) {
      stamp = stamp
          .animate()
          .scale(
            begin: const Offset(2.2, 2.2),
            end: const Offset(1.0, 1.0),
            duration: 380.ms,
            curve: Curves.elasticOut,
          )
          .fadeIn(duration: 180.ms);
    }

    return stamp;
  }
}
