part of 'main.dart';

// ============================================================
// 4. PROFIL PETUALANG
// ============================================================

/// Halaman profil pemain: identitas, statistik, perjalanan level,
/// koleksi kostum, dan pencapaian. Semua data diambil dari [GameProgress]
/// dan otomatis diperbarui lewat [GameProgress.changes].
class ProfileScreen extends StatelessWidget {
  /// Berpindah tab dari dalam Profil (mis. membuka Toko Kostum).
  final ValueChanged<int> onTab;

  const ProfileScreen({required this.onTab, super.key});

  int get _maxStars => kLevels.fold<int>(0, (a, l) => a + l.starTarget);

  Map<CostumeCategory, CostumeItem> _equippedSet(GameProgress progress) {
    final set = <CostumeCategory, CostumeItem>{};
    for (final category in CostumeCategory.values) {
      final id = progress.equippedId(category.name);
      final item = id == null ? null : kCostumeById[id];
      if (item != null) set[category] = item;
    }
    return set;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: GameProgress.instance.changes,
      builder: (_, _, _) {
        final progress = GameProgress.instance;
        return Column(
          children: [
            _header(context),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _heroCard(context, progress),
                    const SizedBox(height: 14),
                    _statsGrid(progress),
                    const SizedBox(height: 22),
                    _sectionTitle(
                      'Perjalanan Level',
                      trailing: '${progress.completedLevels}/${kLevels.length}',
                    ),
                    const SizedBox(height: 10),
                    _levelJourney(context, progress),
                    const SizedBox(height: 22),
                    _sectionTitle(
                      'Koleksi Kostum',
                      trailing:
                          '${progress.ownedCount}/${kCostumeItems.length}',
                    ),
                    const SizedBox(height: 10),
                    _collectionCard(context, progress),
                    const SizedBox(height: 22),
                    _sectionTitle('Pencapaian'),
                    const SizedBox(height: 10),
                    _achievements(progress),
                    const SizedBox(height: 20),
                    _footer(context),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ── HEADER ──────────────────────────────────────────────────
  Widget _header(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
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
              Icons.person_rounded,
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
                  'Profil Petualang',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -.4,
                    height: 1.05,
                  ),
                ),
                SizedBox(height: 4),
                AppText(
                  'Profil pemain dan progres petualanganmu',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
          _roundIcon(Icons.settings_rounded, () => showSettingsSheet(context)),
        ],
      ),
    );
  }

