// Pengujian aturan bintang & koin berdasarkan jumlah kesalahan.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:game_irfan/game_progress.dart';
import 'package:game_irfan/main.dart';

MissionLevel levelByNumber(int n) => kLevels.firstWhere((l) => l.number == n);

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
  });

  setUp(() {
    GameProgress.instance.reset();
  });

  test('koin makin sedikit saat bintang berkurang', () {
    final level = levelByNumber(1); // reward 50 → koin dasar 5
    expect(level.coinRewardFor(3), 5);
    expect(level.coinRewardFor(2), 3);
    expect(level.coinRewardFor(1), 1);
  });

  Future<void> addBlock(WidgetTester tester, String code) async {
    final finder = find.text(code).last;
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await tester.pump();
  }

  /// Tekan JALANKAN lalu tunggu sampai animasi selesai.
  Future<void> tapRun(WidgetTester tester, {required bool success}) async {
    final tombol = find.text('JALANKAN');
    await tester.ensureVisible(tombol);
    await tester.pump();
    await tester.tap(tombol);
    await tester.pump();

    for (var i = 0; i < 400; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      if (find.text('MENJALANKAN').evaluate().isNotEmpty) continue;
      if (success && find.text('HORE! MISI BERHASIL!').evaluate().isNotEmpty) {
        return;
      }
      if (!success &&
          find.textContaining('Kode selesai').evaluate().isNotEmpty) {
        return;
      }
    }
    fail('Eksekusi tidak selesai dalam batas waktu tes');
  }

  testWidgets('satu kesalahan memberi 2 bintang dan koin lebih sedikit', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: ChallengeScreen(level: levelByNumber(1))),
    );

    // Percobaan pertama sengaja gagal (baru 1 dari 2 langkah).
    await addBlock(tester, 'gerak_maju()');
    await tapRun(tester, success: false);

    // Perbaiki program lalu selesaikan level.
    await addBlock(tester, 'gerak_maju()');
    await tapRun(tester, success: true);

    expect(find.text('HORE! MISI BERHASIL!'), findsOneWidget);
    expect(GameProgress.instance.starsOf(1), 2);
    expect(GameProgress.instance.coins, 3);
    expect(find.text('+3 koin'), findsOneWidget);
  });

  testWidgets('dua kesalahan memberi 1 bintang dan koin paling sedikit', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: ChallengeScreen(level: levelByNumber(1))),
    );

    // Dua percobaan gagal berturut-turut.
    await addBlock(tester, 'gerak_maju()');
    await tapRun(tester, success: false);
    await tapRun(tester, success: false);

    // Percobaan ketiga baru berhasil.
    await addBlock(tester, 'gerak_maju()');
    await tapRun(tester, success: true);

    expect(find.text('HORE! MISI BERHASIL!'), findsOneWidget);
    expect(GameProgress.instance.starsOf(1), 1);
    expect(GameProgress.instance.coins, 1);
    expect(find.text('+1 koin'), findsOneWidget);
  });
}
