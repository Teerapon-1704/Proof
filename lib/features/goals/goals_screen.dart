import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/circle_icon_button.dart';
import '../../core/widgets/illustration_view.dart';
import '../../data/models/enums.dart';
import '../../data/models/goal.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tt = Theme.of(context).textTheme;
    final goalsAsync = ref.watch(goalsProvider);
    final counts = ref.watch(goalProvenCountsProvider).value ?? const {};

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(goalsProvider);
            ref.invalidate(goalProvenCountsProvider);
            await ref.read(goalsProvider.future);
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(l10n.goalsTitle, style: tt.headlineMedium),
                      CircleIconButton(
                        icon: Icons.add_rounded,
                        backgroundColor: AppColors.ink,
                        iconColor: Colors.white,
                        onPressed: () => _openGoalEditor(context, ref, l10n),
                      ),
                    ],
                  ),
                ),
              ),
              goalsAsync.when(
                loading: () => const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, _) => SliverFillRemaining(
                  child: Center(
                    child: OutlinedButton(
                      onPressed: () => ref.invalidate(goalsProvider),
                      child: Text(l10n.retry),
                    ),
                  ),
                ),
                data: (goals) {
                  if (goals.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 96),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const IllustrationView(name: 'empty_goals', size: 160),
                            const SizedBox(height: 12),
                            Text(l10n.emptyGoalsTitle, style: tt.titleMedium),
                            const SizedBox(height: 4),
                            Text(
                              l10n.emptyGoalsSubtitle,
                              textAlign: TextAlign.center,
                              style: tt.bodySmall,
                            ),
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              onPressed: () => _openGoalEditor(context, ref, l10n),
                              icon: const Icon(Icons.add_rounded),
                              label: Text(l10n.newGoal),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                    sliver: SliverList.separated(
                      itemCount: goals.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (ctx, idx) {
                        final g = goals[idx];
                        final done = counts[g.id] ?? 0;
                        return _GoalCard(
                          goal: g,
                          doneCount: done,
                          onTap: () => _openGoalEditor(ctx, ref, l10n, existing: g),
                          onAddTask: () => ctx.push('/task/new?goalId=${g.id}'),
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openGoalEditor(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n, {
    Goal? existing,
  }) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final targetCtrl = TextEditingController(
      text: existing?.targetCount?.toString() ?? '',
    );
    var area = existing?.lifeArea ?? LifeArea.health;
    var busy = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    existing == null ? l10n.newGoal : l10n.editGoal,
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  if (existing != null)
                    IconButton(
                      icon: const Icon(Icons.archive_outlined, color: AppColors.danger),
                      onPressed: () async {
                        await ref.read(proofRepositoryProvider).archiveGoal(existing.id);
                        ref.invalidate(goalsProvider);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(
                  labelText: l10n.goalTitleLabel,
                  hintText: l10n.goalTitleHint,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: targetCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.goalTargetCountLabel,
                  hintText: '20',
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final a in LifeArea.values)
                    ChoiceChip(
                      label: Text(a.label(l10n)),
                      selected: area == a,
                      selectedColor: a.bgColor,
                      onSelected: (_) => setModalState(() => area = a),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: busy
                    ? null
                    : () async {
                        final title = titleCtrl.text.trim();
                        if (title.isEmpty) return;
                        setModalState(() => busy = true);
                        final targetCount = int.tryParse(targetCtrl.text.trim());
                        await ref.read(proofRepositoryProvider).saveGoal(
                              id: existing?.id,
                              title: title,
                              lifeArea: area,
                              targetCount: (targetCount != null && targetCount > 0)
                                  ? targetCount
                                  : null,
                            );
                        ref.invalidate(goalsProvider);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                child: Text(busy ? l10n.saving : l10n.save),
              ),
            ],
          ),
        ),
      ),
    );
    titleCtrl.dispose();
    targetCtrl.dispose();
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.goal,
    required this.doneCount,
    required this.onTap,
    required this.onAddTask,
  });

  final Goal goal;
  final int doneCount;
  final VoidCallback onTap;
  final VoidCallback onAddTask;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final target = goal.targetCount;
    final progress = target == null || target == 0
        ? null
        : (doneCount / target).clamp(0.0, 1.0);

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              IllustrationView(name: goal.lifeArea.illustrationName, size: 68),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.title,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      target != null
                          ? l10n.goalProgress(doneCount, target)
                          : l10n.goalProvenCount(doneCount),
                      style: const TextStyle(color: AppColors.muted, fontSize: 12.5),
                    ),
                    if (progress != null) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 7,
                          backgroundColor: AppColors.background,
                          color: goal.lifeArea.fgColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                onPressed: onAddTask,
                icon: const Icon(Icons.add_circle_outline_rounded),
                color: AppColors.action,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
