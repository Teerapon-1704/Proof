import 'package:flutter/material.dart';
import '../../data/models/enums.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';

class TierBadge extends StatelessWidget {
  const TierBadge({
    super.key,
    required this.tier,
    this.compact = false,
  });

  final ProofTier tier;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (bg, fg, icon, label) = switch (tier) {
      ProofTier.self => (
          AppColors.surfaceMuted,
          AppColors.muted,
          Icons.check_rounded,
          l10n.tierSelf,
        ),
      ProofTier.verified => (
          AppColors.primaryLight,
          AppColors.healthFg,
          Icons.verified_rounded,
          l10n.tierVerified,
        ),
      ProofTier.aiVerified => (
          AppColors.primary,
          Colors.white,
          Icons.auto_awesome_rounded,
          l10n.tierAiVerified,
        ),
      ProofTier.gold => (
          AppColors.gold,
          AppColors.ink,
          Icons.workspace_premium_rounded,
          l10n.tierGold,
        ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 12 : 14, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: compact ? 10 : 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
