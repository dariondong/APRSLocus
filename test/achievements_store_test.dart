import 'package:aprslocus/data/sources/achievements_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AchievementCenter.instance.resetToDefaults();
    AchievementCenter.instance.saveDelay = const Duration(milliseconds: 50);
  });

  tearDown(() {
    AchievementCenter.instance.resetToDefaults();
    AchievementCenter.instance.saveDelay = const Duration(seconds: 15);
  });

  test('bump batches writes until saveDelay or flush and unlocks immediately', () async {
    final ach = AchievementCenter.instance;
    final prefs = await SharedPreferences.getInstance();

    await ach.bump('worldListener', by: 64);
    await ach.bump('worldListener', by: 36);
    expect(ach.countOf('worldListener'), 100);
    expect(prefs.containsKey('achCounts'), isFalse);
    expect(prefs.containsKey('achievements'), isFalse);

    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(prefs.getString('achCounts'), '{"worldListener":100}');
    expect(prefs.containsKey('achievements'), isFalse);

    await ach.bump('receiveMsg', by: 50);
    expect(ach.isUnlocked('receiveMsg'), isTrue);
    expect(prefs.getString('achievements'), contains('receiveMsg'));
    expect(prefs.getString('achCounts'), contains('"receiveMsg":50'));

    await prefs.remove('achCounts');
    await prefs.remove('achievements');
    await ach.bump('receiveMsg', by: 10);
    await ach.flush();
    expect(ach.countOf('receiveMsg'), 50);
    expect(prefs.containsKey('achCounts'), isFalse);
    expect(prefs.containsKey('achievements'), isFalse);

    await ach.bump('worldListener', by: 5);
    expect(prefs.containsKey('achCounts'), isFalse);
    await ach.flush();
    expect(prefs.getString('achCounts'), contains('"worldListener":105'));
  });
}
