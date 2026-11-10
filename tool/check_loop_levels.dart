// ignore_for_file: avoid_print
// Pemeriksa cepat level 8-14 (bab 2: Perulangan).
// Meniru mesin game lengkap: gerak, belok, tebang, cukur, pasang papan,
// dan balok ulangi_blok(2)/(3)/(4) dengan semantik yang sama persis
// (balok isi loop dilewati di alur utama, balok di antara dua loop
// milik loop kedua).
//
// Pemeriksaan per level:
//  1. Solusi rencana menang dalam kapasitas & par (3 bintang).
//  2. Program pengecoh yang diharapkan gagal memang gagal.
//  3. Pencarian menyeluruh: TIDAK ADA program lebih pendek dari par
//     yang menang (DFS dengan pemangkasan prefiks gagal).
// Jalankan: dart run tool/check_loop_levels.dart
const kDr = [-1, 0, 1, 0]; // 0=atas 1=kanan 2=bawah 3=kiri
const kDc = [0, 1, 0, -1];

class LoopLevel {
  final String name;
  final int n, sr, sc, sd, gr, gc, capacity, par;
  final List<List<int>> rocks, sheep, trees, walls;
  final List<String> palette;
  const LoopLevel(
    this.name,
    this.n,
    this.sr,
    this.sc,
    this.sd,
    this.gr,
    this.gc,
    this.capacity,
    this.par,
    this.rocks,
    this.sheep,
    this.trees,
    this.walls,
    this.palette,
  );

  bool rockAt(int r, int c) => rocks.any((x) => x[0] == r && x[1] == c);
  int sheepIndexAt(int r, int c) =>
      sheep.indexWhere((x) => x[0] == r && x[1] == c);
  int treeIndexAt(int r, int c) =>
      trees.indexWhere((x) => x[0] == r && x[1] == c);
  int wallIndexAt(int r, int c) =>
      walls.indexWhere((x) => x[0] == r && x[1] == c);
  bool get hasBuild => walls.isNotEmpty;
  bool get hasSheep => sheep.isNotEmpty;
  bool get hasTree => trees.isNotEmpty;
}

// ── Data level 8-14 (harus sama dengan kLevels di lib/main.dart) ──

const level8 = LoopLevel(
  'Mantra Perulangan', 4, 0, 1, 2, 3, 1, 2, 2,
  [], [], [], [],
  ['maju', 'ulang2', 'ulang3', 'ulang4'],
);

const level9 = LoopLevel(
  'Keliling Tebing', 5, 4, 0, 1, 0, 0, 8, 6,
  [
    [1, 0], [1, 1], [1, 2], [1, 3],
    [2, 0], [2, 1], [2, 2], [2, 3],
    [3, 0], [3, 1], [3, 2], [3, 3],
  ],
  [], [], [],
  ['maju', 'kiri', 'ulang3', 'ulang4'],
);

const level10 = LoopLevel(
  'Tebang Beruntun', 5, 0, 1, 2, 4, 1, 5, 3,
  [
    [1, 0], [2, 0], [3, 0], [4, 0],
    [1, 2], [2, 2], [3, 2], [4, 2],
  ],
  [],
  [
    [1, 1], [2, 1], [3, 1], [4, 1],
  ],
  [],
  ['maju', 'destroy', 'ulang3', 'ulang4'],
);

const level11 = LoopLevel(
  'Domba Berkelok', 4, 0, 0, 2, 0, 1, 6, 4,
  [],
  [
    [1, 0], [1, 1], [0, 1],
  ],
  [], [],
  ['maju', 'kanan', 'kiri', 'shear', 'ulang3'],
);

const level12 = LoopLevel(
  'Tangga Zigzag', 5, 4, 0, 0, 0, 4, 8, 7,
  [
    [0, 0], [0, 1], [1, 0], [1, 1], [1, 3],
    [2, 3], [3, 3],
    [4, 1], [4, 2], [4, 3], [4, 4],
  ],
  [], [], [],
  ['maju', 'kanan', 'kiri', 'ulang2', 'ulang3', 'ulang4'],
);

const level13 = LoopLevel(
  'Dinding Berulang', 6, 0, 0, 2, 3, 1, 9, 7,
  [], [], [],
  [
    [1, 0], [2, 0], [3, 0], [4, 0],
    [4, 1], [3, 1],
  ],
  ['place', 'placeBatu', 'maju', 'kiri', 'ulang2', 'ulang4'],
);

