import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';

enum LifeArea {
  health('health'),
  mind('mind'),
  career('career'),
  social('social'),
  finance('finance');

  const LifeArea(this.value);
  final String value;

  static LifeArea fromString(String? raw) =>
      LifeArea.values.firstWhere((e) => e.value == raw, orElse: () => LifeArea.health);

  String label(AppLocalizations l10n) => switch (this) {
        LifeArea.health => l10n.areaHealth,
        LifeArea.mind => l10n.areaMind,
        LifeArea.career => l10n.areaCareer,
        LifeArea.social => l10n.areaSocial,
        LifeArea.finance => l10n.areaFinance,
      };

  Color get bgColor => switch (this) {
        LifeArea.health => AppColors.healthBg,
        LifeArea.mind => AppColors.mindBg,
        LifeArea.career => AppColors.careerBg,
        LifeArea.social => AppColors.socialBg,
        LifeArea.finance => AppColors.financeBg,
      };

  Color get fgColor => switch (this) {
        LifeArea.health => AppColors.healthFg,
        LifeArea.mind => AppColors.mindFg,
        LifeArea.career => AppColors.careerFg,
        LifeArea.social => AppColors.socialFg,
        LifeArea.finance => AppColors.financeFg,
      };

  IconData get icon => switch (this) {
        LifeArea.health => Icons.directions_run_rounded,
        LifeArea.mind => Icons.menu_book_rounded,
        LifeArea.career => Icons.rocket_launch_rounded,
        LifeArea.social => Icons.favorite_rounded,
        LifeArea.finance => Icons.savings_rounded,
      };

  String get illustrationName => 'area_$value';
}

enum ProofType {
  self('self', 1),
  photo('photo', 2),
  aiPhoto('ai_photo', 3),
  location('location', 2),
  combo('combo', 5),
  timer('timer', 2),
  reflection('reflection', 2);

  const ProofType(this.value, this.multiplier);
  final String value;
  final int multiplier;

  static ProofType fromString(String? raw) =>
      ProofType.values.firstWhere((e) => e.value == raw, orElse: () => ProofType.self);

  String label(AppLocalizations l10n) => switch (this) {
        ProofType.self => l10n.proofSelf,
        ProofType.photo => l10n.proofPhoto,
        ProofType.aiPhoto => l10n.proofAiPhoto,
        ProofType.location => l10n.proofLocation,
        ProofType.combo => l10n.proofCombo,
        ProofType.timer => l10n.proofTimer,
        ProofType.reflection => l10n.proofReflection,
      };

  IconData get icon => switch (this) {
        ProofType.self => Icons.check_circle_outline_rounded,
        ProofType.photo => Icons.photo_camera_rounded,
        ProofType.aiPhoto => Icons.auto_awesome_rounded,
        ProofType.location => Icons.location_on_rounded,
        ProofType.combo => Icons.workspace_premium_rounded,
        ProofType.timer => Icons.timer_rounded,
        ProofType.reflection => Icons.edit_note_rounded,
      };

  bool get needsPhoto =>
      this == ProofType.photo || this == ProofType.aiPhoto || this == ProofType.combo;

  bool get needsLocation => this == ProofType.location || this == ProofType.combo;
}

enum ProofTier {
  self('self'),
  verified('verified'),
  aiVerified('ai_verified'),
  gold('gold');

  const ProofTier(this.value);
  final String value;

  static ProofTier fromString(String? raw) =>
      ProofTier.values.firstWhere((e) => e.value == raw, orElse: () => ProofTier.self);
}

enum InstanceStatus {
  pending('pending'),
  done('done');

  const InstanceStatus(this.value);
  final String value;

  static InstanceStatus fromString(String? raw) =>
      raw == 'done' ? InstanceStatus.done : InstanceStatus.pending;
}
