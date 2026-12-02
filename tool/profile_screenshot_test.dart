import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:game_irfan/game_progress.dart';
import 'package:game_irfan/main.dart';

Future<void> _loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    final bytes = File('tool/fonts/$file').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    await _loadFont('Roboto', [
      'Roboto-Regular.ttf',
      'Roboto-Medium.ttf',
      'Roboto-Bold.ttf',
      'Roboto-Black.ttf',
    ]);
    await _loadFont('MaterialIcons', ['MaterialIcons-Regular.otf']);
  });

  testWidgets('capture profile', (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1.0;
    final progress = GameProgress.instance;
    // ignore: invalid_use_of_visible_for_testing_member
    progress.reset();
    progress.xp = 340;
    progress.coins = 420;
    progress.diamonds = 12;
    await progress.setPlayerName('Irfan');
    await progress.recordWin(number: 1, stars: 3, xpGain: 0, coinGain: 0);
    await progress.recordWin(number: 2, stars: 2, xpGain: 0, coinGain: 0);
    await progress.recordWin(number: 3, stars: 3, xpGain: 0, coinGain: 0);

    await tester.pumpWidget(const AlgoCraftApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('screenshots/profil_preview.png'),
    );
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