const level14 = LoopLevel(
  'Puncak Perulangan', 6, 0, 0, 2, 4, 1, 12, 10,
  [
    [2, 1], [3, 1], [4, 2], [5, 2],
  ],
  [
    [1, 0], [2, 0],
  ],
  [
    [3, 0], [4, 0],
  ],
  [
    [5, 0], [5, 1], [4, 1],
  ],
  [
    'maju', 'kiri', 'shear', 'destroy',
    'place', 'placeBatu', 'ulang2', 'ulang3',
  ],
);

// ── Mesin tiruan (semantik sama dengan ChallengeScreen) ──────────

bool isRepeat(String id) =>
    id == 'ulang' || id == 'ulang2' || id == 'ulang3' || id == 'ulang4';

int repeatTimes(String id) =>
    id == 'ulang' || id == 'ulang2' ? 2 : (id == 'ulang3' ? 3 : 4);

int repeatOwner(List<String> prog, int i) {
  for (var j = i + 1; j < prog.length; j++) {
    if (!isRepeat(prog[j])) continue;
    return prog[j] == 'ulang' ? -1 : j;
  }
  return -1;
}

int groupStart(List<String> prog, int at) {
  for (var i = at - 1; i >= 0; i--) {
    if (isRepeat(prog[i])) return i + 1;
  }
  return 0;
}

class Sim {
  final LoopLevel lv;
  int r, c, d;
  final Set<int> chopped = {};
  final Set<int> shorn = {};
  final Set<String> placed = {};
  Sim(this.lv)
      : r = lv.sr,
        c = lv.sc,
        d = lv.sd;

  Sim clone() {
    final s = Sim(lv)
      ..r = r
      ..c = c
      ..d = d;
    s.chopped.addAll(chopped);
    s.shorn.addAll(shorn);
    s.placed.addAll(placed);
    return s;
  }

  void restoreFrom(Sim o) {
    r = o.r;
    c = o.c;
    d = o.d;
    chopped
      ..clear()
      ..addAll(o.chopped);
    shorn
      ..clear()
      ..addAll(o.shorn);
    placed
      ..clear()
      ..addAll(o.placed);
  }

  bool inside(int rr, int cc) => rr >= 0 && rr < lv.n && cc >= 0 && cc < lv.n;

  bool beside(int rr, int cc) =>
      (rr == r - 1 && cc == c) ||
      (rr == r + 1 && cc == c) ||
      (rr == r && cc == c - 1) ||
      (rr == r && cc == c + 1);

  /// Eksekusi satu balok biasa; false kalau program mengerem.
  bool exec(String id, {void Function(String)? log}) {
    switch (id) {
      case 'maju':
        final nr = r + kDr[d], nc = c + kDc[d];
        if (!inside(nr, nc)) {
          log?.call('GAGAL maju ke luar papan ($nr,$nc)');
          return false;
        }
        final ti = lv.treeIndexAt(nr, nc);
        final si = lv.sheepIndexAt(nr, nc);
        if (lv.rockAt(nr, nc) ||
            (ti >= 0 && !chopped.contains(ti)) ||
            (si >= 0 && !shorn.contains(si))) {
          log?.call('GAGAL maju ke ($nr,$nc) terhalang');
          return false;
        }
        r = nr;
        c = nc;
        return true;
      case 'kanan':
        d = (d + 1) % 4;
        return true;
      case 'kiri':
        d = (d + 3) % 4;
        return true;
      case 'destroy':
        if (!lv.hasTree) return false;
        if (chopped.length >= lv.trees.length) return true; // no-op
        for (var i = 0; i < lv.trees.length; i++) {
          if (chopped.contains(i)) continue;
          if (beside(lv.trees[i][0], lv.trees[i][1])) {
            chopped.add(i);
            return true;
          }
        }
        log?.call('GAGAL destroy tanpa pohon di samping');
        return false;
      case 'shear':
        if (!lv.hasSheep) return false;
        if (shorn.length >= lv.sheep.length) return true; // no-op
        for (var i = 0; i < lv.sheep.length; i++) {
          if (shorn.contains(i)) continue;
          if (beside(lv.sheep[i][0], lv.sheep[i][1])) {
            shorn.add(i);
            return true;
          }
        }
        log?.call('GAGAL shear tanpa domba di samping');
        return false;
      case 'place':
      case 'placeBatu':
        if (!lv.hasBuild) return false;
        final fr = r + kDr[d], fc = c + kDc[d];
        if (!inside(fr, fc)) {
          log?.call('GAGAL place di luar papan');
          return false;
        }
        if (lv.wallIndexAt(fr, fc) < 0) {
          log?.call('GAGAL place di ($fr,$fc): bukan area bangunan');
          return false;
        }
        if (lv.rockAt(fr, fc) ||
            lv.treeIndexAt(fr, fc) >= 0 ||
            lv.sheepIndexAt(fr, fc) >= 0) {
          log?.call('GAGAL place di ($fr,$fc): terisi objek lain');
          return false;
        }
        placed.add('$fr,$fc');
        return true;
      case 'tunggu':
        return true;
      default:
        log?.call('GAGAL balok tak dikenal: $id');
        return false;
    }
  }

