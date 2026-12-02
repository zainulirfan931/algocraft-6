import 'package:flutter/material.dart';

// ============================================================
// G. KATALOG KARAKTER — satu tokoh utuh per produk
// ============================================================
//
// Toko AlgoCraft sekarang menjual **karakter utuh**, bukan potongan kostum
// terpisah. Setiap [GameCharacter] sudah membawa kostum & aksesoris
// bawaannya sendiri di dalam satu sprite transparan, jadi memilih karakter
// langsung mengubah tampilan tokoh utama di arena — tanpa perlu memasang
// item satu per satu.
//
// Sumber gambar: `assets/source_images/10 karakter.png` (dipotong menjadi
// `karakter_1.png` … `karakter_10.png`) ditambah Kodi bawaan
// (`karakter_depan.png`). Lembar sumber tidak ikut dibundel ke APK.

/// Kategori karakter di Toko Karakter.
enum CharacterCategory {
  basic('Basic', Icons.star_rounded),
  adventure('Adventure', Icons.explore_rounded),
  fantasy('Fantasy', Icons.auto_awesome_rounded),
  warrior('Warrior', Icons.shield_rounded),
  special('Special', Icons.diamond_rounded),
  legendary('Legendary', Icons.workspace_premium_rounded);

  final String label;
  final IconData icon;
  const CharacterCategory(this.label, this.icon);
}

/// Satu karakter lengkap yang dijual di Toko Karakter.
class GameCharacter {
  final String id;
  final String name;
  final CharacterCategory category;

  /// Path sprite transparan karakter (mis. `assets/images/karakter_1.png`).
  final String sprite;

  /// Deskripsi singkat untuk kartu & dialog pratinjau.
  final String description;

  /// Harga koin. `0` berarti karakter bawaan (gratis & langsung dimiliki).
  final int price;

  final Color baseColor;
  final Color accentColor;

  /// Label kecil di kartu: "Starter" / "Populer" / "Legendaris".
  final String? badge;

  const GameCharacter({
    required this.id,
    required this.name,
    required this.category,
    required this.sprite,
    required this.description,
    this.price = 0,
    required this.baseColor,
    required this.accentColor,
    this.badge,
  });

  /// Karakter bawaan yang gratis dan selalu dimiliki pemain baru.
  bool get isFree => price <= 0;
}

/// Id karakter bawaan yang selalu dimiliki pemain.
const String kStarterCharacterId = 'kodi';

/// Sprite karakter bawaan (dipakai arena sebelum pemain memilih karakter).
const String kStarterCharacterSprite = 'assets/images/karakter_depan.png';

/// Katalog lengkap Toko Karakter: Kodi bawaan + 10 karakter dari
/// `assets/source_images/10 karakter.png`.
const kCharacters = <GameCharacter>[
  GameCharacter(
    id: kStarterCharacterId,
    name: 'Kodi',
    category: CharacterCategory.basic,
    sprite: kStarterCharacterSprite,
    description:
        'Robot petualang bawaan AlgoCraft. Selalu siap menemani latihan '
        'koding pertamamu.',
    price: 0,
    baseColor: Color(0xFF1E9BF0),
    accentColor: Color(0xFF35E0FF),
    badge: 'Starter',
  ),
  GameCharacter(
    id: 'karakter_1',
    name: 'Petualang Biru',
    category: CharacterCategory.basic,
    sprite: 'assets/images/karakter_1.png',
    description: 'Penjelajah santai dengan pakaian biru yang rapi dan tenang.',
    price: 300,
    baseColor: Color(0xFF7C7F9D),
    accentColor: Color(0xFFB9C3F0),
  ),
  GameCharacter(
    id: 'karakter_2',
    name: 'Petualang Merah',
    category: CharacterCategory.basic,
    sprite: 'assets/images/karakter_2.png',
    description: 'Berani dan ceria dengan pakaian merah menyala.',
    price: 400,
    baseColor: Color(0xFFBC6E64),
    accentColor: Color(0xFFFFB4A6),
  ),
  GameCharacter(
    id: 'karakter_3',
    name: 'Penjelajah Gurun',
    category: CharacterCategory.adventure,
    sprite: 'assets/images/karakter_3.png',
    description: 'Tahan panas dan siap menjelajah gurun yang luas.',
    price: 600,
    baseColor: Color(0xFFE29E2C),
    accentColor: Color(0xFFFFD27A),
    badge: 'Populer',
  ),
  GameCharacter(
    id: 'karakter_4',
    name: 'Petualang Rimba',
    category: CharacterCategory.adventure,
    sprite: 'assets/images/karakter_4.png',
    description: 'Ahli bertahan hidup di tengah lebatnya hutan rimba.',
    price: 750,
    baseColor: Color(0xFF97A394),
    accentColor: Color(0xFFD6E3C8),
  ),
  GameCharacter(
    id: 'karakter_5',
    name: 'Penyihir Ungu',
    category: CharacterCategory.fantasy,
    sprite: 'assets/images/karakter_5.png',
    description: 'Menguasai sihir ungu yang misterius dan memukau.',
    price: 950,
    baseColor: Color(0xFF996887),
    accentColor: Color(0xFFE3A6D0),
  ),
  GameCharacter(
    id: 'karakter_6',
    name: 'Penjaga Hutan',
    category: CharacterCategory.fantasy,
    sprite: 'assets/images/karakter_6.png',
    description: 'Menjaga keseimbangan alam dengan sihir hutan kuno.',
    price: 1100,
    baseColor: Color(0xFF827E3C),
    accentColor: Color(0xFFD8D28A),
  ),
  GameCharacter(
    id: 'karakter_7',
    name: 'Ksatria Merah',
    category: CharacterCategory.warrior,
    sprite: 'assets/images/karakter_7.png',
    description: 'Petarung gagah dengan baju zirah merah yang kokoh.',
    price: 1400,
    baseColor: Color(0xFFA74642),
    accentColor: Color(0xFFFF8A7A),
  ),
  GameCharacter(
    id: 'karakter_8',
    name: 'Penjaga Perisai',
    category: CharacterCategory.warrior,
    sprite: 'assets/images/karakter_8.png',
    description: 'Pertahanan tak tergoyahkan dengan perisai besar.',
    price: 1650,
    baseColor: Color(0xFFA27256),
    accentColor: Color(0xFFE7B98E),
  ),
  GameCharacter(
    id: 'karakter_9',
    name: 'Ninja Bayangan',
    category: CharacterCategory.special,
    sprite: 'assets/images/karakter_9.png',
    description: 'Bergerak tanpa suara di balik gelapnya bayangan.',
    price: 2200,
    baseColor: Color(0xFFB66657),
    accentColor: Color(0xFFF0A28E),
    badge: 'Spesial',
  ),
  GameCharacter(
    id: 'karakter_10',
    name: 'Raja Naga',
    category: CharacterCategory.legendary,
    sprite: 'assets/images/karakter_10.png',
    description: 'Penguasa langit dengan kekuatan naga emas yang legendaris.',
    price: 3000,
    baseColor: Color(0xFFBF8747),
    accentColor: Color(0xFFFFD98A),
    badge: 'Legendaris',
  ),
];

/// Pencarian karakter berdasarkan id.
final Map<String, GameCharacter> kCharacterById = {
  for (final character in kCharacters) character.id: character,
};

/// Karakter bawaan (selalu ada di katalog).
GameCharacter get kStarterCharacter =>
    kCharacterById[kStarterCharacterId] ?? kCharacters.first;
