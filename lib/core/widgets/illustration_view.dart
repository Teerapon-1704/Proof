import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Displays an illustration asset from `assets/illustrations/<name>.png`,
/// falling back gracefully to a cohesive flat-vector scene painter if the asset
/// is unavailable (e.g., before generated artwork is placed).
class IllustrationView extends StatelessWidget {
  const IllustrationView({
    super.key,
    required this.name,
    this.size = 180,
  });

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        'assets/illustrations/$name.png',
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => _FallbackIllustration(name: name, size: size),
      ),
    );
  }
}

class _FallbackIllustration extends StatelessWidget {
  const _FallbackIllustration({required this.name, required this.size});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = switch (name) {
      'welcome_hero' => (AppColors.primaryLight, AppColors.primary, Icons.terrain_rounded),
      'area_health' => (AppColors.healthBg, AppColors.healthFg, Icons.directions_run_rounded),
      'area_mind' => (AppColors.mindBg, AppColors.mindFg, Icons.menu_book_rounded),
      'area_career' => (AppColors.careerBg, AppColors.careerFg, Icons.rocket_launch_rounded),
      'area_social' => (AppColors.socialBg, AppColors.socialFg, Icons.favorite_rounded),
      'area_finance' => (AppColors.financeBg, AppColors.financeFg, Icons.savings_rounded),
      'empty_today' => (AppColors.primaryLight, AppColors.primary, Icons.wb_sunny_rounded),
      'empty_gallery' => (AppColors.mindBg, AppColors.mindFg, Icons.photo_camera_rounded),
      'empty_goals' => (AppColors.actionLight, AppColors.action, Icons.flag_rounded),
      'reward_levelup' => (AppColors.goldLight, AppColors.gold, Icons.workspace_premium_rounded),
      'reward_streak' => (AppColors.actionLight, AppColors.action, Icons.local_fire_department_rounded),
      _ => (AppColors.primaryLight, AppColors.primary, Icons.check_circle_rounded),
    };

    return CustomPaint(
      size: Size.square(size),
      painter: _ScenePainter(bg: bg, accent: fg),
      child: Center(
        child: Container(
          width: size * 0.42,
          height: size * 0.42,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: fg.withValues(alpha: 0.14),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Icon(icon, size: size * 0.22, color: fg),
        ),
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  const _ScenePainter({required this.bg, required this.accent});

  final Color bg;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.46;

    // Soft blob backdrop circle
    canvas.drawCircle(center, r, Paint()..color = bg);

    // Warm sun dot
    canvas.drawCircle(
      Offset(size.width * 0.72, size.height * 0.26),
      size.width * 0.08,
      Paint()..color = AppColors.gold.withValues(alpha: 0.7),
    );

    // Layered rolling hills clipped to circle
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: center, radius: r)),
    );
    final hill1 = Path()
      ..moveTo(0, size.height * 0.68)
      ..quadraticBezierTo(size.width * 0.3, size.height * 0.56, size.width * 0.65, size.height * 0.72)
      ..quadraticBezierTo(size.width * 0.85, size.height * 0.80, size.width, size.height * 0.68)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(hill1, Paint()..color = accent.withValues(alpha: 0.22));

    final hill2 = Path()
      ..moveTo(0, size.height * 0.78)
      ..quadraticBezierTo(size.width * 0.45, size.height * 0.64, size.width, size.height * 0.80)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(hill2, Paint()..color = accent.withValues(alpha: 0.34));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ScenePainter oldDelegate) =>
      oldDelegate.bg != bg || oldDelegate.accent != accent;
}
