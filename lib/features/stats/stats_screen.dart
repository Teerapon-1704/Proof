import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/hatched_painter.dart';
import '../../data/models/enums.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tt = Theme.of(context).textTheme;
    final profile = ref.watch(profileProvider).value;
    final statsAsync = ref.watch(statsProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(profileProvider);
            ref.invalidate(statsProvider);
            await ref.read(statsProvider.future);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            children: [
              Text(l10n.statsTitle, style: tt.headlineMedium),
              const SizedBox(height: 16),
              // Summary grid
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      icon: Icons.local_fire_department_rounded,
                      color: AppColors.action,
                      value: '${profile?.currentStreak ?? 0}',
                      label: l10n.currentStreak,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricCard(
                      icon: Icons.emoji_events_rounded,
                      color: AppColors.gold,
                      value: '${profile?.bestStreak ?? 0}',
                      label: l10n.bestStreak,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      icon: Icons.shield_rounded,
                      color: AppColors.primary,
                      value: '${profile?.disciplineScore ?? 0}',
                      label: l10n.disciplineLabel,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricCard(
                      icon: Icons.ac_unit_rounded,
                      color: AppColors.mindFg,
                      value: '${profile?.streakFreezes ?? 0}',
                      label: l10n.freezesLeft,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              statsAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, _) => Center(
                  child: OutlinedButton(
                    onPressed: () => ref.invalidate(statsProvider),
                    child: Text(l10n.retry),
                  ),
                ),
                data: (stats) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Proof Calendar (Reference 1 style)
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(l10n.thisMonth, style: tt.titleMedium),
                              Text(
                                DateFormat.yMMM().format(stats.today),
                                style: const TextStyle(color: AppColors.muted),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _MonthCalendar(
                            today: stats.today,
                            dayTotals: stats.dayTotals,
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 12,
                            runSpacing: 6,
                            children: [
                              _LegendDot(color: AppColors.primary, label: l10n.legendProven),
                              _LegendDot(color: AppColors.primaryLight, label: l10n.legendPartial),
                              _LegendDot(color: AppColors.action, label: l10n.legendToday),
                              _LegendHatched(label: l10n.legendMissed),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Last 7 days bar chart (Reference 1 style with hatched empty bars)
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.last7Days, style: tt.titleMedium),
                          const SizedBox(height: 16),
                          _SevenDayBars(
                            today: stats.today,
                            dayTotals: stats.dayTotals,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // XP by life area
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.xpByArea, style: tt.titleMedium),
                          const SizedBox(height: 12),
                          _AreaXpBars(xpByArea: stats.xpByArea, l10n: l10n),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthCalendar extends StatelessWidget {
  const _MonthCalendar({required this.today, required this.dayTotals});

  final DateTime today;
  final Map<String, ({int due, int done})> dayTotals;

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(today.year, today.month, 1);
    final daysInMonth = DateTime(today.year, today.month + 1, 0).day;
    final leadingBlanks = (firstDay.weekday - 1); // Mon = 0
    final fmt = DateFormat('yyyy-MM-dd');

    final cells = <Widget>[
      for (final d in ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
        Center(
          child: Text(
            d,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      for (int i = 0; i < leadingBlanks; i++) const SizedBox(),
      for (int day = 1; day <= daysInMonth; day++)
        _buildDayCell(
          day: day,
          isToday: day == today.day,
          totals: dayTotals[fmt.format(DateTime(today.year, today.month, day))],
          isPast: day < today.day,
        ),
    ];

    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 6,
      children: cells,
    );
  }

  Widget _buildDayCell({
    required int day,
    required bool isToday,
    required ({int due, int done})? totals,
    required bool isPast,
  }) {
    final allDone = totals != null && totals.due > 0 && totals.done >= totals.due;
    final someDone = totals != null && totals.done > 0 && !allDone;
    final missed = isPast && totals != null && totals.due > 0 && totals.done == 0;

    if (missed) {
      return HatchedBox(
        borderRadius: 999,
        backgroundColor: const Color(0xFFF7F7F7),
        child: Center(
          child: Text(
            '$day',
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    Color bg = Colors.transparent;
    Color fg = AppColors.ink;
    if (allDone) {
      bg = AppColors.primary;
      fg = Colors.white;
    } else if (isToday) {
      bg = AppColors.action;
      fg = Colors.white;
    } else if (someDone) {
      bg = AppColors.primaryLight;
      fg = AppColors.healthFg;
    }

    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: isToday && allDone
            ? Border.all(color: AppColors.action, width: 2.5)
            : null,
      ),
      child: Text(
        '$day',
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: (allDone || isToday || someDone)
              ? FontWeight.w800
              : FontWeight.w500,
          color: fg,
        ),
      ),
    );
  }
}

class _SevenDayBars extends StatelessWidget {
  const _SevenDayBars({required this.today, required this.dayTotals});

  final DateTime today;
  final Map<String, ({int due, int done})> dayTotals;

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('yyyy-MM-dd');
    final days = List.generate(7, (i) => today.subtract(Duration(days: 6 - i)));

    return SizedBox(
      height: 150,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (final d in days) () {
            final key = fmt.format(d);
            final totals = dayTotals[key];
            final ratio = (totals == null || totals.due == 0)
                ? 0.0
                : (totals.done / totals.due).clamp(0.0, 1.0);
            final isToday = d.day == today.day && d.month == today.month;

            return Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '${(ratio * 100).round()}%',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  width: 28,
                  height: 104,
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      const Positioned.fill(
                        child: HatchedBox(
                          borderRadius: 10,
                          backgroundColor: Color(0xFFF6F6F6),
                          gap: 6,
                          child: SizedBox.expand(),
                        ),
                      ),
                      if (ratio > 0)
                        Container(
                          width: 28,
                          height: 104 * ratio,
                          decoration: BoxDecoration(
                            color: isToday ? AppColors.ink : AppColors.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${d.day}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isToday ? FontWeight.w900 : FontWeight.w600,
                    color: isToday ? AppColors.action : AppColors.muted,
                  ),
                ),
              ],
            );
          }(),
        ],
      ),
    );
  }
}

class _AreaXpBars extends StatelessWidget {
  const _AreaXpBars({required this.xpByArea, required this.l10n});

  final Map<LifeArea, int> xpByArea;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final maxXp = xpByArea.values.fold<int>(0, (a, b) => a > b ? a : b);
    if (maxXp == 0) {
      return Text(l10n.noStatsYet, style: const TextStyle(color: AppColors.muted));
    }

    return Column(
      children: [
        for (final area in LifeArea.values) ...[
          Row(
            children: [
              SizedBox(
                width: 74,
                child: Text(
                  area.label(l10n),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: (xpByArea[area] ?? 0) / maxXp,
                    minHeight: 10,
                    backgroundColor: AppColors.background,
                    color: area.fgColor,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 48,
                child: Text(
                  '${xpByArea[area] ?? 0}',
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.muted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
      ],
    );
  }
}

class _LegendHatched extends StatelessWidget {
  const _LegendHatched({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          width: 12,
          height: 12,
          child: HatchedBox(borderRadius: 99, gap: 4, strokeWidth: 1.5, child: SizedBox()),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
      ],
    );
  }
}