  /// Kondisi menang: prioritas sama dengan _finish di game.
  bool get win {
    if (lv.hasBuild) {
      return lv.walls.every((w) => placed.contains('${w[0]},${w[1]}'));
    }
    if (lv.hasSheep) return shorn.length >= lv.sheep.length;
    if (lv.hasTree) return chopped.length >= lv.trees.length;
    return r == lv.gr && c == lv.gc;
  }
}

/// Menjalankan program lengkap pada level: true kalau menang.
bool runProgram(
  LoopLevel lv,
  List<String> prog, {
  void Function(String)? log,
}) {
  final sim = Sim(lv);
  for (var i = 0; i < prog.length; i++) {
    final id = prog[i];
    if (isRepeat(id)) {
      if (i == 0) {
        log?.call('GAGAL repeat jadi balok pertama');
        return false;
      }
      if (id == 'ulang') {
        if (!sim.exec(prog[i - 1], log: log)) return false;
        if (!sim.exec(prog[i - 1], log: log)) return false;
        continue;
      }
      final start = groupStart(prog, i);
      if (start >= i) {
        log?.call('GAGAL $id tanpa balok di atasnya');
        return false;
      }
      log?.call(
          '   ${repeatTimes(id)}x balok ${start + 1}-$i (${prog.sublist(start, i).join(', ')})');
      for (var k = 0; k < repeatTimes(id); k++) {
        for (var j = start; j < i; j++) {
          if (!sim.exec(prog[j], log: log)) return false;
        }
      }
      continue;
    }
    if (repeatOwner(prog, i) >= 0) continue; // isi loop
    if (!sim.exec(id, log: log)) return false;
  }
  return sim.win;
}

bool fail = false;

void check(
  String label,
  LoopLevel lv,
  List<String> prog, {
  bool expect = true,
  bool expect3Stars = true,
}) {
  final ok = runProgram(lv, prog, log: (l) => print('      $l'));
  final fits = prog.length <= lv.capacity;
  final stars = prog.length <= lv.par;
  final good = ok == expect && (!expect || (fits && (!expect3Stars || stars)));
  print(
    '$label: ${ok ? "MENANG" : "GAGAL"} · kapasitas ${fits ? "OK" : "LEWAT"}'
    ' · 3 bintang ${stars ? "OK" : "TIDAK"} · ${prog.length} balok',
  );
  if (!good) fail = true;
}

/// Pencarian menyeluruh program 1..par-1 balok: tidak boleh ada yang
/// menang. DFS menjalankan tiap prefiks sebagai program lengkap;
/// kalau prefiks mengerem, semua perpanjangannya juga mengerem
/// (eksekusi pertama tiap balok selalu di keadaan yang sama), jadi
/// cabangnya dipangkas.
int _nodes = 0;

bool noShorterWin(LoopLevel lv) {
  final bound = lv.par - 1;
  final prog = <String>[];
  // Keadaan program saat ini (prefiks sebagai program lengkap).
  final sim = Sim(lv);
  // Snapshot keadaan tepat setelah balok repeat terakhir dieksekusi,
  // untuk memutar ulang badan loop saat repeat baru ditambahkan.
  final afterRepeat = <Sim>[];
  final repeatAt = <int>[];

  bool dfs() {
    _nodes++;
    if (prog.isNotEmpty && sim.win) {
      print(
          '      DITEMUKAN solusi ${prog.length} balok: ${prog.join(', ')}');
      return false; // ada solusi lebih pendek dari par
    }
    if (prog.length >= bound) return true;
    for (final id in lv.palette) {
      if (isRepeat(id)) {
        if (id == 'ulang' || prog.isEmpty) continue; // pasti gagal
        final at = prog.length;
        final start = groupStart(prog, at);
        if (start >= at) continue; // tanpa badan: pasti gagal
        // Keadaan awal badan loop: tepat setelah repeat sebelumnya.
        final base = afterRepeat.isEmpty ? Sim(lv) : afterRepeat.last;
        final t = base.clone();
        var ok = true;
        for (var k = 0; k < repeatTimes(id) && ok; k++) {
          for (var j = start; j < at && ok; j++) {
            if (!t.exec(prog[j])) ok = false;
          }
        }
        if (!ok) continue; // badan loop mengerem: prune

        final savedStandalone = sim.clone();
        sim.restoreFrom(t);
        prog.add(id);
        afterRepeat.add(t.clone());
        repeatAt.add(at);
        if (!dfs()) return false;
        prog.removeLast();
        afterRepeat.removeLast();
        repeatAt.removeLast();
        sim.restoreFrom(savedStandalone);
      } else {
        final saved = sim.clone();
        if (sim.exec(id)) {
          prog.add(id);
          if (!dfs()) return false;
          prog.removeLast();
        }
        sim.restoreFrom(saved);
      }
    }
    return true;
  }

  _nodes = 0;
  final ok = dfs();
  print('   (penelusuran $_nodes prefiks)');
  return ok;
}