  Widget _roundIcon(IconData icon, VoidCallback onTap) {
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

  // ── KARTU IDENTITAS ────────────────────────────────────────
  Widget _heroCard(BuildContext context, GameProgress progress) {
    final equipped = _equippedSet(progress);
    final rank = _rankName(progress.xp);
    final next = _nextRankXp(progress.xp);
    final floor = _rankFloor(progress.xp);
    final ratio = next == null
        ? 1.0
        : ((progress.xp - floor) / (next - floor)).clamp(0.0, 1.0).toDouble();

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 15),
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
            color: Colors.black.withValues(alpha: .3),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(
            height: 190,
            width: double.infinity,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const CustomPaint(painter: _PreviewBackdropPainter()),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: CharacterPreview(equipped: equipped),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Expanded(
                child: AppText(
                  progress.playerName,
                  translate: false,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -.3,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => _editName(context),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .06),
                    shape: BoxShape.circle,
                    border: Border.all(color: C.navyLine),
                  ),
                  child: const Icon(
                    Icons.edit_rounded,
                    size: 16,
                    color: C.cyanSoft,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: C.cyan.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: C.cyan.withValues(alpha: .4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.workspace_premium_rounded,
                      size: 13,
                      color: C.cyan,
                    ),
                    const SizedBox(width: 5),
                    AppText(
                      rank,
                      style: const TextStyle(
                        color: C.cyanSoft,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: .3,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              AppText(
                next == null
                    ? '${_groupNum(progress.xp)} XP'
                    : '${_groupNum(progress.xp)} / ${_groupNum(next)} XP',
                translate: false,
                style: const TextStyle(
                  color: C.muted,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 7,
              backgroundColor: C.navyLine,
              valueColor: const AlwaysStoppedAnimation(C.cyan),
            ),
          ),
        ],
      ),
    );
  }

  String _rankName(int xp) {
    if (xp >= 1000) return 'Master Algoritma';
    if (xp >= 500) return 'Pembangun';
    if (xp >= 200) return 'Penjelajah';
    return 'Pemula';
  }

  int _rankFloor(int xp) {
    if (xp >= 1000) return 1000;
    if (xp >= 500) return 500;
    if (xp >= 200) return 200;
    return 0;
  }

  int? _nextRankXp(int xp) {
    if (xp < 200) return 200;
    if (xp < 500) return 500;
    if (xp < 1000) return 1000;
    return null;
  }

  Future<void> _editName(BuildContext context) async {
    final progress = GameProgress.instance;
    var draft = progress.playerName;
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: C.navyCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: C.navyLine),
        ),
        title: const AppText(
          'Ubah Nama',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        content: TextFormField(
          initialValue: progress.playerName,
          autofocus: true,
          maxLength: 16,
          textCapitalization: TextCapitalization.words,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
          decoration: InputDecoration(
            labelText: AppLang.instance.translate('Nama pemain'),
            labelStyle: const TextStyle(color: C.muted),
            counterStyle: const TextStyle(color: C.dim),
            filled: true,
            fillColor: C.navyDeep,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: C.navyLine),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: C.cyan, width: 1.4),
            ),
          ),
          onChanged: (value) => draft = value,
          onFieldSubmitted: (value) => Navigator.pop(dialogContext, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const AppText(
              'Batal',
              style: TextStyle(color: C.muted, fontWeight: FontWeight.w800),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, draft),
            child: const AppText(
              'Simpan',
              style: TextStyle(color: C.cyan, fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
    if (result != null) {
      await progress.setPlayerName(result);
    }
  }

  // ── STATISTIK ───────────────────────────────────────────────
  Widget _statsGrid(GameProgress progress) {
    final stats = <({IconData icon, Color color, String value, String label})>[
      (
        icon: Icons.star_rounded,
        color: C.gold,
        value: '${progress.totalStars} / $_maxStars',
        label: 'Total Bintang',
      ),
      (
        icon: Icons.flag_rounded,
        color: C.green,
        value: '${progress.completedLevels} / ${kLevels.length}',
        label: 'Level Selesai',
      ),
      (
        icon: Icons.bolt_rounded,
        color: C.orangePop,
        value: _groupNum(progress.xp),
        label: 'XP',
      ),
      (
        icon: Icons.monetization_on_rounded,
        color: C.gold,
        value: _groupNum(progress.coins),
        label: 'Koin',
      ),
      (
        icon: Icons.diamond_rounded,
        color: C.cyan,
        value: _groupNum(progress.diamonds),
        label: 'Diamond',
      ),
      (
        icon: Icons.checkroom_rounded,
        color: C.pink,
        value: '${progress.ownedCount} / ${kCostumeItems.length}',
        label: 'Kostum Dimiliki',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 16) / 3;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final stat in stats)
              SizedBox(
                width: width,
                child: _statTile(stat.icon, stat.color, stat.value, stat.label),
              ),
          ],
        );
      },
    );
  }

  Widget _statTile(IconData icon, Color color, String value, String label) {
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 10, 9, 9),
      decoration: BoxDecoration(
        color: C.navyCard,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: C.navyLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 27,
            height: 27,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 15, color: color),
          ),
          const SizedBox(height: 7),
          AppText(
            value,
            translate: false,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
          const SizedBox(height: 4),
          AppText(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: C.muted,
              fontSize: 8.5,
              fontWeight: FontWeight.w700,
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }

  // ── JUDUL BAGIAN ────────────────────────────────────────────
  Widget _sectionTitle(String title, {String? trailing}) {
    return Row(
      children: [
        Expanded(
          child: AppText(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w900,
              letterSpacing: -.2,
            ),
          ),
        ),
        if (trailing != null)
          AppText(
            trailing,
            translate: false,
            style: const TextStyle(
              color: C.cyan,
              fontSize: 11,
              fontWeight: FontWeight.w900,
            ),
          ),
      ],
    );
  }

  // ── PERJALANAN LEVEL ────────────────────────────────────────
  Widget _levelJourney(BuildContext context, GameProgress progress) {
    return SizedBox(
      height: 98,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: kLevels.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final level = kLevels[index];
          final stars = progress.starsOf(level.number);
          final unlocked = progress.isUnlocked(level.number);
          return GestureDetector(
            onTap: unlocked
                ? () => Navigator.push(
                    context,
                    playfulRoute(ChallengeScreen(level: level)),
                  )
                : null,
            child: Container(
              width: 64,
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                color: unlocked
                    ? C.navyCard
                    : C.navyCard.withValues(alpha: .55),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: unlocked
                      ? C.navyLine
                      : Colors.white.withValues(alpha: .05),
                ),
              ),
              child: Column(
                children: [
                  AppText(
                    '${level.number}',
                    translate: false,
                    style: TextStyle(
                      color: unlocked ? Colors.white : C.dim,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      height: 1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < level.starTarget; i++)
                        Icon(
                          i < stars
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          size: 11,
                          color: i < stars ? C.gold : C.dim,
                        ),
                    ],
                  ),
                  const Spacer(),
                  Icon(
                    unlocked ? Icons.play_arrow_rounded : Icons.lock_rounded,
                    size: 15,
                    color: unlocked ? C.cyan : C.dim,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ── KOLEKSI KOSTUM ──────────────────────────────────────────
  Widget _collectionCard(BuildContext context, GameProgress progress) {
    final equipped = _equippedSet(progress);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: C.navyCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: C.navyLine),
      ),
      child: Column(
        children: [
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final category in CostumeCategory.values)
                _collectionChip(category, equipped[category]),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: BigButton(
              'Buka Toko Kostum',
              C.blue,
              () => onTab(2),
              icon: Icons.storefront_rounded,
              height: 44,
            ),
          ),
        ],
      ),
    );
  }

  Widget _collectionChip(CostumeCategory category, CostumeItem? item) {
    final color = item?.baseColor ?? C.navyLine;
    return Container(
      width: 158,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: .35)),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .16),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              category.icon,
              size: 15,
              color: item?.accentColor ?? C.dim,
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  category.label,
                  style: const TextStyle(
                    color: C.dim,
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .4,
                  ),
                ),
                const SizedBox(height: 2),
                AppText(
                  item?.name ?? 'Belum dipakai',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: item == null ? C.muted : Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── PENCAPAIAN ──────────────────────────────────────────────
  Widget _achievements(GameProgress progress) {
    final achievements =
        <({IconData icon, String title, String description, bool done})>[
          (
            icon: Icons.flag_rounded,
            title: 'Langkah Pertama',
            description: 'Selesaikan Level 1',
            done: progress.starsOf(1) > 0,
          ),
          (
            icon: Icons.cut_rounded,
            title: 'Penebang Pertama',
            description: 'Selesaikan Level 3',
            done: progress.starsOf(3) > 0,
          ),
          (
            icon: Icons.content_cut_rounded,
            title: 'Tukang Cukur',
            description: 'Selesaikan Level 4',
            done: progress.starsOf(4) > 0,
          ),
          (
            icon: Icons.carpenter_rounded,
            title: 'Arsitek Rumah',
            description: 'Selesaikan Level 6',
            done: progress.starsOf(6) > 0,
          ),
          (
            icon: Icons.star_rounded,
            title: 'Bintang Sempurna',
            description: 'Raih 3 bintang di semua level',
            done: progress.totalStars >= _maxStars,
          ),
          (
            icon: Icons.checkroom_rounded,
            title: 'Kolektor',
            description: 'Miliki 10 kostum',
            done: progress.ownedCount >= 10,
          ),
        ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 8) / 2;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final achievement in achievements)
              SizedBox(
                width: width,
                child: _achievementTile(
                  achievement.icon,
                  achievement.title,
                  achievement.description,
                  achievement.done,
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _achievementTile(
    IconData icon,
    String title,
    String description,
    bool done,
  ) {
    return Container(
      constraints: const BoxConstraints(minHeight: 72),
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: done
            ? C.gold.withValues(alpha: .08)
            : Colors.white.withValues(alpha: .03),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: done ? C.gold.withValues(alpha: .38) : C.navyLine,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: (done ? C.gold : C.dim).withValues(alpha: .14),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              done ? icon : Icons.lock_rounded,
              size: 16,
              color: done ? C.gold : C.dim,
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: done ? Colors.white : C.muted,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 3),
                AppText(
                  description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: done ? C.muted : C.dim,
                    fontSize: 8.5,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── FOOTER ──────────────────────────────────────────────────
  Widget _footer(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .035),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: C.navyLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppText(
            'AlgoCraft v$kAppVersion',
            translate: false,
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 3),
          const AppText(
            'Semua progres tersimpan otomatis',
            maxLines: 2,
            style: TextStyle(
              color: C.muted,
              fontSize: 9,
              fontWeight: FontWeight.w600,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: BigButton(
              'Pengaturan',
              C.navyCard2,
              () => showSettingsSheet(context),
              icon: Icons.settings_rounded,
              height: 40,
            ),
          ),
        ],
      ),
    );
  }
}
