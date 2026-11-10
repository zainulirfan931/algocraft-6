import 'dart:async';
import 'dart:io' show Platform;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pengelola audio game: musik latar (loop) + efek suara satu-kali.
///
/// - Status on/off dan volume musik/efek disimpan lewat [SharedPreferences].
/// - Semua pemanggilan otomatis diabaikan saat test widget
///   (plugin audio tidak tersedia di lingkungan test).
/// - Musik bisa saja ditahan kebijakan autoplay browser; audio akan
///   dicoba lagi otomatis pada interaksi pengguna berikutnya.
class GameAudio {
  GameAudio._();
  static final GameAudio instance = GameAudio._();

  /// Bertambah setiap kali on/off atau volume berubah — dipakai UI
  /// (tombol speaker dan slider) untuk mendengarkan perubahan.
  final ValueNotifier<int> changes = ValueNotifier<int>(0);

  bool musicOn = true;
  bool sfxOn = true;
  double musicVolume = .7;
  double sfxVolume = .8;

  /// Status gabungan untuk tombol speaker cepat di layar misi/toko.
  bool get soundOn => musicOn || sfxOn;

  /// Volume lama (musik) — dipertahankan untuk kompatibilitas.
  double get volume => musicVolume;

  AudioPlayer? _bgm;
  final Map<String, AudioPlayer> _sfx = {};
  bool _inited = false;

  /// True saat berjalan di test widget (FLUTTER_TEST=1).
  bool get _skip =>
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  /// Muat preferensi lalu mulai musik. Panggil sekali dari main().
  Future<void> init() async {
    if (_inited || _skip) return;
    _inited = true;
    try {
      final p = await SharedPreferences.getInstance();
      final legacySound = p.getBool('sound_on');
      final legacyVolume = p.getDouble('volume');
      musicOn = p.getBool('music_on') ?? legacySound ?? true;
      sfxOn = p.getBool('sfx_on') ?? legacySound ?? true;
      musicVolume = p.getDouble('music_volume') ?? legacyVolume ?? .7;
      sfxVolume = p.getDouble('sfx_volume') ?? legacyVolume ?? .8;
      changes.value++;
    } catch (_) {
      // Preferensi tidak tersedia — pakai default.
    }
    if (musicOn) _playBgm();
  }

  void _playBgm() {
    if (_skip || !musicOn || musicVolume <= 0) return;
    try {
      final player = _bgm ??= AudioPlayer();
      player.setReleaseMode(ReleaseMode.loop);
      player.setVolume((musicVolume * .55).clamp(0, 1));
      unawaited(player.play(AssetSource('audio/bgm.wav')).catchError((_) {}));
    } catch (_) {
      // Audio tidak didukung di perangkat ini — diamkan.
    }
  }

  /// Coba jalankan musik lagi kalau belum jalan (mis. tahan autoplay).
  void _resumeBgm() {
    if (!musicOn) return;
    if (_bgm == null) {
      _playBgm();
    } else if (_bgm!.state != PlayerState.playing) {
      _playBgm();
    }
  }

  /// Mainkan efek suara sekali. [name] = nama file di assets/audio
  /// tanpa ekstensi, mis. 'click', 'place', 'win', 'fail'.
  Future<void> playSfx(String name) async {
    if (_skip || !sfxOn || sfxVolume <= 0) return;
    _resumeBgm();
    try {
      final player = _sfx[name] ??= AudioPlayer();
      await player.stop();
      await player.setVolume(sfxVolume.clamp(0, 1));
      await player.play(AssetSource('audio/$name.wav'));
    } catch (_) {
      // Gagal diputar — abaikan.
    }
  }

  /// Nyalakan/matikan semua suara (tombol speaker cepat).
  Future<void> setSoundOn(bool on) async {
    musicOn = on;
    sfxOn = on;
    changes.value++;
    _savePrefs();
    if (on) {
      _playBgm();
      return;
    }
    try {
      await _bgm?.stop();
      for (final p in _sfx.values) {
        await p.stop();
      }
    } catch (_) {}
  }

  Future<void> setMusicOn(bool on) async {
    if (musicOn == on) return;
    musicOn = on;
    changes.value++;
    _savePrefs();
    if (on) {
      _playBgm();
      return;
    }
    try {
      await _bgm?.stop();
    } catch (_) {}
  }

  Future<void> setSfxOn(bool on) async {
    if (sfxOn == on) return;
    sfxOn = on;
    changes.value++;
    _savePrefs();
    if (on) return;
    try {
      for (final p in _sfx.values) {
        await p.stop();
      }
    } catch (_) {}
  }

  /// Atur volume musik 0..1.
  void setMusicVolume(double v) {
    musicVolume = v.clamp(0, 1);
    changes.value++;
    _savePrefs();
    try {
      _bgm?.setVolume((musicVolume * .55).clamp(0, 1));
    } catch (_) {}
  }

  /// Atur volume efek suara 0..1.
  void setSfxVolume(double v) {
    sfxVolume = v.clamp(0, 1);
    changes.value++;
    _savePrefs();
  }

  /// Volume lama (musik + efek) — dipertahankan untuk kompatibilitas.
  void setVolume(double v) {
    musicVolume = v.clamp(0, 1);
    sfxVolume = v.clamp(0, 1);
    changes.value++;
    _savePrefs();
    try {
      _bgm?.setVolume((musicVolume * .55).clamp(0, 1));
    } catch (_) {}
  }

  void _savePrefs() {
    if (_skip) return;
    unawaited(_savePrefsAsync());
  }

  Future<void> _savePrefsAsync() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool('music_on', musicOn);
      await p.setBool('sfx_on', sfxOn);
      await p.setDouble('music_volume', musicVolume);
      await p.setDouble('sfx_volume', sfxVolume);
      // Simpan juga kunci lama supaya versi sebelumnya tetap konsisten.
      await p.setBool('sound_on', soundOn);
      await p.setDouble('volume', musicVolume);
    } catch (_) {}
  }
}
