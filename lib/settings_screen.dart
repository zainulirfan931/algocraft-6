part of 'main.dart';

/// Membuka panel Pengaturan dari ikon gear di beranda.
Future<void> showSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: .68),
    builder: (_) => const _SettingsSheet(),
  );
}

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context) {
    final audio = GameAudio.instance;
    return SafeArea(
      top: false,
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(12),
          constraints: const BoxConstraints(maxWidth: 430),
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
                color: Colors.black.withValues(alpha: .45),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: ValueListenableBuilder<int>(
            valueListenable: audio.changes,
            builder: (context, _, _) => ValueListenableBuilder<int>(
              valueListenable: AppLang.instance.changes,
              builder: (context, _, _) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _header(context),
                    const SizedBox(height: 16),
                    _sectionLabel('Bahasa'),
                    const SizedBox(height: 8),
                    _languageOptions(),
                    const SizedBox(height: 18),
                    _sectionLabel('Suara'),
                    const SizedBox(height: 8),
                    _soundCard(context, audio),
                    const SizedBox(height: 18),
                    _aboutCard(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [C.cyan, Color(0xFF2AA8FF)]),
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(
            Icons.settings_rounded,
            color: C.navyDeep,
            size: 22,
          ),
        ),
        const SizedBox(width: 11),
        const Expanded(
          child: AppText(
            'Pengaturan',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .07),
              shape: BoxShape.circle,
              border: Border.all(color: C.navyLine),
            ),
            child: const Icon(
              Icons.close_rounded,
              color: C.muted,
              size: 18,
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionLabel(String text) {
    return AppText(
      text,
      style: const TextStyle(
        color: C.cyan,
        fontSize: 9.5,
        fontWeight: FontWeight.w900,
        letterSpacing: .9,
      ),
    );
  }

  Widget _languageOptions() {
    return Row(
      children: [
        Expanded(child: _languageOption('Indonesia', false)),
        const SizedBox(width: 8),
        Expanded(child: _languageOption('English', true)),
      ],
    );
  }

  Widget _languageOption(String label, bool english) {
    final active = AppLang.instance.isEnglish == english;
    return GestureDetector(
      onTap: () => AppLang.instance.setEnglish(english),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: active
              ? C.cyan.withValues(alpha: .16)
              : Colors.white.withValues(alpha: .04),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active ? C.cyan : C.navyLine,
            width: active ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? C.cyan : Colors.white.withValues(alpha: .07),
                borderRadius: BorderRadius.circular(8),
              ),
              child: AppText(
                english ? 'EN' : 'ID',
                translate: false,
                style: TextStyle(
                  color: active ? C.navyDeep : C.muted,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppText(
                label,
                translate: false,
                style: TextStyle(
                  color: active ? Colors.white : C.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (active)
              const Icon(Icons.check_circle_rounded, color: C.cyan, size: 17),
          ],
        ),
      ),
    );
  }

  Widget _soundCard(BuildContext context, GameAudio audio) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .04),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: C.navyLine),
      ),
      child: Column(
        children: [
          _toggleRow('Musik', audio.musicOn, audio.setMusicOn),
          _volumeRow(
            context,
            'Volume Musik',
            audio.musicVolume,
            audio.musicOn,
            audio.setMusicVolume,
          ),
          const Divider(color: C.navyLine, height: 18),
          _toggleRow('Efek Suara', audio.sfxOn, audio.setSfxOn),
          _volumeRow(
            context,
            'Volume Efek',
            audio.sfxVolume,
            audio.sfxOn,
            audio.setSfxVolume,
          ),
        ],
      ),
    );
  }

  Widget _toggleRow(String label, bool value, ValueChanged<bool> onChanged) {
    return Row(
      children: [
        Expanded(
          child: AppText(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Switch(value: value, onChanged: onChanged),
      ],
    );
  }

  Widget _volumeRow(
    BuildContext context,
    String label,
    double value,
    bool enabled,
    ValueChanged<double> onChanged,
  ) {
    final pct = (value * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: AppText(
                label,
                style: TextStyle(
                  color: enabled ? C.muted : C.dim,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            AppText(
              '$pct%',
              translate: false,
              style: TextStyle(
                color: enabled ? C.cyanSoft : C.dim,
                fontSize: 10.5,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 3,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
          ),
          child: Slider(
            value: value.clamp(0, 1),
            onChanged: enabled ? onChanged : null,
            activeColor: C.cyan,
            inactiveColor: C.navyLine,
          ),
        ),
      ],
    );
  }

  Widget _aboutCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .04),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: C.navyLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline_rounded, color: C.cyan, size: 17),
              const SizedBox(width: 7),
              const AppText(
                'Tentang',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              AppText(
                'v$kAppVersion',
                translate: false,
                style: const TextStyle(
                  color: C.cyanSoft,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          const AppText(
            'Belajar algoritma sambil bermain',
            style: TextStyle(
              color: C.muted,
              fontSize: 11,
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 3),
          const AppText(
            'Pengaturan disimpan otomatis',
            style: TextStyle(
              color: C.dim,
              fontSize: 10,
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
