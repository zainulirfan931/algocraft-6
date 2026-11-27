import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'characters.dart';

/// Penyimpanan progres pemain: bintang per level, XP, dan koin.
///
/// - Disimpan sebagai satu JSON di SharedPreferences (kunci `progress_v1`)
///   sehingga bertahan setelah aplikasi ditutup dan dibuka lagi.
/// - Aturan kunci progresif: level N terbuka kalau level N-1 sudah pernah
///   selesai (minimal 1 bintang). Level pertama selalu terbuka.
/// - [changes] berdenyut setiap kali data berubah supaya UI (pil XP/koin,
///   kartu progres, peta level) bisa memperbarui diri sendiri.
class GameProgress {
  GameProgress._();
  static final GameProgress instance = GameProgress._();

  static const _key = 'progress_v1';
  static const defaultPlayerName = 'AlgoCoder';

  final ValueNotifier<int> changes = ValueNotifier<int>(0);

  /// Nama pemain yang tampil di halaman Profil.
  String playerName = defaultPlayerName;

  /// Bintang terbaik per nomor level (level yang belum pernah selesai
  /// tidak punya entri).
  final Map<int, int> _stars = {};

  /// Id kostum yang sudah dibeli di Toko Kostum.
  final Set<String> _owned = {};

  /// Kostum yang sedang dipakai per kategori (nama kategori → id item).
  final Map<String, String> _equipped = {};

  /// Id karakter yang sudah dibeli di Toko Karakter (selain karakter
  /// bawaan yang selalu dimiliki).
  final Set<String> _ownedCharacters = {};

  /// Id karakter yang sedang dipakai sebagai tokoh utama di arena.
  String activeCharacterId = kStarterCharacterId;

  /// Nomor bab yang hadiah diamondnya sudah pernah diklaim.
  final Set<int> _diamondChapters = {};

  int xp = 0;
  int coins = 0;
  int diamonds = 0;
  bool _loaded = false;

