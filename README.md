<div align="center" id="top">

<a href="#arsitektur-aplikasi">
  <img src="docs/assets/hero-banner.svg" alt="Mual Nauli — Aplikasi Marketplace Kelompok Tani Berbasis Flutter & Supabase" width="100%" />
</a>

<br />

<p>
  <img src="https://img.shields.io/badge/Versi-1.0.0%2B1-1E4D3B?style=for-the-badge" alt="Versi 1.0.0+1" />
  <img src="https://img.shields.io/badge/Flutter-3.x-1E4D3B?style=for-the-badge&amp;logo=flutter&amp;logoColor=E0A526" alt="Flutter 3.x" />
  <img src="https://img.shields.io/badge/Dart-%5E3.14.3-1E4D3B?style=for-the-badge&amp;logo=dart&amp;logoColor=FFFFFF" alt="Dart ^3.14.3" />
  <img src="https://img.shields.io/badge/Supabase-PostgreSQL_17-14221B?style=for-the-badge&amp;logo=supabase&amp;logoColor=3ECF8E" alt="Supabase PostgreSQL 17" />
  <img src="https://img.shields.io/badge/State-Provider-14221B?style=for-the-badge&amp;logo=flutter&amp;logoColor=2C6B52" alt="Provider State" />
  <img src="https://img.shields.io/badge/Platform-Android_APK-2C6B52?style=for-the-badge&amp;logo=android&amp;logoColor=FFFFFF" alt="Android APK" />
  <img src="https://img.shields.io/badge/Auth-Single_Role-E0A526?style=for-the-badge&amp;logoColor=14221B" alt="Single Role" />
  <img src="https://img.shields.io/badge/Tests-13_Passing-2C6B52?style=for-the-badge&amp;logo=dart&amp;logoColor=FFFFFF" alt="13 Tests Passing" />
</p>

<p>
  <img src="docs/assets/icons/pulse-dot.svg" width="13" height="13" align="absmiddle" alt="Status Aplikasi" />
  <strong>Mode Online Multi-Ponsel Aktif:</strong>
  Supabase PostgreSQL (<code>ap-southeast-1</code> &middot; RLS Aktif &middot; 3 Tabel Relasional &middot; Storage <code>product-photos</code>) &bull;
  <a href="#quick-start">Panduan Build APK</a>
</p>

<p>
  <a href="#ringkasan-eksekutif">Ringkasan</a> &bull;
  <a href="#arsitektur-aplikasi">Arsitektur</a> &bull;
  <a href="#galeri-antarmuka">Antarmuka</a> &bull;
  <a href="#fitur-utama">Fitur &amp; Aturan</a> &bull;
  <a href="#quick-start">Quick Start</a> &bull;
  <a href="#pengujian-terintegrasi">Pengujian</a> &bull;
  <a href="#dokumentasi-dan-kredit">Referensi</a>
</p>

</div>

<img src="docs/assets/divider-pulse.svg" width="100%" alt="" />

<h2 id="ringkasan-eksekutif">
  <img src="docs/assets/icons/activity.svg" width="22" height="22" align="absmiddle" alt="" />
  Ringkasan Eksekutif &amp; Fakta Implementasi
</h2>

**Mual Nauli** (`com.mualnauli.mual_nauli`, versi `1.0.0+1`) adalah aplikasi mobile Android berbasis **Flutter (Dart)** dan **Supabase (PostgreSQL 17, Auth, Storage)** untuk marketplace kelompok tani multi-ponsel. Aplikasi ini memfasilitasi pemasaran hasil pertanian—**bibit padi**, **gabah**, dan **beras**—secara langsung antar perangkat, lengkap dengan pemesanan di dalam aplikasi, pengurangan serta pengembalian stok otomatis secara atomik di server PostgreSQL, dan tautan kontak cepat ke WhatsApp (`https://wa.me/...`).

Seluruh akun memiliki **1 role tunggal** (`pengguna`) sehingga setiap akun terdaftar dapat membeli sekaligus berjualan, dilengkapi halaman **Profil** untuk mengubah nama, nomor WhatsApp, dan keluar dari akun.

