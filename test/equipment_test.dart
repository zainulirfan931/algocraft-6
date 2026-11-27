// Uji struktural sistem equipment: memastikan pakaian benar-benar menempel
// pada tubuh sprite dan tidak tampil sebagai gambar mengambang.
//
// Uji ini meraster `paintKodi` ke bitmap lalu memeriksa pikselnya, jadi
// hasilnya objektif dan tidak bergantung pada selera tampilan.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:game_irfan/main.dart';

const int _w = 600;
const int _h = 960;
const double _scale = 897; // tinggi tubuh = 0.78 × scale ≈ 700 px
const Offset _ground = Offset(_w / 2, 720);

Future<ui.Image?> _loadSprite() => loadUiImage('assets/images/karakter_depan.png');

/// Raster satu karakter ke RGBA mentah.
Future<Uint8List> _render(ui.Image sprite, EquipLoadout loadout) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  paintKodi(
    canvas,
    ground: _ground,
    scale: _scale,
    pose: RobotPose.idle,
    poseT: 0,
    idleT: 0,
    dir: 2,
    sprite: sprite,
    loadout: loadout,
    showRing: false,
    showArrow: false,
  );
  final image = recorder.endRecording().toImageSync(_w, _h);
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  return data!.buffer.asUint8List();
}

bool _opaque(Uint8List px, int i) => px[i * 4 + 3] > 24;

/// Bounding box piksel opak: (kiri, atas, kanan, bawah).
(int, int, int, int) _bounds(Uint8List px) {
  var left = _w, top = _h, right = -1, bottom = -1;
  for (var y = 0; y < _h; y++) {
    for (var x = 0; x < _w; x++) {
      if (_opaque(px, y * _w + x)) {
        if (x < left) left = x;
        if (x > right) right = x;
        if (y < top) top = y;
        if (y > bottom) bottom = y;
      }
    }
  }
  return (left, top, right, bottom);
}

/// Jumlah piksel yang berbeda (warna maupun alpha) antara dua render.
int _diff(Uint8List a, Uint8List b) {
  var n = 0;
  for (var i = 0; i < _w * _h; i++) {
    final o = i * 4;
    if ((a[o] - b[o]).abs() > 12 ||
        (a[o + 1] - b[o + 1]).abs() > 12 ||
        (a[o + 2] - b[o + 2]).abs() > 12 ||
        (a[o + 3] - b[o + 3]).abs() > 12) {
      n++;
    }
  }
  return n;
}

CostumeItem _item(String id) {
  final item = kCostumeById[id];
  if (item == null) throw StateError('item tidak ada: $id');
  return item;
}

void main() {
  setUpAll(TestWidgetsFlutterBinding.ensureInitialized);

  testWidgets('setiap kostum menghasilkan gambar yang berbeda dari tubuh polos',
      (tester) async {
    late Uint8List baseline;
    late ui.Image sprite;
    await tester.runAsync(() async {
      sprite = (await _loadSprite())!;
      baseline = await _render(sprite, const EquipLoadout());
      // Tubuh polos harus benar-benar terlihat.
      expect(_bounds(baseline).$3, greaterThan(0), reason: 'sprite gagal dimuat');

      for (final item in kCostumeItems) {
        final px = await _render(sprite, EquipLoadout({item.category: item}));
        final changed = _diff(px, baseline);
        expect(
          changed,
          greaterThan(30),
          reason: '${item.id} (${item.name}) tidak menggambar apa pun',
        );
      }
    });
  });

  testWidgets('pakaian badan tidak keluar dari siluet sprite', (tester) async {
    await tester.runAsync(() async {
      final sprite = (await _loadSprite())!;
      final baseline = await _render(sprite, const EquipLoadout());
      final body = EquipLoadout.fromMap({
        CostumeCategory.baju: _item('baju_kaos'),
        CostumeCategory.sepatu: _item('sepatu_lari'),
        CostumeCategory.syal: _item('syal_biru'),
      });
      final px = await _render(sprite, body);
      // Lapisan badan di-mask oleh alpha sprite, jadi siluet praktis tetap.
      // Piksel tepi sprite yang semi-transparan boleh naik sedikit alpha
      // (komposit srcOver), tapi pakaian tidak boleh menambah bidang baru.
      var added = 0;
      var removed = 0;
      for (var i = 0; i < _w * _h; i++) {
        final before = _opaque(baseline, i);
        final after = _opaque(px, i);
        if (after && !before) added++;
        if (!after && before) removed++;
      }
      expect(removed, 0, reason: 'pakaian tidak boleh menghapus tubuh');
      expect(
        added,
        lessThan(1500),
        reason: 'pakaian menambah $added piksel di luar siluet tubuh',
      );
    });
  });

  testWidgets('topi muncul di atas kepala dan sayap melebar ke samping',
      (tester) async {
    await tester.runAsync(() async {
      final sprite = (await _loadSprite())!;
      final baseline = await _render(sprite, const EquipLoadout());
      final baseBounds = _bounds(baseline);

      final hat = await _render(
        sprite,
        EquipLoadout.fromMap({CostumeCategory.topi: _item('topi_petualang')}),
      );
      final hatBounds = _bounds(hat);
      expect(
        hatBounds.$2,
        lessThan(baseBounds.$2),
        reason: 'topi harus menambah piksel di atas kepala',
      );

      final wings = await _render(
        sprite,
        EquipLoadout.fromMap({CostumeCategory.sayap: _item('sayap_peri')}),
      );
      final wingBounds = _bounds(wings);
      expect(
        wingBounds.$1,
        lessThan(baseBounds.$1),
        reason: 'sayap harus melebar ke kiri',
      );
      expect(
        wingBounds.$3,
        greaterThan(baseBounds.$3),
        reason: 'sayap harus melebar ke kanan',
      );
    });
  });

  testWidgets('kacamata mengubah area mata', (tester) async {
    await tester.runAsync(() async {
      final sprite = (await _loadSprite())!;
      final baseline = await _render(sprite, const EquipLoadout());
      final px = await _render(
        sprite,
        EquipLoadout.fromMap({CostumeCategory.aksesoris: _item('akses_kacamata')}),
      );
      // Pusat mata dari rig: x = tengah, y = 0.262 × tinggi tubuh.
      final eyeY = (163.5 + 0.262 * 700).round();
      var changed = 0;
      for (var dy = -30; dy <= 30; dy++) {
        for (var dx = -90; dx <= 90; dx++) {
          final i = (eyeY + dy) * _w + (_w ~/ 2 + dx);
          final o = i * 4;
          if ((baseline[o] - px[o]).abs() > 12 ||
              (baseline[o + 1] - px[o + 1]).abs() > 12 ||
              (baseline[o + 2] - px[o + 2]).abs() > 12) {
            changed++;
          }
        }
      }
      expect(changed, greaterThan(200), reason: 'kacamata tidak tampak di mata');
    });
  });
}
