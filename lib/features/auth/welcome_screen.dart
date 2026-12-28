import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/env.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/illustration_view.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  bool _codeSent = false;
  bool _busy = false;
  String? _error;
  int _cooldown = 0;
  Timer? _timer;

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _cooldown = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_cooldown <= 1) {
        t.cancel();
        setState(() => _cooldown = 0);
      } else {
        setState(() => _cooldown--);
      }
    });
  }

  Future<void> _sendOtp() async {
    final l10n = AppLocalizations.of(context);
    final email = _emailController.text.trim();
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(email)) {
      setState(() => _error = l10n.emailInvalid);
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(supabaseProvider).auth.signInWithOtp(
            email: email,
            shouldCreateUser: true,
          );
      if (!mounted) return;
      setState(() {
        _codeSent = true;
        _busy = false;
      });
      _startCooldown();
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _mapAuthError(e, l10n);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.authErrorGeneric;
      });
    }
  }

  Future<void> _verifyOtp() async {
    final l10n = AppLocalizations.of(context);
    final email = _emailController.text.trim();
    final code = _codeController.text.trim();
    if (!RegExp(r'^\d{6,8}$').hasMatch(code)) {
      setState(() => _error = l10n.otpInvalid);
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(supabaseProvider).auth.verifyOTP(
            type: OtpType.email,
            email: email,
            token: code,
          );
      ref.invalidate(profileProvider);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _mapAuthError(e, l10n, isOtpVerify: true);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.authErrorGeneric;
      });
    }
  }

  Future<void> _signInGoogle() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(supabaseProvider).auth.signInWithOAuth(OAuthProvider.google);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _mapAuthError(e, l10n);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.authErrorGeneric;
      });
    }
  }

  String _mapAuthError(AuthException e, AppLocalizations l10n, {bool isOtpVerify = false}) {
    final msg = e.message.toLowerCase();
    if (msg.contains('rate') || e.statusCode == '429') {
      return l10n.authErrorRateLimit;
    }
    if (isOtpVerify || msg.contains('otp') || msg.contains('token') || msg.contains('expired')) {
      return l10n.authErrorInvalidOtp;
    }
    return l10n.authErrorGeneric;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Language switcher top right
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _LangChip(
                        label: l10n.langEn,
                        active: locale.languageCode == 'en',
                        onTap: () => ref
                            .read(localeProvider.notifier)
                            .setLocale(const Locale('en'), syncProfile: false),
                      ),
                      _LangChip(
                        label: l10n.langTh,
                        active: locale.languageCode == 'th',
                        onTap: () => ref
                            .read(localeProvider.notifier)
                            .setLocale(const Locale('th'), syncProfile: false),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Center(child: IllustrationView(name: 'welcome_hero', size: 220)),
              const SizedBox(height: 12),
              Text(
                l10n.appName,
                textAlign: TextAlign.center,
                style: tt.displaySmall?.copyWith(fontSize: 40),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.tagline,
                textAlign: TextAlign.center,
                style: tt.titleMedium?.copyWith(color: AppColors.primary),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.welcomeSubtitle,
                textAlign: TextAlign.center,
                style: tt.bodyMedium?.copyWith(color: AppColors.muted),
              ),
              const SizedBox(height: 28),
              if (!_codeSent) ...[
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _sendOtp(),
                  decoration: InputDecoration(
                    labelText: l10n.emailLabel,
                    hintText: l10n.emailHint,
                    fillColor: AppColors.background,
                    prefixIcon: const Icon(Icons.mail_outline_rounded),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _error!,
                    style: const TextStyle(color: AppColors.danger, fontSize: 13),
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _busy ? null : _sendOtp,
                  child: Text(_busy ? l10n.sendingCode : l10n.sendCode),
                ),
                if (Env.enableGoogleLogin) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _signInGoogle,
                    icon: const Icon(Icons.login_rounded, size: 18),
                    label: Text(l10n.continueWithGoogle),
                  ),
                ],
              ] else ...[
                Text(
                  l10n.otpTitle,
                  style: tt.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.otpSubtitle(_emailController.text.trim()),
                  style: tt.bodyMedium?.copyWith(color: AppColors.muted),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _codeController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 8,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 6,
                  ),
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onSubmitted: (_) => _verifyOtp(),
                  decoration: InputDecoration(
                    labelText: l10n.otpLabel,
                    hintText: l10n.otpHint,
                    counterText: '',
                    fillColor: AppColors.background,
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.danger, fontSize: 13),
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _busy ? null : _verifyOtp,
                  child: Text(_busy ? l10n.verifyingCode : l10n.verifyCode),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => setState(() {
                                _codeSent = false;
                                _codeController.clear();
                                _error = null;
                              }),
                      child: Text(l10n.changeEmail),
                    ),
                    TextButton(
                      onPressed: (_busy || _cooldown > 0) ? null : _sendOtp,
                      child: Text(
                        _cooldown > 0 ? l10n.resendIn(_cooldown) : l10n.resendCode,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 24),
              Text.rich(
                TextSpan(
                  style: tt.bodySmall,
                  children: [
                    TextSpan(text: l10n.legalAgreementPrefix),
                    TextSpan(
                      text: l10n.privacyPolicy,
                      style: const TextStyle(
                        color: AppColors.ink,
                        decoration: TextDecoration.underline,
                        fontWeight: FontWeight.w600,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () => context.push('/privacy'),
                    ),
                    TextSpan(text: l10n.legalAnd),
                    TextSpan(
                      text: l10n.termsOfService,
                      style: const TextStyle(
                        color: AppColors.ink,
                        decoration: TextDecoration.underline,
                        fontWeight: FontWeight.w600,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () => context.push('/terms'),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LangChip extends StatelessWidget {
  const _LangChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.ink : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : AppColors.muted,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