<table>
  <thead>
    <tr>
      <th>Aspek Teknis</th>
      <th>Spesifikasi Aktual</th>
      <th>Keterangan Implementasi</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><strong>Identitas &amp; Versi</strong></td>
      <td><code>com.mualnauli.mual_nauli</code><br /><code>1.0.0+1</code></td>
      <td>Target Android (<code>android/app/build.gradle.kts</code>) dengan Java/Kotlin 17 serta SDK Dart <code>^3.14.3</code>.</td>
    </tr>
    <tr>
      <td><strong>Database Cloud</strong></td>
      <td><code>Supabase PostgreSQL 17</code></td>
      <td>Proyek <code>mualnauli</code> (region Singapore <code>ap-southeast-1</code>), 3 tabel relasional (<code>profiles</code>, <code>produk</code>, <code>pesanan</code>), RLS aktif, dan 10 custom index (FK, composite, partial, GIN).</td>
    </tr>
    <tr>
      <td><strong>Autentikasi &amp; Kepemilikan</strong></td>
      <td><code>Supabase Auth (1 Role)</code></td>
      <td>Daftar/masuk dengan nomor WhatsApp (normalisasi <code>08</code> &rarr; <code>628</code>) atau nama; trigger <code>on_auth_user_created</code> membuat profil otomatis; semua akun dapat membeli &amp; berjualan.</td>
    </tr>
    <tr>
      <td><strong>Media Foto Produk</strong></td>
      <td><code>Supabase Storage</code></td>
      <td>Bucket publik <code>product-photos</code> (batas 3 MB, JPG/PNG/WebP), validasi header <em>magic bytes</em>, serta penghapusan otomatis foto lama saat produk diubah/dihapus.</td>
    </tr>
    <tr>
      <td><strong>Manajemen Stok Atomik</strong></td>
      <td><code>PostgreSQL RPC</code></td>
      <td><code>create_order_atomic</code> mengurangi stok secara atomik (<code>stok &gt;= jumlah</code>) dan <code>update_order_status_atomic</code> memulihkan stok 1x saat penjual membatalkan pesanan (bebas <em>race condition</em> multi-ponsel).</td>
    </tr>
    <tr>
      <td><strong>Identitas Visual &amp; UI</strong></td>
      <td><code>#1E4D3B</code> &middot; <code>#E0A526</code> &middot; <code>#F1F5EC</code></td>
      <td>Material 3 (<code>material_ui ^1.1.0</code>) dengan <code>google_fonts</code> (<code>Bricolage Grotesque</code> &amp; <code>Figtree</code>) serta gradien placeholder per kategori.</td>
    </tr>
    <tr>
      <td><strong>Target Distribusi</strong></td>
      <td><code>app-release.apk</code></td>
      <td>Dikompilasi via <code>flutter build apk --release</code> dengan <code>&lt;queries&gt;</code> Android 11+ untuk tautan <code>https</code> (<code>wa.me</code>). <em>Saat ini <code>release</code> masih menggunakan <code>debug</code> signing config.</em></td>
    </tr>
  </tbody>
</table>

<img src="docs/assets/divider-pulse.svg" width="100%" alt="" />

<h2 id="arsitektur-aplikasi">
  <img src="docs/assets/icons/layers.svg" width="22" height="22" align="absmiddle" alt="" />
  Arsitektur Aplikasi Multi-Ponsel (Flutter + Supabase)
</h2>

<p align="center">
  <img src="docs/assets/architecture-flow.svg" alt="Diagram Arsitektur Flutter dan Supabase Mual Nauli" width="100%" />
</p>

<details>
<summary><strong>Lihat Diagram Topologi Struktural (Mermaid)</strong></summary>

```mermaid
flowchart LR
    UI["Layar Flutter (MainShellScreen + 9 Layar Fitur)<br/>Mode Tamu & Pengguna (Beli + Jual + Profil)"] --> PROV["State Management (Provider)<br/>AuthProvider · ProductProvider · OrderProvider"]
    PROV --> REPO["Repository Layer (supabase_flutter)<br/>AuthRepository · ProductRepository · OrderRepository"]
    REPO --> DB[("Supabase PostgreSQL 17 (ap-southeast-1)<br/>profiles · produk · pesanan<br/>RLS + Index + RPC Stok Atomik")]
    REPO --> ST["Supabase Storage<br/>bucket: product-photos (<= 3 MB)"]
    PROV --> AUTH["Supabase Auth<br/>Persistensi Sesi JWT"]
    UI --> WA["External Launcher (url_launcher)<br/>https://wa.me/62..."]
```

