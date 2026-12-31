// Optional SQLite/Drift reference schema for scaling INROUTINE beyond SharedPreferences.
// Not imported by main.dart so cloud builds succeed cleanly without codegen conflicts.
//
// Add drift, sqlite3_flutter_libs, path_provider, path, drift_dev, build_runner to pubspec.yaml
// and run: dart run build_runner build --delete-conflicting-outputs
/*
class CompletionLogs extends Table {
  /// Idempotency key prevents duplicate rewards offline & during sync:
  /// format: "${taskId}::${yyyy-MM-dd}"
  TextColumn get id => text()();
  TextColumn get routineId => text()();
  TextColumn get taskId => text()();
  TextColumn get dateKey => text()();
  IntColumn get expAwarded => integer()();
  DateTimeColumn get completedAt => dateTime()();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}
*/
