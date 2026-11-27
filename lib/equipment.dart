part of 'main.dart';

// ============================================================
// F. SISTEM EQUIPMENT — rig anchor 2D untuk karakter sprite Kodi
// ============================================================
//
// Karakter AlgoCraft memakai sprite 2D `assets/images/karakter_depan.png`
// (bukan model 3D), jadi tidak ada bone/skeleton yang bisa dipakai.
// Sebagai gantinya dipakai "paper-doll rig":
//
// * Setiap bagian tubuh punya [BodyAnchor] dengan koordinat ternormalisasi
//   terhadap tinggi tubuh (0 = atas kepala, 1 = bawah kaki).
// * Setiap potong pakaian digambar relatif ke anchor tersebut, sehingga
//   ukuran dan posisinya selalu ikut dimensi karakter.
// * Pakaian yang menempel di badan di-mask dengan alpha sprite tubuh
//   (lihat [paintKodi]), jadi tidak mungkin melayang di luar siluet.
// * Semua gambar berada di dalam transformasi pose yang sama dengan
//   tubuh, sehingga ikut berjalan, melompat, berputar, dan bergoyang.
//
// Menambah kostum baru cukup dengan menambah [CostumeItem] di katalog toko.
// Bentuk visualnya dipilih dari kategori + `variant` lewat [equipPlanFor].

/// Titik pemasangan pada tubuh Kodi.
///
/// Nama anchor mengikuti istilah rig 3D (Head, Torso, Left Arm, dst.) agar
/// mudah dipetakan bila nanti karakter diganti model 3D.
enum BodyAnchor {
  headTop,
  head,
  eyes,
  neck,
  chest,
  torso,
  waist,
  hips,
  leftShoulder,
  rightShoulder,
  leftElbow,
  rightElbow,
  leftHand,
  rightHand,
  leftThigh,
  rightThigh,
  leftKnee,
  rightKnee,
  leftAnkle,
  rightAnkle,
  leftFoot,
  rightFoot,
  back,
}

/// Slot peralatan logis.
///
/// Lebih rinci daripada [CostumeCategory] karena satu kategori toko bisa
/// berisi beberapa jenis barang (mis. Aksesoris berisi kacamata, tas, jam).
/// [celana] dan [rambut] sudah didukung renderer walau belum ada itemnya,
/// sehingga kostum baru tinggal ditambahkan tanpa mengubah kode gambar.
enum EquipSlot {
  rambut,
  topi,
  kacamata,
  baju,
  celana,
  sepatu,
  syal,
  sayap,
  tas,
  aksesoris,
}

/// Slot yang dipakai sebuah item toko.
EquipSlot equipSlotFor(CostumeItem item) {
  switch (item.category) {
    case CostumeCategory.baju:
      return EquipSlot.baju;
    case CostumeCategory.topi:
      return EquipSlot.topi;
    case CostumeCategory.sepatu:
      return EquipSlot.sepatu;
    case CostumeCategory.syal:
      return EquipSlot.syal;
    case CostumeCategory.sayap:
      return EquipSlot.sayap;
    case CostumeCategory.aksesoris:
      // Satu kategori, beberapa titik pasang.
      switch (item.variant % 6) {
        case 0:
          return EquipSlot.kacamata; // Kacamata Kode → area mata
        case 2:
          return EquipSlot.tas; // Ransel Explorer → punggung
        default:
          return EquipSlot.aksesoris;
      }
  }
}

/// Anchor utama untuk sebuah slot.
BodyAnchor anchorForSlot(EquipSlot slot) {
  switch (slot) {
    case EquipSlot.rambut:
    case EquipSlot.topi:
      return BodyAnchor.headTop;
    case EquipSlot.kacamata:
      return BodyAnchor.eyes;
    case EquipSlot.baju:
      return BodyAnchor.torso;
    case EquipSlot.celana:
      return BodyAnchor.hips;
    case EquipSlot.sepatu:
      return BodyAnchor.leftFoot;
    case EquipSlot.syal:
      return BodyAnchor.neck;
    case EquipSlot.sayap:
    case EquipSlot.tas:
      return BodyAnchor.back;
    case EquipSlot.aksesoris:
      return BodyAnchor.chest;
  }
}

/// Posisi anchor dalam satuan tinggi tubuh (origin = tengah-atas sprite).
class CharacterRig {
  final Map<BodyAnchor, Offset> anchors;
  final double headRadius;
  final double bodyWidth;

  const CharacterRig(
    this.anchors, {
    required this.headRadius,
    required this.bodyWidth,
  });

  Offset anchor(BodyAnchor a) => anchors[a] ?? Offset.zero;

  /// Rig untuk sprite `karakter_depan.png` (260×454).
  ///
  /// Angka diukur langsung dari siluet sprite: kepala besar khas Kodi,
  /// bahu di y≈0.37, pinggang 0.655, kaki 0.69–0.86, dan sepatu 0.86–0.95.
  static const sprite = CharacterRig(
    _kSpriteAnchors,
    headRadius: .150,
    bodyWidth: .5727,
  );

  /// Rig cadangan untuk robot kartun bawaan (dipakai hanya bila sprite gagal
  /// dimuat). Proporsinya mengikuti `_CartoonArt.robot`.
  static const cartoon = CharacterRig(_kCartoonAnchors, headRadius: .20, bodyWidth: .72);
}

const _kSpriteAnchors = <BodyAnchor, Offset>{
  BodyAnchor.headTop: Offset(0, .020),
  BodyAnchor.head: Offset(0, .175),
  BodyAnchor.eyes: Offset(0, .262),
  BodyAnchor.neck: Offset(0, .335),
  BodyAnchor.chest: Offset(0, .470),
  BodyAnchor.torso: Offset(0, .505),
  BodyAnchor.waist: Offset(0, .655),
  BodyAnchor.hips: Offset(0, .690),
  BodyAnchor.leftShoulder: Offset(-.160, .375),
  BodyAnchor.rightShoulder: Offset(.160, .375),
  BodyAnchor.leftElbow: Offset(-.120, .525),
  BodyAnchor.rightElbow: Offset(.120, .525),
  BodyAnchor.leftHand: Offset(-.200, .615),
  BodyAnchor.rightHand: Offset(.200, .615),
  BodyAnchor.leftThigh: Offset(-.076, .715),
  BodyAnchor.rightThigh: Offset(.076, .715),
  BodyAnchor.leftKnee: Offset(-.076, .780),
  BodyAnchor.rightKnee: Offset(.076, .780),
  BodyAnchor.leftAnkle: Offset(-.088, .860),
  BodyAnchor.rightAnkle: Offset(.088, .860),
  BodyAnchor.leftFoot: Offset(-.088, .900),
  BodyAnchor.rightFoot: Offset(.088, .900),
  BodyAnchor.back: Offset(0, .520),
};

const _kCartoonAnchors = <BodyAnchor, Offset>{
  BodyAnchor.headTop: Offset(0, .140),
  BodyAnchor.head: Offset(0, .330),
  BodyAnchor.eyes: Offset(0, .360),
  BodyAnchor.neck: Offset(0, .455),
  BodyAnchor.chest: Offset(0, .545),
  BodyAnchor.torso: Offset(0, .575),
  BodyAnchor.waist: Offset(0, .710),
  BodyAnchor.hips: Offset(0, .745),
  BodyAnchor.leftShoulder: Offset(-.240, .520),
  BodyAnchor.rightShoulder: Offset(.240, .520),
  BodyAnchor.leftElbow: Offset(-.255, .640),
  BodyAnchor.rightElbow: Offset(.255, .640),
  BodyAnchor.leftHand: Offset(-.255, .720),
  BodyAnchor.rightHand: Offset(.255, .720),
  BodyAnchor.leftThigh: Offset(-.097, .780),
  BodyAnchor.rightThigh: Offset(.097, .780),
  BodyAnchor.leftKnee: Offset(-.097, .840),
  BodyAnchor.rightKnee: Offset(.097, .840),
  BodyAnchor.leftAnkle: Offset(-.097, .900),
  BodyAnchor.rightAnkle: Offset(.097, .900),
  BodyAnchor.leftFoot: Offset(-.097, .925),
  BodyAnchor.rightFoot: Offset(.097, .925),
  BodyAnchor.back: Offset(0, .600),
};

