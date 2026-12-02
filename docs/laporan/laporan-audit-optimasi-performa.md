# Laporan Audit, Cleanup, dan Optimasi AlgoCraft

Tanggal: 2 Desember 2026
Proyek: `D:\game irfan\Algocraft`
Target: Flutter/Dart, Android + Web
Prinsip: perubahan minimal, desain/gameplay/fitur tidak diubah.

---

## 1. File yang Diperiksa

### Source Dart (`lib/`)

| File | Baris (awal audit) |
|---|---:|
| `main.dart` | 6.260 |
| `equipment.dart` | 1.748 |
| `shop_screen.dart` | 1.741 |
| `app_lang.dart` | 842 |
| `arena_visuals.dart` | 992 |
| `profile_screen.dart` | 943 |
| `settings_screen.dart` | 345 |
| `game_progress.dart` | 245 |
| `characters.dart` | 186 |
| `game_audio.dart` | 167 |
| **Total** | **13.469** |

### Konfigurasi dan aset

- `pubspec.yaml`, `pubspec.lock`
- `android/app/build.gradle.kts`, `android/gradle.properties`, `android/settings.gradle.kts`
- `web/index.html`
- Seluruh isi `assets/images/` dan `assets/audio/`
- Folder `test/` (12 file) dan `tool/` (4 file)
- File lama di root: `main.dart` (prototipe 22 KB, bukan entry point Flutter)

### Pemeriksaan yang dilakukan

- `flutter analyze`
- `flutter test`
- Audit referensi aset (apakah gambar/audio benar-benar dipakai)
- Audit dependency langsung dan tidak langsung
- Audit lifecycle controller, timer, listener, dan `setState`
- Audit alokasi objek pada jalur animasi arena
- Pemeriksaan isi APK (entry terbesar dan aset yang ikut terbundel)
- Build APK release universal dan split-per-ABI

---

## 2. Kode Bertumpuk / Duplikat yang Ditemukan

1. **`lib/main.dart` sangat besar (6.260 baris)** dan memuat banyak bagian UI, gameplay, level, dan animasi. Ini bukan bug, tetapi menyulitkan perawatan. Refactor besar sengaja tidak dilakukan karena berisiko mengubah perilaku.
2. **`main.dart` lama di root proyek** adalah prototipe terpisah yang tidak dipakai Flutter (entry point sebenarnya `lib/main.dart`). File dipindahkan ke `docs/archive/main_prototype_legacy.dart.txt` agar tidak membingungkan.
3. **Pola widget berulang** (panel, header, kartu, label) tersebar di beberapa layar. Tidak ditemukan deklarasi top-level yang benar-benar konflik; sebagian besar berupa pola visual yang memang berbeda konteks. Tidak dijadikan satu widget bersama agar desain tidak berubah.
4. **Lembar gambar sumber** (`10 karakter.png`, `baju .png`, `karakter.png`, `logo.png`, `sepatu.png`, `domba dan pohon.png`, `algocraft_logo.svg`) hanya dirujuk di komentar, bukan dimuat saat runtime. Sebelumnya semuanya ikut masuk APK.
5. **Widget `KodiPoseStrip`** tidak dipakai aplikasi runtime, tetapi masih dipakai oleh `test/visual_test.dart` dan `tool/screenshots_test.dart`, sehingga tidak dihapus.

---

## 3. Penyebab Performa Lambat (Hasil Audit)

Temuan berikut berasal dari audit statis dan struktur rendering. Tidak ada profiling FPS/RAM di perangkat Android fisik pada sesi ini.

1. **Decode ulang sprite setiap kali level dibuka.**
   `loadUiImage()` memakai `rootBundle.load` + `instantiateImageCodec` tanpa cache. Setiap masuk level, sprite karakter/domba/pohon di-decode lagi sehingga memicu alokasi memori dan GC.

2. **Alokasi list setiap frame animasi arena.**
   `AnimatedBuilder` arena membuat ulang `treesChopped`, `sheepShorn`, dan salinan `placed` sekitar 60 kali per detik, walaupun datanya belum berubah.

3. **Terjemahan dihitung ulang pada setiap rebuild teks.**
   `AppLang.translate()` menjalankan pencarian kamus, lowercase, regex dinamis, dan penggantian frasa berulang kali untuk string yang sama. Saat bahasa Inggris aktif dan UI sering rebuild, pekerjaan ini berulang tanpa perlu.

4. **Aset sumber besar ikut dibundel.**
   Tujuh file sumber berukuran total **9,51 MB** tidak dipakai runtime tetapi masuk ke APK.

5. **APK universal membawa tiga arsitektur.**
   Satu APK release berisi `armeabi-v7a`, `arm64-v8a`, dan `x86_64` sekaligus. Sebagian besar ukuran APK berasal dari `libflutter.so` dan `libapp.so` per ABI.

