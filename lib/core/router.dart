import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../data/providers.dart';
import '../features/auth/welcome_screen.dart';
import '../features/gallery/gallery_screen.dart';
import '../features/goals/goals_screen.dart';
import '../features/legal/legal_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/places/places_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/prove/prove_screen.dart';
import '../features/stats/stats_screen.dart';
import '../features/task_editor/task_editor_screen.dart';
import '../features/today/today_screen.dart';
import '../l10n/app_localizations.dart';
import 'theme/app_colors.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final user = ref.watch(currentUserProvider);
  final profileAsync = ref.watch(profileProvider);

  return GoRouter(
    initialLocation: '/today',
    redirect: (context, state) {
      final path = state.uri.path;
      final isLegal = path == '/privacy' || path == '/terms';
      if (isLegal) return null;

      if (user == null) {
        return path == '/welcome' ? null : '/welcome';
      }

      if (profileAsync.isLoading) return null;
      final profile = profileAsync.value;
      if (profile != null && !profile.onboarded) {
        return path == '/onboarding' ? null : '/onboarding';
      }

      if (path == '/welcome' || (path == '/onboarding' && profile?.onboarded == true)) {
        return '/today';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/welcome',
        builder: (_, _) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/privacy',
        builder: (_, _) => const LegalScreen(isPrivacy: true),
      ),
      GoRoute(
        path: '/terms',
        builder: (_, _) => const LegalScreen(isPrivacy: false),
      ),
      ShellRoute(
        builder: (context, state, child) => _MainShell(
          location: state.uri.path,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/today',
            builder: (_, _) => const TodayScreen(),
          ),
          GoRoute(
            path: '/gallery',
            builder: (_, _) => const GalleryScreen(),
          ),
          GoRoute(
            path: '/goals',
            builder: (_, _) => const GoalsScreen(),
          ),
          GoRoute(
            path: '/stats',
            builder: (_, _) => const StatsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/task/new',
        builder: (_, state) => TaskEditorScreen(
          initialGoalId: state.uri.queryParameters['goalId'],
        ),
      ),
      GoRoute(
        path: '/task/:templateId/edit',
        builder: (_, state) => TaskEditorScreen(
          templateId: state.pathParameters['templateId'],
        ),
      ),
      GoRoute(
        path: '/prove/:instanceId',
        builder: (_, state) => ProveScreen(
          instanceId: state.pathParameters['instanceId']!,
        ),
      ),
      GoRoute(
        path: '/places',
        builder: (_, _) => const PlacesScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (_, _) => const ProfileScreen(),
      ),
    ],
  );
});

class _MainShell extends StatelessWidget {
  const _MainShell({required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      body: child,
      bottomNavigationBar: SizedBox(
        height: 78 + bottomPad,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              height: 68 + bottomPad,
              padding: EdgeInsets.only(bottom: bottomPad, left: 8, right: 8),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NavItem(
                    icon: Icons.home_rounded,
                    label: l10n.navToday,
                    active: location.startsWith('/today'),
                    onTap: () => context.go('/today'),
                  ),
                  _NavItem(
                    icon: Icons.photo_library_rounded,
                    label: l10n.navGallery,
                    active: location.startsWith('/gallery'),
                    onTap: () => context.go('/gallery'),
                  ),
                  const SizedBox(width: 60),
                  _NavItem(
                    icon: Icons.flag_rounded,
                    label: l10n.navGoals,
                    active: location.startsWith('/goals'),
                    onTap: () => context.go('/goals'),
                  ),
                  _NavItem(
                    icon: Icons.bar_chart_rounded,
                    label: l10n.navStats,
                    active: location.startsWith('/stats'),
                    onTap: () => context.go('/stats'),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              child: Material(
                color: AppColors.action,
                shape: const CircleBorder(),
                elevation: 6,
                shadowColor: AppColors.action.withValues(alpha: 0.45),
                child: InkWell(
                  onTap: () => context.push('/task/new'),
                  customBorder: const CircleBorder(),
                  child: const SizedBox(
                    width: 58,
                    height: 58,
                    child: Icon(Icons.add_rounded, color: Colors.white, size: 30),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primary : AppColors.muted;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
