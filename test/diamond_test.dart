// Test ekonomi diamond: hadiah tamat bab sekali per bab, dan item
// eksklusif di Toko dibeli dengan diamond (bukan koin).

import 'package:flutter_test/flutter_test.dart';

import 'package:game_irfan/game_progress.dart';
import 'package:game_irfan/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    GameProgress.instance.reset();
  });

  test('hadiah diamond tiap bab naik dan item eksklusif berharga diamond', () {
    expect(chapterDiamondReward(1), 10);
    expect(chapterDiamondReward(2), 15);

    final exclusive = kCostumeItems.where((item) => item.isExclusive).toList();
    expect(exclusive.length, 6);
    for (final item in exclusive) {
      expect(item.diamondPrice, greaterThan(0));
      expect(item.effectivePrice, item.diamondPrice);
    }

    final biasa = kCostumeById['topi_petualang']!;
    expect(biasa.isExclusive, isFalse);
    expect(biasa.effectivePrice, biasa.price);
  });

  test('hadiah bab hanya diberikan sekali', () async {
    final progress = GameProgress.instance;

    expect(await progress.claimChapterReward(1, 10), isTrue);
    expect(progress.diamonds, 10);
    expect(progress.isChapterRewarded(1), isTrue);

    // Klaim ulang tidak menambah diamond lagi.
    expect(await progress.claimChapterReward(1, 10), isFalse);
    expect(progress.diamonds, 10);
  });

  test('item eksklusif memakai diamond dan koin tidak berkurang', () async {
    final progress = GameProgress.instance;
    progress.coins = 1000;
    progress.diamonds = 5;

    final item = kCostumeById['baju_cape']!;
    final ok = await progress.buyItem(
      item.id,
      item.effectivePrice,
      useDiamond: true,
    );

    expect(ok, isTrue);
    expect(progress.ownsItem(item.id), isTrue);
    expect(progress.coins, 1000);
    expect(progress.diamonds, 0);
  });

  test('pembelian diamond gagal kalau saldo kurang', () async {
    final progress = GameProgress.instance;
    progress.coins = 1000;
    progress.diamonds = 2;

    final item = kCostumeById['baju_armor']!;
    final ok = await progress.buyItem(
      item.id,
      item.effectivePrice,
      useDiamond: true,
    );

    expect(ok, isFalse);
    expect(progress.ownsItem(item.id), isFalse);
    expect(progress.coins, 1000);
    expect(progress.diamonds, 2);
  });

  test('bab baru dianggap tuntas setelah semua levelnya selesai', () async {
    final progress = GameProgress.instance;

    expect(isChapterComplete(1), isFalse);
    for (final level in chapterLevels(1)) {
      await progress.recordWin(
        number: level.number,
        stars: 1,
        xpGain: 0,
        coinGain: 0,
      );
    }

    expect(isChapterComplete(1), isTrue);
    expect(isChapterComplete(2), isFalse);
  });
}
