import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../core/app_controller.dart';
import '../../core/models.dart';
import '../../core/progression_engine.dart';

class DashboardScreen extends StatefulWidget {
  final InroutineController controller;
  final void Function(int tabIndex) onNavigate;

  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onNavigate,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late TextEditingController _labelCtrl;

  @override
  void initState() {
    super.initState();
    _labelCtrl = TextEditingController(text: widget.controller.primaryColumnLabel);
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    super.dispose();
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Future<void> _handleToggle(BuildContext context, Routine r, TaskItem t) async {
    final result = await widget.controller.toggleTask(r, t);
    if (!context.mounted) return;
    if (result.leveledUp) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Level ${result.newLevel} Reached'),
          content: Text('Your standing is now ${result.newRankName}.'),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Continue'),
            ),
          ],
        ),
      );
    } else if (result.newlyUnlocked.isNotEmpty) {
      final first = result.newlyUnlocked.first;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Achievement unlocked: ${first.title} (+${first.bonusExp} EXP)'),
        ),
      );
    } else {
      final sign = result.expDelta >= 0 ? '+' : '';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text('${result.completed ? 'Completed' : 'Undid'} "${t.name}" ($sign${result.expDelta} EXP)'),
        ),
      );
    }
  }

  Widget _buildRoutineColumn({
    required BuildContext context,
    required Widget header,
    required String subtitle,
    required List<Routine> items,
    required Set<String> doneIds,
    required bool isHolidayToday,
    required String emptyText,
    required String footerText,
    required String footerActionLabel,
    required VoidCallback onFooterTap,
    required Color? highlightColor,
  }) {
    final c = widget.controller;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: inroutineCardDecoration(context).copyWith(
        border: Border.all(
          color: highlightColor ??
              (Theme.of(context).brightness == Brightness.dark
                  ? InroutineColors.darkBorder
                  : InroutineColors.lightBorder),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0x2894A3B8)),
              ),
              child: Text(
                emptyText,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
              ),
            )
          else
            ...items.map((routine) {
              final accent = InroutineColors.fromKey(routine.colorKey);
              final doneCount = routine.tasks.where((t) => doneIds.contains(t.id)).length;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0x0D94A3B8),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0x1F94A3B8)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            routine.name,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                          ),
                        ),
                        Text(
                          '${routine.scheduleLabel} · $doneCount/${routine.tasks.length}',
                          style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...routine.tasks.map((task) {
                      final done = doneIds.contains(task.id);
                      return InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => _handleToggle(context, routine, task),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
                          child: Row(
                            children: [
                              Icon(
                                done
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                color: done
                                    ? InroutineColors.emerald
                                    : const Color(0xFF64748B),
                                size: 22,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  task.name,
                                  style: TextStyle(
                                    fontSize: 13,
                                    decoration: done ? TextDecoration.lineThrough : null,
                                    color: done ? const Color(0xFF94A3B8) : null,
                                  ),
                                ),
                              ),
                              Text(
                                '+${task.expReward}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: done
                                      ? InroutineColors.emerald
                                      : InroutineColors.blue,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              );
            }),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  footerText,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                ),
              ),
              TextButton(
                onPressed: onFooterTap,
                child: Text(footerActionLabel, style: const TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final today = DateTime.now();
    final todayKey = ProgressionEngine.toDateKey(today);
    final todayStatus = c.classifyDate(today);
    final levelInfo = c.levelInfo;
    final streaks = c.streaks;

    final scheduledToday = c.routines
        .where((r) => r.isScheduledOn(today, isHoliday: todayStatus.isHoliday))
        .expand((r) => r.tasks)
        .toList();
    final doneIds = c.completions
        .where((l) => l.dateKey == todayKey)
        .map((l) => l.taskId)
        .toSet();
    final completedCount = scheduledToday.where((t) => doneIds.contains(t.id)).length;
    final remainingCount = scheduledToday.length - completedCount;
    final pct = scheduledToday.isEmpty
        ? 0
        : ((completedCount / scheduledToday.length) * 100).round();
    final todayExp = c.completions
        .where((l) => l.dateKey == todayKey)
        .fold<int>(0, (s, l) => s + l.expAwarded);

    final primaryItems = c.routines.where((r) {
      if (r.scheduleType == 'holidays' || r.scheduleType == 'weekends') return false;
      if (r.scheduleType == 'custom') {
        return !todayStatus.isHoliday && r.isScheduledOn(today, isHoliday: false);
      }
      return true;
    }).toList();

    final holidayItems = c.routines.where((r) {
      if (r.scheduleType == 'holidays' || r.scheduleType == 'weekends') return true;
      if (r.scheduleType == 'custom') {
        return todayStatus.isHoliday && r.isScheduledOn(today, isHoliday: true);
      }
      return false;
    }).toList();

    HolidayEntry? nextHoliday;
    for (final h in c.holidays) {
      if (h.dateKey.compareTo(todayKey) > 0) {
        nextHoliday = h;
        break;
      }
    }

    final primaryDone = primaryItems
        .expand((r) => r.tasks)
        .where((t) => doneIds.contains(t.id))
        .length;
    final primaryTotal = primaryItems.fold<int>(0, (s, r) => s + r.tasks.length);
    final holidayDone = holidayItems
        .expand((r) => r.tasks)
        .where((t) => doneIds.contains(t.id))
        .length;
    final holidayTotal = holidayItems.fold<int>(0, (s, r) => s + r.tasks.length);

    final statusLabel = todayStatus.isHoliday
        ? 'Holiday (${todayStatus.reason})'
        : (c.primaryColumnLabel.trim().isNotEmpty
            ? c.primaryColumnLabel.trim()
            : 'Regular Day');

    final primaryColumn = _buildRoutineColumn(
      context: context,
      header: TextField(
        controller: _labelCtrl,
        onChanged: (v) => c.updatePrimaryColumnLabel(v),
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        decoration: const InputDecoration(
          isDense: true,
          hintText: 'Write what this routine is for...',
          border: UnderlineInputBorder(),
          suffixIcon: Icon(Icons.edit_rounded, size: 16),
        ),
      ),
      subtitle: '${!todayStatus.isHoliday ? "Active today" : "Not active today"} · $primaryDone/$primaryTotal tasks done',
      items: primaryItems,
      doneIds: doneIds,
      isHolidayToday: todayStatus.isHoliday,
      emptyText: 'No routines in this column yet. Tap Manage to add one.',
      footerText: c.calendarConfig.autoSecondSaturday
          ? 'Sundays & 2nd Saturdays auto-off'
          : 'Uses your Calendar rules',
      footerActionLabel: 'Manage',
      onFooterTap: () => widget.onNavigate(1),
      highlightColor: !todayStatus.isHoliday ? InroutineColors.emerald.withAlpha(110) : null,
    );

    final holidayColumn = _buildRoutineColumn(
      context: context,
      header: Row(
        children: const [
          Icon(Icons.wb_sunny_rounded, color: InroutineColors.amber, size: 20),
          SizedBox(width: 8),
          Text('Holidays', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ],
      ),
      subtitle: todayStatus.isHoliday
          ? 'Active today · ${todayStatus.reason}'
          : '$holidayDone/$holidayTotal tasks done',
      items: holidayItems,
      doneIds: doneIds,
      isHolidayToday: todayStatus.isHoliday,
      emptyText: 'No routines set for Holidays or Exam Gaps yet.',
      footerText: nextHoliday != null
          ? 'Next: ${nextHoliday.name} (${nextHoliday.dateKey})'
          : 'No upcoming custom holidays',
      footerActionLabel: 'Add holiday',
      onFooterTap: () => widget.onNavigate(2),
      highlightColor: todayStatus.isHoliday ? InroutineColors.amber.withAlpha(130) : null,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        // Welcome Header Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              colors: [Color(0xFF0F1729), Color(0xFF172554)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: const Color(0x333B82F6)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$todayKey · $statusLabel',
                style: TextStyle(
                  color: todayStatus.isHoliday
                      ? const Color(0xFFFCD34D)
                      : const Color(0xFF6EE7B7),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${_greeting()}, ${c.username}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                pct == 100 && scheduledToday.isNotEmpty
                    ? 'Every scheduled task for today is complete.'
                    : 'Small repeatable actions compound into lasting discipline.',
                style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Level & Rank Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: inroutineCardDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Level ${levelInfo.level} · ${levelInfo.currentRank.name}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        levelInfo.nextRank != null
                            ? 'Next rank: ${levelInfo.nextRank!.name} (Lv. ${levelInfo.nextRank!.minLevel})'
                            : 'Maximum rank reached',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                      ),
                    ],
                  ),
                  Text(
                    '${levelInfo.totalExp} EXP',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: InroutineColors.blue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: levelInfo.progress,
                  minHeight: 8,
                  backgroundColor: const Color(0x2694A3B8),
                  valueColor: const AlwaysStoppedAnimation(InroutineColors.violet),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${levelInfo.expIntoLevel} / ${levelInfo.expForNextLevel} EXP to Level ${levelInfo.level + 1}',
                style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Daily Stats Row
        Row(
          children: [
            Expanded(child: _MiniMetric(context: context, label: 'Today', value: '$pct%')),
            const SizedBox(width: 10),
            Expanded(child: _MiniMetric(context: context, label: 'Done', value: '$completedCount')),
            const SizedBox(width: 10),
            Expanded(child: _MiniMetric(context: context, label: 'Left', value: '$remainingCount')),
            const SizedBox(width: 10),
            Expanded(child: _MiniMetric(context: context, label: 'EXP', value: '+$todayExp')),
          ],
        ),
        const SizedBox(height: 16),

        // Two-Column Routine Checklists (no standalone checklist!)
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 700) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: primaryColumn),
                  const SizedBox(width: 14),
                  Expanded(child: holidayColumn),
                ],
              );
            }
            return Column(
              children: [
                primaryColumn,
                const SizedBox(height: 14),
                holidayColumn,
              ],
            );
          },
        ),
        const SizedBox(height: 16),

        // Consistency Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: inroutineCardDecoration(context),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Current Streak', style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
                  Text('${streaks.current} days', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('Longest Streak', style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
                  Text('${streaks.longest} days', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => widget.onNavigate(4),
                icon: const Icon(Icons.analytics_rounded, size: 18),
                label: const Text('Analytics'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => widget.onNavigate(2),
                icon: const Icon(Icons.calendar_month_rounded, size: 18),
                label: const Text('Calendar'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MiniMetric extends StatelessWidget {
  final BuildContext context;
  final String label;
  final String value;

  const _MiniMetric({required this.context, required this.label, required this.value});

  @override
  Widget build(BuildContext _) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: inroutineCardDecoration(context, radius: 14),
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
        ],
      ),
    );
  }
}