/// Satu set perlengkapan yang sedang dikenakan.
class EquipLoadout {
  final Map<CostumeCategory, CostumeItem> items;

  const EquipLoadout([this.items = const {}]);

  CostumeItem? of(CostumeCategory category) => items[category];

  CostumeItem? slotItem(EquipSlot slot) {
    for (final item in items.values) {
      if (equipSlotFor(item) == slot) return item;
    }
    return null;
  }

  bool get isEmpty => items.isEmpty;

  /// Salinan dengan satu item diganti — dipakai pratinjau toko.
  EquipLoadout withItem(CostumeItem item) =>
      EquipLoadout({...items, item.category: item});

  static EquipLoadout fromMap(Map<CostumeCategory, CostumeItem> map) =>
      EquipLoadout(Map.unmodifiable(map));

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! EquipLoadout || other.items.length != items.length) {
      return false;
    }
    for (final entry in items.entries) {
      if (other.items[entry.key]?.id != entry.value.id) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll([
    for (final e in items.entries) '${e.key.name}:${e.value.id}',
  ]);

  /// Perlengkapan yang benar-benar tersimpan di [GameProgress].
  factory EquipLoadout.equipped() {
    final progress = GameProgress.instance;
    final map = <CostumeCategory, CostumeItem>{};
    for (final category in CostumeCategory.values) {
      final id = progress.equippedId(category.name);
      if (id == null) continue;
      final item = kCostumeById[id];
      // Hanya item yang dimiliki yang boleh tampil.
      if (item != null && progress.ownsItem(item.id)) map[category] = item;
    }
    return EquipLoadout(map);
  }
}

// ============================================================
// F.1 RENCANA OUTFIT — bentuk mengikuti kategori + varian
// ============================================================

enum _SleeveLength { none, short, long, wide }

enum _LowerKind { none, shorts, pants, skirt, robe }

enum _Emblem { none, code, star, diamond, bolt }

class _OutfitPlan {
  final _SleeveLength sleeve;
  final _LowerKind lower;
  final bool hood;
  final bool cape;
  final bool lapel;
  final bool armor;
  final bool sash;
  final bool vest;
  final _Emblem emblem;

  const _OutfitPlan({
    this.sleeve = _SleeveLength.short,
    this.lower = _LowerKind.none,
    this.hood = false,
    this.cape = false,
    this.lapel = false,
    this.armor = false,
    this.sash = false,
    this.vest = false,
    this.emblem = _Emblem.none,
  });
}

/// Bentuk visual tiap baju. Menambah kostum baru = menambah case di sini
/// (atau membiarkan nilai bawaan yang tetap rapi).
_OutfitPlan _equipPlanFor(CostumeItem item) {
  switch (item.id) {
    case 'baju_kaos':
      return const _OutfitPlan(emblem: _Emblem.code);
    case 'baju_jaket':
      return const _OutfitPlan(
        sleeve: _SleeveLength.long,
        lower: _LowerKind.pants,
        emblem: _Emblem.bolt,
      );
    case 'baju_ninja':
      return const _OutfitPlan(
        sleeve: _SleeveLength.long,
        lower: _LowerKind.pants,
        sash: true,
      );
    case 'baju_armor':
      return const _OutfitPlan(
        sleeve: _SleeveLength.short,
        lower: _LowerKind.skirt,
        armor: true,
        emblem: _Emblem.diamond,
      );
    case 'baju_hoodie':
      return const _OutfitPlan(
        sleeve: _SleeveLength.long,
        hood: true,
        emblem: _Emblem.none,
      );
    case 'baju_vest':
      return const _OutfitPlan(
        sleeve: _SleeveLength.none,
        vest: true,
        emblem: _Emblem.bolt,
      );
    case 'baju_robe':
      return const _OutfitPlan(
        sleeve: _SleeveLength.wide,
        lower: _LowerKind.robe,
        sash: true,
        emblem: _Emblem.star,
      );
    case 'baju_suit':
      return const _OutfitPlan(
        sleeve: _SleeveLength.long,
        lower: _LowerKind.pants,
        lapel: true,
      );
    case 'baju_jersey':
      return const _OutfitPlan(
        sleeve: _SleeveLength.short,
        lower: _LowerKind.shorts,
        emblem: _Emblem.star,
      );
    case 'baju_cape':
      return const _OutfitPlan(
        sleeve: _SleeveLength.long,
        lower: _LowerKind.pants,
        cape: true,
        emblem: _Emblem.diamond,
      );
    default:
      return const _OutfitPlan();
  }
}

// ============================================================
// F.2 ALAT GAMBAR
// ============================================================

const _kInk = Color(0xFF0B1220);

Color _shade(Color c, [double t = .28]) => Color.lerp(c, _kInk, t)!;

Color _tint(Color c, [double t = .30]) => Color.lerp(c, Colors.white, t)!;

void _moveTo(Path p, Offset o) => p.moveTo(o.dx, o.dy);

void _lineTo(Path p, Offset o) => p.lineTo(o.dx, o.dy);

void _quadTo(Path p, Offset c, Offset e) =>
    p.quadraticBezierTo(c.dx, c.dy, e.dx, e.dy);

void _fill(Canvas cv, Path path, Color color) =>
    cv.drawPath(path, Paint()..color = color);

void _stroke(
  Canvas cv,
  Path path,
  Color color,
  double width, {
  StrokeCap cap = StrokeCap.round,
}) {
  cv.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = cap
      ..strokeJoin = StrokeJoin.round
      ..color = color,
  );
}

/// Konteks gambar pakaian: asal koordinat, skala, dan anchor karakter.
class _EquipBrush {
  final Canvas cv;
  final Offset top;
  final double h;
  final CharacterRig rig;
  final RobotPose pose;
  final double poseT;
  final double idleT;

  const _EquipBrush({
    required this.cv,
    required this.top,
    required this.h,
    required this.rig,
    required this.pose,
    required this.poseT,
    required this.idleT,
  });

  Offset at(double x, double y) => top + Offset(x * h, y * h);

  Offset anchor(BodyAnchor a) {
    final p = rig.anchor(a);
    return top + Offset(p.dx * h, p.dy * h);
  }

  double u(double v) => v * h;

  /// Gobaan halus supaya kain terasa hidup tanpa mengubah anchor.
  double get breeze => math.sin(idleT * math.pi * 2);
}

Path _torsoPath(_EquipBrush g, {double grow = 0}) {
  final p = Path();
  _moveTo(p, g.at(-.062 - grow * .2, .338));
  _quadTo(p, g.at(-.030, .394), g.at(0, .402 + grow * .2));
  _quadTo(p, g.at(.030, .394), g.at(.062 + grow * .2, .338));
  _lineTo(p, g.at(.148 + grow, .372));
  _quadTo(p, g.at(.146 + grow, .455), g.at(.117 + grow, .548));
  _lineTo(p, g.at(.126 + grow, .664));
  _quadTo(p, g.at(0, .700 + grow), g.at(-.126 - grow, .664));
  _lineTo(p, g.at(-.117 - grow, .548));
  _quadTo(p, g.at(-.146 - grow, .455), g.at(-.148 - grow, .372));
  p.close();
  return p;
}