</details>

Konfigurasi klien dan implementasi akses data berada pada [`lib/core/config/supabase_config.dart`](lib/core/config/supabase_config.dart), [`lib/data/repositories/`](lib/data/repositories/), dan [`lib/providers/`](lib/providers/).

<img src="docs/assets/divider-pulse.svg" width="100%" alt="" />

<h2 id="galeri-antarmuka">
  <img src="docs/assets/icons/preview.svg" width="22" height="22" align="absmiddle" alt="" />
  Ringkasan Layar &amp; Antarmuka Android
</h2>

<table>
  <tr>
    <td width="50%" valign="top">
      <p><strong>1. Beranda, Hero, Katalog &amp; Edukasi</strong><br /><code>lib/screens/home_screen.dart</code></p>
      <p><sub>Banner gradien hijau (<code>#1E4D3B</code> &rarr; <code>#15382B</code>) bergaris diagonal emas, 3 kartu kategori cepat (<em>Bibit padi</em>, <em>Gabah</em>, <em>Beras</em>), tab filter kapsul, pencarian produk/penjual via RPC <code>search_catalog</code>, tata letak responsif (1 kolom HP / 2 kolom layar &ge; 600 px), tombol <em>Pesan</em> &amp; <em>WhatsApp</em>, pull-to-refresh, serta bagian edukasi perbedaan bibit, gabah, dan beras.</sub></p>
    </td>
    <td width="50%" valign="top">
      <p><strong>2. Dashboard Pengguna &amp; Profil Akun</strong><br /><code>lib/screens/dashboard_screen.dart</code> &middot; <code>profile_screen.dart</code></p>
      <p><sub>Ringkasan statistik <em>Produk saya</em> dan <em>Pesanan menunggu</em> milik pengguna, tombol aksi <code>+ Tambah produk</code>, serta halaman <strong>Profil</strong> (diakses dari tombol <code>Profil</code> di AppBar) untuk memperbarui nama, nomor WhatsApp, dan tombol <strong>Keluar</strong>.</sub></p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <p><strong>3. Kelola Produk &amp; Form Produk</strong><br /><code>lib/screens/my_products_screen.dart</code> &middot; <code>product_form_screen.dart</code></p>
      <p><sub>Daftar produk milik pengguna dengan aksi <em>Ubah</em> &amp; <em>Hapus</em> (disertai dialog konfirmasi), plus formulir input nama, kategori, satuan, harga Rupiah, stok, deskripsi, serta unggah foto dari Galeri/Kamera ke Supabase Storage <code>product-photos</code> (validasi JPG/PNG/WebP maks. 3 MB).</sub></p>
    </td>
    <td width="50%" valign="top">
      <p><strong>4. Daftar Pesanan &amp; Kontrol Status</strong><br /><code>lib/screens/orders_screen.dart</code></p>
      <p><sub>Menampilkan seluruh pesanan di mana pengguna berperan sebagai pembeli maupun penjual; penjual produk dapat memperbarui status ke <code>diproses</code>, <code>selesai</code>, atau <code>dibatalkan</code> (dengan pemulihan stok atomik di server).</sub></p>
    </td>
  </tr>
</table>

<details>
<summary><strong>Lihat Layar Lainnya (Navigasi Adaptif, Masuk/Daftar &amp; Buat Pesanan)</strong></summary>

<table>
  <tr>
    <td width="50%" valign="top">
      <p><strong>Masuk &amp; Daftar Akun</strong><br /><code>lib/screens/login_screen.dart</code> &middot; <code>register_screen.dart</code></p>
      <p><sub>Masuk menggunakan nomor WhatsApp atau nama/username, dilengkapi <em>flash banner</em> notifikasi; pendaftaran akun baru memvalidasi nama (1&ndash;120 karakter), WA (9&ndash;20 digit), kata sandi minimal 6 karakter, dan langsung dapat berjualan.</sub></p>
    </td>
    <td width="50%" valign="top">
      <p><strong>Buat Pesanan &amp; Shell Navigasi</strong><br /><code>lib/screens/order_create_screen.dart</code> &middot; <code>main_shell_screen.dart</code></p>
      <p><sub>Formulir pesanan mengambil stok terbaru dari server dan menghitung total harga secara real-time. <code>MainShellScreen</code> menampilkan 2 tab untuk <strong>Tamu</strong> (Beranda, Masuk) dan 4 tab untuk semua <strong>Pengguna</strong> yang masuk (Beranda, Dashboard, Produk, Pesanan) beserta tombol <code>Profil</code> di AppBar.</sub></p>
    </td>
  </tr>
</table>

</details>

<sub><em>Catatan: Berkas tangkapan layar perangkat belum disertakan di repositori; seluruh rincian layar di atas mengacu langsung pada implementasi aktual pada direktori <code>lib/screens/</code>.</em></sub>

<img src="docs/assets/divider-pulse.svg" width="100%" alt="" />

<h2 id="fitur-utama">
  <img src="docs/assets/icons/database.svg" width="22" height="22" align="absmiddle" alt="" />
  Kemampuan Inti, Stack Teknologi &amp; Aturan Bisnis
</h2>

<table>
  <thead>
    <tr>
      <th>Komponen / Modul</th>
      <th>Teknologi Utama</th>
      <th>Kemampuan Teknis Aktual</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><strong>Autentikasi &amp; Profil</strong><br /><code>auth_repository.dart</code>, <code>supabase_config.dart</code></td>
      <td><code>supabase_flutter ^2.18.5</code></td>
      <td>Autentikasi via Supabase Auth, trigger <code>on_auth_user_created</code> untuk membuat baris <code>public.profiles</code>, normalisasi WA <code>0</code> &rarr; <code>62</code>, login via WhatsApp/nama, pembaruan profil (nama &amp; nomor WA dengan cek duplikat), serta persistensi sesi JWT otomatis.</td>
    </tr>
    <tr>
      <td><strong>Katalog &amp; Media Produk</strong><br /><code>product_repository.dart</code>, <code>image_storage_utils.dart</code></td>
      <td><code>supabase_flutter</code>,<br /><code>image_picker ^1.1.2</code></td>
      <td>Pencarian katalog lewat RPC <code>search_catalog</code> (index composite &amp; <code>pg_trgm</code> GIN), penjagaan kepemilikan RLS (<code>(select auth.uid()) = pengguna_id</code>), validasi ukuran foto &le; 3 MB + <em>magic bytes</em> JPG/PNG/WebP, unggah ke Storage <code>product-photos</code>, serta hapus foto lama otomatis.</td>
    </tr>
    <tr>
      <td><strong>Transaksi Pesanan &amp; Stok</strong><br /><code>order_repository.dart</code></td>
      <td><code>PostgreSQL RPC</code></td>
      <td>RPC <code>create_order_atomic</code> mengurangi stok atomik di server (<code>WHERE id = p_produk_id AND stok &gt;= p_jumlah</code>) dan <code>update_order_status_atomic</code> memulihkan stok 1x saat dibatalkan penjual, dengan penguncian status final (<code>selesai</code> / <code>dibatalkan</code>).</td>
    </tr>
    <tr>
      <td><strong>Kontak WhatsApp &amp; Utilitas</strong><br /><code>phone_utils.dart</code>, <code>currency_utils.dart</code>, <code>category_utils.dart</code></td>
      <td><code>url_launcher ^6.3.1</code>,<br />Dart Core</td>
      <td>Normalisasi nomor WA (9&ndash;20 digit), tautan <code>https://wa.me/62...</code> dengan pesan otomatis nama penjual &amp; produk, format harga <code>Rp 15.000</code> (tanpa desimal), dan gradien placeholder warna per kategori saat foto kosong.</td>
    </tr>
    <tr>
      <td><strong>Antarmuka &amp; Tema Desain</strong><br /><code>app_colors.dart</code>, <code>app_theme.dart</code></td>
      <td><code>material_ui ^1.1.0</code>,<br /><code>google_fonts ^6.2.1</code>,<br /><code>provider ^6.1.2</code></td>
      <td>Palet warna resmi Mual Nauli (<code>#1E4D3B</code> / <code>#E0A526</code> / <code>#F1F5EC</code>), tipografi <em>Bricolage Grotesque</em> &amp; <em>Figtree</em>, komponen kartu produk dengan dukungan <code>Image.network</code>, flash banner, dan navigasi adaptif.</td>
    </tr>
  </tbody>
</table>

<details open>
<summary><strong>Matriks Hak Akses (RLS + 1 Role Tunggal) &amp; Rumus Transaksi Stok</strong></summary>

| Aksi / Fitur | Tamu (`anon`) | Pengguna Terdaftar (`authenticated`) |
| :--- | :---: | :---: |
| Lihat Beranda, Cari &amp; Filter Produk | Ya | Ya |
| Hubungi Penjual via WhatsApp (`wa.me`) | Ya | Ya |
| Buat Pesanan (`stok > 0`) | Arahkan ke Masuk | Ya (via `create_order_atomic`) |
| Lihat Riwayat Pesanan | Tidak | Ya (Pesanan Dibeli &amp; Pesanan Masuk) |
| Lihat Dashboard Statistik | Tidak | Ya (Produk &amp; Pesanan Masuk Milik Sendiri) |
| Tambah, Ubah &amp; Hapus Produk | Tidak | Ya (Produk Milik Sendiri — RLS) |
| Ubah Status Pesanan &amp; Pulihkan Stok | Tidak | Ya (via `update_order_status_atomic`, Penjual Saja) |
| Ubah Profil (Nama &amp; WhatsApp) &amp; Keluar | Tidak | Ya (Halaman Profil) |

```text
Saat Pesan      : total = jumlah × harga_satuan  |  produk.stok = produk.stok - jumlah  (syarat: jumlah >= 1 dan stok >= jumlah)
Saat Dibatalkan : produk.stok = produk.stok + pesanan.jumlah  (syarat: penjual_id == auth.uid() dan status lama IN ('menunggu', 'diproses'))
Status Final    : 'selesai' dan 'dibatalkan' tidak dapat diubah lagi oleh siapa pun.
```

</details>

<img src="docs/assets/divider-pulse.svg" width="100%" alt="" />

<h2 id="quick-start">
  <img src="docs/assets/icons/terminal.svg" width="22" height="22" align="absmiddle" alt="" />
  Panduan Menjalankan Proyek &amp; Struktur Repositori
</h2>

**Prasyarat:** Flutter SDK 3.x (teruji pada Flutter `3.50.3`), Dart SDK `^3.14.3`, Android SDK, dan koneksi internet ke proyek Supabase `mualnauli`.

> **Penting (Pengaturan Auth Supabase):** Agar pendaftar baru menggunakan nomor WhatsApp bisa langsung masuk tanpa verifikasi email, pastikan opsi **Confirm email** di Dashboard Supabase (**Authentication → Sign In / Providers → Email**) dalam keadaan **nonaktif (OFF)**.

<details open>
<summary><strong>Opsi A &mdash; Jalankan di Emulator / Perangkat Android &amp; Build APK Rilis</strong></summary>

```bash
# 1. Pasang seluruh dependensi Dart/Flutter
flutter pub get

# 2. Analisis statis dan jalankan seluruh unit test
flutter analyze
flutter test

# 3. Jalankan aplikasi pada emulator atau perangkat Android terhubung
flutter run

# 4. Bangun file APK rilis siap pasang
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

</details>

<details>
<summary><strong>Opsi B &mdash; Alur Pengujian Multi-Ponsel</strong></summary>

1. Instal `app-release.apk` pada 2 perangkat Android (HP A &amp; HP B).
2. Di **HP A**, pilih **Daftar** untuk membuat akun penjual, buka tab **Produk** atau **Dashboard**, lalu tambahkan produk beserta foto (otomatis terunggah ke Supabase Storage).
3. Ketuk tombol **Profil** di pojok kanan atas untuk menguji pembaruan nama / nomor WhatsApp atau menekan **Keluar**.
4. Di **HP B**, buka **Beranda** (produk dari HP A langsung tampil online), pilih **Daftar** untuk akun pembeli, lalu pesan produk tersebut (stok berkurang atomik di PostgreSQL).
5. Di **HP A**, buka tab **Pesanan** dan ubah status pesanan ke `diproses`, `selesai`, atau `dibatalkan` (pembatalan memulihkan stok otomatis 1x).

</details>

<details>
<summary><strong>Struktur Repositori Aktual</strong></summary>

```text
mual_nauli/
├── pubspec.yaml
├── analysis_options.yaml
├── README.md
├── android/
│   └── app/
│       ├── build.gradle.kts              # applicationId: com.mualnauli.mual_nauli
│       └── src/main/AndroidManifest.xml  # Izin INTERNET & <queries> https (wa.me)
│
├── lib/
│   ├── main.dart                         # Supabase.initialize(...) + runApp
│   ├── app.dart
│   ├── core/
│   │   ├── config/                       # supabase_config.dart (URL & publishable key)
│   │   ├── theme/                        # app_colors.dart, app_theme.dart
│   │   ├── utils/                        # category_utils, currency_utils, image_storage_utils,
│   │   │                                 # password_utils, phone_utils
│   │   └── widgets/                      # mual_nauli_app_bar, product_card,
│   │                                     # category_placeholder, flash_banner
│   ├── data/
│   │   ├── models/                       # user_model.dart, product_model.dart, order_model.dart
│   │   └── repositories/                 # auth_repository, product_repository, order_repository
│   ├── providers/                        # auth_provider, product_provider, order_provider
│   └── screens/                          # main_shell_screen, home_screen, login_screen,
│                                         # register_screen, profile_screen, dashboard_screen,
│                                         # my_products_screen, product_form_screen,
│                                         # order_create_screen, orders_screen
│
├── test/
│   ├── utils_test.dart                   # 9 unit test (Phone, Currency, Category, Password, Image)
│   └── models_and_supabase_utils_test.dart # 4 unit test (Model UUID/PostgREST & Storage URL)
│
└── docs/
    └── assets/                           # hero-banner.svg, architecture-flow.svg, divider & ikon SVG
```

</details>

<img src="docs/assets/divider-pulse.svg" width="100%" alt="" />

<h2 id="pengujian-terintegrasi">
  <img src="docs/assets/icons/shield.svg" width="22" height="22" align="absmiddle" alt="" />
  Pengujian &amp; Penjaminan Kualitas
</h2>

Terverifikasi bersih pada analisis statis (`No issues found!`) dan seluruh **13 pengujian lulus** (`flutter test`).

```bash
flutter analyze
flutter test
```

<table>
  <thead>
    <tr>
      <th>Berkas Uji Aktual</th>
      <th>Target Verifikasi</th>
      <th>Cakupan Kasus Uji</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><code>test/utils_test.dart</code><br /><sub>(9 kasus uji)</sub></td>
      <td>Utilitas Inti (<code>PhoneUtils</code>, <code>CurrencyUtils</code>, <code>CategoryUtils</code>, <code>PasswordUtils</code>, <code>ImageStorageUtils</code>)</td>
      <td>Normalisasi <code>08</code> &rarr; <code>628</code>, validasi panjang nomor WA, pembentukan URI <code>wa.me</code>, format <code>Rp 15.000</code>, pemetaan label kategori, hashing &amp; verifikasi PBKDF2-HMAC-SHA256, serta validasi ukuran (&le; 3 MB) dan format foto.</td>
    </tr>
    <tr>
      <td><code>test/models_and_supabase_utils_test.dart</code><br /><sub>(4 kasus uji)</sub></td>
      <td>Parsing Model Supabase &amp; Helper Storage</td>
      <td>Parsing <code>UserModel</code> UUID + timestamp, parsing <code>ProductModel</code> dari RPC <code>search_catalog</code> maupun relasi PostgREST, parsing <code>OrderModel</code> &amp; status final, serta deteksi URL remote &amp; ekstraksi path objek bucket <code>product-photos</code>.</td>
    </tr>
  </tbody>
</table>

<img src="docs/assets/divider-pulse.svg" width="100%" alt="" />

<h2 id="dokumentasi-dan-kredit">
  <img src="docs/assets/icons/docs.svg" width="22" height="22" align="absmiddle" alt="" />
  Referensi Berkas &amp; Kredit
</h2>

- **Konfigurasi Paket &amp; Versi:** [`pubspec.yaml`](pubspec.yaml)
- **Konfigurasi Supabase Klien:** [`lib/core/config/supabase_config.dart`](lib/core/config/supabase_config.dart)
- **Konfigurasi Build Android:** [`android/app/build.gradle.kts`](android/app/build.gradle.kts) &amp; [`android/app/src/main/AndroidManifest.xml`](android/app/src/main/AndroidManifest.xml)
- **Suite Pengujian:** [`test/utils_test.dart`](test/utils_test.dart) &amp; [`test/models_and_supabase_utils_test.dart`](test/models_and_supabase_utils_test.dart)
- **Inspirasi Desain README:** [GabzyP/ELITIS](https://github.com/GabzyP/ELITIS)
