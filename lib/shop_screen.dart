part of 'main.dart';

// ============================================================
// 5. TOKO KOSTUM SCREEN
// ============================================================

/// Kategori kostum yang dijual di Toko Kostum.
enum CostumeCategory {
  baju('Baju', Icons.checkroom_rounded),
  topi('Topi', Icons.school_rounded),
  sepatu('Sepatu', Icons.hiking_rounded),
  syal('Syal', Icons.waves_rounded),
  sayap('Sayap', Icons.flight_rounded),
  aksesoris('Aksesoris', Icons.diamond_rounded);

  final String label;
  final IconData icon;
  const CostumeCategory(this.label, this.icon);
}

/// Satu barang yang dijual di Toko Kostum.
class CostumeItem {
  final String id;
  final String name;
  final CostumeCategory category;
  final IconData icon;

  /// Harga koin. Untuk item eksklusif, harga ini diabaikan dan
  /// [diamondPrice] yang dipakai.
  final int price;

  /// Harga diamond. Nilai > 0 menandai item eksklusif yang hanya bisa
  /// dibeli dengan diamond.
  final int diamondPrice;
  final Color baseColor;
  final Color accentColor;

  /// Varian bentuk untuk ilustrasi voxel (0–9).
  final int variant;

  /// Label kecil di kartu: "Populer" / "Eksklusif".
  final String? badge;

  const CostumeItem(
    this.id,
    this.name,
    this.category,
    this.icon,
    this.price,
    this.baseColor,
    this.accentColor, [
    this.variant = 0,
    this.badge,
    this.diamondPrice = 0,
  ]);

  /// True kalau item ini dibeli dengan diamond, bukan koin.
  bool get isExclusive => diamondPrice > 0;

  /// Harga yang benar-benar dibayar sesuai mata uangnya.
  int get effectivePrice => isExclusive ? diamondPrice : price;
}

/// Gambar aset untuk ilustrasi 10 item kategori Baju.
///
/// Diambil satu per satu dari lembar `assets/images/baju .png` (grid 5×2,
/// urutan kiri→kanan lalu atas→bawah) menjadi `baju_1.png`–`baju_10.png`.
const kBajuArtPaths = <String, String>{
  'baju_kaos': 'assets/images/baju_1.png',
  'baju_jaket': 'assets/images/baju_2.png',
  'baju_ninja': 'assets/images/baju_3.png',
  'baju_armor': 'assets/images/baju_4.png',
  'baju_hoodie': 'assets/images/baju_5.png',
  'baju_vest': 'assets/images/baju_6.png',
  'baju_robe': 'assets/images/baju_7.png',
  'baju_suit': 'assets/images/baju_8.png',
  'baju_jersey': 'assets/images/baju_9.png',
  'baju_cape': 'assets/images/baju_10.png',
};

/// Path gambar kartu untuk [item], atau null kalau item memakai ilustrasi
/// voxel.
///
/// Sepuluh item kategori [CostumeCategory.baju] memakai potongan gambar
/// `assets/images/baju .png` masing-masing sebagai ilustrasi kartu toko.
/// Gambar ini bukan tekstur pakaian: latarnya opak (kartu navy), jadi
/// pakaian yang dikenakan karakter digambar oleh sistem rig di
/// `equipment.dart`, bukan dengan menempelkan potongan gambar ini.
String? costumeTexturePath(CostumeItem? item) =>
    item == null ? null : kBajuArtPaths[item.id];

