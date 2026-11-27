# AlgoCraft 1.2.0

Game edukasi algoritma berbasis blok kode untuk anak. Pemain menyusun perintah
seperti `gerak_maju()`, `belok_kanan()`, `ulangi_blok()`, `destroy()`, `shear()`,
dan `place()` untuk membantu robot Kodi menyelesaikan misi di tujuh level.

Versi **1.2.0** menambahkan aset visual dan animasi tanpa mengubah logika
permainan, progres, atau penilaian bintang.

## Fitur visual 1.2.0

- Delapan pose robot Kodi: diam, berjalan, lompat, menebang, mencukur, membangun,
  berhasil, dan gagal.
- Kostum yang sedang dipakai benar-benar terpasang di tubuh Kodi: baju menutupi
  torso, celana/rok menutupi kaki, topi dan rambut di kepala, sepatu di kedua
  kaki, syal di leher, sayap/ransel di punggung, serta kacamata, masker, jam,
  dan kristal di anchor masing-masing.
- Pakaian digambar di dalam rig anchor karakter (`lib/equipment.dart`) dan
  di-mask dengan siluet sprite, jadi tidak melayang, tidak terpotong, dan ikut
  bergerak saat berjalan, berlari, melompat, berputar, atau bergoyang.
- Animasi gerak, belok, dan lompat saat program dijalankan.
- Pohon tumbang, domba dicukur, dan papan bangunan muncul dengan animasi.
- Lima tema papan: Padang Rumput, Jalan Setapak, Hutan Cemara, Kandang Domba,
  dan Lahan Bangun.
- Transisi layar fade + slide serta perayaan piala, bintang, dan konfeti di layar
  hasil.

## Menjalankan

```bash
flutter pub get
flutter run -d chrome
```

## Pengujian

```bash
flutter analyze
flutter test
```

Hasil terbaru: `flutter analyze` tanpa masalah dan **52/52 pengujian lulus**
(termasuk `test/equipment_test.dart` yang memeriksa pakaian menempel di tubuh).

Tangkapan layar bukti dapat dibuat ulang dengan:

```bash
flutter test tool/screenshots_test.dart --update-goldens
```

Hasilnya tersimpan di `tool/screenshots/`.

Pratinjau seluruh kostum (satu baris, lima set lengkap) dapat dibuat dengan:

```bash
flutter test tool/equip_render_test.dart --update-goldens
```

Hasilnya tersimpan di `tool/equip_grid.png`.

## Laporan dan bukti

- Laporan mingguan: [`docs/laporan/laporan-mingguan-1.2.0.md`](docs/laporan/laporan-mingguan-1.2.0.md)
- Dokumen Word: [`docs/laporan/Laporan_Mingguan_AlgoCraft_1.2.0.docx`](docs/laporan/Laporan_Mingguan_AlgoCraft_1.2.0.docx)
- Tangkapan layar: [`docs/laporan/img/animasi/`](docs/laporan/img/animasi/)
- Hasil pengujian: [`docs/laporan/bukti/`](docs/laporan/bukti/)

## Struktur utama

| Berkas | Keterangan |
|---|---|
| `lib/main.dart` | Model level, blok perintah, mesin eksekusi, arena, dan layar hasil. |
| `lib/arena_visuals.dart` | Tema papan, pose robot, `paintKodi`, konfeti, transisi, dan galeri pose. |
| `lib/equipment.dart` | Rig anchor tubuh dan painter pakaian yang menempel pada karakter. |
| `lib/shop_screen.dart` | Toko kostum dan katalog item. |
| `lib/game_progress.dart` | Progres bintang, XP, koin, kostum, dan penyimpanan lokal. |
| `lib/game_audio.dart` | Musik latar dan efek suara. |
| `test/visual_test.dart` | Pengujian tema, pose, animasi, kostum, dan lebar layar. |
| `test/equipment_test.dart` | Pengujian pakaian menempel pada siluet tubuh karakter. |
| `tool/screenshots_test.dart` | Generator tangkapan layar bukti. |