6. **Animasi idle arena tetap berjalan 60 fps.**
   Arena sudah dibungkus `RepaintBoundary`, jadi dampaknya terlokalisasi. Namun repaint seluruh papan tetap terjadi selama animasi idle. Perubahan besar pada layer statis/dinamis sengaja tidak dilakukan agar animasi dan oklusi karakter tidak berubah.

7. **Dependency tidak terpakai.**
   `flutter_svg` dan `cupertino_icons` tidak dirujuk sama sekali oleh kode, tetapi masih menjadi dependency langsung. `flutter_svg` juga menarik beberapa paket transitif.

8. **Gambar banner `bg.png` cukup besar (1,97 MB, 1651×953).**
   Belum diubah formatnya untuk menjaga kualitas visual dan menghindari perubahan desain.

Tidak ditemukan kebocoran controller yang jelas: `AnimationController` di `_ChallengeScreenState`, `_LevelCompleteScreenState`, dan `KodiPoseStrip` sudah di-`dispose()`. Tidak ditemukan `StreamSubscription` atau `Timer` yang tertinggal di source.

---

## 4. Error / Warning yang Ditemukan

### Diperbaiki

1. `unused_local_variable` pada `test/_lang_scan_test.dart` (`markers` tidak dipakai).
2. `avoid_print` pada test audit terjemahan.
3. `invalid_use_of_visible_for_testing_member` pada `tool/profile_screenshot_test.dart`.

### Tidak ditemukan

- Error kompilasi Dart/Flutter.
- Konflik nama top-level.
- Controller/animasi yang tidak dibersihkan.
- Overflow baru pada test layout yang tersedia.

### Catatan (bukan error, tidak diubah)

- `_lang_scan_test` masih menampilkan beberapa string dinamis berstatus `UNCHANGED` dalam mode Inggris (misalnya teks dengan interpolasi `$_moves`). Ini keterbatasan terjemahan dinamis yang sudah ada sebelumnya, bukan akibat optimasi. Perbaikannya memerlukan template terjemahan khusus dan di luar scope perubahan minimal.

---

## 5. File yang Berhasil Diperbaiki

### Kode

- `lib/arena_visuals.dart`
- `lib/app_lang.dart`
- `lib/main.dart`
- `lib/characters.dart`
- `lib/shop_screen.dart`
- `pubspec.yaml`
- `pubspec.lock` (regenerasi setelah dependency dihapus)
- `test/_lang_scan_test.dart`
- `tool/profile_screenshot_test.dart`

### Aset dan arsip

- `assets/images/10 karakter.png` → `assets/source_images/10 karakter.png`
- `assets/images/baju .png` → `assets/source_images/baju .png`
- `assets/images/karakter.png` → `assets/source_images/karakter.png`
- `assets/images/logo.png` → `assets/source_images/logo.png`
- `assets/images/sepatu.png` → `assets/source_images/sepatu.png`
- `assets/images/domba dan pohon.png` → `assets/source_images/domba dan pohon.png`
- `assets/images/algocraft_logo.svg` → `assets/source_images/algocraft_logo.svg`
- `main.dart` (root) → `docs/archive/main_prototype_legacy.dart.txt`

File aset sumber **dipindahkan, bukan dihapus**, sehingga materi desain tetap tersedia.

---

## 6. Perubahan yang Dilakukan dan Alasannya

| Perubahan | Alasan | Dampak |
|---|---|---|
| Cache `Future<ui.Image?>` per path di `loadUiImage()` | Sprite dipakai berulang saat berpindah level | Menghindari decode ulang, mengurangi churn memori/GC |
| `codec.dispose()` setelah mengambil frame | Resource codec tidak perlu ditahan | Lifecycle resource lebih rapi |
| Cache terjemahan `Map<String,String>` di `AppLang` | Teks UI sering rebuild | Mengurangi pencarian kamus/regex berulang |
| Cache dibersihkan saat bahasa berubah | Menjaga hasil terjemahan tetap benar | Tidak ada stale translation |
| Snapshot `treesChopped`, `sheepShorn`, `placed` dihitung sekali per `setState` | Sebelumnya dibuat ulang tiap frame animasi | Mengurangi alokasi list per frame |
| Hapus dependency `flutter_svg` dan `cupertino_icons` | Tidak ada referensi di source | Mengurangi 8 paket (termasuk transitif) |
| Pindahkan 7 aset sumber ke `assets/source_images/` | Tidak dipakai runtime, tetapi sebelumnya ikut APK | APK lebih kecil tanpa menghapus aset asli |
| Arsipkan `main.dart` lama ke `docs/archive/` | Dead code di root membingungkan | Struktur proyek lebih jelas |
| Perbaiki 3 warning analyzer | Menjaga `flutter analyze` bersih | Tidak ada perubahan perilaku |

### Perubahan lingkungan build (bukan kode aplikasi)

Drive C: sempat penuh saat build. Cache Gradle dan Pub dipindahkan ke D: lalu diarahkan kembali dengan junction:

- `C:\Users\USER\.gradle` → `D:\gradle-home`
- `C:\Users\USER\AppData\Local\Pub\Cache` → `D:\pub-cache`

