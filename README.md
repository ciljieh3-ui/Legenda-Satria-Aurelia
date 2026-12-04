# Legenda Satria Aurelia

**Legenda Satria Aurelia** adalah game petualangan aksi 2D bergaya pixel art yang dikembangkan dengan Godot 4.7. Pemain mengikuti perjalanan Arven melintasi kerajaan Aurelia untuk mengungkap rahasia segel kuno dan pilihan yang ditinggalkan oleh Aldric.

## Status proyek

- Engine: Godot 4.7.
- Platform sasaran: Android.
- Renderer: Compatibility (OpenGL).
- Resolusi internal: 480 × 270, tekstur nearest-neighbour.
- Bab yang dapat dimainkan saat ini: **Bab I — Gerbang Kota Aurelia**.
- GitHub Actions saat ini menjalankan pemeriksaan kontrak proyek dan impor/parse Godot.
- **APK belum diterbitkan oleh workflow saat ini.** Preset ekspor Android tersedia, tetapi proses ekspor dan penerbitan APK otomatis belum aktif.

## Fitur yang sudah ada pada Bab I

- Kontrol sentuh Android dan kontrol keyboard.
- Bergerak, melompat, pulse, dan dash setelah kemampuan terbuka.
- Area kota samping dengan latar berlapis, menara, gerbang, pepohonan, kios pasar, dan platform.
- Musuh biasa dan Gorgul sebagai penjaga gerbang.
- Koin, pos pemeriksaan, kondisi menang/kalah, dan pengulangan bab.
- Pengalaman (XP), level karakter, peningkatan HP dan kekuatan serangan.
- Penyimpanan progres karakter secara lokal di perangkat.
- Tiga landmark pada jalur hutan pembuka dengan status penemuan dan hadiah XP yang tersimpan satu kali.
- Properti hutan dari atlas sumber proyek, dengan kabut dan partikel lingkungan yang bergerak.

## Kontrol

| Aksi | Android | Keyboard |
|---|---|---|
| Bergerak | Tombol kiri / kanan | A / D atau panah |
| Melompat | Tombol atas | Spasi / W |
| Pulse | Tombol ✧ | J |
| Dash | Tombol ✦ setelah terbuka | K |
| Jeda | Tombol Ⅱ | Esc |

## Kisah dan cakupan dunia

Ringkasan cerita berbahasa Indonesia, tokoh, sepuluh wilayah, dan konsep tiga akhir cerita tersedia di [KISAH_DAN_FITUR.md](docs/KISAH_DAN_FITUR.md).

Sepuluh wilayah dan tiga akhir merupakan arah cerita keseluruhan. Build saat ini baru menyediakan Bab I; wilayah, adegan, dan akhir berikutnya belum seluruhnya tersedia untuk dimainkan.

## Validasi otomatis

GitHub Actions pada cabang `development/godot-rebuild` menjalankan:

- `tests/static_project_check.py`
- `tests/story_contract.py`
- `tests/progression_contract.py`
- `tests/exploration_contract.py`
- Tes runtime simpan-muat progres dan penemuan landmark menggunakan Godot 4.7.
- Impor dan parse proyek menggunakan Godot 4.7 dalam mode headless.

Validasi ini memeriksa struktur dan pemuatan proyek. Validasi belum menggantikan pengujian gameplay langsung maupun pengujian ekspor pada perangkat Android.

## Build Android

Preset ekspor Android disimpan di `export_presets.cfg`. Workflow ekspor APK dan penerbitan GitHub Release belum diaktifkan, sehingga repositori ini belum menyediakan APK unduhan otomatis.

Sebelum rilis Android, proyek perlu melewati pengujian runtime pada resolusi asli, pemeriksaan kontrol sentuh, pengujian penyimpanan, dan verifikasi hasil ekspor pada perangkat sasaran.