Path _legPath(_EquipBrush g, double side, {required double width, required double bottom}) {
  final thigh = g.anchor(side < 0 ? BodyAnchor.leftThigh : BodyAnchor.rightThigh);
  final ankle = g.at(side * .090, bottom);
  final knee = g.anchor(side < 0 ? BodyAnchor.leftKnee : BodyAnchor.rightKnee);
  final p = Path();
  _moveTo(p, thigh + Offset(-width * g.h * .5, 0));
  _quadTo(
    p,
    knee + Offset(-width * g.h * .48, 0),
    ankle + Offset(-width * g.h * .40, 0),
  );
  _lineTo(p, ankle + Offset(width * g.h * .40, 0));
  _quadTo(
    p,
    knee + Offset(width * g.h * .48, 0),
    thigh + Offset(width * g.h * .5, 0),
  );
  p.close();
  return p;
}

// ============================================================
// F.3 LAPISAN BELAKANG — sayap, cape, ransel
// ============================================================

void _paintEquipmentBehind(_EquipBrush g, EquipLoadout loadout) {
  final wings = loadout.of(CostumeCategory.sayap);
  if (wings != null) _paintWings(g, wings);

  final top = loadout.of(CostumeCategory.baju);
  if (top != null && _equipPlanFor(top).cape) _paintCape(g, top);

  final bag = loadout.slotItem(EquipSlot.tas);
  if (bag != null) _paintBackpack(g, bag);
}

void _paintWings(_EquipBrush g, CostumeItem item) {
  final flap = math.sin(g.idleT * math.pi * 2) * .045;
  final anchor = g.anchor(BodyAnchor.back);
  final base = item.baseColor;
  final accent = item.accentColor;
  final translucent = item.variant == 0 || item.variant == 3;

  for (final side in const [-1.0, 1.0]) {
    final lift = flap * side;
    final path = Path();
    if (item.variant == 2 || item.variant == 5) {
      // Sayap naga / void: tulang bersudut.
      _moveTo(path, anchor + Offset(side * g.u(.045), -g.u(.025)));
      _lineTo(path, anchor + Offset(side * g.u(.340), -g.u(.215) + lift));
      _lineTo(path, anchor + Offset(side * g.u(.205), -g.u(.020) + lift));
      _lineTo(path, anchor + Offset(side * g.u(.360), g.u(.030) + lift));
      _lineTo(path, anchor + Offset(side * g.u(.175), g.u(.080) + lift));
      _lineTo(path, anchor + Offset(side * g.u(.220), g.u(.190) + lift));
      _lineTo(path, anchor + Offset(side * g.u(.060), g.u(.120)));
    } else if (item.variant == 4) {
      // Sayap robot: panel logam bertingkat.
      _moveTo(path, anchor + Offset(side * g.u(.050), -g.u(.030)));
      _lineTo(path, anchor + Offset(side * g.u(.300), -g.u(.180) + lift));
      _lineTo(path, anchor + Offset(side * g.u(.260), -g.u(.040) + lift));
      _lineTo(path, anchor + Offset(side * g.u(.330), g.u(.020) + lift));
      _lineTo(path, anchor + Offset(side * g.u(.180), g.u(.060) + lift));
      _lineTo(path, anchor + Offset(side * g.u(.205), g.u(.160) + lift));
      _lineTo(path, anchor + Offset(side * g.u(.055), g.u(.105)));
    } else {
      // Sayap peri / burung / cahaya: bulat lembut.
      _moveTo(path, anchor + Offset(side * g.u(.045), -g.u(.030)));
      _quadTo(
        path,
        anchor + Offset(side * g.u(.330), -g.u(.250) + lift),
        anchor + Offset(side * g.u(.390), g.u(.020) + lift),
      );
      _quadTo(
        path,
        anchor + Offset(side * g.u(.280), g.u(.015) + lift),
        anchor + Offset(side * g.u(.310), g.u(.105) + lift),
      );
      _quadTo(
        path,
        anchor + Offset(side * g.u(.205), g.u(.085) + lift),
        anchor + Offset(side * g.u(.210), g.u(.175) + lift),
      );
      _quadTo(
        path,
        anchor + Offset(side * g.u(.110), g.u(.120)),
        anchor + Offset(side * g.u(.045), g.u(.090)),
      );
    }
    path.close();

    // Isi sayap + outline + urat.
    _fill(
      g.cv,
      path,
      base.withValues(alpha: translucent ? .55 : .82),
    );
    _stroke(
      g.cv,
      path,
      accent.withValues(alpha: .9),
      g.u(.014),
    );
    final vein = Path();
    _moveTo(vein, anchor + Offset(side * g.u(.060), -g.u(.010)));
    _lineTo(vein, anchor + Offset(side * g.u(.210), g.u(.055) + lift));
    _stroke(g.cv, vein, accent.withValues(alpha: .45), g.u(.008));
  }

  if (item.variant == 3) {
    // Sayap cahaya: aura lembut di belakang.
    for (var i = 0; i < 3; i++) {
      final a = g.idleT * math.pi * 2 + i * math.pi * 2 / 3;
      _paintSparkle(
        g.cv,
        anchor +
            Offset(
              math.cos(a) * g.u(.20),
              math.sin(a) * g.u(.11) - g.u(.05),
            ),
        g.u(.022),
        item.accentColor,
        opacity: .7,
      );
    }
  }
}

void _paintCape(_EquipBrush g, CostumeItem item) {
  final anchor = g.anchor(BodyAnchor.back);
  final sway = g.breeze * g.u(.014);
  final p = Path();
  _moveTo(p, anchor + Offset(-g.u(.145), -g.u(.135)));
  _quadTo(
    p,
    anchor + Offset(-g.u(.250), g.u(.080)),
    anchor + Offset(-g.u(.190) + sway, g.u(.300)),
  );
  _quadTo(
    p,
    anchor + Offset(0, g.u(.235)),
    anchor + Offset(g.u(.190) + sway, g.u(.300)),
  );
  _quadTo(
    p,
    anchor + Offset(g.u(.250), g.u(.080)),
    anchor + Offset(g.u(.145), -g.u(.135)),
  );
  _quadTo(p, anchor + Offset(0, -g.u(.060)), anchor + Offset(-g.u(.145), -g.u(.135)));
  p.close();
  _fill(g.cv, p, _shade(item.baseColor, .18));
  _stroke(g.cv, p, item.accentColor.withValues(alpha: .75), g.u(.012));
  // Lapisan dalam.
  final inner = Path();
  _moveTo(inner, anchor + Offset(-g.u(.10), -g.u(.10)));
  _quadTo(
    inner,
    anchor + Offset(-g.u(.13) + sway, g.u(.16)),
    anchor + Offset(-g.u(.06) + sway, g.u(.245)),
  );
  _lineTo(inner, anchor + Offset(g.u(.06) + sway, g.u(.245)));
  _quadTo(
    inner,
    anchor + Offset(g.u(.13) + sway, g.u(.16)),
    anchor + Offset(g.u(.10), -g.u(.10)),
  );
  inner.close();
  _fill(g.cv, inner, _shade(item.baseColor, .38));
}

void _paintBackpack(_EquipBrush g, CostumeItem item) {
  final anchor = g.anchor(BodyAnchor.back);
  final rect = Rect.fromCenter(
    center: anchor + Offset(0, g.u(.010)),
    width: g.u(.235),
    height: g.u(.245),
  );
  final r = RRect.fromRectAndRadius(rect, Radius.circular(g.u(.055)));
  g.cv.drawRRect(r, Paint()..color = _shade(item.baseColor, .12));
  g.cv.drawRRect(
    r,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = g.u(.012)
      ..color = item.accentColor.withValues(alpha: .8),
  );
  // Kantong depan + tali.
  g.cv.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: anchor + Offset(0, g.u(.055)),
        width: g.u(.145),
        height: g.u(.090),
      ),
      Radius.circular(g.u(.030)),
    ),
    Paint()..color = item.accentColor.withValues(alpha: .28),
  );
  g.cv.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: anchor + Offset(0, g.u(-.095)),
        width: g.u(.075),
        height: g.u(.030),
      ),
      Radius.circular(g.u(.012)),
    ),
    Paint()..color = item.accentColor,
  );
}