Tujuannya agar build berikutnya tidak memenuhi drive C: dan tetap memakai cache yang sudah ada.

---

## 7. Bagian yang Sengaja Tidak Diubah

- Warna, font, layout, ukuran komponen, dan desain seluruh halaman.
- Sistem level, papan, blok perintah, bintang, koin, diamond, toko, dan karakter.
- Durasi/gerak animasi karakter, domba, pohon, dan perayaan.
- Struktur navigasi dan bottom navigation.
- Format audio WAV dan kualitas `bg.png`.
- `main.dart` tidak dipecah menjadi banyak file pada sesi ini (risiko regresi tinggi).
- Modal toko `maxWidth: 380` tetap seperti sebelumnya karena itu dialog, bukan wrapper aplikasi.
- Terjemahan string dinamis tidak diubah karena memerlukan perubahan konten/kamus yang lebih luas.

---

## 8. Hasil Pengujian Setelah Optimasi

| Pemeriksaan | Hasil |
|---|---|
| `flutter analyze` | **No issues found** |
| `flutter test` | **62 test lulus** |
| Build APK release universal | **Berhasil** |
| Build APK split-per-ABI | **Berhasil** |
| Kompilasi Android | Berhasil, hanya warning SDK XML dari lingkungan Android SDK (bukan kode aplikasi) |
| Verifikasi visual manual Chrome | Tidak dilakukan pada sesi ini karena browser tool tidak terhubung |

Test yang berjalan mencakup antara lain: shell utama, profil, toko, filter/pembelian karakter, penyelesaian level 1–14, loop, hadiah bintang, diamond, penyimpanan progres, layout sempit, serta animasi menebang/mencukur.

Catatan: plugin audio dinonaktifkan otomatis di lingkungan widget test, jadi pemutaran audio tidak diuji otomatis. Kode audio tidak diubah.

---

## 9. Perbandingan Ukuran APK

### Sebelum optimasi (universal, release)

- `app-release.apk`: **67,12 MB** (70.383.307 byte)

### Sesudah optimasi

| Varian | Ukuran |
|---|---:|
| Universal release (`app-release.apk`) | **57,50 MB** (60.293.876 byte) |
| `app-arm64-v8a-release.apk` | **25,13 MB** |
| `app-armeabi-v7a-release.apk` | **22,69 MB** |
| `app-x86_64-release.apk` | **26,55 MB** |

**Selisih universal:** turun **9,62 MB** atau sekitar **14,3%**.

Aset sumber yang dikeluarkan dari bundle: **9,51 MB**. Sisa pengurangan berasal dari dependency yang dihapus dan perubahan build.

Untuk distribusi ke perangkat Android modern, APK `arm64-v8a` sekitar **25 MB** jauh lebih kecil daripada APK universal.

---

## 10. Rekomendasi Optimasi Lanjutan

1. **Rilis memakai App Bundle atau split-per-ABI.** Ini memberi dampak ukuran terbesar. APK universal tidak perlu dibagikan jika perangkat target jelas.
2. **Konversi `assets/audio/bgm.wav` (689 KB) ke OGG/AAC** dan uji loop audio. Ini berpotensi menghemat ratusan KB.
3. **Konversi/kompres `bg.png` ke WebP** atau turunkan resolusinya secara terkontrol, lalu bandingkan screenshot sebelum/sesudah.
4. **Optimasi layer arena:** pisahkan papan statis dan karakter animasi dengan `RepaintBoundary`/layer terpisah. Perlu uji regresi visual karena urutan oklusi karakter dengan pohon/domba harus tetap sama.
5. **Pecah `lib/main.dart` secara bertahap** menjadi file per layar/fitur untuk perawatan. Lakukan setelah ada automated visual regression test.
6. **Lengkapi terjemahan string dinamis** (status langkah, kapasitas blok, reward) dengan template, bukan `replaceAll` teks jadi.
7. **Profil di perangkat low-end** memakai Flutter DevTools (frame chart, memory, raster time) untuk memastikan optimasi berikutnya berbasis data, bukan asumsi.
8. **Hapus kode yang hanya dipakai tooling** jika dokumentasi screenshot tidak lagi dibutuhkan. Untuk saat ini `KodiPoseStrip` dan `ArenaShowcase` dipertahankan karena dipakai `tool/`.
9. **Gunakan keystore release sendiri** sebelum publikasi; saat ini konfigurasi release masih memakai debug signing.

---

## Ringkasan Eksekutif

- Tidak ada perubahan desain, gameplay, level, karakter, toko, atau navigasi.
- 3 warning analyzer diperbaiki; `flutter analyze` bersih.
- 62 test lulus.
- APK universal turun dari **67,12 MB** menjadi **57,50 MB** (−14,3%).
- APK arm64 hasil split: **25,13 MB**.
- Aset sumber 9,51 MB tidak lagi masuk APK, tetapi tetap tersimpan di `assets/source_images/`.
- Optimasi runtime yang diterapkan: cache decode gambar, cache terjemahan, dan pengurangan alokasi list per frame.
