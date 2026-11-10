// Test level 8-14 (bab 2: Perulangan) — solusi intended harus menang
// dengan 3 bintang dan membuka level berikutnya.
// Desain & pola test mengikuti widget_test.dart.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:game_irfan/game_progress.dart';
import 'package:game_irfan/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

MissionLevel levelByNumber(int n) => kLevels.firstWhere((l) => l.number == n);

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    // Store in-memory supaya GameProgress bisa menyimpan & muat ulang di test.
    SharedPreferences.setMockInitialValues({});
  });

  setUp(() {
    // Setiap test mulai dari progres kosong agar bintang/unlock independen.
    GameProgress.instance.reset();
  });

  /// Menambahkan balok lewat palet (palet selalu setelah panel kode,
  /// jadi pencocokan terakhir adalah entri palet).
  Future<void> addBlock(WidgetTester tester, String code) async {
    final finder = find.text(code).last;
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await tester.pump();
  }

  Future<void> runUntilSelesai(WidgetTester tester) async {
    final tombol = find.text('JALANKAN');
    await tester.ensureVisible(tombol);
    await tester.pump();
    await tester.tap(tombol);
    // Animasi karakter sengaja dibuat lambat, jadi beri waktu lebih banyak.
    for (var i = 0; i < 300; i++) {
      if (find.text('HORE! MISI BERHASIL!').evaluate().isNotEmpty) return;
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> solveLevel(
    WidgetTester tester, {
    required int number,
    required String missionFragment,
    required List<String> program,
  }) async {
    await tester.pumpWidget(
      MaterialApp(home: ChallengeScreen(level: levelByNumber(number))),
    );

    expect(find.textContaining(missionFragment), findsOneWidget);

    for (final code in program) {
      await addBlock(tester, code);
    }
    final lv = levelByNumber(number);
    expect(find.text('${program.length} / ${lv.capacity} balok'),
        findsOneWidget);

    await runUntilSelesai(tester);
    expect(find.text('HORE! MISI BERHASIL!'), findsOneWidget);
    expect(find.text('Level $number: ${lv.title}'), findsOneWidget);

    // 3 bintang: solusi intended tepat sepanjang par, dan level
    // berikutnya terbuka (kecuali level terakhir).
    expect(GameProgress.instance.starsOf(number), 3);
    if (number < kLevels.last.number) {
      expect(GameProgress.instance.isUnlocked(number + 1), isTrue);
    }
  }

  testWidgets('Level 8: satu gerak_maju + ulangi_blok(3)', (
    WidgetTester tester,
  ) async {
    await solveLevel(
      tester,
      number: 8,
      missionFragment: 'mantra baru!',
      program: const ['gerak_maju()', 'ulangi_blok(3)'],
    );
  });

  testWidgets('Level 9: keliling tebing dengan ulangi_blok(3)', (
    WidgetTester tester,
  ) async {
    await solveLevel(
      tester,
      number: 9,
      missionFragment: 'Kelilingi tebing',
      program: const [
        'gerak_maju()',
        'gerak_maju()',
        'gerak_maju()',
        'gerak_maju()',
        'belok_kiri()',
        'ulangi_blok(3)',
      ],
    );
  });

  testWidgets('Level 10: tebang beruntun dengan destroy + ulangi_blok(4)', (
    WidgetTester tester,
  ) async {
    await solveLevel(
      tester,
      number: 10,
      missionFragment: 'destroy() juga bisa masuk',
      program: const ['destroy()', 'gerak_maju()', 'ulangi_blok(4)'],
    );
  });

  testWidgets('Level 11: cukur domba berkelok dengan ulangi_blok(3)', (
    WidgetTester tester,
  ) async {
    await solveLevel(
      tester,
      number: 11,
      missionFragment: 'jalur berkelok',
      program: const [
        'shear()',
        'gerak_maju()',
        'belok_kiri()',
        'ulangi_blok(3)',
      ],
    );
  });

  testWidgets('Level 12: tangga zigzag dengan ulangi_blok(2)', (
    WidgetTester tester,
  ) async {
    await solveLevel(
      tester,
      number: 12,
      missionFragment: 'tangga zigzag',
      program: const [
        'gerak_maju()',
        'gerak_maju()',
        'belok_kanan()',
        'gerak_maju()',
        'gerak_maju()',
        'belok_kiri()',
        'ulangi_blok(2)',
      ],
    );
  });

  testWidgets('Level 13: dua perulangan dalam satu program', (
    WidgetTester tester,
  ) async {
    await solveLevel(
      tester,
      number: 13,
      missionFragment: 'DUA perulangan',
      program: const [
        'place("kayu")',
        'gerak_maju()',
        'ulangi_blok(4)',
        'belok_kiri()',
        'place("kayu")',
        'gerak_maju()',
        'ulangi_blok(2)',
      ],
    );
  });

  testWidgets('Level 14: ujian akhir dengan tiga perulangan', (
    WidgetTester tester,
  ) async {
    await solveLevel(
      tester,
      number: 14,
      missionFragment: 'TIGA',
      program: const [
        'shear()',
        'gerak_maju()',
        'ulangi_blok(2)',
        'destroy()',
        'gerak_maju()',
        'ulangi_blok(2)',
        'place("kayu")',
        'gerak_maju()',
        'belok_kiri()',
        'ulangi_blok(3)',
      ],
    );
  });
}
