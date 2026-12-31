import 'package:flutter_test/flutter_test.dart';
import 'package:inroutine/core/progression_engine.dart';

void main() {
  group('ProgressionEngine', () {
    test('uses exact formula 100 + (level - 1) * 50', () {
      expect(ProgressionEngine.expRequiredForLevel(1), 100);
      expect(ProgressionEngine.expRequiredForLevel(2), 150);
      expect(ProgressionEngine.expRequiredForLevel(3), 200);
      expect(ProgressionEngine.expRequiredForLevel(5), 300);
    });

    test('resolves cumulative EXP, level, and rank accurately', () {
      final lvl1 = ProgressionEngine.resolve(0);
      expect(lvl1.level, 1);
      expect(lvl1.currentRank.name, 'Initiate');

      final lvl2 = ProgressionEngine.resolve(100);
      expect(lvl2.level, 2);
      expect(lvl2.expIntoLevel, 0);
      expect(lvl2.expForNextLevel, 150);

      final lvl3 = ProgressionEngine.resolve(250);
      expect(lvl3.level, 3);
      expect(lvl3.currentRank.name, 'Apprentice');
    });
  });
}
