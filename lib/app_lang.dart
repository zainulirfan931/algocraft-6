import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pengelola bahasa tampilan aplikasi (Indonesia / English).
///
/// - Pilihan bahasa disimpan di SharedPreferences (`lang_en`).
/// - [changes] berdenyut setiap kali bahasa berubah supaya seluruh teks
///   (lewat [AppText]) ikut diperbarui tanpa restart.
class AppLang {
  AppLang._();
  static final AppLang instance = AppLang._();

  static const _prefKey = 'lang_en';

  final ValueNotifier<int> changes = ValueNotifier<int>(0);

  bool isEnglish = false;

  /// Cache hasil terjemahan. Teks UI sering dibangun ulang (animasi,
  /// rebuild progres), sedangkan kamus dan pola regex cukup dihitung sekali.
  final Map<String, String> _cache = {};

  Future<void> init() async {
    try {
      final p = await SharedPreferences.getInstance();
      isEnglish = p.getBool(_prefKey) ?? false;
      _cache.clear();
      changes.value++;
    } catch (_) {
      // Preferensi tidak tersedia — pakai bahasa Indonesia.
    }
  }

  Future<void> setEnglish(bool value) async {
    if (isEnglish == value) return;
    isEnglish = value;
    _cache.clear();
    changes.value++;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool(_prefKey, value);
    } catch (_) {
      // Gagal menyimpan — pilihan tetap berlaku selama sesi ini.
    }
  }

  /// Terjemahkan teks Indonesia ke Inggris. Saat mode Indonesia, teks
  /// dikembalikan apa adanya.
  String translate(String input) {
    if (!isEnglish || input.isEmpty) return input;

    final cached = _cache[input];
    if (cached != null) return cached;

    final exact = _en[input];
    if (exact != null) return _cache[input] = exact;

    // Label yang di-uppercase di kode (mis. kategori.toUpperCase()).
    final lower = _enLower[input.toLowerCase()];
    if (lower != null) {
      final allCaps =
          input == input.toUpperCase() && input != input.toLowerCase();
      return _cache[input] = allCaps ? lower.toUpperCase() : lower;
    }

    final dynamic = _translateDynamic(input);
    if (dynamic != null) return _cache[input] = dynamic;

    // Teks yang tersusun dari beberapa potongan (string multi-baris):
    // terjemahkan potongan terpanjang lebih dulu.
    var out = input;
    for (final phrase in _phrases) {
      if (out.contains(phrase.key)) {
        out = out.replaceAll(phrase.key, phrase.value);
      }
    }
    return _cache[input] = out;
  }

  /// Pola untuk teks yang mengandung angka/nama dinamis.
  String? _translateDynamic(String s) {
    RegExpMatch? m;

    m = RegExp(r'^Level (\d+): (.+)$').firstMatch(s);
    if (m != null) return 'Level ${m[1]}: ${translate(m[2]!)}';

    m = RegExp(r'^Lv (\d+): (.+)$').firstMatch(s);
    if (m != null) return 'Lv ${m[1]}: ${translate(m[2]!)}';

    m = RegExp(r'^(\d+)\. (.+)$').firstMatch(s);
    if (m != null) {
      final title = translate(m[2]!);
      if (title != m[2]) return '${m[1]}. $title';
    }

    m = RegExp(r'^Target: (\d+) bintang$').firstMatch(s);
    if (m != null) return 'Target: ${m[1]} stars';

    m = RegExp(r'^(\d+) Bintang$').firstMatch(s);
    if (m != null) return '${m[1]} Stars';

    m = RegExp(r'^Selesaikan Level (\d+) dulu!$').firstMatch(s);
    if (m != null) return 'Finish Level ${m[1]} first!';

    m = RegExp(r'^Balok ini belum dibuka di level (\d+)$').firstMatch(s);
    if (m != null) return 'This block is not unlocked at level ${m[1]}';

    m = RegExp(r'^Bangun (\d+) Papan Dinding$').firstMatch(s);
    if (m != null) return 'Build ${m[1]} Wall Planks';

    m = RegExp(r'^Cukur (\d+) Domba$').firstMatch(s);
    if (m != null) return 'Shear ${m[1]} Sheep';

    m = RegExp(r'^Tebang (\d+) Pohon$').firstMatch(s);
    if (m != null) return 'Chop ${m[1]} Trees';

    m = RegExp(r'^(\d+) / (\d+) balok$').firstMatch(s);
    if (m != null) return '${m[1]} / ${m[2]} blocks';

    m = RegExp(r'^Area Kode \((\d+) Blok\)$').firstMatch(s);
    if (m != null) return 'Code Area (${m[1]} Blocks)';

    m = RegExp(r'^Kapasitas level ini hanya (\d+) (?:balok|blok)$')
        .firstMatch(s);
    if (m != null) return 'This level only holds ${m[1]} blocks';

    m = RegExp(r'^Papan: (\d+)/(\d+)$').firstMatch(s);
    if (m != null) return 'Planks: ${m[1]}/${m[2]}';

    m = RegExp(r'^Kayu (\d+)/(\d+)$').firstMatch(s);
    if (m != null) return 'Wood ${m[1]}/${m[2]}';

    m = RegExp(r'^Papan (\d+)/(\d+)$').firstMatch(s);
    if (m != null) return 'Planks ${m[1]}/${m[2]}';

    m = RegExp(r'^Mengulang (\d+)x: balok (\d+)-(\d+)$').firstMatch(s);
    if (m != null) return 'Repeating ${m[1]}x: blocks ${m[2]}-${m[3]}';

    m = RegExp(r'^Mengulang (\d+)x: (.+)$').firstMatch(s);
    if (m != null) return 'Repeating ${m[1]}x: ${translate(m[2]!)}';

    m = RegExp(r'^Balok (\d+)/(\d+) selesai\. Tekan Langkah lagi\.$')
        .firstMatch(s);
    if (m != null) return 'Block ${m[1]}/${m[2]} done. Press Step again.';

    m = RegExp(r'^Misi berhasil! Kamu raih (\d+) bintang\.$').firstMatch(s);
    if (m != null) return 'Mission complete! You earned ${m[1]} stars.';

    m = RegExp(r'^\+(\d+) koin$').firstMatch(s);
    if (m != null) return '+${m[1]} coins';

    m = RegExp(r'^\+(\d+) Diamond$').firstMatch(s);
    if (m != null) return '+${m[1]} Diamonds';

    m = RegExp(r'^Bonus \+(\d+) Diamond$').firstMatch(s);
    if (m != null) return 'Bonus +${m[1]} Diamonds';

    m = RegExp(r'^BAB (\d+) SELESAI!$').firstMatch(s);
    if (m != null) return 'CHAPTER ${m[1]} COMPLETE!';

    m = RegExp(r'^Dunia (\d+)$').firstMatch(s);
    if (m != null) return 'World ${m[1]}';

    m = RegExp(r'^BAB (\d+)$').firstMatch(s);
    if (m != null) return 'CHAPTER ${m[1]}';

    m = RegExp(r'^(\d+)% Selesai$').firstMatch(s);
    if (m != null) return '${m[1]}% Complete';

    m = RegExp(r'^Gagal! (.+) - tidak ada petak di depan bot$').firstMatch(s);
    if (m != null) return 'Failed! ${m[1]} - no tile in front of the bot';

    m = RegExp(r'^Gagal! (.+) harus di petak area bangunan \(garis oranye\)$')
        .firstMatch(s);
    if (m != null) {
      return 'Failed! ${m[1]} must be on a building area tile (orange line)';
    }

    m = RegExp(r'^putaran: (\d+)°$').firstMatch(s);
    if (m != null) return 'turn: ${m[1]}°';

    m = RegExp(r'^Kode selesai, kayu baru (\d+)/(\d+)\.$').firstMatch(s);
    if (m != null) return 'Code finished, wood is only ${m[1]}/${m[2]}.';

    m = RegExp(r'^Kode selesai, papan baru (\d+)/(\d+)\.$').firstMatch(s);
    if (m != null) return 'Code finished, planks are only ${m[1]}/${m[2]}.';

    m = RegExp(r'^Kode selesai, wool baru (\d+)/(\d+)\.$').firstMatch(s);
    if (m != null) return 'Code finished, wool is only ${m[1]}/${m[2]}.';

    m = RegExp(r'^(\d+) langkah$').firstMatch(s);
    if (m != null) return '${m[1]} steps';

    m = RegExp(r'^(.+) · Kayu (\d+)/(\d+) terkumpul!$').firstMatch(s);
    if (m != null) return '${m[1]} · Wood ${m[2]}/${m[3]} collected!';

    m = RegExp(r'^(.+) · Wool (\d+)/(\d+) terkumpul!$').firstMatch(s);
    if (m != null) return '${m[1]} · Wool ${m[2]}/${m[3]} collected!';

    m = RegExp(r'^(.+) · Papan (\d+)/(\d+) terpasang!$').firstMatch(s);
    if (m != null) return '${m[1]} · Planks ${m[2]}/${m[3]} installed!';

    return null;
  }
}