/// Katalog lengkap Toko Kostum.
/// 10 baju, 10 topi, 8 sepatu, 6 syal, 6 sayap, 6 aksesoris.
const kCostumeItems = <CostumeItem>[
  // ── Baju (10) ──────────────────────────────────────────────
  CostumeItem(
    'baju_kaos',
    'Kaos Kode',
    CostumeCategory.baju,
    Icons.code_rounded,
    80,
    Color(0xFF2563EB),
    Color(0xFF38E1F0),
    0,
    'Populer',
  ),
  CostumeItem(
    'baju_jaket',
    'Jaket Robot',
    CostumeCategory.baju,
    Icons.dry_cleaning_rounded,
    150,
    Color(0xFF1E3A8A),
    Color(0xFF38E1F0),
    1,
  ),
  CostumeItem(
    'baju_ninja',
    'Baju Ninja',
    CostumeCategory.baju,
    Icons.sports_martial_arts_rounded,
    220,
    Color(0xFF1F2937),
    Color(0xFFFF5A5F),
    2,
  ),
  CostumeItem(
    'baju_armor',
    'Armor Ksatria',
    CostumeCategory.baju,
    Icons.shield_rounded,
    320,
    Color(0xFFB8C7E6),
    Color(0xFF38E1F0),
    3,
    'Eksklusif',
    4,
  ),
  CostumeItem(
    'baju_hoodie',
    'Hoodie Cyber',
    CostumeCategory.baju,
    Icons.checkroom_rounded,
    180,
    Color(0xFF4C1D95),
    Color(0xFFFF4FD8),
    4,
  ),
  CostumeItem(
    'baju_vest',
    'Rompi Neon',
    CostumeCategory.baju,
    Icons.bolt_rounded,
    140,
    Color(0xFF0F766E),
    Color(0xFFB6F35A),
    5,
  ),
  CostumeItem(
    'baju_robe',
    'Jubah Sage',
    CostumeCategory.baju,
    Icons.auto_awesome_rounded,
    260,
    Color(0xFF6D28D9),
    Color(0xFFFFC857),
    6,
  ),
  CostumeItem(
    'baju_suit',
    'Setelan Galaksi',
    CostumeCategory.baju,
    Icons.work_rounded,
    350,
    Color(0xFF0F172A),
    Color(0xFF8B5CF6),
    7,
  ),
  CostumeItem(
    'baju_jersey',
    'Jersey Turbo',
    CostumeCategory.baju,
    Icons.sports_soccer_rounded,
    200,
    Color(0xFFDC2626),
    Color(0xFFFFC857),
    8,
  ),
  CostumeItem(
    'baju_cape',
    'Mantel Void',
    CostumeCategory.baju,
    Icons.dark_mode_rounded,
    450,
    Color(0xFF1E1B4B),
    Color(0xFF8B5CF6),
    9,
    'Eksklusif',
    5,
  ),

  // ── Topi (10) ──────────────────────────────────────────────
  CostumeItem(
    'topi_petualang',
    'Topi Petualang',
    CostumeCategory.topi,
    Icons.explore_rounded,
    90,
    Color(0xFF8B5A2B),
    Color(0xFFFFC857),
    0,
  ),
  CostumeItem(
    'topi_koki',
    'Topi Koki',
    CostumeCategory.topi,
    Icons.restaurant_rounded,
    130,
    Color(0xFFF2F6FF),
    Color(0xFFB8C7E6),
    1,
  ),
  CostumeItem(
    'topi_helm',
    'Helm Astronot',
    CostumeCategory.topi,
    Icons.rocket_launch_rounded,
    280,
    Color(0xFFB8C7E6),
    Color(0xFF38E1F0),
    2,
  ),
  CostumeItem(
    'topi_mahkota',
    'Mahkota Emas',
    CostumeCategory.topi,
    Icons.workspace_premium_rounded,
    420,
    Color(0xFFFFC857),
    Color(0xFFFF6B9A),
    3,
    'Eksklusif',
    4,
  ),
  CostumeItem(
    'topi_cap',
    'Cap Neon',
    CostumeCategory.topi,
    Icons.sports_baseball_rounded,
    100,
    Color(0xFF2563EB),
    Color(0xFF38E1F0),
    4,
    'Populer',
  ),
  CostumeItem(
    'topi_beanie',
    'Beanie Koding',
    CostumeCategory.topi,
    Icons.ac_unit_rounded,
    120,
    Color(0xFF7C3AED),
    Color(0xFFFF6B9A),
    5,
  ),
  CostumeItem(
    'topi_hacker',
    'Headset Hacker',
    CostumeCategory.topi,
    Icons.headset_mic_rounded,
    240,
    Color(0xFF1F2937),
    Color(0xFF4DE3A2),
    6,
  ),
  CostumeItem(
    'topi_dragon',
    'Mahkota Naga',
    CostumeCategory.topi,
    Icons.whatshot_rounded,
    380,
    Color(0xFF7F1D1D),
    Color(0xFFFF8A2B),
    7,
  ),
  CostumeItem(
    'topi_visor',
    'Visor Cyber',
    CostumeCategory.topi,
    Icons.remove_red_eye_rounded,
    260,
    Color(0xFF0F172A),
    Color(0xFF38E1F0),
    8,
  ),
  CostumeItem(
    'topi_tophat',
    'Topi Pesulap',
    CostumeCategory.topi,
    Icons.theater_comedy_rounded,
    300,
    Color(0xFF1F2937),
    Color(0xFF8B5CF6),
    9,
  ),

  // ── Sepatu (8) ─────────────────────────────────────────────
  CostumeItem(
    'sepatu_lari',
    'Sepatu Lari',
    CostumeCategory.sepatu,
    Icons.directions_run_rounded,
    70,
    Color(0xFF3D8BFF),
    Color(0xFF9BF0F7),
    0,
    'Populer',
  ),
  CostumeItem(
    'sepatu_boot',
    'Sepatu Boot',
    CostumeCategory.sepatu,
    Icons.hiking_rounded,
    140,
    Color(0xFF8B5A2B),
    Color(0xFFFFC857),
    1,
  ),
  CostumeItem(
    'sepatu_ninja',
    'Sepatu Ninja',
    CostumeCategory.sepatu,
    Icons.bolt_rounded,
    190,
    Color(0xFF1F2937),
    Color(0xFFFF5A5F),
    2,
  ),
  CostumeItem(
    'sepatu_roket',
    'Sepatu Roket',
    CostumeCategory.sepatu,
    Icons.rocket_rounded,
    300,
    Color(0xFFB8C7E6),
    Color(0xFFFF8A2B),
    3,
    'Eksklusif',
    3,
  ),
  CostumeItem(
    'sepatu_neon',
    'Sepatu Neon',
    CostumeCategory.sepatu,
    Icons.light_mode_rounded,
    160,
    Color(0xFF0F766E),
    Color(0xFFB6F35A),
    4,
  ),
  CostumeItem(
    'sepatu_gladiator',
    'Sepatu Gladiator',
    CostumeCategory.sepatu,
    Icons.shield_rounded,
    210,
    Color(0xFF7C2D12),
    Color(0xFFFFC857),
    5,
  ),
  CostumeItem(
    'sepatu_es',
    'Sepatu Es',
    CostumeCategory.sepatu,
    Icons.ac_unit_rounded,
    250,
    Color(0xFF67E8F9),
    Color(0xFFF2F6FF),
    6,
  ),
  CostumeItem(
    'sepatu_void',
    'Sepatu Void',
    CostumeCategory.sepatu,
    Icons.dark_mode_rounded,
    340,
    Color(0xFF1E1B4B),
    Color(0xFF8B5CF6),
    7,
  ),

  // ── Syal (6) ───────────────────────────────────────────────
  CostumeItem(
    'syal_biru',
    'Syal Biru',
    CostumeCategory.syal,
    Icons.waves_rounded,
    60,
    Color(0xFF3D8BFF),
    Color(0xFF9BF0F7),
    0,
    'Populer',
  ),
  CostumeItem(
    'syal_hangat',
    'Syal Hangat',
    CostumeCategory.syal,
    Icons.ac_unit_rounded,
    110,
    Color(0xFFFF6B9A),
    Color(0xFFF2F6FF),
    1,
  ),
  CostumeItem(
    'syal_super',
    'Syal Super',
    CostumeCategory.syal,
    Icons.auto_awesome_rounded,
    230,
    Color(0xFF8B5CF6),
    Color(0xFFFFC857),
    2,
  ),
  CostumeItem(
    'syal_neon',
    'Syal Neon',
    CostumeCategory.syal,
    Icons.bolt_rounded,
    140,
    Color(0xFF0F766E),
    Color(0xFFB6F35A),
    3,
  ),
  CostumeItem(
    'syal_naga',
    'Syal Naga',
    CostumeCategory.syal,
    Icons.whatshot_rounded,
    280,
    Color(0xFF7F1D1D),
    Color(0xFFFF8A2B),
    4,
  ),
  CostumeItem(
    'syal_bintang',
    'Syal Bintang',
    CostumeCategory.syal,
    Icons.star_rounded,
    200,
    Color(0xFF1E1B4B),
    Color(0xFFFFC857),
    5,
  ),

  // ── Sayap (6) ──────────────────────────────────────────────
  CostumeItem(
    'sayap_peri',
    'Sayap Peri',
    CostumeCategory.sayap,
    Icons.auto_fix_high_rounded,
    160,
    Color(0xFFFF6B9A),
    Color(0xFF9BF0F7),
    0,
  ),
  CostumeItem(
    'sayap_burung',
    'Sayap Burung',
    CostumeCategory.sayap,
    Icons.flight_rounded,
    240,
    Color(0xFFF2F6FF),
    Color(0xFFB8C7E6),
    1,
  ),
  CostumeItem(
    'sayap_naga',
    'Sayap Naga',
    CostumeCategory.sayap,
    Icons.whatshot_rounded,
    360,
    Color(0xFF7F1D1D),
    Color(0xFFFF8A2B),
    2,
  ),
  CostumeItem(
    'sayap_cahaya',
    'Sayap Cahaya',
    CostumeCategory.sayap,
    Icons.flare_rounded,
    460,
    Color(0xFFFFC857),
    Color(0xFFF2F6FF),
    3,
    'Eksklusif',
    5,
  ),
  CostumeItem(
    'sayap_robot',
    'Sayap Robot',
    CostumeCategory.sayap,
    Icons.smart_toy_rounded,
    300,
    Color(0xFFB8C7E6),
    Color(0xFF38E1F0),
    4,
  ),
  CostumeItem(
    'sayap_void',
    'Sayap Void',
    CostumeCategory.sayap,
    Icons.dark_mode_rounded,
    520,
    Color(0xFF1E1B4B),
    Color(0xFF8B5CF6),
    5,
  ),

  // ── Aksesoris (6) ──────────────────────────────────────────
  CostumeItem(
    'akses_kacamata',
    'Kacamata Kode',
    CostumeCategory.aksesoris,
    Icons.visibility_rounded,
    90,
    Color(0xFF1F2937),
    Color(0xFF38E1F0),
    0,
  ),
  CostumeItem(
    'akses_headphone',
    'Headphone Bass',
    CostumeCategory.aksesoris,
    Icons.headphones_rounded,
    160,
    Color(0xFF7C3AED),
    Color(0xFFFF6B9A),
    1,
    'Populer',
  ),
  CostumeItem(
    'akses_ransel',
    'Ransel Explorer',
    CostumeCategory.aksesoris,
    Icons.backpack_rounded,
    220,
    Color(0xFF8B5A2B),
    Color(0xFFFFC857),
    2,
  ),
  CostumeItem(
    'akses_jam',
    'Jam Waktu',
    CostumeCategory.aksesoris,
    Icons.watch_rounded,
    260,
    Color(0xFFB8C7E6),
    Color(0xFF38E1F0),
    3,
  ),
  CostumeItem(
    'akses_gem',
    'Kristal Energi',
    CostumeCategory.aksesoris,
    Icons.diamond_rounded,
    340,
    Color(0xFF8B5CF6),
    Color(0xFF9BF0F7),
    4,
    'Eksklusif',
    4,
  ),
  CostumeItem(
    'akses_masker',
    'Masker Cyber',
    CostumeCategory.aksesoris,
    Icons.health_and_safety_rounded,
    190,
    Color(0xFF0F172A),
    Color(0xFF4DE3A2),
    5,
  ),
];

