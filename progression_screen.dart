import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../app/theme.dart';
import '../../core/app_controller.dart';
import '../../core/progression_engine.dart';

class ProgressionScreen extends StatelessWidget {
  final InroutineController controller;

  const ProgressionScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final info = controller.levelInfo;
    final streaks = controller.streaks;
    final bestStreak = streaks.current > streaks.longest ? streaks.current : streaks.longest;
    final unlockedMap = {for (final u in controller.unlockedAchievements) u.id: u};

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Progression', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            OutlinedButton.icon(
              onPressed: () => Share.share(
                'Reached Level ${info.level} (${info.currentRank.name}) with ${info.totalExp} total EXP in INROUTINE.',
              ),
              icon: const Icon(Icons.share_rounded, size: 16),
              label: const Text('Share'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Formula: 100 + (Current Level - 1) × 50 EXP per level',
          style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: inroutineCardDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Level ${info.level} — ${info.currentRank.name}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(info.currentRank.description, style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: info.progress,
                  minHeight: 9,
                  backgroundColor: const Color(0x2694A3B8),
                  valueColor: const AlwaysStoppedAnimation(InroutineColors.blue),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${info.expIntoLevel} / ${info.expForNextLevel} EXP · Total ${info.totalExp} EXP',
                style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text('Rank Hierarchy', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        ...controller.rankThresholds.map((rank) {
          final unlocked = info.level >= rank.minLevel;
          final isCurrent = info.currentRank.id == rank.id;
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: inroutineCardDecoration(context, radius: 14),
            child: Row(
              children: [
                Icon(
                  Icons.shield_rounded,
                  color: unlocked ? Color(rank.accentArgb) : const Color(0xFF475569),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(rank.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text('Level ${rank.minLevel}+', style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
                    ],
                  ),
                ),
                Text(
                  isCurrent ? 'Current' : unlocked ? 'Unlocked' : 'Locked',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isCurrent
                        ? InroutineColors.blue
                        : unlocked
                            ? InroutineColors.emerald
                            : const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 20),
        const Text('Achievements', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        ...ProgressionEngine.achievements.map((def) {
          final unlocked = unlockedMap[def.id];
          final currentVal = def.metric == 'total_tasks'
              ? controller.completions.length
              : def.metric == 'streak'
                  ? bestStreak
                  : (unlocked != null ? 1 : 0);
          final progress = unlocked != null
              ? 1.0
              : (currentVal / def.targetValue).clamp(0.0, 1.0);
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: inroutineCardDecoration(context, radius: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      unlocked != null ? Icons.emoji_events_rounded : Icons.lock_outline_rounded,
                      color: unlocked != null ? InroutineColors.violet : const Color(0xFF64748B),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(def.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    Text('+${def.bonusExp} EXP', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: InroutineColors.blue)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(def.description, style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: const Color(0x2694A3B8),
                    valueColor: AlwaysStoppedAnimation(
                      unlocked != null ? InroutineColors.emerald : InroutineColors.blue,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  unlocked != null
                      ? 'Unlocked ${unlocked.unlockedAt.split('T').first}'
                      : '${currentVal.clamp(0, def.targetValue)} / ${def.targetValue} · ${def.conditionLabel}',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