/// Peta terjemahan Indonesia → Inggris untuk seluruh teks aplikasi.
const Map<String, String> _en = {
  // ── Navigasi & beranda ─────────────────────────────────────
  'Beranda': 'Home',
  'Peta': 'Map',
  'Toko': 'Shop',
  'KODI - Sobat Robot': 'KODI - Robot Buddy',
  'Halo Sobat Kode! 🚀': 'Hello, Code Buddy! 🚀',
  'Pulau logika menunggumu. Siap melanjutkan petualangan algoritma hari ini?': 'The logic island awaits. Ready to continue your algorithm adventure today?',
  'MISI AKTIF': 'ACTIVE MISSION',
  '85% Selesai': '85% Complete',
  'LANJUTKAN MISI SEKARANG': 'CONTINUE MISSION NOW',
  'Progres Belajar': 'Learning Progress',
  'Tuntas': 'Completed',
  'KOMUNITAS ALGO': 'ALGO COMMUNITY',
  '8.420 Sobat Kode telah menyelesaikan petualangan algoritma bersama!':
      '8,420 Code Buddies have completed the algorithm adventure together!',
  'Musik & Suara': 'Music & Sound',
  'BAB 1': 'CHAPTER 1',
  'BAB 2': 'CHAPTER 2',
  'Gerak & Arah': 'Movement & Direction',
  'Logika blok maju, belok, & langkah': 'Logic of forward, turn, & step blocks',
  'Perulangan (Loop)': 'Loops',
  'Otomatisasi blok kode berulang': 'Automate repeating code blocks',
  'Terkunci': 'Locked',
  'Selesai': 'Done',
  'Selesaikan Bab 1 dulu untuk membuka bab ini!':
      'Finish Chapter 1 first to unlock this chapter!',
  'AYO MULAI': "LET'S START",

  // ── Pengaturan ─────────────────────────────────────────────
  'Pengaturan': 'Settings',
  'Bahasa': 'Language',
  'Indonesia': 'Indonesia',
  'English': 'English',
  'Suara': 'Sound',
  'Musik': 'Music',
  'Efek Suara': 'Sound Effects',
  'Volume Musik': 'Music Volume',
  'Volume Efek': 'Sound Effects Volume',
  'Tentang': 'About',
  'Versi': 'Version',
  'Tutup': 'Close',
  'Belajar algoritma sambil bermain': 'Learn algorithms while playing',
  'Pengaturan disimpan otomatis': 'Settings are saved automatically',

  // ── Level: judul, lokasi, kesulitan ────────────────────────
  'Menuju Kambing': 'To the Goat',
  'Pertanyaan Berurutan': 'Sequential Commands',
  'Tebang Pohon': 'Chop Tree',
  'Tebang Kayu': 'Chop Wood',
  'Mencukur Domba': 'Shear the Sheep',
  'Cukur Domba': 'Shear Sheep',
  'Bangun Rumah': 'Build a House',
  'Dinding Pertama': 'The First Wall',
  'Dinding Rumah': 'House Wall',
  'Sisa Rumah': 'The Rest of the House',
  'Mantra Perulangan': 'Loop Mantra',
  'Mantra Loop': 'Loop Spell',
  'Keliling Tebing': 'Around the Cliff',
  'Tebang Beruntun': 'Chop in a Row',
  'Domba Berkelok': 'Winding Sheep',
  'Cukur Berkelok': 'Winding Shearing',
  'Tangga Zigzag': 'Zigzag Stairs',
  'Dinding Berulang': 'Repeating Walls',
  'Puncak Perulangan': 'The Loop Summit',
  'Puncak Loop': 'Loop Summit',
  'Padang Rumput': 'Meadow',
  'Jalan Setapak': 'Footpath',
  'Hutan Cemara': 'Pine Forest',
  'Kandang Domba': 'Sheep Pen',
  'Bukit Batu': 'Rocky Hill',
  'Lahan Kosong': 'Empty Lot',
  'Lahan Bangun': 'Building Site',
  'TINGKAT MUDAH': 'EASY LEVEL',
  'TINGKAT SEDANG': 'MEDIUM LEVEL',
  'TINGKAT SULIT': 'HARD LEVEL',
  'TINGKAT': 'LEVEL',
  'KAPASITAS': 'CAPACITY',
  'TARGET': 'TARGET',
  'MISI': 'MISSION',

  // ── Level 1 ────────────────────────────────────────────────
  'Pasang 2 balok gerak_maju() agar bot sampai ke kambing di padang rumput!':
      'Place 2 gerak_maju() blocks so the bot reaches the goat in the meadow!',
  'Bantu bot melangkah maju mendekati kambing di padang rumput! ':
      'Help the bot step forward toward the goat in the meadow! ',
  'Pasang 2 balok gerak_maju agar sampai ke sasaran.':
      'Place 2 gerak_maju blocks to reach the target.',
  'Kambing berada tepat 2 petak di depanmu. Jalankan kode untuk melihat ':
      'The goat is exactly 2 tiles ahead. Run the code to see ',
  'robot mendekati kambing, lalu raih 3 bintang!':
      'the robot approach the goat, then earn 3 stars!',
  'Blok disusun dari atas ke bawah. Bot berjalan mengikuti urutan itu.':
      'Blocks are arranged top to bottom. The bot follows that order.',
  'Kapasitas level ini hanya 2 balok — sudah cukup untuk sampai.':
      'This level only holds 2 blocks — enough to reach the goal.',
  'Kalau salah, tekan Atur Ulang lalu coba lagi.':
      'If you make a mistake, press Reset and try again.',

  // ── Level 2 ────────────────────────────────────────────────
  'Susun beberapa perintah berurutan agar bot mengelilingi batu dan sampai ke kambing!': 'Arrange several commands in order so the bot goes around the rock and reaches the goat!',
  'Batu besar menutup jalan lurus. Belok kiri, naik 1 petak, lalu jalan ':
      'A big rock blocks the straight path. Turn left, move up 1 tile, then ',
  'memutar ke kanan dan turun lagi untuk sampai ke kambing.':
      'turn right and go down again to reach the goat.',
  'Saat menghadap kanan, "belok_kiri()" membuat bot menghadap atas. ':
      'When facing right, "belok_kiri()" makes the bot face up. ',
  'Jalankan langkah demi langkah untuk melihat arahnya berubah.':
      'Run step by step to see the direction change.',
  'Batu di depan menutup jalan lurus - bot harus memutar arah.':
      'The rock ahead blocks the straight path - the bot must turn.',
  'Urutan solved: Belok Kiri, Gerak Maju, Belok Kanan, Gerak Maju 3x, ':
      'Solved sequence: Turn Left, Move Forward, Turn Right, Move Forward 3x, ',
  'Belok Kanan, Gerak Maju. Total 8 balok.':
      'Turn Right, Move Forward. 8 blocks total.',
  'Arah awal bot menghadap kanan, jadi belok pertama ke kiri.':
      'The bot starts facing right, so the first turn is left.',

  // ── Level 3 ────────────────────────────────────────────────
  'Kayu adalah materi pembelajaran yang sangat penting. Banyak hal ':
      'Wood is a very important learning material. Many things ',
  'terbuat darinya. Jalan menuju pohon dan gunakan blok perintah ':
      'are made from it. Walk to the tree and use the ',
  'destroy untuk memotongnya.': 'destroy command block to cut it down.',
  'Pohon besar menutup petak sasaran. Bot tidak bisa melangkah ke petak ':
      'A big tree covers the target tile. The bot cannot step onto the ',
  'pohon, jadi berjalan sampai petak di sebelahnya lalu pakai destroy().':
      'tree tile, so walk to the tile next to it and use destroy().',
  'destroy() hanya berhasil kalau bot berdiri tepat di samping pohon. ':
      'destroy() only works when the bot stands right next to the tree. ',
  'Arahkan wajah bot ke pohon lalu tekan Jalankan.':
      'Face the bot toward the tree, then press Run.',
  'Pohon tidak bisa dilalui seperti batu — harus ditebang lebih dulu.':
      'Trees cannot be walked through like rocks — they must be chopped first.',
  'Jalan 2 petak sampai berdiri di samping pohon, lalu pakai destroy().':
      'Walk 2 tiles to stand next to the tree, then use destroy().',
  'Contoh urutan menang: gerak_maju(), gerak_maju(), destroy().':
      'Winning sequence example: gerak_maju(), gerak_maju(), destroy().',

  // ── Level 4 ────────────────────────────────────────────────
  'Waktunya mencukur domba! Gunakan perintah shear untuk mengumpulkan ':
      'Time to shear the sheep! Use the shear command to collect ',
  'wool dari kedua domba.': 'wool from both sheep.',
  'Dekati domba sampai berdiri di petak sebelahnya, lalu pakai shear(). ': 'Approach a sheep until you stand on the tile next to it, then use shear(). ',
  'Setelah dicukur, petak domba jadi kosong dan bisa dilalui.':
      'After shearing, the sheep tile becomes empty and can be walked on.',
  'Kedua domba harus dicukur dalam satu kali jalan. Kalau masih ada ':
      'Both sheep must be shorn in one run. If there are still ',
  'domba yang belum dicukur, tekan Atur Ulang lalu coba lagi.':
      'unshorn sheep, press Reset and try again.',
  'Domba tidak bisa dilalui sebelum dicukur - cukur dulu dengan shear().': 'Sheep cannot be walked through before shearing - shear them first with shear().',
  'shear() hanya berhasil saat bot berdiri tepat di sebelah domba.':
      'shear() only works when the bot stands right next to a sheep.',
  'Contoh urutan menang: kiri, maju, ulang, shear, kanan, maju, maju, shear.': 'Winning sequence example: left, forward, repeat, shear, right, forward, forward, shear.',

  // ── Level 5 ────────────────────────────────────────────────
  'Kita harus membangun rumah sebelum matahari terbenam. Rumah ':
      'We must build a house before sunset. A house ',
  'memerlukan sangat banyak kayu. Tebang ke-3 pohon.':
      'needs a lot of wood. Chop all 3 trees.',
  'Ada 3 pohon yang harus ditebang semua. Setiap destroy() hanya ':
      'There are 3 trees that must all be chopped. Each destroy() only ',
  'menebang satu pohon, jadi tebang satu per satu.':
      'chops one tree, so chop them one by one.',
  'Pohon di depan bot memblokir jalan. Tebang dulu, baru jalan lewat petak ': 'The tree in front of the bot blocks the path. Chop it first, then walk through the tile ',
  'yang tadinya dihuni pohon itu.': 'that the tree used to occupy.',
  'Butuh 3 destroy() - satu untuk setiap pohon.':
      'You need 3 destroy() - one for each tree.',
  'Setelah pohon ditebang, petaknya kosong dan bisa dilalui.':
      'After a tree is chopped, its tile is empty and can be walked on.',
  'Contoh urutan menang: destroy, maju, maju, destroy, maju, kiri, maju, ': 'Winning sequence example: destroy, forward, forward, destroy, forward, left, forward, ',
  'destroy. Total 8 balok.': 'destroy. 8 blocks total.',

  // ── Level 6 ────────────────────────────────────────────────
  'Setiap rumah dimulai dengan dinding. Bangunlah bagian pertama rumah ':
      'Every house starts with a wall. Build the first part of the house ',
  'Anda dengan meletakkan perintah place dan move forward ke dalam ':
      'by putting the place and move forward commands into a ',
  'repeat loop.': 'repeat loop.',
  'Petak bergaris oranye di sisi kiri adalah area dinding. place() ':
      'The orange-striped tiles on the left are the wall area. place() ',
  'meletakkan papan kayu di petak di depan bot, lalu gerak_maju() ': 'places a wooden plank on the tile in front of the bot, then gerak_maju() ',
  'membuat bot melangkah ke petak itu.': 'makes the bot step onto that tile.',
  'Masukkan place("kayu") dan gerak_maju() ke dalam perulangan: ':
      'Put place("kayu") and gerak_maju() inside a loop: ',
  'ulangi_blok(4) menjalankan keduanya 4 kali sehingga 4 papan terpasang ':
      'ulangi_blok(4) runs both 4 times so 4 planks are installed ',
  'hanya dengan 3 balok.': 'with only 3 blocks.',
  'ulangi_blok(4) menjalankan place + maju tepat 4 kali - balok di atasnya ': 'ulangi_blok(4) runs place + forward exactly 4 times - the blocks above it ',
  'tidak ikut dijalankan lagi di luar loop.':
      'are not run again outside the loop.',
  'Urutan menang: place("kayu"), gerak_maju(), ulangi_blok(4). ':
      'Winning sequence: place("kayu"), gerak_maju(), ulangi_blok(4). ',
  'Total 3 balok untuk 4 papan.': '3 blocks total for 4 planks.',
  'Papan harus dipasang sebelum bot melangkah. Kalau maju dulu baru ':
      'Planks must be placed before the bot steps. If you move first and then ',
  'place, bot akan melewati petak dinding tanpa memasang papan.':
      'place, the bot will pass the wall tile without installing a plank.',

  // ── Level 7 ────────────────────────────────────────────────
  'Bangunlah sisa rumah Anda dari material sesuka Anda. Perintah repeat ': 'Build the rest of your house with any material you like. The repeat command ',
  'akan membantu.': 'will help.',
  'Sisa dindingnya berbentuk huruf L. ulangi_blok(3) mengulang place + ':
      'The remaining wall is L-shaped. ulangi_blok(3) repeats place + ',
  'maju tiga kali untuk sisi pertama, lalu belok kiri dan pasang papan ': 'forward three times for the first side, then turn left and install planks ',
  'satu per satu untuk sisi kedua.': 'one by one for the second side.',
  'Material bebas: place("kayu") dan place("batu") sama-sama dihitung ':
      'Any material: place("kayu") and place("batu") both count ',
  'sebagai papan dinding. Contoh urutan: place, maju, ulangi_blok(3), ':
      'as wall planks. Example sequence: place, forward, ulangi_blok(3), ',
  'belok_kiri, place, maju, place, maju.':
      'turn_left, place, forward, place, forward.',
  'ulangi_blok(3) menjalankan balok di atasnya tepat 3 kali - balok itu ':
      'ulangi_blok(3) runs the blocks above it exactly 3 times - those blocks ',
  'tidak dijalankan lagi di luar loop.': 'are not run again outside the loop.',
  'Urutan menang: place, maju, ulangi_blok(3), kiri, place, maju, ': 'Winning sequence: place, forward, ulangi_blok(3), left, place, forward, ',
  'place, maju. Total 8 balok untuk 5 papan.':
      'place, forward. 8 blocks total for 5 planks.',
  'Campurkan material sesuka Anda: papan kayu dan batu sama-sama menutup ':
      'Mix materials as you like: wooden planks and stone both cover ',
  'petak area bangunan.': 'the building area tiles.',

  // ── Level 8 ────────────────────────────────────────────────
  'Level baru, mantra baru! Sampai ke kandang kambing 3 petak di ':
      'A new level, a new spell! Reach the goat pen 3 tiles to the ',
  'selatan hanya dengan 2 balok: satu gerak_maju() dan satu ':
      'south with only 2 blocks: one gerak_maju() and one ',
  'ulangi_blok(3).': 'ulangi_blok(3).',
  'Balok di atas ulangi_blok(3) dijalankan tepat 3 kali. Jadi ':
      'The block above ulangi_blok(3) runs exactly 3 times. So ',
  'gerak_maju() + ulangi_blok(3) membuat bot melangkah 3 petak - ':
      'gerak_maju() + ulangi_blok(3) makes the bot step 3 tiles - ',
  'cukup 2 balok!': 'with just 2 blocks!',
  'Kapasitas level ini hanya 2 balok. Tiga balok gerak_maju() tidak ':
      'This level only holds 2 blocks. Three gerak_maju() blocks ',
  'akan muat, jadi perulangan adalah satu-satunya jalan.':
      "won't fit, so looping is the only way.",
  'Pasang gerak_maju() dulu, lalu ulangi_blok(3) di bawahnya.':
      'Put gerak_maju() first, then ulangi_blok(3) below it.',
  'ulangi_blok(2) hanya 2 langkah dan ulangi_blok(4) kelewat jauh - ':
      'ulangi_blok(2) is only 2 steps and ulangi_blok(4) overshoots - ',
  'pilih jumlah yang tepat.': 'pick the right count.',
  'Balok pengulang harus berada di bawah balok yang diulang, ':
      'A repeat block must sit below the blocks it repeats, ',
  'tidak bisa jadi balok pertama.': "it can't be the first block.",

  // ── Level 9 ────────────────────────────────────────────────
  'Tebing raksasa menutup jalan lurus ke utara. Kelilingi tebing ':
      'A giant cliff blocks the straight path north. Go around the cliff ',
  'lewat pinggir timur dengan perulangan - 12 langkah hanya perlu ':
      'along the east edge with a loop - 12 steps need only ',
  '6 balok!': '6 blocks!',
  'Rute keliling punya pola: 4 kali maju lalu belok kiri, diulang 3 ':
      'The detour has a pattern: 4 forwards then a left turn, repeated 3 ',
  'putaran. Masukkan 4 balok maju dan 1 belok kiri ke dalam ':
      'times. Put 4 forward blocks and 1 left turn inside ',
  'Tiga sisi tebing sama panjang: selatan, timur, lalu utara. Satu ':
      'Three cliff sides are the same length: south, east, then north. One ',
  'badan loop yang sama bisa dipakai untuk ketiganya.':
      'loop body can serve all three.',
  'Keliling tebing tanpa loop butuh 14 balok - kapasitas hanya 8, ': 'Going around the cliff without a loop takes 14 blocks - capacity is only 8, ',
  'jadi perulangan wajib.': 'so looping is required.',
  'Urutan menang: maju, maju, maju, maju, kiri, ulangi_blok(3). ': 'Winning sequence: forward, forward, forward, forward, left, ulangi_blok(3). ',
  'Total 6 balok untuk 12 langkah.': '6 blocks total for 12 steps.',
  'ulangi_blok(4) menambah satu putaran ekstra - bot akan menabrak ':
      'ulangi_blok(4) adds one extra lap - the bot will crash into ',
  'tebing. Tiga putaran saja yang pas.':
      'the cliff. Three laps are just right.',

  // ── Level 10 ───────────────────────────────────────────────
  'Empat pohon cemara tumbuh berjajar di lorong batu. Tebang semuanya ':
      'Four pine trees grow in a row inside the rock corridor. Chop them all ',
  'dengan satu perulangan: destroy() juga bisa masuk ke dalam loop!':
      'with a single loop: destroy() can go inside a loop too!',
  'Polanya: tebang pohon di depan, lalu maju ke petaknya. Ulangi ':
      'The pattern: chop the tree ahead, then step onto its tile. Repeat ',
  'pola destroy + maju sebanyak jumlah pohonnya.':
      'the destroy + forward pattern as many times as there are trees.',
  'Setelah ditebang, petak pohon jadi jalan biasa. Jadi badan loop ':
      'Once chopped, the tree tile becomes a normal path. So a loop body ',
  'destroy + maju bisa berjalan mulus 4 kali.':
      'of destroy + forward can run smoothly 4 times.',
  'Urutan menang: destroy, maju, ulangi_blok(4). Total 3 balok untuk ':
      'Winning sequence: destroy, forward, ulangi_blok(4). 3 blocks total for ',
  '4 pohon.': '4 trees.',
  'Tanpa loop butuh 8 balok - kapasitas hanya 5.':
      'Without a loop it takes 8 blocks - capacity is only 5.',
  'Hati-hati urutan: maju dulu baru destroy akan menabrak pohon yang ':
      'Careful with the order: moving before destroying will crash into the ',
  'belum ditebang.': 'tree that has not been chopped yet.',

  // ── Level 11 ───────────────────────────────────────────────
  'Tiga domba berkerumun di pojok kandang membentuk jalur berkelok. ':
      'Three sheep huddle in the pen corner forming a winding path. ',
  'Cukur semuanya dengan satu loop - belokan juga boleh masuk badan ':
      'Shear them all with a single loop - turns can go inside the ',
  'loop!': 'loop body too!',
  'Jalurnya menurun lalu berbelok ke timur lalu ke utara. Badan loop ':
      'The path goes down then turns east then north. A loop body ',
  'shear + maju + kiri bisa mengikuti kelokan itu 3 kali.':
      'of shear + forward + left can follow that bend 3 times.',
  'Setelah dicukur, petak domba jadi jalan biasa - bot bisa maju ke ': 'After shearing, the sheep tile becomes a normal path - the bot can step ',
  'sana sebelum mencukur domba berikutnya.':
      'there before shearing the next sheep.',
  'Urutan menang: shear, maju, kiri, ulangi_blok(3). Total 4 balok ':
      'Winning sequence: shear, forward, left, ulangi_blok(3). 4 blocks ',
  'untuk 3 domba.': 'total for 3 sheep.',
  'Belokan di dalam badan loop diulang juga - pastikan arah beloknya ':
      'Turns inside the loop body are repeated too - make sure the turn ',
  'sesuai kelokan kandang.': 'matches the pen bends.',
  'Tanpa loop butuh 7 balok - kapasitas hanya 6.':
      'Without a loop it takes 7 blocks - capacity is only 6.',

  // ── Level 12 ────────────────────────────────────────────────
  'Naiki tangga zigzag di sisi bukit: 2 petak ke utara, 2 petak ke ':
      'Climb the zigzag stairs on the hillside: 2 tiles north, 2 tiles ',
  'timur, bergantian sampai puncak. Tangga ini hanya bisa dipanjat ':
      'east, alternating to the top. These stairs can only be climbed ',
  'dengan perulangan yang benar!': 'with the right loop!',
  'Badan loop-nya berisi 6 balok: maju, maju, belok kanan, maju, ':
      'The loop body holds 6 blocks: forward, forward, turn right, forward, ',
  'maju, belok kiri. Pola zigzag itu diulang 2 kali saja.':
      'forward, turn left. That zigzag pattern repeats just 2 times.',
  'Zigzag naik butuh dua belokan BERBEDA: kanan saat mau ke timur, ':
      'Climbing a zigzag needs two DIFFERENT turns: right when heading east, ',
  'kiri saat mau ke utara. Perhatikan urutannya.':
      'left when heading north. Watch the order.',
  'Urutan menang: maju, maju, kanan, maju, maju, kiri, ':
      'Winning sequence: forward, forward, right, forward, forward, left, ',
  'ulangi_blok(2). Total 7 balok untuk 8 langkah.':
      'ulangi_blok(2). 7 blocks total for 8 steps.',
  'Memanjat tanpa loop butuh 11 balok - kapasitas hanya 8.':
      'Climbing without a loop takes 11 blocks - capacity is only 8.',
  'ulangi_blok(3) atau (4) membuat bot kelewat puncak dan jatuh dari ':
      'ulangi_blok(3) or (4) makes the bot overshoot the top and fall off ',
  'papan. Dua putaran saja yang pas.': 'the board. Two laps are just right.',

  // ── Level 13 ───────────────────────────────────────────────
  'Rumah bab 2 butuh dinding besar: 6 papan membentuk huruf L. ':
      'The chapter 2 house needs a big wall: 6 planks in an L shape. ',
  'Gunakan DUA perulangan dalam satu program - satu untuk tiap sisi ':
      'Use TWO loops in one program - one for each side ',
  'dinding!': 'of the wall!',
  'Sisi pertama: place + maju di dalam ulangi_blok(4) untuk 4 papan ':
      'First side: place + forward inside ulangi_blok(4) for 4 planks ',
  'vertikal. Lalu belokan kiri masuk ke badan loop kedua: kiri + ':
      'going down. Then the left turn joins the second loop body: left + ',
  'place + maju diulang 2 kali.': 'place + forward repeated 2 times.',
  'Balok di antara dua loop otomatis jadi milik loop kedua - ':
      'Blocks between two loops automatically belong to the second loop - ',
  'manfaatkan itu: belokan kiri ikut diulang untuk membangun sisi ':
      'use that: the left turn is repeated too to build the ',
  'atas.': 'top side.',
  'Urutan menang: place, maju, ulangi_blok(4), kiri, place, maju, ': 'Winning sequence: place, forward, ulangi_blok(4), left, place, forward, ',
  'ulangi_blok(2). Total 7 balok untuk 6 papan.':
      'ulangi_blok(2). 7 blocks total for 6 planks.',
  'Loop pertama membangun sisi bawah, loop kedua sisi kanan - ':
      'The first loop builds the lower side, the second the right side - ',
  'belok kiri di antaranya milik loop kedua.':
      'the left turn between them belongs to the second loop.',
  'Tanpa loop butuh 14 balok - kapasitas hanya 9.':
      'Without loops it takes 14 blocks - capacity is only 9.',

  // ── Level 14 ───────────────────────────────────────────────
  'Ujian akhir bab 2! Lorong sempit ini berisi 2 domba, 2 pohon, dan ': 'The chapter 2 final exam! This narrow corridor holds 2 sheep, 2 trees, and ',
  'rumah batu di ujungnya. Selesaikan ketiganya dengan TIGA ':
      'a stone house at the end. Complete all three with THREE ',
  'perulangan dalam satu program.': 'loops in one program.',
  'Susun tiga loop berurutan: shear + maju (2x), destroy + maju (2x), ': 'Stack three loops in a row: shear + forward (2x), destroy + forward (2x), ',
  'lalu place + maju + kiri (3x). Semuanya mengalir di satu lorong ':
      'then place + forward + left (3x). Everything flows down one corridor ',
  'yang sama.': 'the whole way.',
  'Badan loop boleh berisi aksi apa pun - cukur, tebang, pasang ':
      'A loop body can hold any action - shear, chop, place ',
  'papan, bahkan belokan. Tentukan jumlah pengulangan sesuai ':
      'planks, even turns. Choose the repeat count to match ',
  'sasaran masing-masing.': 'each target.',
  'Urutan menang: shear, maju, ulangi_blok(2), destroy, maju, ':
      'Winning sequence: shear, forward, ulangi_blok(2), destroy, forward, ',
  'ulangi_blok(2), place, maju, kiri, ulangi_blok(3). ':
      'ulangi_blok(2), place, forward, left, ulangi_blok(3). ',
  'Total 10 balok.': '10 blocks total.',
  'Batu di kanan lorong menjaga rumah - satu-satunya jalan adalah ':
      'Rocks on the right guard the house - the only way is ',
  'menyelesaikan lorong sampai ujung.':
      'finishing the corridor to the very end.',
  'Loop ketiga memasang papan sambil berbelok kiri: papan pertama ke ':
      'The third loop places planks while turning left: the first plank goes ',
  'selatan, dua berikutnya mengikuti belokan.':
      'south, the next two follow the turn.',

  // ── Blok perintah ──────────────────────────────────────────
  'Gerak Maju': 'Move Forward',
  'Lompat': 'Jump',
  'Belok Kanan': 'Turn Right',
  'Belok Kiri': 'Turn Left',
  'Ulangi': 'Repeat',
  'Ulangi 2x': 'Repeat 2x',
  'Ulangi 3x': 'Repeat 3x',
  'Ulangi 4x': 'Repeat 4x',
  'Letakkan Kayu': 'Place Wood',
  'Letakkan Batu': 'Place Stone',
  'Tunggu': 'Wait',
  'langkah: 1': 'step: 1',
  'langkah: 2': 'steps: 2',
  'putaran: 90°': 'turn: 90°',
  '2x lagi blok sebelumnya': 'repeat previous block 2x',
  'jalankan 2x blok di atasnya': 'run the blocks above 2x',
  'jalankan 3x blok di atasnya': 'run the blocks above 3x',
  'jalankan 4x blok di atasnya': 'run the blocks above 4x',
  'damping pohon': 'next to a tree',
  'kumpulkan wool': 'collect wool',
  'papan kayu': 'wooden plank',
  'batu bata': 'brick',
  '1 detik': '1 second',
  'mulai program': 'start program',
  'belum dibuka': 'locked',

  // ── Layar misi ─────────────────────────────────────────────
  'AlgoCraft - Petualangan Kode': 'AlgoCraft - Code Adventure',
  'PETUNJUK ALGOBOOT': 'ALGOBOOT TIP',
  'PALET BLOK PERINTAH': 'COMMAND BLOCK PALETTE',
  'Tips Cepat': 'Quick Tips',
  'Urutan Kode': 'Code Order',
  'Pratinjau Kode': 'Code Preview',
  'Pratinjau Teks': 'Text Preview',
  'Seret blok ke bawah blok mulai. Ketuk palet untuk menambah cepat.':
      'Drag blocks below the start block. Tap the palette to add quickly.',
  'Seret blok ke Area Kode, atau ketuk untuk menambah di urutan akhir.':
      'Drag blocks to the Code Area, or tap to add them at the end.',
  'Seret blok ke area ini': 'Drag a block here',
  'Lepaskan blok di sini': 'Drop the block here',
  'JALANKAN': 'RUN',
  'MENJALANKAN': 'RUNNING',
  'Langkah': 'Step',
  'Pilihan belum tersedia': 'This option is not available yet',
  'Balok dihapus': 'Block removed',
  'Urutan blok diperbarui': 'Block order updated',
  'Tambahkan balok dulu di Palet Blok Perintah':
      'Add blocks first from the Command Block Palette',
  'Semua balok sudah dijalankan. Tekan Atur Ulang.':
      'All blocks have run. Press Reset.',
  'Balok isi perulangan dijalankan oleh ulangi_blok':
      'Loop body blocks are run by ulangi_blok',
  'Menjalankan kode...': 'Running code...',
  'Batu menghalangi jalan!': 'A rock blocks the way!',
  'Gagal! lompat() mendarat di batu.': 'Failed! lompat() landed on a rock.',
  'Domba menghalangi jalan! Cukur dulu dengan shear().':
      'A sheep blocks the way! Shear it first with shear().',
  'Pohon menghalangi jalan! Tebang dulu dengan destroy().':
      'A tree blocks the way! Chop it first with destroy().',
  'Gagal! destroy() butuh bot di samping pohon':
      'Failed! destroy() needs the bot next to a tree',
  'Level ini tidak punya pohon untuk ditebang':
      'This level has no trees to chop',
  'Level ini tidak punya domba untuk dicukur':
      'This level has no sheep to shear',
  'Gagal! shear() butuh bot di samping domba':
      'Failed! shear() needs the bot next to a sheep',
  'Level ini tidak punya area bangunan': 'This level has no building area',
  'Petak di depan bot masih terisi objek lain':
      'The tile in front of the bot is occupied by another object',
  'Kode selesai, kambing belum tercapai.':
      'Code finished, but the goat was not reached.',

  // ── Pesan status arena ─────────────────────────────────────
  ' · Memasang papan...': ' · Installing a plank...',
  ' · Mencukur domba...': ' · Shearing the sheep...',
  ' · Menebang pohon...': ' · Chopping the tree...',
  ' · Semua domba sudah dicukur': ' · All sheep have been shorn',
  ' · Semua pohon sudah ditebang': ' · All trees have been chopped',
  ' · Petak itu sudah terpasang papan': ' · That tile already has a plank',
  'tunggu(1) · 1 detik': 'tunggu(1) · 1 second',

  // ── Layar hasil ────────────────────────────────────────────
  'HORE! MISI BERHASIL!': 'HOORAY! MISSION COMPLETE!',
  'LEVEL BERIKUTNYA': 'NEXT LEVEL',
  'ULANGI & SEMPURNAKAN': 'RETRY & PERFECT',
  'Kembali ke Beranda': 'Back to Home',
  'Semua level sudah selesai!': 'All levels completed!',

  // ── Toko kostum ────────────────────────────────────────────
  'Toko Kostum': 'Costume Shop',
  'Kustomisasi karaktermu dengan gaya terbaik!':
      'Customize your character in style!',
  'Katalog Kostum': 'Costume Catalog',
  'Semua': 'All',
  'Baju': 'Shirt',
  'Topi': 'Hat',
  'Sepatu': 'Shoes',
  'Syal': 'Scarf',
  'Sayap': 'Wings',
  'Aksesoris': 'Accessories',
  'Beli': 'Buy',
  'Pakai': 'Wear',
  'Dipakai': 'Worn',
  'Dimiliki': 'Owned',
  'DIPAKAI': 'WORN',
  'DIMILIKI': 'OWNED',
  'PREVIEW': 'PREVIEW',
  'Populer': 'Popular',
  'Eksklusif': 'Exclusive',
  'Sedang dipakai': 'Currently worn',
  'Ada di inventaris': 'In inventory',
  'Pratinjau sebelum membeli': 'Preview before buying',
  'Pratinjau item sebelum dibeli.': 'Preview the item before buying.',
  'Kostum ini sedang dipakai.': 'This costume is currently worn.',
  'Kostum ini ada di inventaris.': 'This costume is in your inventory.',
  'Lepas kostum': 'Remove costume',
  'Preview Karakter': 'Character Preview',
  'TUTUP': 'CLOSE',
  'Item ini sudah dimiliki.': 'You already own this item.',
  'Koin belum cukup. Butuh ': 'Not enough coins. You need ',
  ' koin.': ' coins.',
  'Diamond belum cukup. Butuh ': 'Not enough diamonds. You need ',
  ' diamond.': ' diamonds.',
  ' dibeli & langsung dipakai!': ' purchased & equipped!',
  ' dilepas.': ' removed.',
  ' dipakai!': ' equipped!',
  'Halo, AlgoCoder! 👋': 'Hi, AlgoCoder! 👋',
  'KOIN': 'COINS',
  'DIAMOND': 'DIAMONDS',

  // ── Toko karakter ──────────────────────────────────────────
  'Toko Karakter': 'Character Shop',
  'Pilih karakter petualanganmu!': 'Pick your adventure character!',
  'Katalog Karakter': 'Character Catalog',
  'Karakter Dimiliki': 'Characters Owned',
  'Koleksi Karakter': 'Character Collection',
  'Buka Toko Karakter': 'Open Character Shop',
  'Ketuk karakter untuk memakainya.': 'Tap a character to use it.',
  'DIGUNAKAN': 'IN USE',
  'Digunakan': 'In use',
  'Ada di koleksi': 'In collection',
  'Karakter ini sedang dipakai.': 'This character is currently in use.',
  'Karakter ini ada di koleksimu.': 'This character is in your collection.',
  'Pratinjau karakter sebelum membeli.': 'Preview the character before buying.',
  'Karakter ini sudah dimiliki.': 'You already own this character.',
  'Starter': 'Starter',
  'Spesial': 'Special',
  'Legendaris': 'Legendary',
  'Miliki 5 karakter': 'Own 5 characters',

  // ── Profil ─────────────────────────────────────────────────
  'Profil': 'Profile',
  'Profil Petualang': 'Adventurer Profile',
  'Profil pemain dan progres petualanganmu':
      'Your player profile and adventure progress',
  'Ubah Nama': 'Change Name',
  'Nama pemain': 'Player name',
  'Batal': 'Cancel',
  'Simpan': 'Save',
  'Total Bintang': 'Total Stars',
  'Level Selesai': 'Levels Completed',
  'Kostum Dimiliki': 'Costumes Owned',
  'Koin': 'Coins',
  'Diamond': 'Diamonds',
  'Perjalanan Level': 'Level Journey',
  'Koleksi Kostum': 'Costume Collection',
  'Buka Toko Kostum': 'Open Costume Shop',
  'Pencapaian': 'Achievements',
  'Pemula': 'Beginner',
  'Penjelajah': 'Explorer',
  'Pembangun': 'Builder',
  'Master Algoritma': 'Algorithm Master',
  'Belum dipakai': 'Not equipped',
  'Semua progres tersimpan otomatis': 'All progress is saved automatically',
  'Langkah Pertama': 'First Step',
  'Penebang Pertama': 'First Logger',
  'Tukang Cukur': 'Sheep Shearer',
  'Arsitek Rumah': 'House Architect',
  'Bintang Sempurna': 'Perfect Stars',
  'Kolektor': 'Collector',
  'Selesaikan Level 1': 'Complete Level 1',
  'Selesaikan Level 3': 'Complete Level 3',
  'Selesaikan Level 4': 'Complete Level 4',
  'Selesaikan Level 6': 'Complete Level 6',
  'Raih 3 bintang di semua level': 'Earn 3 stars on every level',
  'Miliki 10 kostum': 'Own 10 costumes',

  // ── Nama kostum ────────────────────────────────────────────
  'Kaos Kode': 'Code Tee',
  'Jaket Robot': 'Robot Jacket',
  'Baju Ninja': 'Ninja Suit',
  'Hoodie Cyber': 'Cyber Hoodie',
  'Rompi Neon': 'Neon Vest',
  'Jubah Sage': 'Sage Robe',
  'Setelan Galaksi': 'Galaxy Suit',
  'Jersey Turbo': 'Turbo Jersey',
  'Mantel Void': 'Void Cloak',
  'Armor Ksatria': 'Knight Armor',
  'Topi Petualang': 'Adventurer Hat',
  'Topi Koki': 'Chef Hat',
  'Helm Astronot': 'Astronaut Helmet',
  'Beanie Koding': 'Coding Beanie',
  'Headset Hacker': 'Hacker Headset',
  'Mahkota Emas': 'Golden Crown',
  'Mahkota Naga': 'Dragon Crown',
  'Topi Pesulap': 'Magician Hat',
  'Visor Cyber': 'Cyber Visor',
  'Cap Neon': 'Neon Cap',
  'Sepatu Lari': 'Running Shoes',
  'Sepatu Boot': 'Boots',
  'Sepatu Ninja': 'Ninja Shoes',
  'Sepatu Neon': 'Neon Shoes',
  'Sepatu Roket': 'Rocket Shoes',
  'Sepatu Gladiator': 'Gladiator Shoes',
  'Sepatu Es': 'Ice Shoes',
  'Sepatu Void': 'Void Shoes',
  'Syal Biru': 'Blue Scarf',
  'Syal Hangat': 'Warm Scarf',
  'Syal Super': 'Super Scarf',
  'Syal Neon': 'Neon Scarf',
  'Syal Naga': 'Dragon Scarf',
  'Syal Bintang': 'Star Scarf',
  'Sayap Peri': 'Fairy Wings',
  'Sayap Burung': 'Bird Wings',
  'Sayap Naga': 'Dragon Wings',
  'Sayap Cahaya': 'Light Wings',
  'Sayap Robot': 'Robot Wings',
  'Sayap Void': 'Void Wings',
  'Kacamata Kode': 'Code Glasses',
  'Headphone Bass': 'Bass Headphones',
  'Ransel Explorer': 'Explorer Backpack',
  'Jam Waktu': 'Time Watch',
  'Kristal Energi': 'Energy Crystal',
  'Masker Cyber': 'Cyber Mask',

  // ── Pose robot (galeri) ────────────────────────────────────
  'DIAM': 'IDLE',
  'BERJALAN': 'WALKING',
  'LOMPAT': 'JUMPING',
  'MENEBANG': 'CHOPPING',
  'MENCUKUR': 'SHEARING',
  'MEMBANGUN': 'BUILDING',
  'BERHASIL': 'SUCCESS',
  'GAGAL': 'FAILED',
};