void _paintBackpackStraps(_EquipBrush g, CostumeItem item) {
  for (final side in const [-1.0, 1.0]) {
    final path = Path();
    _moveTo(
      path,
      g.anchor(side < 0 ? BodyAnchor.leftShoulder : BodyAnchor.rightShoulder) +
          Offset(side * g.u(.035), -g.u(.012)),
    );
    _quadTo(
      path,
      g.at(side * .090, .470),
      g.at(side * .080, .610),
    );
    _stroke(
      g.cv,
      path,
      _shade(item.baseColor, .05),
      g.u(.030),
    );
    _stroke(
      g.cv,
      path,
      item.accentColor.withValues(alpha: .55),
      g.u(.009),
    );
  }
}

// ============================================================
// F.4 LAPISAN BADAN — celana, baju, sepatu, syal
// ============================================================

void _paintEquipmentBody(_EquipBrush g, EquipLoadout loadout) {
  final top = loadout.of(CostumeCategory.baju);
  if (top != null) {
    _paintLower(g, top);
    _paintTop(g, top);
  }

  final shoes = loadout.of(CostumeCategory.sepatu);
  if (shoes != null) _paintShoes(g, shoes);

  final scarf = loadout.of(CostumeCategory.syal);
  if (scarf != null) _paintScarf(g, scarf);

  final bag = loadout.slotItem(EquipSlot.tas);
  if (bag != null) _paintBackpackStraps(g, bag);
}

void _paintLower(_EquipBrush g, CostumeItem top) {
  final plan = _equipPlanFor(top);
  if (plan.lower == _LowerKind.none) return;

  final base = _shade(top.baseColor, .30);
  final accent = top.accentColor;
  final ink = _shade(base, .55);

  // Pinggang: menyatukan kedua kaki dan menutup celah.
  final waist = Path();
  _moveTo(waist, g.at(-.132, .640));
  _lineTo(waist, g.at(.132, .640));
  _lineTo(waist, g.at(.126, .706));
  _quadTo(waist, g.at(0, .724), g.at(-.126, .706));
  waist.close();
  _fill(g.cv, waist, base);

  switch (plan.lower) {
    case _LowerKind.shorts:
      for (final side in const [-1.0, 1.0]) {
        final leg = _legPath(g, side, width: .105, bottom: .745);
        _fill(g.cv, leg, base);
        _stroke(g.cv, leg, ink, g.u(.010));
        _stroke(
          g.cv,
          Path()
            ..moveTo(g.at(side * .150, .700).dx, g.at(side * .150, .700).dy)
            ..lineTo(g.at(side * .060, .700).dx, g.at(side * .060, .700).dy),
          accent.withValues(alpha: .8),
          g.u(.014),
        );
      }
      break;
    case _LowerKind.pants:
    case _LowerKind.skirt:
    case _LowerKind.robe:
      final bottom = plan.lower == _LowerKind.pants ? .878 : .930;
      final width = plan.lower == _LowerKind.pants ? .100 : .125;
      for (final side in const [-1.0, 1.0]) {
        final leg = _legPath(
          g,
          side,
          width: width,
          bottom: bottom,
        );
        _fill(g.cv, leg, base);
        _stroke(g.cv, leg, ink, g.u(.010));
        // Garis lipatan kain.
        _stroke(
          g.cv,
          Path()
            ..moveTo(
              g.at(side * .076, .720).dx,
              g.at(side * .076, .720).dy,
            )
            ..lineTo(
              g.at(side * .086, bottom - .020).dx,
              g.at(side * .086, bottom - .020).dy,
            ),
          _shade(base, .18),
          g.u(.008),
        );
      }
      if (plan.lower == _LowerKind.robe) {
        final skirt = Path();
        _moveTo(skirt, g.at(-.150, .660));
        _quadTo(skirt, g.at(-.205, .810), g.at(-.220, .935));
        _quadTo(skirt, g.at(0, .965), g.at(.220, .935));
        _quadTo(skirt, g.at(.205, .810), g.at(.150, .660));
        skirt.close();
        _fill(g.cv, skirt, base.withValues(alpha: .96));
        _stroke(g.cv, skirt, ink, g.u(.011));
        _stroke(
          g.cv,
          Path()
            ..moveTo(g.at(-.200, .902).dx, g.at(-.200, .902).dy)
            ..quadraticBezierTo(
              g.at(0, .930).dx,
              g.at(0, .930).dy,
              g.at(.200, .902).dx,
              g.at(.200, .902).dy,
            ),
          accent.withValues(alpha: .8),
          g.u(.016),
        );
      }
      if (plan.lower == _LowerKind.skirt) {
        // Tasset armor: dua panel di sisi pinggang.
        for (final side in const [-1.0, 1.0]) {
          final panel = Path();
          _moveTo(panel, g.at(side * .070, .690));
          _lineTo(panel, g.at(side * .175, .690));
          _quadTo(
            panel,
            g.at(side * .180, .790),
            g.at(side * .140, .830),
          );
          _lineTo(panel, g.at(side * .070, .800));
          panel.close();
          _fill(g.cv, panel, _tint(base, .10));
          _stroke(g.cv, panel, accent.withValues(alpha: .9), g.u(.009));
        }
      }
      break;
    case _LowerKind.none:
      break;
  }
}

