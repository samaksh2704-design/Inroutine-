import 'models.dart';

class LevelBreakdown {
  final int level;
  final int totalExp;
  final int expIntoLevel;
  final int expForNextLevel;
  final double progress;
  final RankThreshold currentRank;
  final RankThreshold? nextRank;

  const LevelBreakdown({
    required this.level,
    required this.totalExp,
    required this.expIntoLevel,
    required this.expForNextLevel,
    required this.progress,
    required this.currentRank,
    this.nextRank,
  });
}

class StreakSummary {
  final int current;
  final int longest;

  const StreakSummary({required this.current, required this.longest});
}

class ProgressionEngine {
  static const List<RankThreshold> defaultRanks = [
    RankThreshold(
      id: 'initiate',
      name: 'Initiate',
      minLevel: 1,
      accentArgb: 0xFF64748B,
      description: 'Establishing your first repeatable habits.',
    ),
    RankThreshold(
      id: 'apprentice',
      name: 'Apprentice',
      minLevel: 3,
      accentArgb: 0xFF3B82F6,
      description: 'Building momentum through steady daily execution.',
    ),
    RankThreshold(
      id: 'disciplined',
      name: 'Disciplined',
      minLevel: 6,
      accentArgb: 0xFF6366F1,
      description: 'Sustaining structured routines on demanding days.',
    ),
    RankThreshold(
      id: 'dedicated',
      name: 'Dedicated',
      minLevel: 10,
      accentArgb: 0xFF8B5CF6,
      description: 'Consistency is a deliberate part of your system.',
    ),
    RankThreshold(
      id: 'elite',
      name: 'Elite',
      minLevel: 16,
      accentArgb: 0xFF0EA5E9,
      description: 'High-output execution across personal pillars.',
    ),
    RankThreshold(
      id: 'ascendant',
      name: 'Ascendant',
      minLevel: 24,
      accentArgb: 0xFFA855F7,
      description: 'Mastery over schedule design and recovery.',
    ),
    RankThreshold(
      id: 'apex',
      name: 'Apex',
      minLevel: 35,
      accentArgb: 0xFFF59E0B,
      description: 'Peak long-term consistency and personal excellence.',
    ),
  ];

  static const List<AchievementDef> achievements = [
    AchievementDef(
      id: 'first_step',
      title: 'First Step',
      description: 'Complete your first scheduled task.',
      conditionLabel: '1 completed task',
      bonusExp: 25,
      targetValue: 1,
      metric: 'total_tasks',
    ),
    AchievementDef(
      id: 'getting_started',
      title: 'Getting Started',
      description: 'Reach ten completed routine tasks.',
      conditionLabel: '10 completed tasks',
      bonusExp: 50,
      targetValue: 10,
      metric: 'total_tasks',
    ),
    AchievementDef(
      id: 'consistent',
      title: 'Consistent',
      description: 'Complete tasks for 3 consecutive days.',
      conditionLabel: '3-day streak',
      bonusExp: 60,
      targetValue: 3,
      metric: 'streak',
    ),
    AchievementDef(
      id: 'dedicated',
      title: 'Dedicated',
      description: 'Maintain an active completion streak for 7 days.',
      conditionLabel: '7-day streak',
      bonusExp: 120,
      targetValue: 7,
      metric: 'streak',
    ),
    AchievementDef(
      id: 'unstoppable',
      title: 'Unstoppable',
      description: 'Complete tasks for 30 consecutive days.',
      conditionLabel: '30-day streak',
      bonusExp: 350,
      targetValue: 30,
      metric: 'streak',
    ),
    AchievementDef(
      id: 'routine_master',
      title: 'Routine Master',
      description: 'Accumulate 100 completed tasks across all routines.',
      conditionLabel: '100 completed tasks',
      bonusExp: 300,
      targetValue: 100,
      metric: 'total_tasks',
    ),
    AchievementDef(
      id: 'perfectionist',
      title: 'Perfectionist',
      description: 'Complete every task scheduled for a single day.',
      conditionLabel: '100% daily completion',
      bonusExp: 80,
      targetValue: 1,
      metric: 'perfect_day',
    ),
  ];

  /// Exact INROUTINE formula: 100 + (Current Level - 1) * 50
  static int expRequiredForLevel(int level) {
    final safeLevel = level < 1 ? 1 : level;
    return 100 + (safeLevel - 1) * 50;
  }