final Map<String, String> _enLower = {
  for (final e in _en.entries) e.key.toLowerCase(): e.value,
};

/// Potongan teks yang diterjemahkan di dalam kalimat gabungan.
/// Diurutkan dari yang terpanjang supaya frasa panjang menang.
final List<MapEntry<String, String>> _phrases = (() {
  final list = _en.entries.where((e) => e.key.length >= 5).toList()
    ..sort((a, b) => b.key.length.compareTo(a.key.length));
  return list;
})();

/// Membuat seluruh teks di bawah [AppLangScope] ikut berubah saat bahasa
/// diganti. Widget [AppText] mendaftar sebagai dependen.
class AppLangScope extends InheritedNotifier<ValueNotifier<int>> {
  const AppLangScope({
    super.key,
    required ValueNotifier<int> notifier,
    required super.child,
  }) : super(notifier: notifier);

  static void watch(BuildContext context) {
    context.dependOnInheritedWidgetOfExactType<AppLangScope>();
  }
}

/// Pengganti `Text` yang otomatis menerjemahkan isinya sesuai bahasa aktif.
///
/// Semua pemakaian `Text(` di aplikasi diganti dengan `AppText(` supaya
/// tidak perlu membungkus setiap string satu per satu. Parameter penting
/// dari `Text` tetap diteruskan.
class AppText extends StatelessWidget {
  final String data;
  final bool translate;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final TextScaler? textScaler;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;

  const AppText(
    this.data, {
    super.key,
    this.translate = true,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
  });

  @override
  Widget build(BuildContext context) {
    AppLangScope.watch(context);
    return Text(
      translate ? AppLang.instance.translate(data) : data,
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      textScaler: textScaler,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
    );
  }
}
