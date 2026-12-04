# Legenda Satria Aurelia

**Legenda Satria Aurelia** adalah game petualangan aksi 2D bergaya pixel art yang dikembangkan dengan Godot 4.7. Pemain mengikuti perjalanan Arven melintasi kerajaan Aurelia untuk mengungkap rahasia segel kuno dan pilihan yang ditinggalkan oleh Aldric.

## Status build

- Platform sasaran: Android.
- Renderer: Compatibility (OpenGL), dengan fokus pada kompatibilitas perangkat.
- Resolusi internal: 480 × 270, tekstur nearest-neighbour.
- Bab yang dapat dimainkan saat ini: **Bab I — Gerbang Kota Aurelia**.
- APK Android dibuat otomatis oleh GitHub Actions setiap ada push ke cabang pengembangan.
- Setiap build pengembangan diterbitkan sebagai **pre-release**. Tag versi `v*` menerbitkan release versi.
- Pemeriksaan otomatis mencakup kontrak proyek, cerita, progres karakter, impor proyek, ekspor APK, dan verifikasi tanda tangan APK.

## Fitur yang sudah ada pada bab yang dapat dimainkan

- Kontrol sentuh Android dan kontrol keyboard.
- Bergerak, melompat, pulse, dan dash setelah kemampuan terbuka.
- Area kota samping dengan latar berlapis, menara, gerbang, pepohonan, kios pasar, dan platform.
- Musuh biasa dan Gorgul sebagai penjaga gerbang Bab I.
- Koin, pos pemeriksaan, kondisi menang/kalah, dan pengulangan bab.
- Pengalaman (XP), level karakter, peningkatan HP dan kekuatan serangan.
- Penyimpanan progres karakter secara lokal di perangkat.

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

**Catatan cakupan:** sepuluh wilayah dan tiga akhir merupakan arah cerita keseluruhan. Build saat ini baru menyediakan Bab I; wilayah, adegan, dan akhir berikutnya belum seluruhnya tersedia untuk dimainkan.

## Build dan unduhan Android

1. Push ke `development/godot-rebuild` akan menjalankan validasi dan ekspor APK.
2. Jika berhasil, GitHub membuat pre-release bernama **Legenda Satria Aurelia · Build N**.
3. Buka tab **Releases** pada repositori dan pilih pre-release terbaru untuk mengunduh `Legenda-Satria-Aurelia.apk`.
4. Untuk release versi stabil, buat dan push tag versi seperti `v0.1.0`.

APK otomatis saat ini ditandatangani dengan debug key sementara untuk instalasi dan pengujian. Ini bukan kunci rilis permanen untuk distribusi Google Play.

## Validasi lokal

Jalankan dari direktori proyek:

```bash
python tests/static_project_check.py
python tests/story_contract.py
python tests/progression_contract.py
godot --headless --editor --path . --quit
```

Validasi otomatis tidak menggantikan pengujian langsung di berbagai perangkat Android.
