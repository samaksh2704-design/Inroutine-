import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../core/app_controller.dart';
import '../../core/models.dart';
import '../../core/templates.dart';

class RoutinesScreen extends StatelessWidget {
  final InroutineController controller;

  const RoutinesScreen({super.key, required this.controller});

  Future<void> _showAddRoutineDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    var category = RoutineTemplates.categories.first;
    var schedule = 'daily';
    var colorKey = 'blue';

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
                const Text('Create Routine', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Routine Name', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: category,
                  decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                  items: RoutineTemplates.categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setSheetState(() => category = v ?? category),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: schedule,
                  decoration: const InputDecoration(labelText: 'Schedule', border: OutlineInputBorder()),
                  items: const [
                    DropdownMenuItem(value: 'school_days', child: Text('School / Work Days')),
                    DropdownMenuItem(value: 'holidays', child: Text('Holidays / Exam Gaps')),
                    DropdownMenuItem(value: 'daily', child: Text('Daily')),
                    DropdownMenuItem(value: 'weekdays', child: Text('Weekdays')),
                    DropdownMenuItem(value: 'weekends', child: Text('Weekends')),
                  ],
                  onChanged: (v) => setSheetState(() => schedule = v ?? 'daily'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: colorKey,
                  decoration: const InputDecoration(labelText: 'Accent Color', border: OutlineInputBorder()),
                  items: const [
                    DropdownMenuItem(value: 'blue', child: Text('Blue')),
                    DropdownMenuItem(value: 'violet', child: Text('Violet')),
                    DropdownMenuItem(value: 'teal', child: Text('Teal')),
                    DropdownMenuItem(value: 'emerald', child: Text('Emerald')),
                    DropdownMenuItem(value: 'amber', child: Text('Amber')),
                    DropdownMenuItem(value: 'rose', child: Text('Rose')),
                  ],
                  onChanged: (v) => setSheetState(() => colorKey = v ?? 'blue'),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () async {
                    final name = nameCtrl.text.trim();
                    if (name.isEmpty) return;
                    await controller.addRoutine(
                      name: name,
                      description: descCtrl.text.trim(),
                      category: category,
                      colorKey: colorKey,
                      scheduleType: schedule,
                      scheduledTime: '08:00',
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Save Routine'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showAddTaskDialog(BuildContext context, Routine routine) async {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final expCtrl = TextEditingController(text: '25');

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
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
            Text('Add Task to ${routine.name}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Task Name', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: expCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'EXP Reward (5–500)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) return;
                await controller.addTask(
                  routineId: routine.id,
                  name: name,
                  description: descCtrl.text.trim(),
                  expReward: int.tryParse(expCtrl.text.trim()) ?? 25,
                  scheduledTime: routine.scheduledTime,
                  category: routine.category,
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Add Task'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('My Routines', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            FilledButton.icon(
              onPressed: () => _showAddRoutineDialog(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('New'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (controller.routines.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: inroutineCardDecoration(context),
            child: const Center(child: Text('No routines yet. Tap New to create one.')),
          )
        else
          ...controller.routines.map((routine) {
            final accent = InroutineColors.fromKey(routine.colorKey);
            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(16),
              decoration: inroutineCardDecoration(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(routine.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                            Text(
                              '${routine.category} · ${routine.scheduleLabel} · ${routine.tasks.length} tasks',
                              style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Duplicate',
                        onPressed: () => controller.duplicateRoutine(routine),
                        icon: const Icon(Icons.copy_rounded, size: 19),
                      ),
                      IconButton(
                        tooltip: 'Delete',
                        onPressed: () => controller.deleteRoutine(routine.id),
                        icon: const Icon(Icons.delete_outline_rounded, size: 20, color: InroutineColors.rose),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  ...routine.tasks.map((task) {
                    final done = controller.isTaskCompletedToday(task.id);
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: IconButton(
                        onPressed: () => controller.toggleTask(routine, task),
                        icon: Icon(
                          done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                          color: done ? InroutineColors.emerald : const Color(0xFF64748B),
                        ),
                      ),
                      title: Text(task.name, style: const TextStyle(fontSize: 14)),
                      subtitle: Text('+${task.expReward} EXP', style: const TextStyle(fontSize: 12)),
                      trailing: IconButton(
                        onPressed: () => controller.deleteTask(routine.id, task.id),
                        icon: const Icon(Icons.close_rounded, size: 18),
                      ),
                    );
                  }),
                  TextButton.icon(
                    onPressed: () => _showAddTaskDialog(context, routine),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add Task'),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}
