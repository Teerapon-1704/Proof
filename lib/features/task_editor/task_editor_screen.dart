import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/circle_icon_button.dart';
import '../../data/models/enums.dart';
import '../../data/models/task_models.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

class TaskEditorScreen extends ConsumerStatefulWidget {
  const TaskEditorScreen({
    super.key,
    this.templateId,
    this.initialGoalId,
  });

  final String? templateId;
  final String? initialGoalId;

  @override
  ConsumerState<TaskEditorScreen> createState() => _TaskEditorScreenState();
}

class _TaskEditorScreenState extends ConsumerState<TaskEditorScreen> {
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  LifeArea _area = LifeArea.health;
  ProofType _proofType = ProofType.aiPhoto;
  String? _placeId;
  String? _goalId;
  bool _isRepeat = true;
  Set<int> _repeatDays = {1, 2, 3, 4, 5, 6, 7};
  DateTime _oneOffDate = DateTime.now();
  TimeOfDay? _time;
  int _focusMinutes = 25;
  int _minChars = 100;
  bool _busy = false;
  bool _loadingTemplate = false;
  String? _error;

  bool get _isEditing => widget.templateId != null;

  @override
  void initState() {
    super.initState();
    _goalId = widget.initialGoalId;
    if (_isEditing) {
      _loadExisting();
    }
  }

