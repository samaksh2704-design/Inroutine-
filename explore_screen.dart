import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../core/app_controller.dart';
import '../../core/templates.dart';

class ExploreScreen extends StatefulWidget {
  final InroutineController controller;
  final VoidCallback onImported;

  const ExploreScreen({
    super.key,
    required this.controller,
    required this.onImported,
  });

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final cats = ['All', ...RoutineTemplates.categories];
    final items = _selectedCategory == 'All'
        ? RoutineTemplates.all
        : RoutineTemplates.all.where((r) => r.category == _selectedCategory).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        const Text('Routine Library', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        const Text(
          'Preview and import editable copies into My Routines.',
          style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: cats.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, idx) {
              final cat = cats[idx];
              final active = _selectedCategory == cat;
              return ChoiceChip(
                label: Text(cat),
                selected: active,
                onSelected: (_) => setState(() => _selectedCategory = cat),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        ...items.map((tpl) {
          final totalExp = tpl.tasks.fold<int>(0, (s, t) => s + t.expReward);
          final accent = InroutineColors.fromKey(tpl.colorKey);
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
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
                      child: Text(tpl.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                    Text('+$totalExp EXP', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: InroutineColors.blue)),
                  ],
                ),
                const SizedBox(height: 4),
                Text('${tpl.category} · ${tpl.tasks.length} tasks', style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
                const SizedBox(height: 8),
                Text(tpl.description, style: const TextStyle(fontSize: 13)),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: () async {
                      await widget.controller.importTemplate(tpl);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Imported "${tpl.name}"')),
                      );
                      widget.onImported();
                    },
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Import Copy'),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
