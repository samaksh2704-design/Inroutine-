class RankThreshold {
  final String id;
  final String name;
  final int minLevel;
  final int accentArgb;
  final String description;

  const RankThreshold({
    required this.id,
    required this.name,
    required this.minLevel,
    required this.accentArgb,
    required this.description,
  });

  RankThreshold copyWith({int? minLevel}) => RankThreshold(
        id: id,
        name: name,
        minLevel: minLevel ?? this.minLevel,
        accentArgb: accentArgb,
        description: description,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'minLevel': minLevel,
        'accentArgb': accentArgb,
        'description': description,
      };

  factory RankThreshold.fromJson(Map<String, dynamic> json) => RankThreshold(
        id: json['id'] as String? ?? 'initiate',
        name: json['name'] as String? ?? 'Initiate',
        minLevel: (json['minLevel'] as num?)?.toInt() ?? 1,
        accentArgb: (json['accentArgb'] as num?)?.toInt() ?? 0xFF64748B,
        description: json['description'] as String? ?? '',
      );
}

class TaskItem {
  final String id;
  final String routineId;
  final String name;
  final String description;
  final int expReward;
  final String scheduledTime; // HH:mm
  final String category;
  final int sortOrder;

  const TaskItem({
    required this.id,
    required this.routineId,
    required this.name,
    required this.description,
    required this.expReward,
    required this.scheduledTime,
    required this.category,
    required this.sortOrder,
  });

  TaskItem copyWith({
    String? name,
    String? description,
    int? expReward,
    String? scheduledTime,
    String? category,
    int? sortOrder,
  }) =>
      TaskItem(
        id: id,
        routineId: routineId,
        name: name ?? this.name,
        description: description ?? this.description,
        expReward: expReward ?? this.expReward,
        scheduledTime: scheduledTime ?? this.scheduledTime,
        category: category ?? this.category,
        sortOrder: sortOrder ?? this.sortOrder,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'routineId': routineId,
        'name': name,
        'description': description,
        'expReward': expReward,
        'scheduledTime': scheduledTime,
        'category': category,
        'sortOrder': sortOrder,
      };

  factory TaskItem.fromJson(Map<String, dynamic> json) => TaskItem(
        id: json['id'] as String,
        routineId: json['routineId'] as String,
        name: json['name'] as String,
        description: json['description'] as String? ?? '',
        expReward: (json['expReward'] as num?)?.toInt() ?? 20,
        scheduledTime: json['scheduledTime'] as String? ?? '08:00',
        category: json['category'] as String? ?? 'Productivity',
        sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      );
}

class HolidayEntry {
  final String id;
  final String dateKey; // yyyy-MM-dd
  final String name;
  final String type; // sudden, exam_gap, national, religious, second_saturday, custom
  final String note;

  const HolidayEntry({
    required this.id,
    required this.dateKey,
    required this.name,
    required this.type,
    this.note = '',
  });

  String get typeLabel {
    switch (type) {
      case 'sudden':
        return 'Sudden';
      case 'exam_gap':
        return 'Exam Gap';
      case 'national':
        return 'National';
      case 'religious':
        return 'Religious';
      case 'second_saturday':
        return 'Sat Off';
      default:
        return 'Holiday';
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'dateKey': dateKey,
        'name': name,
        'type': type,
        'note': note,
      };

  factory HolidayEntry.fromJson(Map<String, dynamic> json) => HolidayEntry(
        id: json['id'] as String? ?? 'hol_${json['dateKey']}',
        dateKey: json['dateKey'] as String? ?? '',
        name: json['name'] as String? ?? 'Holiday',
        type: json['type'] as String? ?? 'custom',
        note: json['note'] as String? ?? '',
      );
}

class CalendarConfig {
  final List<int> schoolDays; // Dart DateTime.weekday: 1=Mon..7=Sun
  final bool autoSecondSaturday;
  final bool autoFourthSaturday;
  final bool includeSundaysAsHoliday;

  const CalendarConfig({
    this.schoolDays = const [1, 2, 3, 4, 5, 6],
    this.autoSecondSaturday = true,
    this.autoFourthSaturday = false,
    this.includeSundaysAsHoliday = true,
  });

