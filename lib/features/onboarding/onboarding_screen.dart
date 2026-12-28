import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/illustration_view.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _nameController = TextEditingController();
  String _timezone = 'Asia/Bangkok';
  bool _busy = false;
  String? _error;

  static const _commonTimezones = [
    'Asia/Bangkok',
    'Asia/Singapore',
    'Asia/Tokyo',
    'Asia/Seoul',
    'Asia/Ho_Chi_Minh',
    'Europe/London',
    'Europe/Paris',
    'America/New_York',
    'America/Los_Angeles',
    'Australia/Sydney',
    'UTC',
  ];

  @override
  void initState() {
    super.initState();
    _detectTimezone();
  }

  Future<void> _detectTimezone() async {
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      if (mounted && info.identifier.isNotEmpty) {
        setState(() => _timezone = info.identifier);
      }
    } catch (_) {
      // keep Asia/Bangkok fallback
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = l10n.displayNameRequired);
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final locale = ref.read(localeProvider).languageCode;
      await ref.read(proofRepositoryProvider).updateProfile(
            displayName: name,
            timezone: _timezone,
            locale: locale,
            onboarded: true,
          );
      ref.invalidate(profileProvider);
      if (mounted) {
        context.go('/today');
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = l10n.loadError;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);
    final tt = Theme.of(context).textTheme;
    final zones = _commonTimezones.contains(_timezone)
        ? _commonTimezones
        : [_timezone, ..._commonTimezones];

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              const Center(child: IllustrationView(name: 'reward_streak', size: 150)),
              const SizedBox(height: 16),
              Text(l10n.onboardingTitle, style: tt.displaySmall?.copyWith(fontSize: 30)),
              const SizedBox(height: 6),
              Text(l10n.onboardingSubtitle, style: tt.bodyMedium?.copyWith(color: AppColors.muted)),
              const SizedBox(height: 28),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: l10n.displayNameLabel,
                  hintText: l10n.displayNameHint,
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _timezone,
                decoration: InputDecoration(
                  labelText: l10n.timezoneLabel,
                  prefixIcon: const Icon(Icons.schedule_rounded),
                ),
                items: zones
                    .map((z) => DropdownMenuItem(value: z, child: Text(z)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _timezone = v);
                },
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.language_rounded, color: AppColors.muted),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(l10n.language, style: tt.titleSmall),
                    ),
                    ChoiceChip(
                      label: Text(l10n.langEn),
                      selected: locale.languageCode == 'en',
                      onSelected: (_) => ref
                          .read(localeProvider.notifier)
                          .setLocale(const Locale('en'), syncProfile: false),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(l10n.langTh),
                      selected: locale.languageCode == 'th',
                      onSelected: (_) => ref
                          .read(localeProvider.notifier)
                          .setLocale(const Locale('th'), syncProfile: false),
                    ),
                  ],
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: AppColors.danger)),
              ],
              const SizedBox(height: 28),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: Text(_busy ? l10n.saving : l10n.startProving),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
