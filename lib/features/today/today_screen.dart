import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/geo_utils.dart';
import '../../core/widgets/illustration_view.dart';
import '../../core/widgets/pill_banner.dart';
import '../../core/widgets/tier_badge.dart';
import '../../data/models/enums.dart';
import '../../data/models/task_models.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  bool _bannerDismissed = false;

  Future<void> _refresh() async {
    ref.invalidate(profileProvider);
    ref.invalidate(todayInstancesProvider);
    await ref.read(todayInstancesProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tt = Theme.of(context).textTheme;
    final profileAsync = ref.watch(profileProvider);
    final instancesAsync = ref.watch(todayInstancesProvider);
    final filter = ref.watch(areaFilterProvider);

    final profile = profileAsync.value;
    final allInstances = instancesAsync.value ?? const <TaskInstance>[];
    final pendingCount =
        allInstances.where((i) => i.status == InstanceStatus.pending).length;
    final visible = filter == null
        ? allInstances
        : allInstances.where((i) => i.template.lifeArea == filter).toList();

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _refresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                sliver: SliverList.list(
                  children: [
                    // Top bar with brand pill and avatar
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                l10n.appName,
                                style: tt.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () => context.push('/profile'),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: const BoxDecoration(
                              color: AppColors.ink,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              profile?.initials ?? 'P',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    // Hero headline (Reference 1 style)
                    Text(
                      l10n.todayHeadline,
                      style: tt.displaySmall?.copyWith(fontSize: 32),
                    ),
                    const SizedBox(height: 16),
                    // Compact stat card: streak, discipline, level + XP bar
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              _StatMini(
                                icon: Icons.local_fire_department_rounded,
                                iconColor: AppColors.action,
                                value: '${profile?.currentStreak ?? 0}',
                                label: l10n.streakDays(profile?.currentStreak ?? 0),
                              ),
                              _DividerVert(),
                              _StatMini(
                                icon: Icons.shield_rounded,
                                iconColor: AppColors.primary,
                                value: '${profile?.disciplineScore ?? 0}',
                                label: l10n.disciplineLabel,
                              ),
                              _DividerVert(),
                              _StatMini(
                                icon: Icons.workspace_premium_rounded,
                                iconColor: AppColors.gold,
                                value: l10n.levelLabel(profile?.level ?? 1),
                                label: l10n.xpLabel(profile?.totalXp ?? 0),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: profile == null
                                  ? 0
                                  : levelProgress(profile.totalXp, profile.level),
                              minHeight: 7,
                              backgroundColor: AppColors.background,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!_bannerDismissed && allInstances.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      PillBanner(
                        icon: pendingCount > 0
                            ? Icons.auto_awesome_rounded
                            : Icons.celebration_rounded,
                        iconColor: pendingCount > 0
                            ? AppColors.action
                            : AppColors.primary,
                        message: pendingCount > 0
                            ? l10n.pendingBanner(pendingCount)
                            : l10n.allDoneBanner,
                        onDismiss: () => setState(() => _bannerDismissed = true),
                      ),
                    ],
                    const SizedBox(height: 16),
                    // Life area chips (Reference 2 style)
                    SizedBox(
                      height: 38,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _FilterChip(
                            label: l10n.allAreas,
                            active: filter == null,
                            onTap: () =>
                                ref.read(areaFilterProvider.notifier).select(null),
                          ),
                          for (final area in LifeArea.values) ...[
                            const SizedBox(width: 8),
                            _FilterChip(
                              label: area.label(l10n),
                              icon: area.icon,
                              active: filter == area,
                              onTap: () => ref
                                  .read(areaFilterProvider.notifier)
                                  .select(filter == area ? null : area),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(l10n.todayTasks, style: tt.titleLarge),
                        Text(
                          '${allInstances.length - pendingCount}/${allInstances.length}',
                          style: tt.titleSmall?.copyWith(color: AppColors.muted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
              if (instancesAsync.isLoading && allInstances.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (instancesAsync.hasError && allInstances.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(l10n.loadError, textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: _refresh,
                            child: Text(l10n.retry),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else if (visible.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 96),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const IllustrationView(name: 'empty_today', size: 150),
                        const SizedBox(height: 12),
                        Text(l10n.emptyTodayTitle, style: tt.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          l10n.emptyTodaySubtitle,
                          textAlign: TextAlign.center,
                          style: tt.bodySmall,
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: () => context.push('/task/new'),
                          icon: const Icon(Icons.add_rounded),
                          label: Text(l10n.addFirstTask),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  sliver: SliverList.separated(
                    itemCount: visible.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, idx) => _TaskCard(instance: visible[idx]),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatMini extends StatelessWidget {
  const _StatMini({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: iconColor),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.muted, fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}

class _DividerVert extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 32, color: AppColors.border);
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData? icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? AppColors.ink : AppColors.surface,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 14,
                  color: active ? Colors.white : AppColors.ink,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  color: active ? Colors.white : AppColors.ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.instance});

  final TaskInstance instance;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tpl = instance.template;
    final done = instance.status == InstanceStatus.done;
    final proof = instance.latestProof;
    final isGold = tpl.proofType == ProofType.combo;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: done
            ? Border.all(color: AppColors.primary.withValues(alpha: 0.28), width: 1.2)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: tpl.lifeArea.bgColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  tpl.lifeArea.icon,
                  color: tpl.lifeArea.fgColor,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tpl.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        decoration: done ? TextDecoration.lineThrough : null,
                        color: done ? AppColors.muted : AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              tpl.proofType.icon,
                              size: 13,
                              color: isGold ? const Color(0xFFB58200) : AppColors.muted,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${tpl.proofType.label(l10n)} · ${l10n.proofMultiplier(tpl.proofType.multiplier)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: isGold
                                    ? const Color(0xFFB58200)
                                    : AppColors.muted,
                                fontWeight: isGold ? FontWeight.w700 : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        if (tpl.formattedTime != null)
                          Text(
                            tpl.formattedTime!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => context.push('/task/${tpl.id}/edit'),
                icon: const Icon(Icons.more_horiz_rounded, color: AppColors.muted),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          if (tpl.place != null && !done) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.place_outlined, size: 14, color: AppColors.muted),
                const SizedBox(width: 4),
                Text(
                  tpl.place!.name,
                  style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
                ),
              ],
            ),
          ],
          if (done && proof != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                TierBadge(tier: proof.tier),
                const SizedBox(width: 8),
                Text(
                  l10n.xpGain(proof.xpAwarded),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
            if (proof.aiReason != null && proof.aiReason!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                proof.aiReason!,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.muted,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ] else ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: isGold ? AppColors.gold : AppColors.action,
                  foregroundColor: isGold ? AppColors.ink : Colors.white,
                  minimumSize: const Size(0, 42),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                ),
                onPressed: () => context.push('/prove/${instance.id}'),
                icon: Icon(tpl.proofType.icon, size: 16),
                label: Text(l10n.proveIt),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
