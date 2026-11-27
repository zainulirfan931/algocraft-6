// Render pratinjau karakter untuk pemeriksaan visual manual.
//
//   flutter test tool/equip_render_test.dart --update-goldens
//
// Hasil: tool/equip_grid.png
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:game_irfan/characters.dart';
import 'package:game_irfan/main.dart';

void main() {
  setUpAll(TestWidgetsFlutterBinding.ensureInitialized);

  testWidgets('render grid karakter', (tester) async {
    tester.view.physicalSize = const Size(1400, 760);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: const Color(0xFF0B1530),
          body: Row(
            children: [
              for (final character in kCharacters)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: CharacterPreview(sprite: character.sprite),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 800));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('equip_grid.png'),
    );
  });
}
