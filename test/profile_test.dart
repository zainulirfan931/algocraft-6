// Test halaman Profil Petualang: isi profil tampil, nama bisa diubah,
// dan layout tetap aman pada layar sempit.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:game_irfan/characters.dart';
import 'package:game_irfan/game_progress.dart';
import 'package:game_irfan/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Profil tampil dan nama pemain bisa diubah', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final progress = GameProgress.instance;
    progress.reset();
    progress.changes.value++;

    await tester.pumpWidget(const AlgoCraftApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();

    expect(find.text('Profil Petualang'), findsOneWidget);
    expect(find.text('AlgoCoder'), findsOneWidget);
    expect(find.text('Total Bintang'), findsOneWidget);
    expect(find.text('Perjalanan Level'), findsOneWidget);
    expect(find.text('Koleksi Karakter'), findsOneWidget);
    expect(find.text('Pencapaian'), findsOneWidget);
    expect(find.text('Pengaturan'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.edit_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Ubah Nama'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Irfan');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(progress.playerName, 'Irfan');
    expect(find.text('Irfan'), findsOneWidget);
  });

  testWidgets('Profil tidak overflow pada layar sempit', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: Scaffold(
          backgroundColor: C.navy,
          body: ProfileScreen(onTab: (_) {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Profil Petualang'), findsOneWidget);
  });

  testWidgets('Ketuk karakter di koleksi untuk memakainya', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final progress = GameProgress.instance;
    progress.reset();
    progress.coins = 5000;
    await progress.buyCharacter('karakter_1', 300);
    expect(progress.activeCharacterId, kStarterCharacterId);

    await tester.pumpWidget(const AlgoCraftApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();

    final chip = find.text('Petualang Biru');
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();
    await tester.tap(chip);
    await tester.pumpAndSettle();

    expect(progress.activeCharacterId, 'karakter_1');
  });

  test('Nama pemain disimpan dan nama kosong kembali ke bawaan', () async {
    final progress = GameProgress.instance;
    progress.reset();

    await progress.setPlayerName('  Irfan   Algo  ');
    expect(progress.playerName, 'Irfan Algo');

    await progress.setPlayerName('   ');
    expect(progress.playerName, GameProgress.defaultPlayerName);
  });
}
