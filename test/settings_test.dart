import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:game_irfan/app_lang.dart';
import 'package:game_irfan/main.dart';

void main() {
  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() {
    AppLang.instance.isEnglish = false;
  });

  testWidgets('gear membuka Pengaturan dan bahasa bisa diganti', (tester) async {
    await tester.pumpWidget(const AlgoCraftApp());
    await tester.pumpAndSettle();

    // Ikon speaker lama sudah diganti gear.
    expect(find.byIcon(Icons.settings_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.settings_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Pengaturan'), findsOneWidget);
    expect(find.text('Bahasa'), findsOneWidget);
    expect(find.text('Musik'), findsOneWidget);
    expect(find.text('Efek Suara'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    // Panel dan teks di belakangnya langsung memakai bahasa Inggris.
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Music'), findsOneWidget);
    expect(find.text('Sound Effects'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('pilihan bahasa tersimpan di SharedPreferences', (tester) async {
    await AppLang.instance.setEnglish(true);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('lang_en'), isTrue);
    expect(AppLang.instance.translate('Pengaturan'), 'Settings');

    await AppLang.instance.setEnglish(false);
    expect(AppLang.instance.translate('Pengaturan'), 'Pengaturan');
  });
}