  CalendarConfig copyWith({
    List<int>? schoolDays,
    bool? autoSecondSaturday,
    bool? autoFourthSaturday,
    bool? includeSundaysAsHoliday,
  }) =>
      CalendarConfig(
        schoolDays: schoolDays ?? this.schoolDays,
        autoSecondSaturday: autoSecondSaturday ?? this.autoSecondSaturday,
        autoFourthSaturday: autoFourthSaturday ?? this.autoFourthSaturday,
        includeSundaysAsHoliday:
            includeSundaysAsHoliday ?? this.includeSundaysAsHoliday,
      );

  Map<String, dynamic> toJson() => {
        'schoolDays': schoolDays,
        'autoSecondSaturday': autoSecondSaturday,
        'autoFourthSaturday': autoFourthSaturday,
        'includeSundaysAsHoliday': includeSundaysAsHoliday,
      };

  factory CalendarConfig.fromJson(Map<String, dynamic> json) => CalendarConfig(
        schoolDays: (json['schoolDays'] as List<dynamic>? ?? [1, 2, 3, 4, 5, 6])
            .map((e) => (e as num).toInt())
            .toList(),
        autoSecondSaturday: json['autoSecondSaturday'] as bool? ?? true,
        autoFourthSaturday: json['autoFourthSaturday'] as bool? ?? false,
        includeSundaysAsHoliday: json['includeSundaysAsHoliday'] as bool? ?? true,
      );
}

class DayClassification {
  final bool isHoliday;
  final String reason;
  final String? type;
  final HolidayEntry? entry;

  const DayClassification({
    required this.isHoliday,
    required this.reason,
    this.type,
    this.entry,
  });
}

class Routine {
  final String id;
  final String name;
  final String description;
  final String iconKey;
  final String colorKey;
  final String category;
  final String scheduleType; // daily, weekdays, weekends, school_days, holidays, custom
  final List<int> customDays; // 1=Mon ... 7=Sun (Dart DateTime.weekday)
  final String scheduledTime;
  final int sortOrder;
  final List<TaskItem> tasks;

  const Routine({
    required this.id,
    required this.name,
    required this.description,
    required this.iconKey,
    required this.colorKey,
    required this.category,
    required this.scheduleType,
    required this.customDays,
    required this.scheduledTime,
    required this.sortOrder,
    required this.tasks,
  });

  bool isScheduledOn(
    DateTime date, {
    bool? isHoliday,
  }) {
    final wd = date.weekday; // 1=Mon..7=Sun
    switch (scheduleType) {
      case 'weekdays':
        return wd >= 1 && wd <= 5;
      case 'weekends':
        return wd == 6 || wd == 7;
      case 'school_days':
        return !(isHoliday ?? (wd == 7));
      case 'holidays':
        return isHoliday ?? (wd == 7);
      case 'custom':
        return customDays.contains(wd);
      default:
        return true;
    }
  }

  String get scheduleLabel {
    switch (scheduleType) {
      case 'weekdays':
        return 'Weekdays';
      case 'weekends':
        return 'Weekends';
      case 'school_days':
        return 'School Days';
      case 'holidays':
        return 'Holidays';
      case 'custom':
        const names = {1: 'Mon', 2: 'Tue', 3: 'Wed', 4: 'Thu', 5: 'Fri', 6: 'Sat', 7: 'Sun'};
        final sorted = [...customDays]..sort();
        return sorted.isEmpty ? 'Unscheduled' : sorted.map((d) => names[d] ?? '').join(', ');
      default:
        return 'Daily';
    }
  }

