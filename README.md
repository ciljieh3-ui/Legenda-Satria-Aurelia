# Legenda Satria Aurelia

**Legenda Satria Aurelia** adalah game petualangan aksi 2D bergaya pixel art yang dikembangkan dengan Godot 4.7. Pemain mengikuti perjalanan Arven melintasi kerajaan Aurelia untuk mengungkap rahasia segel kuno dan pilihan yang ditinggalkan oleh Aldric.

## Status proyek

- Engine: Godot 4.7.
- Platform sasaran: Android.
- Renderer: Compatibility (OpenGL).
- Resolusi internal: 480 × 270, tekstur nearest-neighbour.
- Bab yang dapat dimainkan saat ini: **Bab I — Gerbang Kota Aurelia**.
- Workflow GitHub Actions mendefinisikan pemeriksaan kontrak, impor Godot, capture viewport, serta ekspor APK pada event push yang sesuai.
- **APK untuk commit PR ini belum diverifikasi.** Pengujian perangkat Android juga belum dilakukan.

## Fitur yang sudah ada pada Bab I

- Kontrol sentuh Android dan kontrol keyboard.
- Bergerak, melompat, pulse, dan dash setelah kemampuan terbuka.
- Area kota samping dengan latar berlapis, menara, gerbang, pepohonan, kios pasar, dan platform.
- Musuh biasa dan Gorgul sebagai penjaga gerbang.
- Koin, pos pemeriksaan, kondisi menang/kalah, dan pengulangan bab.
- Pengalaman (XP), level karakter, peningkatan HP dan kekuatan serangan.
- Penyimpanan progres karakter secara lokal di perangkat.
- Empat landmark pada jalur hutan pembuka dengan status penemuan dan hadiah XP yang tersimpan satu kali.
- Lapisan pohon dan kanopi memakai aset sumber CC0 Karisori Studio. Kabut, partikel, dan aksen tumbuhan bawah bergerak mengikuti angin; aksen tumbuhan bawah dibuat sebagai geometri Godot.
- Sembilan fragmen dan empat landmark, termasuk jalur rahasia kanopi dengan tiga pijakan bertingkat, altar geometri Godot, serta penemuan Arsip Kanopi yang tersimpan.
- Mekanisme akar kuno dengan gerbang, batu rune, dan penanda yang dirender sebagai geometri Godot; status gerbang tersimpan dan tetap terbuka setelah game dimulai ulang.
- Dua jamur pantul interaktif dengan bentuk cap, batang, dan bintik yang dirender sebagai geometri Godot untuk memberi dorongan vertikal menuju lintasan yang lebih tinggi.
- Angin kanopi berganti arah dalam siklus yang terlihat pada jejak daun; hembusan memengaruhi lompatan Arven mulai dari pendekatan lift akar hingga koridor kanopi. Kabut, partikel, pohon, dan lift memakai sumber kekuatan angin yang sama.
- Lift akar di jalur masuk kanopi naik-turun mengikuti kekuatan hembusan angin yang sama dengan koridor kanopi; pemain harus membaca siklus angin untuk memilih waktu lompatan.
- Dahan gantung di antara lift akar dan pijakan rapuh bergerak mendatar dan vertikal mengikuti fase angin yang tertunda; tabrakan memakai `AnimatableBody2D`, sedangkan bentuk dahan, lumut, serat akar, dan daun dibuat dari geometri Godot, bukan gambar generatif.
- Satu pijakan akar rapuh di jalur kanopi memberi peringatan sebelum runtuh, menonaktifkan tabrakan sementara, lalu pulih otomatis agar rute tetap dapat dilalui.
- Jalur alternatif kanopi bertingkat empat platform melompati rintangan darat dan menyambung kembali ke lintasan utama; visual batu dan lumut dirender dari geometri proyek.
- Hembusan angin kanopi memiliki jejak visual berlapis dan serpihan daun kecil yang bergerak melintasi koridor; efek dirender ringan dari geometri, selaras dengan dorongan angin saat Arven berada di udara.

## Kebijakan dan sumber aset