void _paintTop(_EquipBrush g, CostumeItem item) {
  final plan = _equipPlanFor(item);
  final base = item.baseColor;
  final accent = item.accentColor;
  final ink = _shade(base, .55);

  // Lengan lebih dulu supaya jahitan bahu badan menutupinya.
  if (plan.sleeve != _SleeveLength.none) {
    for (final side in const [-1.0, 1.0]) {
      _paintSleeve(g, item, plan, side);
    }
  }

  final body = _torsoPath(g);
  if (plan.vest) {
    // Rompi terbuka: dua panel dengan celah di tengah.
    final left = Path();
    _moveTo(left, g.at(-.062, .338));
    _quadTo(left, g.at(-.030, .394), g.at(0, .402));
    _lineTo(left, g.at(-.018, .664));
    _quadTo(left, g.at(-.080, .684), g.at(-.126, .664));
    _lineTo(left, g.at(-.117, .548));
    _quadTo(left, g.at(-.146, .455), g.at(-.148, .372));
    left.close();
    final right = Path();
    _moveTo(right, g.at(.062, .338));
    _quadTo(right, g.at(.030, .394), g.at(0, .402));
    _lineTo(right, g.at(.018, .664));
    _quadTo(right, g.at(.080, .684), g.at(.126, .664));
    _lineTo(right, g.at(.117, .548));
    _quadTo(right, g.at(.146, .455), g.at(.148, .372));
    right.close();
    _fill(g.cv, left, base);
    _fill(g.cv, right, base);
    _stroke(g.cv, left, ink, g.u(.010));
    _stroke(g.cv, right, ink, g.u(.010));
  } else {
    _fill(g.cv, body, base);
    // Bayangan lembut agar kain menyatu dengan tubuh.
    g.cv.save();
    g.cv.clipPath(body);
    g.cv.drawRect(
      body.getBounds(),
      Paint()
        ..shader = ui.Gradient.linear(
          body.getBounds().topLeft,
          body.getBounds().bottomRight,
          [
            Colors.white.withValues(alpha: .12),
            Colors.transparent,
            Colors.black.withValues(alpha: .20),
          ],
          [0, .52, 1],
        ),
    );
    g.cv.restore();
    _stroke(g.cv, body, ink, g.u(.011));
  }

  // Kerah.
  final collar = Path();
  _moveTo(collar, g.at(-.070, .345));
  _quadTo(collar, g.at(0, .425), g.at(.070, .345));
  _stroke(
    g.cv,
    collar,
    _tint(accent, .18),
    g.u(.022),
  );
  _stroke(g.cv, collar, ink.withValues(alpha: .45), g.u(.006));

  // Detail sesuai varian.
  if (plan.hood) {
    final hood = Path();
    _moveTo(hood, g.at(-.095, .360));
    _quadTo(hood, g.at(0, .300), g.at(.095, .360));
    _quadTo(hood, g.at(.075, .410), g.at(0, .420));
    _quadTo(hood, g.at(-.075, .410), g.at(-.095, .360));
    hood.close();
    _fill(g.cv, hood, _shade(base, .22));
    _stroke(g.cv, hood, _shade(base, .45), g.u(.008));
    // Tali hoodie.
    for (final side in const [-1.0, 1.0]) {
      _stroke(
        g.cv,
        Path()
          ..moveTo(g.at(side * .026, .408).dx, g.at(side * .408, .408).dy)
          ..lineTo(g.at(side * .034, .500).dx, g.at(side * .034, .500).dy),
        accent,
        g.u(.011),
      );
    }
  }

  if (plan.lapel) {
    // Kemeja putih + dasi + kerah jas.
    final shirt = Path();
    _moveTo(shirt, g.at(-.038, .345));
    _quadTo(shirt, g.at(0, .400), g.at(.038, .345));
    _lineTo(shirt, g.at(.050, .560));
    _lineTo(shirt, g.at(0, .610));
    _lineTo(shirt, g.at(-.050, .560));
    shirt.close();
    _fill(g.cv, shirt, const Color(0xFFF2F6FF));
    final tie = Path();
    _moveTo(tie, g.at(0, .390));
    _lineTo(tie, g.at(.024, .430));
    _lineTo(tie, g.at(.010, .555));
    _lineTo(tie, g.at(-.010, .555));
    _lineTo(tie, g.at(-.024, .430));
    tie.close();
    _fill(g.cv, tie, _tint(accent, .10));
    for (final side in const [-1.0, 1.0]) {
      final lapel = Path();
      _moveTo(lapel, g.at(side * .070, .350));
      _lineTo(lapel, g.at(side * .148, .380));
      _lineTo(lapel, g.at(side * .048, .545));
      _lineTo(lapel, g.at(side * .030, .410));
      lapel.close();
      _fill(g.cv, lapel, _shade(base, .18));
      _stroke(g.cv, lapel, ink, g.u(.007));
    }
    // Kancing.
    for (var i = 0; i < 2; i++) {
      g.cv.drawCircle(
        g.at(-.002, .590 + i * .028),
        g.u(.009),
        Paint()..color = accent,
      );
    }
  }

  if (plan.armor) {
    // Pelat dada + pelat bahu.
    final plate = Path();
    _moveTo(plate, g.at(-.090, .405));
    _lineTo(plate, g.at(.090, .405));
    _quadTo(plate, g.at(.100, .500), g.at(.070, .570));
    _lineTo(plate, g.at(0, .605));
    _lineTo(plate, g.at(-.070, .570));
    _quadTo(plate, g.at(-.100, .500), g.at(-.090, .405));
    plate.close();
    _fill(g.cv, plate, _tint(base, .20));
    _stroke(g.cv, plate, accent, g.u(.012));
    for (final side in const [-1.0, 1.0]) {
      final pad = Rect.fromCenter(
        center: g.anchor(
          side < 0 ? BodyAnchor.leftShoulder : BodyAnchor.rightShoulder,
        ),
        width: g.u(.125),
        height: g.u(.095),
      );
      g.cv.drawOval(pad, Paint()..color = _tint(base, .10));
      g.cv.drawOval(
        pad,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = g.u(.010)
          ..color = accent,
      );
    }
  }

  if (plan.sash) {
    final sash = Path();
    _moveTo(sash, g.at(-.140, .615));
    _lineTo(sash, g.at(.140, .615));
    _lineTo(sash, g.at(.132, .665));
    _lineTo(sash, g.at(-.132, .665));
    sash.close();
    _fill(g.cv, sash, accent);
    _stroke(g.cv, sash, _shade(accent, .45), g.u(.009));
    _stroke(
      g.cv,
      Path()
        ..moveTo(g.at(-.132, .640).dx, g.at(-.132, .640).dy)
        ..lineTo(g.at(.132, .640).dx, g.at(.132, .640).dy),
      _shade(accent, .35),
      g.u(.010),
    );
  }

  if (plan.emblem != _Emblem.none) {
    _paintEmblem(g, plan.emblem, item, g.at(0, .485));
  }
}

void _paintSleeve(
  _EquipBrush g,
  CostumeItem item,
  _OutfitPlan plan,
  double side,
) {
  final base = item.baseColor;
  final accent = item.accentColor;
  final ink = _shade(base, .55);

  final shoulder = g.anchor(
    side < 0 ? BodyAnchor.leftShoulder : BodyAnchor.rightShoulder,
  );
  final elbow = g.anchor(
    side < 0 ? BodyAnchor.leftElbow : BodyAnchor.rightElbow,
  );
  final hand = g.anchor(
    side < 0 ? BodyAnchor.leftHand : BodyAnchor.rightHand,
  );

  final start = Offset(shoulder.dx + side * g.u(.012), shoulder.dy + g.u(.020));
  final mid = Offset(elbow.dx + side * g.u(.018), elbow.dy - g.u(.015));
  final end = switch (plan.sleeve) {
    _SleeveLength.short => g.at(side * .158, .495),
    _SleeveLength.long => Offset(hand.dx - side * g.u(.010), hand.dy - g.u(.030)),
    _SleeveLength.wide => Offset(hand.dx + side * g.u(.010), hand.dy - g.u(.010)),
    _SleeveLength.none => start,
  };
  final width = switch (plan.sleeve) {
    _SleeveLength.short => g.u(.115),
    _SleeveLength.long => g.u(.095),
    _SleeveLength.wide => g.u(.150),
    _SleeveLength.none => g.u(.0),
  };

  final path = Path();
  _moveTo(path, start);
  _quadTo(path, mid, end);
  _stroke(g.cv, path, ink, width + g.u(.014));
  _stroke(g.cv, path, base, width);
  if (plan.sleeve != _SleeveLength.wide) {
    // Manset di ujung lengan.
    g.cv.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: end,
          width: width * .9,
          height: g.u(.035),
        ),
        Radius.circular(g.u(.014)),
      ),
      Paint()..color = accent.withValues(alpha: .9),
    );
  }
}

void _paintEmblem(
  _EquipBrush g,
  _Emblem emblem,
  CostumeItem item,
  Offset c,
) {
  final accent = item.accentColor;
  final r = g.u(.040);
  switch (emblem) {
    case _Emblem.code:
      _stroke(
        g.cv,
        Path()
          ..moveTo(c.dx - r * .75, c.dy - r * .55)
          ..lineTo(c.dx - r * 1.15, c.dy)
          ..lineTo(c.dx - r * .75, c.dy + r * .55),
        accent,
        g.u(.013),
      );
      _stroke(
        g.cv,
        Path()
          ..moveTo(c.dx + r * .75, c.dy - r * .55)
          ..lineTo(c.dx + r * 1.15, c.dy)
          ..lineTo(c.dx + r * .75, c.dy + r * .55),
        accent,
        g.u(.013),
      );
      break;
    case _Emblem.star:
      _paintStar(g.cv, c, r, accent);
      break;
    case _Emblem.diamond:
      final p = Path();
      _moveTo(p, c + Offset(0, -r));
      _lineTo(p, c + Offset(r * .72, 0));
      _lineTo(p, c + Offset(0, r));
      _lineTo(p, c + Offset(-r * .72, 0));
      p.close();
      _fill(g.cv, p, accent);
      _stroke(g.cv, p, _kInk.withValues(alpha: .4), g.u(.006));
      break;
    case _Emblem.bolt:
      final p = Path();
      _moveTo(p, c + Offset(-r * .45, -r));
      _lineTo(p, c + Offset(r * .25, -r * .15));
      _lineTo(p, c + Offset(-r * .05, -r * .15));
      _lineTo(p, c + Offset(r * .45, r));
      _lineTo(p, c + Offset(-r * .20, r * .05));
      _lineTo(p, c + Offset(r * .08, r * .05));
      p.close();
      _fill(g.cv, p, accent);
      break;
    case _Emblem.none:
      break;
  }
}

