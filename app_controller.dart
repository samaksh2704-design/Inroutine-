import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';
import 'progression_engine.dart';

class InroutineController extends ChangeNotifier {
  static const String _storageKey = 'inroutine_state_v1';

  String username = 'Explorer';
  String email = 'local@inroutine.device';
  String createdAt = DateTime.now().toIso8601String();
  int totalExp = 0;

  bool isDarkMode = true;
  bool use24HourTime = false;
  bool routineReminders = true;
  bool achievementAlerts = true;
  bool levelUpAlerts = true;

  String primaryColumnLabel = '';
  CalendarConfig calendarConfig = const CalendarConfig();
  List<HolidayEntry> holidays = [];

  List<RankThreshold> rankThresholds = [...ProgressionEngine.defaultRanks];
  List<Routine> routines = [];
  List<CompletionLog> completions = [];
  List<UnlockedAchievement> unlockedAchievements = [];

  int _idCounter = 1;
  String _newId(String prefix) {
    _idCounter += 1;
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}_$_idCounter';
  }

  LevelBreakdown get levelInfo =>
      ProgressionEngine.resolve(totalExp, thresholds: rankThresholds);

  StreakSummary get streaks => ProgressionEngine.calculateStreaks(completions);

  DayClassification classifyDate(DateTime date) =>
      ProgressionEngine.classifyDay(date, calendarConfig, holidays);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      _seedStarterRoutine();
      holidays = ProgressionEngine.commonHolidayPresets(DateTime.now().year);
      await _persist();
      notifyListeners();
      return;
    }

    try {
      final data = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      username = data['username'] as String? ?? 'Explorer';
      email = data['email'] as String? ?? 'local@inroutine.device';
      createdAt = data['createdAt'] as String? ?? DateTime.now().toIso8601String();
      totalExp = (data['totalExp'] as num?)?.toInt() ?? 0;
      isDarkMode = data['isDarkMode'] as bool? ?? true;
      use24HourTime = data['use24HourTime'] as bool? ?? false;
      routineReminders = data['routineReminders'] as bool? ?? true;
      achievementAlerts = data['achievementAlerts'] as bool? ?? true;
      levelUpAlerts = data['levelUpAlerts'] as bool? ?? true;
      primaryColumnLabel = data['primaryColumnLabel'] as String? ?? '';

      final calRaw = data['calendarConfig'];
      calendarConfig = calRaw is Map
          ? CalendarConfig.fromJson(Map<String, dynamic>.from(calRaw))
          : const CalendarConfig();

      final holRaw = data['holidays'] as List<dynamic>?;
      holidays = holRaw != null
          ? holRaw
              .map((e) => HolidayEntry.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList()
          : ProgressionEngine.commonHolidayPresets(DateTime.now().year);
      holidays.sort((a, b) => a.dateKey.compareTo(b.dateKey));

      final ranksRaw = data['rankThresholds'] as List<dynamic>?;
      rankThresholds = ranksRaw != null && ranksRaw.isNotEmpty
          ? ranksRaw.map((e) => RankThreshold.fromJson(Map<String, dynamic>.from(e as Map))).toList()
          : [...ProgressionEngine.defaultRanks];

      final routinesRaw = data['routines'] as List<dynamic>? ?? [];
      routines = routinesRaw
          .map((e) => Routine.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

      final compRaw = data['completions'] as List<dynamic>? ?? [];
      completions = compRaw
          .map((e) => CompletionLog.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();

      final achRaw = data['unlockedAchievements'] as List<dynamic>? ?? [];
      unlockedAchievements = achRaw
          .map((e) => UnlockedAchievement.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      _seedStarterRoutine();
      holidays = ProgressionEngine.commonHolidayPresets(DateTime.now().year);
    }
    notifyListeners();
  }

  /// One clean uncompleted starter routine — zero fabricated stats or EXP.
  void _seedStarterRoutine() {
    const rid = 'rt_starter_morning';
    routines = [
      const Routine(
        id: rid,
        name: 'Morning Anchor',
        description: 'Start the day with hydration, daylight, and a clear top priority.',
        iconKey: 'sunrise',
        colorKey: 'blue',
        category: 'Morning Routine',
        scheduleType: 'daily',
        customDays: [1, 2, 3, 4, 5, 6, 7],
        scheduledTime: '07:00',
        sortOrder: 0,
        tasks: [
          TaskItem(id: 'tk_s1', routineId: rid, name: 'Hydrate with 500ml water', description: 'Drink before coffee or screens.', expReward: 20, scheduledTime: '07:00', category: 'Morning Routine', sortOrder: 0),
          TaskItem(id: 'tk_s2', routineId: rid, name: '10 min daylight exposure', description: 'Step outside or near a bright window.', expReward: 25, scheduledTime: '07:10', category: 'Morning Routine', sortOrder: 1),
          TaskItem(id: 'tk_s3', routineId: rid, name: 'Write top 3 priorities', description: 'Define outcomes that matter today.', expReward: 30, scheduledTime: '07:25', category: 'Productivity', sortOrder: 2),
          TaskItem(id: 'tk_s4', routineId: rid, name: '25-min focused session', description: 'Zero-distraction deep work start.', expReward: 40, scheduledTime: '08:00', category: 'Discipline', sortOrder: 3),
        ],
      ),
    ];
    totalExp = 0;
    completions = [];
    unlockedAchievements = [];
  }

  String exportJsonString() {
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'INROUTINE',
      'exportedAt': DateTime.now().toIso8601String(),
      'username': username,
      'email': email,
      'createdAt': createdAt,
      'totalExp': totalExp,
      'isDarkMode': isDarkMode,
      'use24HourTime': use24HourTime,
      'routineReminders': routineReminders,
      'achievementAlerts': achievementAlerts,
      'levelUpAlerts': levelUpAlerts,
      'primaryColumnLabel': primaryColumnLabel,
      'calendarConfig': calendarConfig.toJson(),
      'holidays': holidays.map((h) => h.toJson()).toList(),
      'rankThresholds': rankThresholds.map((r) => r.toJson()).toList(),
      'routines': routines.map((r) => r.toJson()).toList(),
      'completions': completions.map((c) => c.toJson()).toList(),
      'unlockedAchievements': unlockedAchievements.map((u) => u.toJson()).toList(),
    });
  }

  /// Imports a JSON backup exported from either the Flutter app or the web app.
  /// Returns a human-readable summary on success, or throws FormatException on invalid JSON.
  Future<String> importJsonString(String raw) async {
    final decodedAny = jsonDecode(raw);
    if (decodedAny is! Map) {
      throw const FormatException('Backup must be a JSON object.');
    }
    final decoded = Map<String, dynamic>.from(decodedAny);
    if (decoded['app'] != null && decoded['app'] != 'INROUTINE') {
      throw const FormatException('This file is not an INROUTINE backup.');
    }

    final isWebWrapped = decoded['data'] is Map;
    final data = isWebWrapped
        ? Map<String, dynamic>.from(decoded['data'] as Map)
        : decoded;

    final hasKnown = data['routines'] is List ||
        data['completions'] is List ||
        data['holidays'] is List ||
        data['profile'] is Map ||
        data['totalExp'] != null;
    if (!hasKnown) {
      throw const FormatException('Missing INROUTINE routine or profile data.');
    }

    final profileMap = data['profile'] is Map
        ? Map<String, dynamic>.from(data['profile'] as Map)
        : const <String, dynamic>{};
    final settingsMap = data['settings'] is Map
        ? Map<String, dynamic>.from(data['settings'] as Map)
        : const <String, dynamic>{};
    final notifMap = settingsMap['notifications'] is Map
        ? Map<String, dynamic>.from(settingsMap['notifications'] as Map)
        : const <String, dynamic>{};

    username = (profileMap['username'] ?? data['username'] ?? username) as String;
    email = (profileMap['email'] ?? data['email'] ?? email) as String;
    createdAt = (profileMap['createdAt'] ?? data['createdAt'] ?? createdAt) as String;
    totalExp = ((profileMap['totalExp'] ?? data['totalExp'] ?? 0) as num)
        .toInt()
        .clamp(0, 1 << 30);

    if (settingsMap['theme'] is String) {
      isDarkMode = settingsMap['theme'] != 'light';
    } else if (data['isDarkMode'] is bool) {
      isDarkMode = data['isDarkMode'] as bool;
    }

    if (settingsMap['timeFormat'] is String) {
      use24HourTime = settingsMap['timeFormat'] == '24h';
    } else if (data['use24HourTime'] is bool) {
      use24HourTime = data['use24HourTime'] as bool;
    }

    if (notifMap['routineReminders'] is bool) {
      routineReminders = notifMap['routineReminders'] as bool;
    } else if (data['routineReminders'] is bool) {
      routineReminders = data['routineReminders'] as bool;
    }

    if (notifMap['achievementUnlocks'] is bool) {
      achievementAlerts = notifMap['achievementUnlocks'] as bool;
    } else if (data['achievementAlerts'] is bool) {
      achievementAlerts = data['achievementAlerts'] as bool;
    }

    if (notifMap['levelUpAlerts'] is bool) {
      levelUpAlerts = notifMap['levelUpAlerts'] as bool;
    } else if (data['levelUpAlerts'] is bool) {
      levelUpAlerts = data['levelUpAlerts'] as bool;
    }

    if (settingsMap['primaryColumnLabel'] is String) {
      primaryColumnLabel = settingsMap['primaryColumnLabel'] as String;
    } else if (data['primaryColumnLabel'] is String) {
      primaryColumnLabel = data['primaryColumnLabel'] as String;
    }

    final rawCal = settingsMap['calendarConfig'] ?? data['calendarConfig'];
    if (rawCal is Map) {
      final calMap = Map<String, dynamic>.from(rawCal);
      if (isWebWrapped && calMap['schoolDays'] is List) {
        final normalized = (calMap['schoolDays'] as List)
            .whereType<num>()
            .map((d) => d.toInt() == 0 ? 7 : d.toInt())
            .where((d) => d >= 1 && d <= 7)
            .toList();
        calMap['schoolDays'] = normalized;
      }
      calendarConfig = CalendarConfig.fromJson(calMap);
    }

    if (data['holidays'] is List) {
      holidays = (data['holidays'] as List)
          .whereType<Map>()
          .map((e) => HolidayEntry.fromJson(Map<String, dynamic>.from(e)))
          .toList()
        ..sort((a, b) => a.dateKey.compareTo(b.dateKey));
    }

    final rawRanks = settingsMap['rankThresholds'] ?? data['rankThresholds'];
    if (rawRanks is List && rawRanks.isNotEmpty) {
      rankThresholds = rawRanks
          .whereType<Map>()
          .map((e) => RankThreshold.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    if (data['routines'] is List) {
      routines = (data['routines'] as List)
          .whereType<Map>()
          .map((e) {
            final rm = Map<String, dynamic>.from(e);
            if (isWebWrapped && rm['customDays'] is List) {
              rm['customDays'] = (rm['customDays'] as List)
                  .whereType<num>()
                  .map((d) => d.toInt() == 0 ? 7 : d.toInt())
                  .where((d) => d >= 1 && d <= 7)
                  .toList();
            }
            if (rm['sortOrder'] == null && rm['order'] is num) {
              rm['sortOrder'] = (rm['order'] as num).toInt();
            }
            if (rm['iconKey'] == null && rm['icon'] is String) {
              rm['iconKey'] = rm['icon'];
            }
            if (rm['colorKey'] == null && rm['color'] is String) {
              rm['colorKey'] = rm['color'];
            }
            if (rm['tasks'] is List) {
              rm['tasks'] = (rm['tasks'] as List).whereType<Map>().map((t) {
                final tm = Map<String, dynamic>.from(t);
                if (tm['sortOrder'] == null && tm['order'] is num) {
                  tm['sortOrder'] = (tm['order'] as num).toInt();
                }
                return tm;
              }).toList();
            }
            return Routine.fromJson(rm);
          })
          .toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    }

    if (data['completions'] is List) {
      completions = (data['completions'] as List)
          .whereType<Map>()
          .map((e) => CompletionLog.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    if (data['unlockedAchievements'] is List) {
      unlockedAchievements = (data['unlockedAchievements'] as List)
          .whereType<Map>()
          .map((e) => UnlockedAchievement.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    await _persist();
    notifyListeners();
    return '${routines.length} routines, ${completions.length} completions, ${holidays.length} holidays';
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode({
      'username': username,
      'email': email,
      'createdAt': createdAt,
      'totalExp': totalExp,
      'isDarkMode': isDarkMode,
      'use24HourTime': use24HourTime,
      'routineReminders': routineReminders,
      'achievementAlerts': achievementAlerts,
      'levelUpAlerts': levelUpAlerts,
      'primaryColumnLabel': primaryColumnLabel,
      'calendarConfig': calendarConfig.toJson(),
      'holidays': holidays.map((h) => h.toJson()).toList(),
      'rankThresholds': rankThresholds.map((r) => r.toJson()).toList(),
      'routines': routines.map((r) => r.toJson()).toList(),
      'completions': completions.map((c) => c.toJson()).toList(),
      'unlockedAchievements': unlockedAchievements.map((u) => u.toJson()).toList(),
    });
    await prefs.setString(_storageKey, payload);
  }

  bool isTaskCompletedToday(String taskId, [DateTime? date]) {
    final key = '$taskId::${ProgressionEngine.toDateKey(date ?? DateTime.now())}';
    return completions.any((c) => c.id == key);
  }

  Future<ToggleResult> toggleTask(Routine routine, TaskItem task, [DateTime? date]) async {
    final day = date ?? DateTime.now();
    final dateKey = ProgressionEngine.toDateKey(day);
    final idempotencyKey = '${task.id}::$dateKey';
    final existingIdx = completions.indexWhere((c) => c.id == idempotencyKey);

    if (existingIdx >= 0) {
      final removed = completions.removeAt(existingIdx);
      totalExp = (totalExp - removed.expAwarded).clamp(0, 1 << 30);
      HapticFeedback.selectionClick();
      await _persist();
      notifyListeners();
      final lvl = levelInfo;
      return ToggleResult(
        completed: false,
        expDelta: -removed.expAwarded,
        leveledUp: false,
        newLevel: lvl.level,
        newRankName: lvl.currentRank.name,
        newlyUnlocked: const [],
      );
    }

    final prevLevel = levelInfo.level;
    completions.add(
      CompletionLog(
        id: idempotencyKey,
        routineId: routine.id,
        routineName: routine.name,
        taskId: task.id,
        taskName: task.name,
        dateKey: dateKey,
        completedAt: DateTime.now().toIso8601String(),
        expAwarded: task.expReward,
        category: task.category,
      ),
    );

    // Evaluate achievements
    final unlockedIds = unlockedAchievements.map((u) => u.id).toSet();
    final newly = <AchievementDef>[];
    final st = streaks;
    final bestStreak = st.current > st.longest ? st.current : st.longest;
    final dayIsHoliday = classifyDate(day).isHoliday;
    final scheduledToday = routines
        .where((r) => r.isScheduledOn(day, isHoliday: dayIsHoliday))
        .expand((r) => r.tasks)
        .toList();
    final doneTodayIds = completions
        .where((c) => c.dateKey == dateKey)
        .map((c) => c.taskId)
        .toSet();
    final isPerfectDay = scheduledToday.isNotEmpty &&
        scheduledToday.every((t) => doneTodayIds.contains(t.id));

    for (final def in ProgressionEngine.achievements) {
      if (unlockedIds.contains(def.id)) continue;
      final hit = (def.metric == 'total_tasks' && completions.length >= def.targetValue) ||
          (def.metric == 'streak' && bestStreak >= def.targetValue) ||
          (def.metric == 'perfect_day' && isPerfectDay);
      if (hit) {
        newly.add(def);
        unlockedAchievements.add(
          UnlockedAchievement(
            id: def.id,
            unlockedAt: DateTime.now().toIso8601String(),
            bonusExpAwarded: def.bonusExp,
          ),
        );
      }
    }

    final bonusExp = newly.fold<int>(0, (s, d) => s + d.bonusExp);
    totalExp += task.expReward + bonusExp;
    final after = levelInfo;
    final leveledUp = after.level > prevLevel;

    if (leveledUp || newly.isNotEmpty) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.lightImpact();
    }

    await _persist();
    notifyListeners();

    return ToggleResult(
      completed: true,
      expDelta: task.expReward + bonusExp,
      leveledUp: leveledUp,
      newLevel: after.level,
      newRankName: after.currentRank.name,
      newlyUnlocked: newly,
    );
  }

  Future<void> addRoutine({
    required String name,
    required String description,
    required String category,
    required String colorKey,
    required String scheduleType,
    required String scheduledTime,
  }) async {
    routines.add(
      Routine(
        id: _newId('rt'),
        name: name,
        description: description,
        iconKey: 'target',
        colorKey: colorKey,
        category: category,
        scheduleType: scheduleType,
        customDays: const [1, 2, 3, 4, 5, 6, 7],
        scheduledTime: scheduledTime,
        sortOrder: routines.length,
        tasks: const [],
      ),
    );
    await _persist();
    notifyListeners();
  }

  Future<void> deleteRoutine(String routineId) async {
    routines.removeWhere((r) => r.id == routineId);
    for (var i = 0; i < routines.length; i++) {
      routines[i] = routines[i].copyWith(sortOrder: i);
    }
    await _persist();
    notifyListeners();
  }

  Future<void> duplicateRoutine(Routine source) async {
    final rid = _newId('rt');
    routines.add(
      Routine(
        id: rid,
        name: '${source.name} (Copy)',
        description: source.description,
        iconKey: source.iconKey,
        colorKey: source.colorKey,
        category: source.category,
        scheduleType: source.scheduleType,
        customDays: [...source.customDays],
        scheduledTime: source.scheduledTime,
        sortOrder: routines.length,
        tasks: source.tasks
            .asMap()
            .entries
            .map(
              (e) => TaskItem(
                id: _newId('tk'),
                routineId: rid,
                name: e.value.name,
                description: e.value.description,
                expReward: e.value.expReward,
                scheduledTime: e.value.scheduledTime,
                category: e.value.category,
                sortOrder: e.key,
              ),
            )
            .toList(),
      ),
    );
    await _persist();
    notifyListeners();
  }

  Future<void> importTemplate(Routine template) async {
    final rid = _newId('rt');
    routines.add(
      Routine(
        id: rid,
        name: template.name,
        description: template.description,
        iconKey: template.iconKey,
        colorKey: template.colorKey,
        category: template.category,
        scheduleType: template.scheduleType,
        customDays: [...template.customDays],
        scheduledTime: template.scheduledTime,
        sortOrder: routines.length,
        tasks: template.tasks
            .asMap()
            .entries
            .map(
              (e) => TaskItem(
                id: _newId('tk'),
                routineId: rid,
                name: e.value.name,
                description: e.value.description,
                expReward: e.value.expReward,
                scheduledTime: e.value.scheduledTime,
                category: e.value.category,
                sortOrder: e.key,
              ),
            )
            .toList(),
      ),
    );
    await _persist();
    notifyListeners();
  }

  Future<void> addTask({
    required String routineId,
    required String name,
    required String description,
    required int expReward,
    required String scheduledTime,
    required String category,
  }) async {
    final idx = routines.indexWhere((r) => r.id == routineId);
    if (idx < 0) return;
    final r = routines[idx];
    final nextTasks = [
      ...r.tasks,
      TaskItem(
        id: _newId('tk'),
        routineId: routineId,
        name: name,
        description: description,
        expReward: expReward.clamp(5, 500),
        scheduledTime: scheduledTime,
        category: category,
        sortOrder: r.tasks.length,
      ),
    ];
    routines[idx] = r.copyWith(tasks: nextTasks);
    await _persist();
    notifyListeners();
  }

  Future<void> deleteTask(String routineId, String taskId) async {
    final idx = routines.indexWhere((r) => r.id == routineId);
    if (idx < 0) return;
    final r = routines[idx];
    final next = r.tasks.where((t) => t.id != taskId).toList();
    routines[idx] = r.copyWith(tasks: next);
    await _persist();
    notifyListeners();
  }

  Future<void> updateProfile(String newName, String newEmail) async {
    username = newName.trim().isEmpty ? 'Explorer' : newName.trim();
    email = newEmail.trim().isEmpty ? 'local@inroutine.device' : newEmail.trim();
    await _persist();
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    isDarkMode = value;
    await _persist();
    notifyListeners();
  }

  Future<void> updatePreference({
    bool? use24h,
    bool? reminders,
    bool? achievements,
    bool? levelUps,
  }) async {
    if (use24h != null) use24HourTime = use24h;
    if (reminders != null) routineReminders = reminders;
    if (achievements != null) achievementAlerts = achievements;
    if (levelUps != null) levelUpAlerts = levelUps;
    await _persist();
    notifyListeners();
  }

  Future<void> resetProgression() async {
    totalExp = 0;
    completions = [];
    unlockedAchievements = [];
    await _persist();
    notifyListeners();
  }

  Future<void> deleteAllData() async {
    username = 'Explorer';
    email = 'local@inroutine.device';
    primaryColumnLabel = '';
    calendarConfig = const CalendarConfig();
    holidays = ProgressionEngine.commonHolidayPresets(DateTime.now().year);
    rankThresholds = [...ProgressionEngine.defaultRanks];
    _seedStarterRoutine();
    await _persist();
    notifyListeners();
  }

  Future<void> updatePrimaryColumnLabel(String label) async {
    primaryColumnLabel = label.length > 48 ? label.substring(0, 48) : label;
    await _persist();
    notifyListeners();
  }

  Future<void> updateCalendarConfig(CalendarConfig next) async {
    calendarConfig = next;
    await _persist();
    notifyListeners();
  }

  Future<void> addHolidayEntries(List<HolidayEntry> entries) async {
    final map = {for (final h in holidays) h.dateKey: h};
    for (final entry in entries) {
      map[entry.dateKey] = entry;
    }
    holidays = map.values.toList()..sort((a, b) => a.dateKey.compareTo(b.dateKey));
    await _persist();
    notifyListeners();
  }

  Future<void> deleteHoliday(String id) async {
    holidays.removeWhere((h) => h.id == id);
    await _persist();
    notifyListeners();
  }

  String formatTime(String hhmm) {
    final parts = hhmm.split(':');
    if (parts.length != 2) return hhmm;
    final h = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    if (use24HourTime) {
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
    }
    final period = h >= 12 ? 'PM' : 'AM';
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '$h12:${m.toString().padLeft(2, '0')} $period';
  }
}
