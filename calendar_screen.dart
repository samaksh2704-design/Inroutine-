import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../core/app_controller.dart';
import '../../core/models.dart';
import '../../core/progression_engine.dart';

class CalendarScreen extends StatefulWidget {
  final InroutineController controller;

  const CalendarScreen({super.key, required this.controller});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _visibleMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime _selectedDate = DateTime.now();
  bool _showRules = false;

  Future<void> _showAddHolidaySheet(BuildContext context, DateTime initialDate) async {
    final nameCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    var type = 'sudden';
    var startDate = initialDate;
    var endDate = initialDate;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Add Holiday / Exam Gap', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Holiday Name (e.g. Rainy Day, Exam Gap)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: type,
                  decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                  items: const [
                    DropdownMenuItem(value: 'sudden', child: Text('Sudden Holiday')),
                    DropdownMenuItem(value: 'exam_gap', child: Text('Exam Gap / Prep Leave')),
                    DropdownMenuItem(value: 'national', child: Text('National Holiday')),
                    DropdownMenuItem(value: 'religious', child: Text('Religious / Festival')),
                    DropdownMenuItem(value: 'second_saturday', child: Text('Second / Fourth Saturday')),
                    DropdownMenuItem(value: 'custom', child: Text('Personal / Other')),
                  ],
                  onChanged: (v) => setSheetState(() => type = v ?? 'sudden'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: startDate,
                            firstDate: DateTime(2024),
                            lastDate: DateTime(2035),
                          );
                          if (picked != null) {
                            setSheetState(() {
                              startDate = picked;
                              if (endDate.isBefore(startDate)) endDate = startDate;
                            });
                          }
                        },
                        child: Text('Start: ${ProgressionEngine.toDateKey(startDate)}'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: endDate,
                            firstDate: startDate,
                            lastDate: startDate.add(const Duration(days: 60)),
                          );
                          if (picked != null) setSheetState(() => endDate = picked);
                        },
                        child: Text('End: ${ProgressionEngine.toDateKey(endDate)}'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(labelText: 'Note (optional)', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () async {
                    final name = nameCtrl.text.trim();
                    if (name.isEmpty) return;
                    final entries = <HolidayEntry>[];
                    var cursor = DateTime(startDate.year, startDate.month, startDate.day);
                    final end = DateTime(endDate.year, endDate.month, endDate.day);
                    var count = 0;
                    while (!cursor.isAfter(end) && count < 60) {
                      final key = ProgressionEngine.toDateKey(cursor);
                      entries.add(
                        HolidayEntry(
                          id: 'hol_$key',
                          dateKey: key,
                          name: name,
                          type: type,
                          note: noteCtrl.text.trim(),
                        ),
                      );
                      cursor = cursor.add(const Duration(days: 1));
                      count += 1;
                    }
                    await widget.controller.addHolidayEntries(entries);
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Save Holiday'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _typeColor(String? type) {
    switch (type) {
      case 'sudden':
        return InroutineColors.rose;
      case 'exam_gap':
        return InroutineColors.violet;
      case 'national':
        return InroutineColors.amber;
      case 'religious':
        return InroutineColors.teal;
      case 'second_saturday':
        return InroutineColors.indigo;
      default:
        return InroutineColors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final selectedKey = ProgressionEngine.toDateKey(_selectedDate);
    final selectedStatus = c.classifyDate(_selectedDate);
    final monthFirst = DateTime(_visibleMonth.year, _visibleMonth.month, 1);
    final daysInMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0).day;
    final leadingBlanks = monthFirst.weekday - 1; // Mon=1..Sun=7
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    const dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    final scheduled = c.routines
        .where((r) => r.isScheduledOn(_selectedDate, isHoliday: selectedStatus.isHoliday))
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Calendar', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            Row(
              children: [
                IconButton(
                  tooltip: 'Holiday Rules',
                  onPressed: () => setState(() => _showRules = !_showRules),
                  icon: const Icon(Icons.tune_rounded),
                ),
                FilledButton.icon(
                  onPressed: () => _showAddHolidaySheet(context, _selectedDate),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Holiday'),
                ),
              ],
            ),
          ],
        ),
        if (_showRules) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: inroutineCardDecoration(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Automatic Holiday Rules', style: TextStyle(fontWeight: FontWeight.w700)),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Auto Second Saturday Off'),
                  value: c.calendarConfig.autoSecondSaturday,
                  onChanged: (v) => c.updateCalendarConfig(c.calendarConfig.copyWith(autoSecondSaturday: v)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Auto Fourth Saturday Off'),
                  value: c.calendarConfig.autoFourthSaturday,
                  onChanged: (v) => c.updateCalendarConfig(c.calendarConfig.copyWith(autoFourthSaturday: v)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Sundays as Holidays'),
                  value: c.calendarConfig.includeSundaysAsHoliday,
                  onChanged: (v) => c.updateCalendarConfig(c.calendarConfig.copyWith(includeSundaysAsHoliday: v)),
                ),
                const SizedBox(height: 6),
                const Text('School / Work Days', style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: List.generate(7, (idx) {
                    final wd = idx + 1;
                    final selected = c.calendarConfig.schoolDays.contains(wd);
                    return FilterChip(
                      label: Text(dayLabels[idx]),
                      selected: selected,
                      onSelected: (on) {
                        final next = [...c.calendarConfig.schoolDays];
                        if (on && !next.contains(wd)) next.add(wd);
                        if (!on) next.remove(wd);
                        c.updateCalendarConfig(c.calendarConfig.copyWith(schoolDays: next));
                      },
                    );
                  }),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => c.addHolidayEntries(
                    ProgressionEngine.commonHolidayPresets(_visibleMonth.year),
                  ),
                  child: Text('Load ${_visibleMonth.year} National Presets'),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: inroutineCardDecoration(context),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => setState(() {
                      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month - 1, 1);
                    }),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Text(
                    '${months[_visibleMonth.month - 1]} ${_visibleMonth.year}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  IconButton(
                    onPressed: () => setState(() {
                      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1, 1);
                    }),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: dayLabels
                    .map(
                      (l) => Expanded(
                        child: Center(
                          child: Text(
                            l,
                            style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                ),
                itemCount: leadingBlanks + daysInMonth,
                itemBuilder: (context, idx) {
                  if (idx < leadingBlanks) return const SizedBox.shrink();
                  final day = idx - leadingBlanks + 1;
                  final date = DateTime(_visibleMonth.year, _visibleMonth.month, day);
                  final key = ProgressionEngine.toDateKey(date);
                  final info = c.classifyDate(date);
                  final isSelected = key == selectedKey;
                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => setState(() => _selectedDate = date),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: isSelected
                            ? InroutineColors.blue
                            : info.isHoliday
                                ? _typeColor(info.type).withAlpha(32)
                                : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$day',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected ? Colors.white : null,
                            ),
                          ),
                          if (info.isHoliday)
                            Container(
                              width: 5,
                              height: 5,
                              margin: const EdgeInsets.only(top: 2),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isSelected ? Colors.white : _typeColor(info.type),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: inroutineCardDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(selectedKey, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                        Text(
                          selectedStatus.isHoliday
                              ? 'Holiday · ${selectedStatus.reason}'
                              : 'Regular Day',
                          style: TextStyle(
                            fontSize: 12,
                            color: selectedStatus.isHoliday
                                ? _typeColor(selectedStatus.type)
                                : InroutineColors.emerald,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (selectedStatus.entry != null)
                    IconButton(
                      tooltip: 'Remove holiday',
                      onPressed: () => c.deleteHoliday(selectedStatus.entry!.id),
                      icon: const Icon(Icons.delete_outline_rounded, color: InroutineColors.rose),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (scheduled.isEmpty)
                const Text('No routines scheduled for this day.', style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)))
              else
                ...scheduled.map(
                  (r) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      '• ${r.name} (${r.scheduleLabel})',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (c.holidays.isNotEmpty) ...[
          const SizedBox(height: 14),
          const Text('Saved Holidays & Exam Gaps', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ...c.holidays.take(20).map(
                (h) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: inroutineCardDecoration(context, radius: 14),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(color: _typeColor(h.type), shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(h.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                            Text('${h.dateKey} · ${h.typeLabel}', style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => c.deleteHoliday(h.id),
                        icon: const Icon(Icons.close_rounded, size: 18),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ],
    );
  }
}