void _paintShoes(_EquipBrush g, CostumeItem item) {
  final base = item.baseColor;
  final accent = item.accentColor;
  final ink = _shade(base, .55);

  for (final side in const [-1.0, 1.0]) {
    final foot = g.anchor(
      side < 0 ? BodyAnchor.leftFoot : BodyAnchor.rightFoot,
    );
    final w = g.u(.150);
    final hgt = g.u(.090);
    final center = Offset(foot.dx + side * g.u(.006), foot.dy - g.u(.010));
    final rect = Rect.fromCenter(center: center, width: w, height: hgt);
    final shoe = RRect.fromRectAndCorners(
      rect,
      topLeft: Radius.circular(g.u(.032)),
      topRight: Radius.circular(g.u(.032)),
      bottomLeft: Radius.circular(g.u(.020)),
      bottomRight: Radius.circular(g.u(.020)),
    );
    g.cv.drawRRect(shoe, Paint()..color = base);
    // Sol.
    g.cv.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          rect.left - g.u(.006),
          rect.bottom - g.u(.028),
          rect.width + g.u(.012),
          g.u(.032),
        ),
        Radius.circular(g.u(.014)),
      ),
      Paint()..color = _tint(accent, .25),
    );
    g.cv.drawRRect(
      shoe,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = g.u(.010)
        ..color = ink,
    );

    switch (item.variant % 8) {
      case 1:
        // Boot: batang lebih tinggi + gesper.
        g.cv.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: center + Offset(0, -g.u(.048)),
              width: w * .80,
              height: g.u(.070),
            ),
            Radius.circular(g.u(.018)),
          ),
          Paint()..color = _shade(base, .10),
        );
        g.cv.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: center + Offset(0, -g.u(.030)),
              width: w * .55,
              height: g.u(.016),
            ),
            Radius.circular(g.u(.008)),
          ),
          Paint()..color = accent,
        );
        break;
      case 2:
      case 5:
        // Ninja / gladiator: tali menyilang.
        for (var i = 0; i < 3; i++) {
          final y = rect.top + g.u(.020) + i * g.u(.020);
          _stroke(
            g.cv,
            Path()
              ..moveTo(rect.left + g.u(.012), y)
              ..lineTo(rect.right - g.u(.012), y + g.u(.010)),
            accent,
            g.u(.008),
          );
        }
        break;
      case 3:
        // Roket: nosel + api kecil yang berkedip.
        g.cv.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              side < 0 ? rect.left - g.u(.024) : rect.right,
              rect.top + g.u(.018),
              g.u(.024),
              g.u(.048),
            ),
            Radius.circular(g.u(.010)),
          ),
          Paint()..color = _shade(base, .25),
        );
        final flame = .55 + .45 * math.sin(g.idleT * math.pi * 2 + side).abs();
        final flamePath = Path();
        final fx = side < 0
            ? rect.left - g.u(.024)
            : rect.right + g.u(.024);
        _moveTo(flamePath, Offset(fx, rect.top + g.u(.030)));
        _lineTo(flamePath, Offset(fx + side * g.u(.045) * flame, center.dy));
        _lineTo(flamePath, Offset(fx, rect.top + g.u(.060)));
        flamePath.close();
        _fill(g.cv, flamePath, C.orangePop.withValues(alpha: .85));
        break;
      case 4:
      case 6:
      case 7:
        // Neon / es / void: garis cahaya di sisi sepatu.
        _stroke(
          g.cv,
          Path()
            ..moveTo(rect.left + g.u(.020), center.dy)
            ..lineTo(rect.right - g.u(.020), center.dy),
          accent,
          g.u(.012),
        );
        break;
      default:
        // Sneaker: tiga garis laces.
        for (var i = 0; i < 3; i++) {
          final y = rect.top + g.u(.022) + i * g.u(.018);
          _stroke(
            g.cv,
            Path()
              ..moveTo(center.dx - g.u(.032), y)
              ..lineTo(center.dx + g.u(.032), y),
            accent.withValues(alpha: .9),
            g.u(.007),
          );
        }
    }
  }
}

void _paintScarf(_EquipBrush g, CostumeItem item) {
  final base = item.baseColor;
  final accent = item.accentColor;
  final neck = g.anchor(BodyAnchor.neck);
  final band = Rect.fromCenter(
    center: neck + Offset(0, g.u(.030)),
    width: g.u(.285),
    height: g.u(.075),
  );
  g.cv.drawRRect(
    RRect.fromRectAndRadius(band, Radius.circular(g.u(.035))),
    Paint()..color = base,
  );
  g.cv.drawRRect(
    RRect.fromRectAndRadius(band, Radius.circular(g.u(.035))),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = g.u(.009)
      ..color = _shade(base, .5),
  );

  // Pola kecil sesuai varian.
  if (item.variant.isOdd) {
    for (var i = 0; i < 4; i++) {
      g.cv.drawCircle(
        Offset(
          band.left + g.u(.050) + i * g.u(.062),
          band.center.dy,
        ),
        g.u(.009),
        Paint()..color = accent.withValues(alpha: .9),
      );
    }
  } else {
    _stroke(
      g.cv,
      Path()
        ..moveTo(band.left + g.u(.020), band.center.dy)
        ..lineTo(band.right - g.u(.020), band.center.dy),
      accent.withValues(alpha: .8),
      g.u(.008),
    );
  }

  // Simpul + dua ekor yang bergoyang mengikuti animasi.
  final knot = Offset(neck.dx + g.u(.080), neck.dy + g.u(.055));
  g.cv.drawCircle(knot, g.u(.032), Paint()..color = _shade(base, .10));
  for (final side in const [-1.0, 1.0]) {
    final sway = g.breeze * g.u(.012) * side;
    final tail = Path();
    _moveTo(tail, knot + Offset(side * g.u(.012), 0));
    _quadTo(
      tail,
      knot + Offset(side * g.u(.060) + sway, g.u(.070)),
      knot + Offset(side * g.u(.030) + sway, g.u(.150)),
    );
    _lineTo(tail, knot + Offset(side * g.u(.004) + sway, g.u(.145)));
    _quadTo(
      tail,
      knot + Offset(side * g.u(.020), g.u(.065)),
      knot + Offset(side * g.u(-.004), g.u(.005)),
    );
    tail.close();
    _fill(g.cv, tail, side < 0 ? _shade(base, .18) : base);
    _stroke(g.cv, tail, accent.withValues(alpha: .65), g.u(.006));
  }
}

// ============================================================
// F.5 LAPISAN DEPAN — rambut, topi, kacamata, masker, aksesoris
// ============================================================

void _paintEquipmentFront(_EquipBrush g, EquipLoadout loadout) {
  final hair = loadout.slotItem(EquipSlot.rambut);
  if (hair != null) _paintHair(g, hair);

  final headphones = loadout.of(CostumeCategory.aksesoris);
  if (headphones != null && headphones.variant % 6 == 1) {
    _paintHeadphones(g, headphones);
  }

  final hat = loadout.of(CostumeCategory.topi);
  if (hat != null) _paintHat(g, hat);

  final accessory = loadout.of(CostumeCategory.aksesoris);
  if (accessory == null) return;
  switch (accessory.variant % 6) {
    case 0:
      _paintGlasses(g, accessory);
      break;
    case 1:
      break; // headphone sudah digambar di atas
    case 2:
      break; // ransel digambar di lapisan belakang
    case 3:
      _paintWatch(g, accessory);
      break;
    case 4:
      _paintGem(g, accessory);
      break;
    case 5:
      _paintMask(g, accessory);
      break;
    default:
      _paintSparkle(
        g.cv,
        g.anchor(BodyAnchor.chest) + Offset(g.u(.10), -g.u(.02)),
        g.u(.030),
        accessory.accentColor,
      );
  }
}