/// Pencarian cepat item berdasarkan id.
final Map<String, CostumeItem> kCostumeById = {
  for (final item in kCostumeItems) item.id: item,
};

// ============================================================
// 5. TOKO KARAKTER SCREEN
// ============================================================

/// Tab kategori di Toko Karakter. [category] null berarti tab "Semua".
class _ShopTab {
  final String label;
  final IconData icon;
  final CharacterCategory? category;
  const _ShopTab(this.label, this.icon, this.category);
}

const _kShopTabs = <_ShopTab>[
  _ShopTab('Semua', Icons.grid_view_rounded, null),
  _ShopTab('Basic', Icons.star_rounded, CharacterCategory.basic),
  _ShopTab('Adventure', Icons.explore_rounded, CharacterCategory.adventure),
  _ShopTab('Fantasy', Icons.auto_awesome_rounded, CharacterCategory.fantasy),
  _ShopTab('Warrior', Icons.shield_rounded, CharacterCategory.warrior),
  _ShopTab('Special', Icons.diamond_rounded, CharacterCategory.special),
  _ShopTab(
    'Legendary',
    Icons.workspace_premium_rounded,
    CharacterCategory.legendary,
  ),
];

/// Halaman Toko Karakter dengan layout portrait:
/// header → judul → preview karakter → tab kategori → katalog 2 kolom.
///
/// Setiap kartu adalah satu karakter utuh. Membeli karakter langsung
/// memakainya sebagai tokoh utama di arena; karakter yang sudah dimiliki
/// bisa dipakai ulang kapan saja lewat tombol "Pakai".
class CustomizeScreen extends StatefulWidget {
  /// Berpindah tab dari dalam Toko (mis. membuka Profil).
  final ValueChanged<int> onTab;

