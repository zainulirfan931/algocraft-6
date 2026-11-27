// Test alur utama Toko Karakter: layout portrait, filter kategori,
// pembelian karakter, pemakaian, dan dialog pratinjau 360°.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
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

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    GameProgress.instance.reset();
  });

  test('katalog karakter memiliki jumlah sesuai kategori', () {
    int count(CharacterCategory category) =>
        kCharacters.where((c) => c.category == category).length;

    expect(count(CharacterCategory.basic), 3); // Kodi + 2 karakter
    expect(count(CharacterCategory.adventure), 2);
    expect(count(CharacterCategory.fantasy), 2);
    expect(count(CharacterCategory.warrior), 2);
    expect(count(CharacterCategory.special), 1);
    expect(count(CharacterCategory.legendary), 1);
    expect(kCharacters.length, 11);
    expect(kCharacters.map((c) => c.id).toSet().length, kCharacters.length);
    expect(kCharacterById.length, kCharacters.length);

    // Karakter bawaan gratis & ada di katalog.
    expect(kCharacterById[kStarterCharacterId]!.price, 0);
  });

  test('karakter bawaan selalu dimiliki dan aktif', () {
    final progress = GameProgress.instance;
    expect(progress.ownsCharacter(kStarterCharacterId), isTrue);
    expect(progress.activeCharacterId, kStarterCharacterId);
    expect(progress.activeCharacterSprite, kStarterCharacterSprite);
    expect(progress.ownedCharacterCount, 1);
  });

  test('beli karakter gagal kalau koin kurang', () async {
    final progress = GameProgress.instance;
    progress.coins = 100;
    expect(await progress.buyCharacter('karakter_10', 3000), isFalse);
    expect(progress.ownsCharacter('karakter_10'), isFalse);
    expect(progress.coins, 100);
  });

  test('karakter aktif tersimpan dan dimuat ulang', () async {
    SharedPreferences.setMockInitialValues({});
    final progress = GameProgress.instance;
    progress.reset();
    progress.coins = 5000;

    expect(await progress.buyCharacter('karakter_1', 300), isTrue);
    await progress.useCharacter('karakter_1');
    expect(progress.activeCharacterId, 'karakter_1');

    // Simulasi tutup–buka aplikasi.
    progress.reset();
    expect(progress.activeCharacterId, kStarterCharacterId);
    await progress.init();
    expect(progress.ownsCharacter('karakter_1'), isTrue);
    expect(progress.activeCharacterId, 'karakter_1');
  });

  Future<void> openShop(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final progress = GameProgress.instance;
    progress.reset();
    progress.changes.value++;

    await tester.pumpWidget(const AlgoCraftApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Toko'));
    await tester.pumpAndSettle();

    // Isi saldo setelah Beranda tidak lagi ter-mount.
    progress.coins = 5000;
    progress.changes.value++;
    await tester.pumpAndSettle();
  }

  /// Memilih tab kategori. Bar tab bersifat malas (lazy) dan bisa tergeser
  /// horizontal, jadi daftar dikembalikan ke awal lalu digeser sampai tab
  /// target terbangun.
  Future<void> tapTab(WidgetTester tester, String label) async {
    final tabs = find.byKey(const ValueKey('shop_category_tabs'));
    if (tabs.evaluate().isEmpty) {
      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, 700),
      );
      await tester.pumpAndSettle();
    }
    // Kembalikan bar tab ke posisi awal.
    await tester.drag(tabs, const Offset(700, 0));
    await tester.pumpAndSettle();
    for (var i = 0; i < 12 && find.text(label).evaluate().isEmpty; i++) {
      await tester.drag(tabs, const Offset(-140, 0));
      await tester.pumpAndSettle();
    }
    final tab = find.text(label);
    expect(tab, findsWidgets, reason: 'tab $label harus terlihat');
    await tester.ensureVisible(tab.first);
    await tester.pumpAndSettle();
    await tester.tap(tab.first);
    await tester.pumpAndSettle();
  }

  testWidgets('Toko Karakter tampil, bisa filter, membeli dan memakai', (
    tester,
  ) async {
    await openShop(tester);

    expect(find.text('Toko Karakter'), findsOneWidget);
    expect(find.text('Semua'), findsOneWidget);
    expect(find.text('Katalog Karakter'), findsOneWidget);
    expect(find.text('Kodi'), findsWidgets);
    expect(tester.takeException(), isNull);

    // Filter kategori Adventure.
    await tapTab(tester, 'Adventure');
    expect(find.text('Penjelajah Gurun'), findsWidgets);
    expect(tester.takeException(), isNull);

    // Beli karakter pertama kategori Adventure (karakter_3, 600 koin).
    final progress = GameProgress.instance;
    final beli = find.text('Beli').first;
    await tester.ensureVisible(beli);
    await tester.pumpAndSettle();
    await tester.tap(beli);
    await tester.pumpAndSettle();

    expect(progress.ownsCharacter('karakter_3'), isTrue);
    expect(progress.activeCharacterId, 'karakter_3');
    expect(progress.coins, 5000 - 600);
    expect(find.text('Dipakai'), findsWidgets);
    expect(tester.takeException(), isNull);

    // Dialog pratinjau menampilkan sprite dengan proporsi aslinya.
    final previewBtn = find.text('Preview').first;
    await tester.ensureVisible(previewBtn);
    await tester.pumpAndSettle();
    await tester.tap(previewBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Preview Karakter'), findsOneWidget);
    expect(find.text('TUTUP'), findsOneWidget);
    await tester.tap(find.text('TUTUP'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);

    // Kembali ke kategori Basic dan pakai Kodi lagi.
    await tapTab(tester, 'Basic');
    final pakai = find.text('Pakai').first;
    await tester.ensureVisible(pakai);
    await tester.pumpAndSettle();
    await tester.tap(pakai);
    await tester.pumpAndSettle();
    expect(progress.activeCharacterId, kStarterCharacterId);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Toko tidak overflow di layar 360x800', (tester) async {
    await openShop(tester, size: const Size(360, 800));
    expect(find.text('Toko Karakter'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tapTab(tester, 'Adventure');
    expect(find.text('Penjelajah Gurun'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('setiap kartu karakter memakai sprite-nya sendiri', (
    tester,
  ) async {
    await openShop(tester);

    // Semua sprite unik dan benar-benar ada di bundle aset.
    final paths = <String>{};
    for (final character in kCharacters) {
      expect(character.sprite, isNotEmpty);
      paths.add(character.sprite);
      await rootBundle.load(character.sprite);
    }
    expect(paths.length, kCharacters.length);

    final firstSprite = find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName ==
              kCharacterById['karakter_1']!.sprite,
    );
    expect(firstSprite, findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('setelah membeli, arena memakai sprite karakter aktif', (
    tester,
  ) async {
    await openShop(tester);

    final progress = GameProgress.instance;
    await tapTab(tester, 'Adventure');
    final beli = find.text('Beli').first;
    await tester.ensureVisible(beli);
    await tester.pumpAndSettle();
    await tester.tap(beli);
    await tester.pumpAndSettle();

    expect(progress.activeCharacterId, 'karakter_3');
    expect(progress.activeCharacterSprite, 'assets/images/karakter_3.png');

    // Masuk ke arena dengan karakter baru: harus terbangun tanpa error.
    // Arena punya animasi idle berulang, jadi cukup pump beberapa frame.
    await tester.pumpWidget(
      MaterialApp(home: ChallengeScreen(level: kLevels.first)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(ChallengeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