void _paintHair(_EquipBrush g, CostumeItem item) {
  final head = g.anchor(BodyAnchor.head);
  final r = g.rig.headRadius;
  final p = Path();
  _moveTo(p, head + Offset(-g.u(r * .96), -g.u(r * .10)));
  _quadTo(
    p,
    head + Offset(-g.u(r * .78), -g.u(r * 1.10)),
    head + Offset(g.u(r * .10), -g.u(r * 1.12)),
  );
  _quadTo(
    p,
    head + Offset(g.u(r * .92), -g.u(r * 1.00)),
    head + Offset(g.u(r * .94), -g.u(r * .05)),
  );
  _quadTo(
    p,
    head + Offset(g.u(r * .55), -g.u(r * .62)),
    head + Offset(g.u(r * .10), -g.u(r * .70)),
  );
  _quadTo(
    p,
    head + Offset(-g.u(r * .50), -g.u(r * .55)),
    head + Offset(-g.u(r * .96), -g.u(r * .10)),
  );
  p.close();
  _fill(g.cv, p, item.baseColor);
  _stroke(g.cv, p, _shade(item.baseColor, .45), g.u(.008));
}

void _paintHat(_EquipBrush g, CostumeItem item) {
  final base = item.baseColor;
  final accent = item.accentColor;
  final ink = _shade(base, .55);
  final headTop = g.anchor(BodyAnchor.headTop);
  final r = g.rig.headRadius;

  switch (item.variant % 10) {
    case 0:
      // Topi petualang: kubah + brim lebar.
      _paintDome(
        g,
        center: headTop + Offset(0, g.u(.020)),
        width: g.u(r * 1.90),
        height: g.u(r * .95),
        color: base,
        ink: ink,
      );
      g.cv.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: headTop + Offset(0, g.u(.062)),
            width: g.u(r * 2.40),
            height: g.u(.032),
          ),
          Radius.circular(g.u(.016)),
        ),
        Paint()..color = _shade(base, .12),
      );
      _stroke(
        g.cv,
        Path()
          ..moveTo(
            headTop.dx - g.u(r * .92),
            headTop.dy + g.u(.062),
          )
          ..lineTo(
            headTop.dx + g.u(r * .92),
            headTop.dy + g.u(.062),
          ),
        accent,
        g.u(.010),
      );
      break;

    case 1:
      // Topi koki: kubah mengembang.
      for (var i = 0; i < 3; i++) {
        g.cv.drawCircle(
          headTop + Offset((i - 1) * g.u(r * .56), -g.u(r * .18)),
          g.u(r * .50),
          Paint()..color = _tint(base, .04),
        );
      }
      g.cv.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: headTop + Offset(0, g.u(.080)),
            width: g.u(r * 1.55),
            height: g.u(.070),
          ),
          Radius.circular(g.u(.020)),
        ),
        Paint()..color = _shade(base, .08),
      );
      _stroke(
        g.cv,
        Path()
          ..moveTo(headTop.dx - g.u(r * .75), headTop.dy + g.u(.070))
          ..lineTo(headTop.dx + g.u(r * .75), headTop.dy + g.u(.070)),
        accent,
        g.u(.008),
      );
      break;

    case 2:
      // Helm astronot: kubah + visor.
      _paintDome(
        g,
        center: headTop + Offset(0, g.u(.040)),
        width: g.u(r * 2.15),
        height: g.u(r * 1.35),
        color: base,
        ink: ink,
      );
      g.cv.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: headTop + Offset(0, g.u(.035)),
            width: g.u(r * 1.55),
            height: g.u(.070),
          ),
          Radius.circular(g.u(.030)),
        ),
        Paint()..color = accent.withValues(alpha: .65),
      );
      break;

    case 3:
    case 7:
      // Mahkota emas / mahkota naga.
      final baseY = headTop.dy + g.u(.055);
      final p = Path();
      _moveTo(p, Offset(headTop.dx - g.u(r * .95), baseY));
      for (var i = 0; i < 5; i++) {
        final x0 = headTop.dx - g.u(r * .95) + i * g.u(r * .475);
        _lineTo(p, Offset(x0 + g.u(r * .12), baseY - g.u(.095)));
        _lineTo(p, Offset(x0 + g.u(r * .24), baseY));
      }
      _lineTo(p, Offset(headTop.dx + g.u(r * .95), baseY + g.u(.040)));
      _lineTo(p, Offset(headTop.dx - g.u(r * .95), baseY + g.u(.040)));
      p.close();
      _fill(g.cv, p, base);
      _stroke(g.cv, p, ink, g.u(.008));
      for (var i = 0; i < 2; i++) {
        g.cv.drawCircle(
          headTop + Offset((i * 2 - 1) * g.u(r * .42), g.u(.020)),
          g.u(.014),
          Paint()..color = accent,
        );
      }
      if (item.variant == 7) {
        // Tanduk naga.
        for (final side in const [-1.0, 1.0]) {
          final horn = Path();
          _moveTo(
            horn,
            headTop + Offset(side * g.u(r * .80), g.u(.020)),
          );
          _quadTo(
            horn,
            headTop + Offset(side * g.u(r * 1.25), -g.u(.100)),
            headTop + Offset(side * g.u(r * 1.05), -g.u(.170)),
          );
          _lineTo(
            horn,
            headTop + Offset(side * g.u(r * .86), -g.u(.060)),
          );
          horn.close();
          _fill(g.cv, horn, accent);
        }
      }
      break;

    case 4:
      // Cap: kubah + visor ke samping.
      _paintDome(
        g,
        center: headTop + Offset(0, g.u(.035)),
        width: g.u(r * 1.85),
        height: g.u(r * .95),
        color: base,
        ink: ink,
      );
      g.cv.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: headTop + Offset(g.u(r * .90), g.u(.075)),
            width: g.u(r * 1.10),
            height: g.u(.028),
          ),
          Radius.circular(g.u(.014)),
        ),
        Paint()..color = _shade(base, .18),
      );
      _stroke(
        g.cv,
        Path()
          ..moveTo(headTop.dx - g.u(r * .40), headTop.dy + g.u(.040))
          ..lineTo(headTop.dx + g.u(r * .40), g.u(.040)),
        accent,
        g.u(.008),
      );
      break;

    case 5:
      // Beanie: pita + pompom.
      _paintDome(
        g,
        center: headTop + Offset(0, g.u(.045)),
        width: g.u(r * 1.90),
        height: g.u(r * .90),
        color: base,
        ink: ink,
      );
      g.cv.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: headTop + Offset(0, g.u(.070)),
            width: g.u(r * 1.98),
            height: g.u(.038),
          ),
          Radius.circular(g.u(.017)),
        ),
        Paint()..color = _shade(base, .12),
      );
      g.cv.drawCircle(
        headTop + Offset(0, -g.u(r * .78)),
        g.u(r * .30),
        Paint()..color = accent,
      );
      break;

    case 6:
      // Headset hacker: band + earcup + mikrofon.
      _stroke(
        g.cv,
        Path()
          ..moveTo(headTop.dx - g.u(r * 1.10), headTop.dy + g.u(.130))
          ..quadraticBezierTo(
            headTop.dx,
            headTop.dy - g.u(.230),
            headTop.dx + g.u(r * 1.10),
            headTop.dy + g.u(.130),
          ),
        _shade(base, .30),
        g.u(.034),
      );
      for (final side in const [-1.0, 1.0]) {
        final cup = Rect.fromCenter(
          center:
              headTop + Offset(side * g.u(r * 1.02), g.u(.175)),
          width: g.u(.075),
          height: g.u(r * .58),
        );
        g.cv.drawRRect(
          RRect.fromRectAndRadius(cup, Radius.circular(g.u(.030))),
          Paint()..color = base,
        );
        g.cv.drawRRect(
          RRect.fromRectAndRadius(cup, Radius.circular(g.u(.030))),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = g.u(.008)
            ..color = accent,
        );
      }
      _stroke(
        g.cv,
        Path()
          ..moveTo(headTop.dx + g.u(r * 1.00), headTop.dy + g.u(.260))
          ..quadraticBezierTo(
            headTop.dx + g.u(r * .80),
            headTop.dy + g.u(.400),
            headTop.dx + g.u(r * .50),
            headTop.dy + g.u(.400),
          ),
        _shade(base, .20),
        g.u(.016),
      );
      g.cv.drawCircle(
        headTop + Offset(g.u(r * .48), g.u(.400)),
        g.u(.020),
        Paint()..color = accent,
      );
      break;

    case 8:
      // Visor cyber: pita melengkung di dahi.
      g.cv.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: headTop + Offset(0, g.u(r * .40)),
            width: g.u(r * 2.05),
            height: g.u(.075),
          ),
          Radius.circular(g.u(.030)),
        ),
        Paint()..color = _shade(base, .15),
      );
      g.cv.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: headTop + Offset(0, g.u(r * .40)),
            width: g.u(r * 1.72),
            height: g.u(.044),
          ),
          Radius.circular(g.u(.020)),
        ),
        Paint()..color = accent.withValues(alpha: .85),
      );
      _paintSparkle(
        g.cv,
        headTop + Offset(-g.u(r * .55), g.u(r * .40)),
        g.u(.018),
        Colors.white,
        opacity: .9,
      );
      break;

    default:
      // Topi pesulap: silinder + brim + pita.
      g.cv.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: headTop + Offset(0, -g.u(.020)),
            width: g.u(r * 1.55),
            height: g.u(r * .95),
          ),
          Radius.circular(g.u(.018)),
        ),
        Paint()..color = base,
      );
      g.cv.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: headTop + Offset(0, g.u(.068)),
            width: g.u(r * 2.35),
            height: g.u(.032),
          ),
          Radius.circular(g.u(.016)),
        ),
        Paint()..color = _shade(base, .18),
      );
      g.cv.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: headTop + Offset(0, g.u(.030)),
            width: g.u(r * 1.58),
            height: g.u(.045),
          ),
          Radius.circular(g.u(.010)),
        ),
        Paint()..color = accent,
      );
  }
}