  const CustomizeScreen({required this.onTab, super.key});
  @override
  State<CustomizeScreen> createState() => _CustomizeScreenState();
}

class _CustomizeScreenState extends State<CustomizeScreen> {
  CharacterCategory? _category;
  String _selectedId = kCharacters.first.id;

  GameCharacter get _selected =>
      kCharacterById[_selectedId] ?? kCharacters.first;

  List<GameCharacter> _itemsFor(CharacterCategory? category) => category == null
      ? kCharacters
      : kCharacters.where((c) => c.category == category).toList();

  List<GameCharacter> get _visibleItems => _itemsFor(_category);

  void _selectCategory(CharacterCategory? category) {
    final items = _itemsFor(category);
    setState(() {
      _category = category;
      if (!items.any((c) => c.id == _selectedId)) {
        _selectedId = items.first.id;
      }
    });
    GameAudio.instance.playSfx('click');
  }

  Future<void> _onCardTap(GameCharacter character) async {
    setState(() => _selectedId = character.id);
    final progress = GameProgress.instance;
    if (progress.ownsCharacter(character.id)) {
      await progress.useCharacter(character.id);
    }
  }

  void _snack(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: AppText(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _buy(GameCharacter character) async {
    final progress = GameProgress.instance;
    if (progress.ownsCharacter(character.id)) {
      await _use(character);
      return;
    }

    final price = character.price;
    final ok = await progress.buyCharacter(character.id, price);
    if (!mounted) return;
    if (!ok) {
      final enough = progress.coins >= price;
      _snack(
        !enough
            ? 'Koin belum cukup. Butuh ${_groupNum(price)} koin.'
            : 'Karakter ini sudah dimiliki.',
        C.red,
      );
      GameAudio.instance.playSfx('fail');
      return;
    }

    await progress.useCharacter(character.id);
    if (!mounted) return;
    setState(() => _selectedId = character.id);
    GameAudio.instance.playSfx('win');
    _snack('${character.name} dibeli & langsung dipakai!', C.green);
  }

  Future<void> _use(GameCharacter character) async {
    await GameProgress.instance.useCharacter(character.id);
    if (!mounted) return;
    GameAudio.instance.playSfx('click');
    _snack('${character.name} dipakai!', C.cyan);
  }

  void _showPreviewDialog() {
    final progress = GameProgress.instance;
    final selected = _selected;
    final owned = progress.ownsCharacter(selected.id);
    final active = progress.activeCharacterId == selected.id;

    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: .72),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 380,
              maxHeight: MediaQuery.of(dialogContext).size.height * .86,
            ),
            child: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [C.navyCard, C.navyDeep],
                  ),
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: C.navyLine),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .4),
                      blurRadius: 28,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [C.cyan, C.blue],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.visibility_rounded,
                            color: C.navyDeep,
                            size: 21,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const AppText(
                                'Preview Karakter',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 2),
                              AppText(
                                '${selected.name} • ${selected.category.label}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: C.muted,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: C.muted,
                            size: 21,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      height: 320,
                      decoration: BoxDecoration(
                        color: C.navyDeep,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: C.navyLine),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(19),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CustomPaint(painter: _PreviewBackdropPainter()),
                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: CharacterPreview(sprite: selected.sprite),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: AppText(
                        selected.description,
                        style: const TextStyle(
                          color: C.muted,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: AppText(
                            active
                                ? 'Karakter ini sedang dipakai.'
                                : owned
                                ? 'Karakter ini ada di koleksimu.'
                                : 'Pratinjau karakter sebelum membeli.',
                            style: const TextStyle(
                              color: C.muted,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          height: 40,
                          child: BigButton(
                            'TUTUP',
                            C.navyCard2,
                            () => Navigator.pop(dialogContext),
                            icon: Icons.close_rounded,
                            height: 40,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: GameProgress.instance.changes,
      builder: (_, _, _) {
        final progress = GameProgress.instance;
        final selected = _selected;
        final owned = progress.ownsCharacter(selected.id);
        final active = progress.activeCharacterId == selected.id;
        final visible = _visibleItems;

        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _header(progress)),
            SliverToBoxAdapter(child: _titleSection()),
            SliverToBoxAdapter(
              child: _previewPanel(
                selected: selected,
                owned: owned,
                active: active,
              ),
            ),
            SliverToBoxAdapter(child: _categoryTabs()),
            SliverToBoxAdapter(child: _catalogHeader(visible.length)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: .68,
                ),
                delegate: SliverChildBuilderDelegate(
                  (_, index) => _characterCard(visible[index], progress),
                  childCount: visible.length,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ── HEADER: saldo koin / diamond, suara, profil ─────────────
  Widget _header(GameProgress progress) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 4, 0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 350;
          return Row(
            children: [
              _currencyChip(
                Icons.monetization_on_rounded,
                C.gold,
                progress.coins,
                'KOIN',
                compact: compact,
              ),
              const SizedBox(width: 7),
              _currencyChip(
                Icons.diamond_rounded,
                C.cyan,
                progress.diamonds,
                'DIAMOND',
                compact: compact,
              ),
              const Spacer(),
              ValueListenableBuilder<int>(
                valueListenable: GameAudio.instance.changes,
                builder: (_, _, _) => _roundButton(
                  GameAudio.instance.soundOn
                      ? Icons.volume_up_rounded
                      : Icons.volume_off_rounded,
                  () => GameAudio.instance.setSoundOn(
                    !GameAudio.instance.soundOn,
                  ),
                ),
              ),
              const SizedBox(width: 7),
              _profileButton(),
            ],
          );
        },
      ),
    );
  }

  Widget _currencyChip(
    IconData icon,
    Color color,
    int value,
    String label, {
    required bool compact,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 9,
        vertical: compact ? 7 : 7,
      ),
      decoration: BoxDecoration(
        color: C.navyCard,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: C.navyLine),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: compact ? 21 : 24,
            height: compact ? 21 : 24,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .14),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: compact ? 12 : 14, color: color),
          ),
          const SizedBox(width: 6),
          if (compact)
            AppText(
              _groupNum(value),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            )
          else
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  label,
                  style: const TextStyle(
                    color: C.dim,
                    fontSize: 7.5,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 2),
                AppText(
                  _groupNum(value),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _roundButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: C.navyCard,
          shape: BoxShape.circle,
          border: Border.all(color: C.navyLine),
        ),
        child: Icon(icon, size: 18, color: C.cyanSoft),
      ),
    );
  }

  Widget _profileButton() {
    return GestureDetector(
      onTap: () => widget.onTab(3),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(colors: [C.cyan, C.blue]),
          boxShadow: [
            BoxShadow(
              color: C.cyan.withValues(alpha: .3),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipOval(
          child: Image.asset(
            'assets/images/karakter_kepala.png',
            fit: BoxFit.cover,
            width: 36,
            height: 36,
            errorBuilder: (_, _, _) =>
                const CustomPaint(painter: _KodiFacePainter()),
          ),
        ),
      ),
    );
  }

  // ── JUDUL TOKO ──────────────────────────────────────────────
  Widget _titleSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 17, 16, 0),
      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [C.cyan, C.blue],
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: C.cyan.withValues(alpha: .3),
                  blurRadius: 16,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const Icon(
              Icons.groups_rounded,
              color: C.navyDeep,
              size: 25,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  'Toko Karakter',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -.5,
                    height: 1.05,
                  ),
                ),
                SizedBox(height: 4),
                AppText(
                  'Pilih karakter petualanganmu!',
                  maxLines: 2,
                  style: TextStyle(
                    color: C.muted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── PREVIEW KARAKTER ────────────────────────────────────────
  Widget _previewPanel({
    required GameCharacter selected,
    required bool owned,
    required bool active,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 0),
      child: Container(
        height: 296,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF111D40), C.navyDeep],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: C.navyLine),
          boxShadow: [
            BoxShadow(
              color: C.cyan.withValues(alpha: .08),
              blurRadius: 26,
              spreadRadius: -8,
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: .28),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(23),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(painter: _PreviewBackdropPainter()),
              Positioned(
                left: 12,
                right: 12,
                top: 12,
                child: Row(
                  children: [
                    _statusChip(owned: owned, active: active),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: C.navyCard.withValues(alpha: .82),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: C.navyLine),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            selected.category.icon,
                            size: 12,
                            color: C.cyanSoft,
                          ),
                          const SizedBox(width: 4),
                          AppText(
                            selected.category.label.toUpperCase(),
                            style: const TextStyle(
                              color: C.cyanSoft,
                              fontSize: 8.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: .8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Positioned.fill(
                top: 38,
                bottom: 58,
                left: 10,
                right: 10,
                child: CharacterPreview(sprite: selected.sprite),
              ),
              Positioned(
                left: 14,
                right: 14,
                bottom: 12,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppText(
                            selected.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 3),
                          AppText(
                            active
                                ? 'Sedang dipakai'
                                : owned
                                ? 'Ada di koleksi'
                                : '${_groupNum(selected.price)} koin',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: owned ? C.cyan : C.gold,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _previewButton(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusChip({required bool owned, required bool active}) {
    final color = active ? C.cyan : (owned ? C.cyanSoft : C.gold);
    final icon = active
        ? Icons.check_circle_rounded
        : (owned ? Icons.inventory_2_rounded : Icons.auto_awesome_rounded);
    final label = active ? 'DIGUNAKAN' : (owned ? 'DIMILIKI' : 'PREVIEW');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: .55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          AppText(
            label,
            style: TextStyle(
              color: color,
              fontSize: 8.5,
              fontWeight: FontWeight.w900,
              letterSpacing: .8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _previewButton() {
    return GestureDetector(
      onTap: _showPreviewDialog,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: C.cyan.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: C.cyan.withValues(alpha: .6)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.visibility_rounded, size: 15, color: C.cyan),
            SizedBox(width: 5),
            AppText(
              'Preview',
              style: TextStyle(
                color: C.cyan,
                fontSize: 10.5,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── TAB KATEGORI ────────────────────────────────────────────
  Widget _categoryTabs() {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: SizedBox(
        height: 40,
        child: ListView.separated(
          key: const ValueKey('shop_category_tabs'),
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: _kShopTabs.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (_, index) {
            final tab = _kShopTabs[index];
            final active = _category == tab.category;
            return GestureDetector(
              onTap: () => _selectCategory(tab.category),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 13),
                decoration: BoxDecoration(
                  gradient: active
                      ? const LinearGradient(colors: [C.cyan, C.blue])
                      : null,
                  color: active ? null : C.navyCard,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: active ? Colors.transparent : C.navyLine,
                  ),
                  boxShadow: active
                      ? [
                          BoxShadow(
                            color: C.cyan.withValues(alpha: .28),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      tab.icon,
                      size: 14,
                      color: active ? C.navyDeep : C.dim,
                    ),
                    const SizedBox(width: 5),
                    AppText(
                      tab.label,
                      style: TextStyle(
                        color: active ? C.navyDeep : C.muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ── JUDUL KATALOG ───────────────────────────────────────────
  Widget _catalogHeader(int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 17, 16, 10),
      child: Row(
        children: [
          const Expanded(
            child: AppText(
              'Katalog Karakter',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: C.cyan.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: C.cyan.withValues(alpha: .3)),
            ),
            child: AppText(
              '$count KARAKTER',
              style: const TextStyle(
                color: C.cyan,
                fontSize: 8.5,
                fontWeight: FontWeight.w900,
                letterSpacing: .6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── KARTU KARAKTER ──────────────────────────────────────────
  Widget _characterCard(GameCharacter character, GameProgress progress) {
    final selected = character.id == _selectedId;
    final owned = progress.ownsCharacter(character.id);
    final active = progress.activeCharacterId == character.id;

    return GestureDetector(
      onTap: () => _onCardTap(character),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: selected
                ? const [C.navyCard2, C.navyCard]
                : const [C.navyCard, Color(0xFF111B3B)],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? C.cyan : C.navyLine,
            width: selected ? 2 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: C.cyan.withValues(alpha: .18),
                    blurRadius: 18,
                    spreadRadius: -4,
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .18),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _cardArt(character),
                    if (character.badge != null)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: _badge(character.badge!),
                      ),
                    if (active)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: C.cyan.withValues(alpha: .18),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: C.cyan.withValues(alpha: .7),
                            ),
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            size: 14,
                            color: C.cyan,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                decoration: BoxDecoration(
                  color: C.navyDeep.withValues(alpha: .72),
                  border: Border(
                    top: BorderSide(color: C.navyLine.withValues(alpha: .8)),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 28,
                      child: AppText(
                        character.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                          height: 1.18,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    AppText(
                      character.category.label.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: C.dim,
                        fontSize: 8,
                        fontWeight: FontWeight.w900,
                        letterSpacing: .7,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          owned
                              ? (active
                                    ? Icons.check_circle_rounded
                                    : Icons.inventory_2_rounded)
                              : Icons.monetization_on_rounded,
                          size: 13,
                          color: owned ? C.cyan : C.gold,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: AppText(
                            owned
                                ? (active ? 'Digunakan' : 'Dimiliki')
                                : _groupNum(character.price),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: owned ? C.cyan : C.gold,
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        _cardAction(character, owned, active),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cardArt(GameCharacter character) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            character.baseColor.withValues(alpha: .34),
            C.navyDeep.withValues(alpha: .16),
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 8, 6, 4),
              child: Image.asset(
                character.sprite,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.medium,
                errorBuilder: (_, _, _) => Icon(
                  Icons.person_rounded,
                  color: character.accentColor,
                  size: 46,
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 6,
            child: Center(
              child: Container(
                width: 54,
                height: 9,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: .28),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(String badge) {
    final special =
        badge.toLowerCase() == 'legendaris' ||
        badge.toLowerCase() == 'spesial';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: special
              ? const [C.purple, C.cyan]
              : const [C.gold, C.orange],
        ),
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: (special ? C.purple : C.gold).withValues(alpha: .3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: AppText(
        badge.toUpperCase(),
        style: TextStyle(
          color: special ? Colors.white : C.navyDeep,
          fontSize: 7,
          fontWeight: FontWeight.w900,
          letterSpacing: .4,
        ),
      ),
    );
  }

  Widget _cardAction(GameCharacter character, bool owned, bool active) {
    final label = owned ? (active ? 'Dipakai' : 'Pakai') : 'Beli';
    return GestureDetector(
      onTap: active
          ? null
          : () {
              if (owned) {
                _use(character);
              } else {
                _buy(character);
              }
            },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          gradient: !owned
              ? const LinearGradient(colors: [C.gold, C.orange])
              : owned && !active
              ? const LinearGradient(colors: [C.cyan, C.blue])
              : null,
          color: owned && active ? C.cyan.withValues(alpha: .1) : null,
          borderRadius: BorderRadius.circular(8),
          border: owned && active
              ? Border.all(color: C.cyan.withValues(alpha: .35))
              : null,
        ),
        child: AppText(
          label,
          style: TextStyle(
            color: owned && active ? C.cyan : C.navyDeep,
            fontSize: 9,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

// ============================================================
// LATAR PREVIEW
// ============================================================

class _PreviewBackdropPainter extends CustomPainter {
  const _PreviewBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * .55);
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          C.cyan.withValues(alpha: .16),
          C.blue.withValues(alpha: .06),
          Colors.transparent,
        ],
        stops: const [0, .42, 1],
      ).createShader(Rect.fromCircle(center: center, radius: size.width * .56));
    canvas.drawRect(Offset.zero & size, glow);

    final line = Paint()
      ..color = C.cyan.withValues(alpha: .055)
      ..strokeWidth = 1;
    final step = math.max(22.0, size.width / 14);
    for (double x = -size.height; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x + size.height, size.height), line);
    }
    for (double y = size.height * .55; y < size.height; y += step * .55) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height * .84),
        width: size.width * .82,
        height: size.height * .19,
      ),
      Paint()..color = C.cyan.withValues(alpha: .06),
    );

    final star = Paint()..color = C.cyanSoft.withValues(alpha: .45);
    const fractions = <Offset>[
      Offset(.12, .2),
      Offset(.22, .74),
      Offset(.82, .18),
      Offset(.9, .62),
      Offset(.16, .52),
      Offset(.76, .42),
    ];
    for (final fraction in fractions) {
      canvas.drawCircle(
        Offset(size.width * fraction.dx, size.height * fraction.dy),
        1.2,
        star,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PreviewBackdropPainter oldDelegate) => false;
}