- Tidak ada gambar AI baru yang dibuat. Tujuh SVG lingkungan/presentasi yang dikonfirmasi pemilik sebagai AI sudah dihapus dari repository: atlas properti hutan, dua ilustrasi lingkungan hutan, dan empat ilustrasi presentasi Aurelia.
- Pengganti visual kota, langit, logo, mekanisme akar, jamur, altar, serta aksen tanaman menggunakan geometri atau node bawaan Godot; bukan gambar generatif.
- Aset gambar pihak ketiga yang terverifikasi: Pixel Art Woods oleh Karisori Studio, CC0 1.0, pada `assets/source/karsiori/`; detail sumber dan lisensi ada di `docs/ART_ASSET_SOURCES.md`.
- Sprite karakter Arven, Slime, Goblin, dan Gorgul masih memakai SVG lama yang telah dikonfirmasi pemilik sebagai AI. Migrasi karakter ke aset sumber berlisensi masih terbuka; proyek belum dapat disebut bebas aset AI.
- Inventaris mesin-baca ada di `docs/ASSET_PROVENANCE_MANIFEST.json`. Tes `tests/art_asset_audit.py` mengaudit seluruh isi folder `assets/`, referensi runtime, dan klasifikasi sumber setiap file. Mode `--release` menolak distribusi selama masih ada satu pun aset AI yang dikonfirmasi pemilik.

## Panduan playtest

Langkah menjalankan Bab I, kontrol, jalur uji eksplorasi, tes otomatis, dan batasan build dijelaskan di [Panduan Playtest](docs/PLAYTEST_GUIDE.md).

## Kontrol

| Aksi | Android | Keyboard |
|---|---|---|
| Bergerak | Tombol kiri / kanan | A / D atau panah |
| Melompat | Tombol atas | Spasi / W |
| Pulse | Tombol ✧ | J |
| Dash | Tombol ✦ setelah terbuka | K |
| Interaksi mekanisme akar | Tombol AKSI saat dekat batu rune | — |
| Jalur rahasia kanopi | Lompatan bertahap melalui tiga pijakan tersembunyi | — |
| Jeda | Tombol Ⅱ | Esc |

## Kisah dan cakupan dunia

Ringkasan cerita berbahasa Indonesia, tokoh, sepuluh wilayah, dan konsep tiga akhir cerita tersedia di [KISAH_DAN_FITUR.md](docs/KISAH_DAN_FITUR.md).

Sepuluh wilayah dan tiga akhir merupakan arah cerita keseluruhan. Build saat ini baru menyediakan Bab I; wilayah, adegan, dan akhir berikutnya belum seluruhnya tersedia untuk dimainkan.

## Validasi otomatis

GitHub Actions pada cabang `development/godot-rebuild` menjalankan:

- `tests/static_project_check.py`
- `tests/art_asset_audit.py` untuk pemeriksaan provenance aset runtime.
- `tests/story_contract.py`
- `tests/progression_contract.py`
- `tests/exploration_contract.py`
- Tes runtime simpan-muat progres, penemuan landmark, fragmen, checkpoint, dan status mekanisme akar menggunakan Godot 4.7.
- Impor dan parse proyek menggunakan Godot 4.7 dalam mode headless.

Validasi ini memeriksa struktur dan pemuatan proyek. Validasi belum menggantikan pengujian gameplay langsung maupun pengujian ekspor pada perangkat Android.

## Build Android

Preset ekspor Android disimpan di `export_presets.cfg`. Job distribusi menjalankan audit aset mode ketat sebelum ekspor; selama sprite karakter AI lama belum dimigrasikan, APK dan publikasi release akan sengaja diblokir. Build pengembangan dan pemeriksaan kontrak tetap dapat berjalan agar pekerjaan gameplay tidak terhenti. Workflow memiliki job ekspor APK dan publikasi release untuk push non-PR ke cabang rilis atau tag versi. Belum ada APK terverifikasi untuk commit PR ini.

Sebelum rilis Android, proyek perlu melewati pengujian runtime pada resolusi asli, pemeriksaan kontrol sentuh, pengujian penyimpanan, dan verifikasi hasil ekspor pada perangkat sasaran.
