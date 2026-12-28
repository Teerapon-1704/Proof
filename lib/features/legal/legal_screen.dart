import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/config/env.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/circle_icon_button.dart';
import '../../l10n/app_localizations.dart';

class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.isPrivacy});

  final bool isPrivacy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = isPrivacy ? l10n.privacyPolicy : l10n.termsOfService;
    final body = isPrivacy
        ? l10n.privacyBody(Env.supportEmail)
        : l10n.termsBody(Env.supportEmail);

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: CircleIconButton(
            icon: Icons.arrow_back_rounded,
            onPressed: () => context.pop(),
          ),
        ),
        title: Text(title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
          ),
          child: SelectableText(
            body,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.65),
          ),
        ),
      ),
    );
  }
}