  /// Muat progres tersimpan. Panggil sekali dari main().
  Future<void> init() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(_key);
      if (raw == null) return;
      final data = jsonDecode(raw) as Map<String, dynamic>;
      xp = (data['xp'] as num?)?.toInt() ?? 0;
      coins = (data['coins'] as num?)?.toInt() ?? 0;
      diamonds = (data['diamonds'] as num?)?.toInt() ?? 0;
      final savedName = (data['playerName'] as String?)?.trim() ?? '';
      playerName = savedName.isEmpty ? defaultPlayerName : savedName;
      final saved = Map<String, dynamic>.from(
        (data['stars'] as Map?) ?? const <String, dynamic>{},
      );
      _stars
        ..clear()
        ..addAll({
          for (final e in saved.entries)
            int.parse(e.key): (e.value as num).toInt(),
        });
      _owned
        ..clear()
        ..addAll(((data['owned'] as List?) ?? const []).map((e) => '$e'));
      _equipped
        ..clear()
        ..addAll({
          for (final e
              in ((data['equipped'] as Map?) ?? const <String, dynamic>{})
                  .entries)
            '${e.key}': '${e.value}',
        });
      _diamondChapters
        ..clear()
        ..addAll(
          ((data['diamondChapters'] as List?) ?? const []).map(
            (e) => (e as num).toInt(),
          ),
        );
      _ownedCharacters
        ..clear()
        ..addAll(
          ((data['ownedCharacters'] as List?) ?? const []).map((e) => '$e'),
        );
      final savedActive = (data['activeCharacter'] as String?)?.trim() ?? '';
      activeCharacterId =
          savedActive.isNotEmpty && kCharacterById.containsKey(savedActive)
          ? savedActive
          : kStarterCharacterId;
      changes.value++;
    } catch (_) {
      // Penyimpanan tidak tersedia — mulai dari awal tanpa mengganggu game.
    }
  }

  /// Bintang terbaik yang pernah diraih di level [number] (0 kalau belum).
  int starsOf(int number) => _stars[number] ?? 0;

  /// Total bintang seluruh level.
  int get totalStars => _stars.values.fold(0, (a, b) => a + b);

  /// Jumlah level yang sudah pernah diselesaikan.
  int get completedLevels => _stars.values.where((s) => s > 0).length;

  /// Jumlah kostum yang sudah dimiliki.
  int get ownedCount => _owned.length;

  /// Apakah karakter [id] sudah dimiliki? Karakter bawaan selalu dimiliki.
  bool ownsCharacter(String id) =>
      id == kStarterCharacterId || _ownedCharacters.contains(id);

  /// Jumlah karakter yang sudah dimiliki (termasuk karakter bawaan).
  int get ownedCharacterCount =>
      kCharacters.where((c) => ownsCharacter(c.id)).length;

  /// Karakter yang sedang dipakai sebagai tokoh utama.
  GameCharacter get activeCharacter =>
      kCharacterById[activeCharacterId] ?? kStarterCharacter;

  /// Path sprite karakter yang sedang dipakai (untuk arena).
  String get activeCharacterSprite => activeCharacter.sprite;

  /// Apakah level [number] terbuka? (progresif: butuh bintang level sebelumnya)
  bool isUnlocked(int number) => number <= 1 || starsOf(number - 1) > 0;

  /// Catat kemenangan level: bintang disimpan yang terbaik dari semua
  /// percobaan, XP & koin selalu ditambahkan sesuai hadiah level.
  Future<void> recordWin({
    required int number,
    required int stars,
    required int xpGain,
    required int coinGain,
  }) async {
    if (stars > starsOf(number)) _stars[number] = stars;
    xp += xpGain;
    coins += coinGain;
    changes.value++;
    await _save();
  }

  /// Ganti nama pemain. Nama kosong dikembalikan ke nama bawaan.
  Future<void> setPlayerName(String value) async {
    final clean = value.trim().replaceAll(RegExp(r'\s+'), ' ');
    final next = clean.isEmpty ? defaultPlayerName : clean;
    if (playerName == next) return;
    playerName = next;
    changes.value++;
    await _save();
  }

  /// Apakah kostum [id] sudah dimiliki?
  bool ownsItem(String id) => _owned.contains(id);

  /// Apakah item [id] di kategori [category] sedang dipakai?
  bool isItemEquipped(String category, String id) => _equipped[category] == id;

  /// Id kostum yang sedang dipakai pada [category], atau null kalau kosong.
  String? equippedId(String category) => _equipped[category];

  /// Beli kostum [id] seharga [price]. Gagal (return false) kalau
  /// sudah dimiliki atau saldo tidak cukup.
  ///
  /// Set [useDiamond] ke `true` untuk membayar dengan diamond (item
  /// eksklusif), atau biarkan `false` untuk membayar dengan koin.
  Future<bool> buyItem(String id, int price, {bool useDiamond = false}) async {
    if (_owned.contains(id)) return false;
    if (useDiamond) {
      if (diamonds < price) return false;
      diamonds -= price;
    } else {
      if (coins < price) return false;
      coins -= price;
    }
    _owned.add(id);
    changes.value++;
    await _save();
    return true;
  }

  /// Apakah hadiah diamond untuk bab [bab] sudah pernah diklaim?
  bool isChapterRewarded(int bab) => _diamondChapters.contains(bab);

  /// Klaim hadiah diamond sekali saat semua level bab [bab] tuntas.
  /// Return `true` hanya kalau hadiah baru saja diberikan.
  Future<bool> claimChapterReward(int bab, int amount) async {
    if (amount <= 0 || _diamondChapters.contains(bab)) return false;
    _diamondChapters.add(bab);
    diamonds += amount;
    changes.value++;
    await _save();
    return true;
  }

  /// Pakai kostum [id] di kategori [category]. Item harus sudah dimiliki.
  Future<void> equipItem(String category, String id) async {
    if (!_owned.contains(id) || _equipped[category] == id) return;
    _equipped[category] = id;
    changes.value++;
    await _save();
  }

  /// Lepas kostum yang sedang dipakai di kategori [category].
  Future<void> unequipItem(String category) async {
    if (_equipped.remove(category) == null) return;
    changes.value++;
    await _save();
  }

  /// Beli karakter [id] seharga [price] koin. Gagal (return false) kalau
  /// sudah dimiliki atau saldo koin tidak cukup.
  Future<bool> buyCharacter(String id, int price) async {
    if (ownsCharacter(id)) return false;
    if (coins < price) return false;
    coins -= price;
    _ownedCharacters.add(id);
    changes.value++;
    await _save();
    return true;
  }

  /// Pakai karakter [id] sebagai tokoh utama. Karakter harus sudah dimiliki.
  Future<void> useCharacter(String id) async {
    if (!ownsCharacter(id) || activeCharacterId == id) return;
    activeCharacterId = id;
    changes.value++;
    await _save();
  }

  /// Hanya untuk test — kembalikan semua progres ke keadaan kosong.
  @visibleForTesting
  void reset() {
    _stars.clear();
    _owned.clear();
    _equipped.clear();
    _ownedCharacters.clear();
    activeCharacterId = kStarterCharacterId;
    _diamondChapters.clear();
    xp = 0;
    coins = 0;
    diamonds = 0;
    playerName = defaultPlayerName;
    _loaded = false;
    changes.value++;
  }

  Future<void> _save() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(
        _key,
        jsonEncode({
          'playerName': playerName,
          'xp': xp,
          'coins': coins,
          'diamonds': diamonds,
          'diamondChapters': _diamondChapters.toList(),
          'stars': {for (final e in _stars.entries) '${e.key}': e.value},
          'owned': _owned.toList(),
          'equipped': _equipped,
          'ownedCharacters': _ownedCharacters.toList(),
          'activeCharacter': activeCharacterId,
        }),
      );
    } catch (_) {
      // Gagal menyimpan — data tetap hidup di memori selama sesi berjalan.
    }
  }
}