  static LevelBreakdown resolve(
    int totalExpInput, {
    List<RankThreshold> thresholds = defaultRanks,
  }) {
    final totalExp = totalExpInput < 0 ? 0 : totalExpInput;
    var level = 1;
    var remaining = totalExp;

    while (true) {
      final needed = expRequiredForLevel(level);
      if (remaining >= needed) {
        remaining -= needed;
        level += 1;
      } else {
        break;
      }
    }

    final nextLevelExp = expRequiredForLevel(level);
    final sorted = [...thresholds]..sort((a, b) => a.minLevel.compareTo(b.minLevel));
    var currentRank = sorted.first;
    RankThreshold? nextRank;

    for (var i = 0; i < sorted.length; i++) {
      if (level >= sorted[i].minLevel) {
        currentRank = sorted[i];
        nextRank = i + 1 < sorted.length ? sorted[i + 1] : null;
      } else {
        nextRank ??= sorted[i];
        break;
      }
    }

    return LevelBreakdown(
      level: level,
      totalExp: totalExp,
      expIntoLevel: remaining,
      expForNextLevel: nextLevelExp,
      progress: nextLevelExp == 0 ? 0 : (remaining / nextLevelExp).clamp(0.0, 1.0),
      currentRank: currentRank,
      nextRank: nextRank,
    );
  }

  static String toDateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime parseDateKey(String key) {
    final parts = key.split('-');
    return DateTime(
      int.tryParse(parts[0]) ?? 2026,
      parts.length > 1 ? int.tryParse(parts[1]) ?? 1 : 1,
      parts.length > 2 ? int.tryParse(parts[2]) ?? 1 : 1,
    );
  }

  static StreakSummary calculateStreaks(List<CompletionLog> logs) {
    if (logs.isEmpty) return const StreakSummary(current: 0, longest: 0);
    final dates = logs.map((e) => e.dateKey).toSet().toList()..sort();
    var longest = 1;
    var running = 1;

    for (var i = 1; i < dates.length; i++) {
      final prev = parseDateKey(dates[i - 1]);
      final curr = parseDateKey(dates[i]);
      final diff = curr.difference(prev).inDays;
      if (diff == 1) {
        running += 1;
        if (running > longest) longest = running;
      } else if (diff > 1) {
        running = 1;
      }
    }

    final dateSet = dates.toSet();
    final today = DateTime.now();
    DateTime? cursor;
    if (dateSet.contains(toDateKey(today))) {
      cursor = today;
    } else if (dateSet.contains(toDateKey(today.subtract(const Duration(days: 1))))) {
      cursor = today.subtract(const Duration(days: 1));
    }

    var current = 0;
    while (cursor != null && dateSet.contains(toDateKey(cursor))) {
      current += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    return StreakSummary(current: current, longest: longest);
  }

  static bool isSecondSaturday(DateTime date) =>
      date.weekday == DateTime.saturday && date.day >= 8 && date.day <= 14;

  static bool isFourthSaturday(DateTime date) =>
      date.weekday == DateTime.saturday && date.day >= 22 && date.day <= 28;

  static DayClassification classifyDay(
    DateTime date,
    CalendarConfig config,
    List<HolidayEntry> holidays,
  ) {
    final key = toDateKey(date);
    for (final h in holidays) {
      if (h.dateKey == key) {
        return DayClassification(
          isHoliday: true,
          reason: h.name,
          type: h.type,
          entry: h,
        );
      }
    }
    if (config.autoSecondSaturday && isSecondSaturday(date)) {
      return const DayClassification(
        isHoliday: true,
        reason: 'Second Saturday',
        type: 'second_saturday',
      );
    }
    if (config.autoFourthSaturday && isFourthSaturday(date)) {
      return const DayClassification(
        isHoliday: true,
        reason: 'Fourth Saturday',
        type: 'second_saturday',
      );
    }
    if (config.includeSundaysAsHoliday && date.weekday == DateTime.sunday) {
      return const DayClassification(
        isHoliday: true,
        reason: 'Sunday',
        type: 'custom',
      );
    }
    if (config.schoolDays.contains(date.weekday)) {
      return const DayClassification(isHoliday: false, reason: 'Regular Day');
    }
    return const DayClassification(
      isHoliday: true,
      reason: 'Weekly Off',
      type: 'custom',
    );
  }

  static List<HolidayEntry> commonHolidayPresets(int year) {
    HolidayEntry mk(int m, int d, String name, String type, String note) {
      final key = '$year-${m.toString().padLeft(2, '0')}-${d.toString().padLeft(2, '0')}';
      return HolidayEntry(
        id: 'preset_$key',
        dateKey: key,
        name: name,
        type: type,
        note: note,
      );
    }

    return [
      mk(1, 1, "New Year's Day", 'national', 'Annual public holiday'),
      mk(1, 26, 'Republic Day', 'national', 'National holiday'),
      mk(5, 1, 'Labour Day', 'national', 'International Workers Day'),
      mk(8, 15, 'Independence Day', 'national', 'National holiday'),
      mk(10, 2, 'Gandhi Jayanti', 'national', 'National holiday'),
      mk(12, 25, 'Christmas Day', 'religious', 'Festival holiday'),
    ];
  }
}