  Future<void> _loadExisting() async {
    setState(() => _loadingTemplate = true);
    try {
      final list = await ref.read(proofRepositoryProvider).fetchTemplates();
      TaskTemplate? found;
      for (final t in list) {
        if (t.id == widget.templateId) {
          found = t;
          break;
        }
      }
      if (found != null && mounted) {
        _titleController.text = found.title;
        _notesController.text = found.notes ?? '';
        _area = found.lifeArea;
        _proofType = found.proofType;
        _placeId = found.placeId;
        _goalId = found.goalId;
        if (found.repeatDays.isNotEmpty) {
          _isRepeat = true;
          _repeatDays = found.repeatDays.toSet();
        } else {
          _isRepeat = false;
          _oneOffDate = found.oneOffDate ?? DateTime.now();
        }
        if (found.formattedTime != null) {
          final parts = found.formattedTime!.split(':');
          _time = TimeOfDay(
            hour: int.tryParse(parts[0]) ?? 9,
            minute: int.tryParse(parts[1]) ?? 0,
          );
        }
        _focusMinutes = found.focusMinutes ?? 25;
        _minChars = found.minChars ?? 100;
      }
    } finally {
      if (mounted) setState(() => _loadingTemplate = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _error = l10n.taskTitleRequired);
      return;
    }
    if (_proofType.needsLocation && _placeId == null) {
      setState(() => _error = l10n.placeRequired);
      return;
    }
    if (_isRepeat && _repeatDays.isEmpty) {
      setState(() => _error = l10n.scheduleRequired);
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final timeStr = _time == null
          ? null
          : '${_time!.hour.toString().padLeft(2, '0')}:${_time!.minute.toString().padLeft(2, '0')}:00';
      await ref.read(proofRepositoryProvider).saveTemplate(
            id: widget.templateId,
            title: title,
            notes: _notesController.text,
            lifeArea: _area,
            proofType: _proofType,
            placeId: _placeId,
            goalId: _goalId,
            repeatDays: _isRepeat ? (_repeatDays.toList()..sort()) : const [],
            oneOffDate: _isRepeat ? null : _oneOffDate,
            timeOfDay: timeStr,
            focusMinutes: _focusMinutes,
            minChars: _minChars,
          );
      ref.invalidate(todayInstancesProvider);
      ref.invalidate(goalProvenCountsProvider);
      if (mounted) context.pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = l10n.loadError;
        });
      }
    }
  }

  Future<void> _archive() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.archive),
        content: Text(l10n.archiveTaskConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.archive),
          ),
        ],
      ),
    );
    if (ok != true || widget.templateId == null) return;
    await ref.read(proofRepositoryProvider).archiveTemplate(widget.templateId!);
    ref.invalidate(todayInstancesProvider);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tt = Theme.of(context).textTheme;
    final places = ref.watch(placesProvider).value ?? const [];
    final goals = ref.watch(goalsProvider).value ?? const [];

    final dayLabels = [
      (1, l10n.dayMon),
      (2, l10n.dayTue),
      (3, l10n.dayWed),
      (4, l10n.dayThu),
      (5, l10n.dayFri),
      (6, l10n.daySat),
      (7, l10n.daySun),
    ];

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: CircleIconButton(
            icon: Icons.close_rounded,
            onPressed: () => context.pop(),
          ),
        ),
        title: Text(_isEditing ? l10n.editTask : l10n.newTask),
        actions: [
          if (_isEditing)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: CircleIconButton(
                icon: Icons.archive_outlined,
                iconColor: AppColors.danger,
                onPressed: _archive,
              ),
            ),
        ],
      ),
      body: _loadingTemplate
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _titleController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: l10n.taskTitleLabel,
                      hintText: l10n.taskTitleHint,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _notesController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: l10n.taskNotesLabel,
                      hintText: l10n.taskNotesHint,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(l10n.lifeAreaLabel, style: tt.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final area in LifeArea.values)
                        ChoiceChip(
                          avatar: Icon(area.icon, size: 16, color: area.fgColor),
                          label: Text(area.label(l10n)),
                          selected: _area == area,
                          selectedColor: area.bgColor,
                          onSelected: (_) => setState(() => _area = area),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(l10n.proofTypeLabel, style: tt.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final type in ProofType.values)
                        _ProofTypeOption(
                          type: type,
                          selected: _proofType == type,
                          onTap: () => setState(() {
                            _proofType = type;
                            _error = null;
                          }),
                        ),
                    ],
                  ),
                  if (_proofType.needsLocation) ...[
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(l10n.placeLabel, style: tt.titleSmall),
                        TextButton.icon(
                          onPressed: () async {
                            await context.push('/places');
                            ref.invalidate(placesProvider);
                          },
                          icon: const Icon(Icons.add_location_alt_outlined, size: 16),
                          label: Text(l10n.addPlaceShortcut),
                        ),
                      ],
                    ),
                    if (places.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.actionLight,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          l10n.emptyPlacesSubtitle,
                          style: const TextStyle(color: AppColors.careerFg, fontSize: 13),
                        ),
                      )
                    else
                      DropdownButtonFormField<String>(
                        initialValue: places.any((p) => p.id == _placeId)
                            ? _placeId
                            : null,
                        decoration: InputDecoration(
                          hintText: l10n.placeLabel,
                          prefixIcon: const Icon(Icons.place_rounded),
                        ),
                        items: places
                            .map((p) => DropdownMenuItem(
                                  value: p.id,
                                  child: Text('${p.name} (${p.radiusM} m)'),
                                ))
                            .toList(),
                        onChanged: (v) => setState(() => _placeId = v),
                      ),
                  ],
                  if (_proofType == ProofType.timer) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${l10n.focusMinutesLabel}: ${l10n.timerMinutes(_focusMinutes)}',
                            style: tt.titleSmall,
                          ),
                          Slider(
                            value: _focusMinutes.toDouble(),
                            min: 1,
                            max: 120,
                            divisions: 119,
                            activeColor: AppColors.primary,
                            onChanged: (v) => setState(() => _focusMinutes = v.round()),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (_proofType == ProofType.reflection) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${l10n.minCharsLabel}: $_minChars',
                            style: tt.titleSmall,
                          ),
                          Slider(
                            value: _minChars.toDouble(),
                            min: 20,
                            max: 500,
                            divisions: 48,
                            activeColor: AppColors.primary,
                            onChanged: (v) => setState(() => _minChars = v.round()),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Text(l10n.scheduleLabel, style: tt.titleSmall),
                  const SizedBox(height: 8),
                  SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(value: false, label: Text(l10n.scheduleOnce)),
                      ButtonSegment(value: true, label: Text(l10n.scheduleRepeat)),
                    ],
                    selected: {_isRepeat},
                    onSelectionChanged: (s) => setState(() => _isRepeat = s.first),
                  ),
                  const SizedBox(height: 12),
                  if (_isRepeat)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (final (day, label) in dayLabels)
                          GestureDetector(
                            onTap: () => setState(() {
                              if (_repeatDays.contains(day)) {
                                _repeatDays.remove(day);
                              } else {
                                _repeatDays.add(day);
                              }
                            }),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              width: 40,
                              height: 40,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _repeatDays.contains(day)
                                    ? AppColors.primary
                                    : AppColors.surface,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                label,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: _repeatDays.contains(day)
                                      ? Colors.white
                                      : AppColors.ink,
                                ),
                              ),
                            ),
                          ),
                      ],
                    )
                  else
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _oneOffDate,
                          firstDate: DateTime.now().subtract(const Duration(days: 1)),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) setState(() => _oneOffDate = picked);
                      },
                      icon: const Icon(Icons.calendar_today_rounded, size: 16),
                      label: Text(DateFormat.yMMMd().format(_oneOffDate)),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: _time ?? TimeOfDay.now(),
                            );
                            if (picked != null) setState(() => _time = picked);
                          },
                          icon: const Icon(Icons.schedule_rounded, size: 16),
                          label: Text(
                            _time == null ? l10n.pickTime : _time!.format(context),
                          ),
                        ),
                      ),
                      if (_time != null) ...[
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () => setState(() => _time = null),
                          child: Text(l10n.clearTime),
                        ),
                      ],
                    ],
                  ),
                  if (goals.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String?>(
                      initialValue: goals.any((g) => g.id == _goalId) ? _goalId : null,
                      decoration: InputDecoration(
                        labelText: l10n.goalLabel,
                        prefixIcon: const Icon(Icons.flag_outlined),
                      ),
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(l10n.noGoal),
                        ),
                        ...goals.map(
                          (g) => DropdownMenuItem<String?>(
                            value: g.id,
                            child: Text(g.title),
                          ),
                        ),
                      ],
                      onChanged: (v) => setState(() => _goalId = v),
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!, style: const TextStyle(color: AppColors.danger)),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _busy ? null : _save,
                    child: Text(_busy ? l10n.saving : l10n.save),
                  ),
                ],
              ),
            ),
    );
  }
}

class _ProofTypeOption extends StatelessWidget {
  const _ProofTypeOption({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final ProofType type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isGold = type == ProofType.combo;
    final activeBg = isGold ? AppColors.gold : AppColors.ink;
    final activeFg = isGold ? AppColors.ink : Colors.white;

    return Material(
      color: selected ? activeBg : AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                type.icon,
                size: 16,
                color: selected ? activeFg : AppColors.ink,
              ),
              const SizedBox(width: 6),
              Text(
                type.label(l10n),
                style: TextStyle(
                  color: selected ? activeFg : AppColors.ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '×${type.multiplier}',
                style: TextStyle(
                  color: selected
                      ? activeFg.withValues(alpha: 0.85)
                      : AppColors.muted,
                  fontWeight: FontWeight.w800,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
