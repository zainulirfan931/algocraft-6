// Palet Berkembang: level 1-2 bertahap, level 3 ke atas membuka semua balok.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_irfan/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

MissionLevel levelByNumber(int n) => kLevels.firstWhere((l) => l.number == n);

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
  });

  test('Level 1-2 masih memperkenalkan balok secara bertahap', () {
    final level1 = levelByNumber(1);
    final level2 = levelByNumber(2);

    expect(level1.canUse('maju'), isTrue);
    expect(level1.canUse('destroy'), isFalse);
    expect(level2.canUse('kanan'), isTrue);
    expect(level2.canUse('shear'), isFalse);
  });

  test('Level 3 sampai seterusnya membuka seluruh perintah', () {
    for (final lv in kLevels.where((l) => l.number >= kFullPaletteFromLevel)) {
      for (final id in kCmds.keys) {
        expect(
          lv.canUse(id),
          isTrue,
          reason: 'Level ${lv.number} harus menyediakan balok $id',
        );
      }
    }
  });

  testWidgets('Level 3: balok yang dulu terkunci bisa langsung dipakai', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: ChallengeScreen(level: levelByNumber(3))),
    );

    final balok = find.text('place("batu")').last;
    await tester.ensureVisible(balok);
    await tester.pump();
    await tester.tap(balok);
    await tester.pump();

    // Satu di area kode, satu di palet.
    expect(find.text('place("batu")'), findsNWidgets(2));
  });

  testWidgets('Level 2: balok yang belum dibuka tetap tidak bisa dipakai', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: ChallengeScreen(level: levelByNumber(2))),
    );

    final balok = find.text('place("batu")').last;
    await tester.ensureVisible(balok);
    await tester.pump();
    await tester.tap(balok);
    await tester.pump();

    expect(find.text('place("batu")'), findsOneWidget);
  });
}