void _paintDome(
  _EquipBrush g, {
  required Offset center,
  required double width,
  required double height,
  required Color color,
  required Color ink,
}) {
  final rect = Rect.fromCenter(center: center, width: width, height: height * 2);
  final p = Path()..addArc(rect, math.pi, math.pi);
  p.close();
  _fill(g.cv, p, color);
  _stroke(g.cv, p, ink, g.u(.009));
}

void _paintGlasses(_EquipBrush g, CostumeItem item) {
  final eye = g.anchor(BodyAnchor.eyes);
  final r = g.u(.044);
  for (final side in const [-1.0, 1.0]) {
    final c = eye + Offset(side * g.u(.079), 0);
    g.cv.drawCircle(c, r, Paint()..color = item.accentColor.withValues(alpha: .22));
    g.cv.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = g.u(.012)
        ..color = item.baseColor,
    );
    // Pantulan lensa.
    _stroke(
      g.cv,
      Path()
        ..moveTo(c.dx - r * .35, c.dy - r * .45)
        ..lineTo(c.dx + r * .10, c.dy - r * .75),
      Colors.white.withValues(alpha: .7),
      g.u(.008),
    );
  }
  _stroke(
    g.cv,
    Path()
      ..moveTo(eye.dx - g.u(.035), eye.dy)
      ..lineTo(eye.dx + g.u(.035), eye.dy),
    item.baseColor,
    g.u(.012),
  );
  // Tangkai kacamata ke arah telinga.
  for (final side in const [-1.0, 1.0]) {
    _stroke(
      g.cv,
      Path()
        ..moveTo(eye.dx + side * g.u(.120), eye.dy)
        ..lineTo(eye.dx + side * g.u(.160), eye.dy + g.u(.012)),
      item.baseColor,
      g.u(.010),
    );
  }
}

void _paintHeadphones(_EquipBrush g, CostumeItem item) {
  final head = g.anchor(BodyAnchor.head);
  final r = g.rig.headRadius;
  _stroke(
    g.cv,
    Path()
      ..moveTo(head.dx - g.u(r * .95), head.dy)
      ..quadraticBezierTo(head.dx, head.dy - g.u(r * 1.35), head.dx + g.u(r * .95), head.dy),
    _shade(item.baseColor, .25),
    g.u(.030),
  );
  for (final side in const [-1.0, 1.0]) {
    final cup = Rect.fromCenter(
      center: head + Offset(side * g.u(r * .95), g.u(.080)),
      width: g.u(.080),
      height: g.u(r * .62),
    );
    g.cv.drawRRect(
      RRect.fromRectAndRadius(cup, Radius.circular(g.u(.030))),
      Paint()..color = item.baseColor,
    );
    g.cv.drawCircle(
      cup.center,
      g.u(.020),
      Paint()..color = item.accentColor,
    );
  }
}

void _paintWatch(_EquipBrush g, CostumeItem item) {
  final wrist = g.anchor(BodyAnchor.leftHand) + Offset(g.u(.020), -g.u(.030));
  g.cv.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(center: wrist, width: g.u(.075), height: g.u(.048)),
      Radius.circular(g.u(.020)),
    ),
    Paint()..color = item.baseColor,
  );
  g.cv.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(center: wrist, width: g.u(.075), height: g.u(.048)),
      Radius.circular(g.u(.020)),
    ),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = g.u(.008)
      ..color = item.accentColor,
  );
  g.cv.drawRect(
    Rect.fromCenter(center: wrist, width: g.u(.045), height: g.u(.026)),
    Paint()..color = item.accentColor.withValues(alpha: .85),
  );
}

void _paintGem(_EquipBrush g, CostumeItem item) {
  final c = g.anchor(BodyAnchor.chest) + Offset(0, g.u(.010));
  final r = g.u(.055);
  // Aura.
  g.cv.drawCircle(
    c,
    r * 1.45,
    Paint()
      ..color = item.accentColor.withValues(alpha: .20)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, g.u(.020)),
  );
  final p = Path();
  _moveTo(p, c + Offset(0, -r));
  _lineTo(p, c + Offset(r * .62, -r * .20));
  _lineTo(p, c + Offset(r * .38, r));
  _lineTo(p, c + Offset(-r * .38, r));
  _lineTo(p, c + Offset(-r * .62, -r * .20));
  p.close();
  _fill(g.cv, p, item.baseColor);
  _stroke(g.cv, p, item.accentColor, g.u(.010));
  _stroke(
    g.cv,
    Path()
      ..moveTo(c.dx, c.dy - r * .80)
      ..lineTo(c.dx, c.dy + r * .55),
    Colors.white.withValues(alpha: .55),
    g.u(.008),
  );
}

void _paintMask(_EquipBrush g, CostumeItem item) {
  final head = g.anchor(BodyAnchor.head);
  final rect = Rect.fromCenter(
    center: head + Offset(0, g.u(.125)),
    width: g.u(.240),
    height: g.u(.090),
  );
  g.cv.drawRRect(
    RRect.fromRectAndRadius(rect, Radius.circular(g.u(.035))),
    Paint()..color = item.baseColor,
  );
  _stroke(
    g.cv,
    Path()
      ..moveTo(rect.left + g.u(.020), rect.center.dy)
      ..lineTo(rect.right - g.u(.020), rect.center.dy),
    item.accentColor,
    g.u(.008),
  );
  for (final side in const [-1.0, 1.0]) {
    _stroke(
      g.cv,
      Path()
        ..moveTo(rect.center.dx + side * g.u(.115), rect.center.dy)
        ..lineTo(rect.center.dx + side * g.u(.160), rect.center.dy - g.u(.020)),
      item.accentColor.withValues(alpha: .7),
      g.u(.008),
    );
  }
}