void verifyLevel(String label, LoopLevel lv, List<String> solution) {
  print('\n== $label: ${lv.name} (par ${lv.par}, kapasitas ${lv.capacity}) ==');
  check(label, lv, solution);
  final ok = noShorterWin(lv);
  print(
    ok
        ? '   OK: tidak ada solusi < ${lv.par} balok (par terbukti minimal)'
        : '   MASALAH: ada solusi lebih pendek dari par!',
  );
  if (!ok) fail = true;
}

void main() {
  verifyLevel('L8', level8, ['maju', 'ulang3']);

  verifyLevel('L9', level9, [
    'maju', 'maju', 'maju', 'maju', 'kiri', 'ulang3',
  ]);
  print('L9- ulangi_blok(4): putaran ekstra menabrak tebing');
  check('L9a', level9, ['maju', 'maju', 'maju', 'maju', 'kiri', 'ulang4'],
      expect: false);

  verifyLevel('L10', level10, ['destroy', 'maju', 'ulang4']);
  print('L10- tebang tanpa maju: destroy kedua gagal');
  check('L10a', level10, ['destroy', 'ulang4'], expect: false);
  print('L10- maju dulu: menabrak pohon');
  check('L10b', level10, ['maju', 'destroy', 'ulang4'], expect: false);
  print('L10- ulangi_blok(3): hanya 3 dari 4 pohon');
  check('L10c', level10, ['destroy', 'maju', 'ulang3'], expect: false);

  verifyLevel('L11', level11, ['shear', 'maju', 'kiri', 'ulang3']);
  print('L11- dua shear manual: wool hanya 2/3');
  check('L11a', level11, ['shear', 'shear'], expect: false);

  verifyLevel('L12', level12, [
    'maju', 'maju', 'kanan', 'maju', 'maju', 'kiri', 'ulang2',
  ]);
  print('L12- ulangi_blok(3): kelewat puncak, jatuh dari papan');
  check('L12a', level12,
      ['maju', 'maju', 'kanan', 'maju', 'maju', 'kiri', 'ulang3'],
      expect: false);

  verifyLevel('L13', level13, [
    'place', 'maju', 'ulang4', 'kiri', 'place', 'maju', 'ulang2',
  ]);
  print('L13- versi tanpa loop kedua (9 balok): menang, tapi 2 bintang');
  check('L13a', level13, [
    'place', 'maju', 'ulang4', 'kiri', 'place', 'maju', 'kiri', 'place',
    'maju',
  ], expect3Stars: false);
  print('L13- ulangi_blok(3): hanya 3 dari 6 papan');
  check('L13b', level13, ['place', 'maju', 'ulang3'], expect: false);

  verifyLevel('L14', level14, [
    'shear', 'maju', 'ulang2',
    'destroy', 'maju', 'ulang2',
    'place', 'maju', 'kiri', 'ulang3',
  ]);
  print('L14- ulangi_blok(4) di loop ketiga: kelewat rumah');
  check('L14a', level14, [
    'shear', 'maju', 'ulang2',
    'destroy', 'maju', 'ulang2',
    'place', 'maju', 'kiri', 'ulang4',
  ], expect: false);
  print('L14- jalan timur menembus batu: harus gagal (anti-cheese)');
  check('L14b', level14, [
    'kiri', 'maju', 'kanan', 'maju', 'ulang2', 'shear', 'kanan', 'maju',
    'destroy', 'kiri', 'maju', 'destroy',
  ], expect: false);

  print(fail
      ? '\nAda masalah — periksa level di atas.'
      : '\nSemua level 8-14 beres: solusi valid dan par terbukti minimal.');
}
