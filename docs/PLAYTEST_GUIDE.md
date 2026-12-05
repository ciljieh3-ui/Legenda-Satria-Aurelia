# Panduan Playtest — Legenda Satria Aurelia

## Status build

Panduan ini untuk branch pengembangan `feature/playable-goblin-forest`, bukan APK rilis. Proyek memakai Godot 4.7, renderer Compatibility, viewport internal 480×270, dan orientasi lanskap.

## Menjalankan dari editor Godot

1. Unduh/clone repository dan checkout branch `feature/playable-goblin-forest`.
2. Buka Godot 4.7.
3. Pilih **Import** dan arahkan ke `project.godot` di folder repository.
4. Tunggu impor aset selesai.
5. Jalankan project (F6/F5; main scene adalah `scenes/main.tscn`).
6. Gunakan keyboard untuk playtest; pada perangkat Android, kontrol sentuh tersedia pada UI game.

## Kontrol

| Aksi | Keyboard | Android |
|---|---|---|
| Bergerak kiri/kanan | A/D atau panah | Tombol kiri/kanan |
| Melompat | Spasi atau W | Tombol atas |
| Pulse | J | Tombol ✧ |
| Dash (setelah terbuka) | K | Tombol ✦ |
| Interaksi batu rune | — | Tombol AKSI saat dekat |
| Jeda | Esc | Tombol Ⅱ |

## Jalur uji Bab I

1. Mulai dari menu utama dan masuk ke Gerbang Kota Aurelia.
2. Uji gerakan dasar, lompatan, perubahan arah, dan kontrol sentuh bila memakai Android.
3. Jelajahi rute utama, kumpulkan fragmen, koin, dan periksa checkpoint.
4. Lanjutkan ke area Hutan Goblin; amati patroli dan pengejaran musuh.
5. Temukan empat landmark: Gerbang Akar Tua, Arsip Lumut, Arsip Kanopi, dan Sumur Bulan.
6. Temukan sembilan fragmen segel; HUD menampilkan progres segel dan temuan.
7. Uji jalur rahasia kanopi: tiga pijakan bertingkat, jamur pantul, lift akar, dahan yang mengikuti angin, dan pijakan akar rapuh.
8. Dekati batu rune dan gunakan kontrol AKSI untuk membuka gerbang akar.
9. Keluar dan buka kembali game; periksa fragmen, landmark, checkpoint, dan status gerbang yang telah disimpan.
10. Lanjutkan ke penjaga gerbang Gorgul untuk menguji progres akhir Bab I.

## Pemeriksaan yang tersedia

- Kontrak statis: `tests/static_project_check.py`
- Kontrak progres: `tests/progression_contract.py`
- Kontrak cerita: `tests/story_contract.py`
- Kontrak eksplorasi: `tests/exploration_contract.py`
- Audit provenance aset: `tests/art_asset_audit.py`
- Tes runtime penyimpanan eksplorasi: `tests/exploration_runtime.gd`
- Tes runtime progres: `tests/progression_runtime.gd`

Jalankan tes Python dari root repository dengan Python 3. Jalankan tes `.gd` menggunakan Godot 4.7 headless sesuai perintah workflow CI.

## Batasan build saat ini

- Ini adalah Bab I yang dapat dimainkan; sembilan wilayah lanjutan dan tiga konsep akhir cerita belum tersedia sebagai level yang bisa dimainkan.
- Tiga layer lingkungan hutan yang tercatat memakai aset sumber Karisori Studio CC0 1.0.
- Sebanyak 25 SVG karakter lama masih dikonfirmasi sebagai aset AI dan belum selesai dimigrasikan. Karena itu proyek belum memenuhi syarat distribusi source-art-only dan strict release gate tetap memblokir APK rilis.
- Panduan ini tidak menyatakan bahwa build sudah lulus pengujian perangkat Android. Pengujian pada perangkat fisik tetap diperlukan.