  Routine copyWith({
    String? name,
    String? description,
    String? iconKey,
    String? colorKey,
    String? category,
    String? scheduleType,
    List<int>? customDays,
    String? scheduledTime,
    int? sortOrder,
    List<TaskItem>? tasks,
  }) =>
      Routine(
        id: id,
        name: name ?? this.name,
        description: description ?? this.description,
        iconKey: iconKey ?? this.iconKey,
        colorKey: colorKey ?? this.colorKey,
        category: category ?? this.category,
        scheduleType: scheduleType ?? this.scheduleType,
        customDays: customDays ?? this.customDays,
        scheduledTime: scheduledTime ?? this.scheduledTime,
        sortOrder: sortOrder ?? this.sortOrder,
        tasks: tasks ?? this.tasks,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'iconKey': iconKey,
        'colorKey': colorKey,
        'category': category,
        'scheduleType': scheduleType,
        'customDays': customDays,
        'scheduledTime': scheduledTime,
        'sortOrder': sortOrder,
        'tasks': tasks.map((t) => t.toJson()).toList(),
      };

  factory Routine.fromJson(Map<String, dynamic> json) => Routine(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String? ?? '',
        iconKey: json['iconKey'] as String? ?? 'sunrise',
        colorKey: json['colorKey'] as String? ?? 'blue',
        category: json['category'] as String? ?? 'Morning Routine',
        scheduleType: json['scheduleType'] as String? ?? 'daily',
        customDays: (json['customDays'] as List<dynamic>? ?? [1, 2, 3, 4, 5, 6, 7])
            .map((e) => (e as num).toInt())
            .toList(),
        scheduledTime: json['scheduledTime'] as String? ?? '07:00',
        sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
        tasks: (json['tasks'] as List<dynamic>? ?? [])
            .map((e) => TaskItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

class CompletionLog {
  /// Idempotency key: "$taskId::$dateKey" prevents duplicate rewards
  final String id;
  final String routineId;
  final String routineName;
  final String taskId;
  final String taskName;
  final String dateKey; // yyyy-MM-dd
  final String completedAt; // ISO
  final int expAwarded;
  final String category;

  const CompletionLog({
    required this.id,
    required this.routineId,
    required this.routineName,
    required this.taskId,
    required this.taskName,
    required this.dateKey,
    required this.completedAt,
    required this.expAwarded,
    required this.category,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'routineId': routineId,
        'routineName': routineName,
        'taskId': taskId,
        'taskName': taskName,
        'dateKey': dateKey,
        'completedAt': completedAt,
        'expAwarded': expAwarded,
        'category': category,
      };

  factory CompletionLog.fromJson(Map<String, dynamic> json) => CompletionLog(
        id: json['id'] as String,
        routineId: json['routineId'] as String,
        routineName: json['routineName'] as String? ?? '',
        taskId: json['taskId'] as String,
        taskName: json['taskName'] as String? ?? '',
        dateKey: json['dateKey'] as String,
        completedAt: json['completedAt'] as String? ?? DateTime.now().toIso8601String(),
        expAwarded: (json['expAwarded'] as num?)?.toInt() ?? 0,
        category: json['category'] as String? ?? 'Productivity',
      );
}

class AchievementDef {
  final String id;
  final String title;
  final String description;
  final String conditionLabel;
  final int bonusExp;
  final int targetValue;
  final String metric; // total_tasks, streak, perfect_day

  const AchievementDef({
    required this.id,
    required this.title,
    required this.description,
    required this.conditionLabel,
    required this.bonusExp,
    required this.targetValue,
    required this.metric,
  });
}

class UnlockedAchievement {
  final String id;
  final String unlockedAt;
  final int bonusExpAwarded;

  const UnlockedAchievement({
    required this.id,
    required this.unlockedAt,
    required this.bonusExpAwarded,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'unlockedAt': unlockedAt,
        'bonusExpAwarded': bonusExpAwarded,
      };

  factory UnlockedAchievement.fromJson(Map<String, dynamic> json) => UnlockedAchievement(
        id: json['id'] as String,
        unlockedAt: json['unlockedAt'] as String? ?? DateTime.now().toIso8601String(),
        bonusExpAwarded: (json['bonusExpAwarded'] as num?)?.toInt() ?? 0,
      );
}

class ToggleResult {
  final bool completed;
  final int expDelta;
  final bool leveledUp;
  final int newLevel;
  final String newRankName;
  final List<AchievementDef> newlyUnlocked;

  const ToggleResult({
    required this.completed,
    required this.expDelta,
    required this.leveledUp,
    required this.newLevel,
    required this.newRankName,
    required this.newlyUnlocked,
  });
}
