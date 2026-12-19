# Pengembangan Aplikasi Pengelolaan Uang Saku Mahasiswa Berbasis Flutter dengan Metode Black Box Testing

**[PERLU LENGKAPI: Nama Penulis Pertama¹\*, Nama Penulis Kedua², ...]**  
¹ [PERLU LENGKAPI: Program Studi Teknik Informatika, Fakultas Teknik, Universitas Islam Madura (FT-UIM), Pamekasan, Indonesia — sesuaikan bila institusi berbeda]  
² [PERLU LENGKAPI: Afiliasi Penulis Kedua, jika ada]  
\* Penulis Korespondensi: [PERLU LENGKAPI: email@domain.ac.id]

---

## Info Artikel

**Riwayat Artikel:**  
Diterima [PERLU LENGKAPI: dd mm yyyy]  
Direvisi [PERLU LENGKAPI: dd mm yyyy]  
Disetujui [PERLU LENGKAPI: dd mm yyyy]

*(Catatan penyusunan: Draf ini mengikuti struktur dan kaidah penulisan artikel ilmiah pada template jurnal acuan SINTA 1 — International Journal of Evaluation and Research in Education (IJERE) — dalam Bahasa Indonesia akademik, serta memadukan substansi dari Panduan Penulisan Proposal TA Fakultas Teknik UIM Pamekasan 2023/2024. Penggunaan template ini tidak menyiratkan bahwa artikel telah terbit atau terindeks pada jurnal terkait.)*

---

## Abstrak

Pengelolaan uang saku secara manual sering kali menyulitkan mahasiswa karena keterbatasan waktu, kurangnya keteraturan pencatatan, serta lemahnya pengendalian pengeluaran harian. Penelitian ini bertujuan mengembangkan **SAKUKU**, aplikasi pengelolaan uang saku mahasiswa berbasis *framework* Flutter dan bahasa pemrograman Dart dengan penyimpanan basis data lokal SQLite melalui pustaka Drift agar dapat dijalankan secara lintas platform (Web, Android, dan desktop Windows). Tahapan penelitian meliputi identifikasi masalah dan analisis kebutuhan, perancangan skema basis data dan antarmuka, implementasi aplikasi beserta fitur finansial inti, serta pengujian fungsional menggunakan metode *Black Box Testing*. Basis data lokal dirancang pada `aturuang_db` (skema versi 2) yang memuat tabel `Transactions` (dengan batasan integritas `CHECK` serta indeks pada `transactionDate` dan `type`), `UserSettingsTable`, dan `SavingsGoals`. Aplikasi menyediakan alur pembuka (*Splash Screen* dan *Welcome Screen*) serta empat modul navigasi utama, yaitu Beranda (total saldo, ringkasan keuangan, progres anggaran bulanan, dan rekomendasi batas pengeluaran harian), Transaksi (tambah, ubah, hapus, cari, filter, dan validasi input), Statistik (grafik batang perbandingan pemasukan–pengeluaran dan rincian pengeluaran per kategori), serta Profil (pengaturan nama, anggaran bulanan, tanggal uang saku berikutnya, dan tema terang/gelap). Pengujian *Black Box Testing* dilakukan terhadap sembilan skenario fungsional utama pada lingkungan Flutter Web (Chrome), meliputi pencatatan pemasukan, pencatatan pengeluaran, validasi nominal kosong, pembaruan saldo, riwayat transaksi, statistik, rekomendasi anggaran, mode gelap, dan halaman profil. Hasil pengujian menunjukkan seluruh skenario berhasil dijalankan (9 berhasil, 0 gagal, persentase keberhasilan 100%). Dengan demikian, aplikasi SAKUKU terbukti mampu menjalankan fungsi dasar pencatatan dan pemantauan uang saku mahasiswa secara konsisten dan terstruktur.

**Kata Kunci:** aplikasi keuangan mahasiswa; *black box testing*; drift sqlite; flutter; pengelolaan uang saku

---

## Abstract

Manual pocket money management often poses challenges for university students due to limited time, irregular record-keeping, and weak control over daily spending. This study aims to develop **SAKUKU**, a student pocket money management application built with the Flutter framework and Dart programming language using a local SQLite database powered by Drift to support cross-platform execution across Web, Android, and Windows desktop. The research stages encompass problem identification and requirements analysis, database schema and user interface design, implementation of core financial features, and functional evaluation using the Black Box Testing method. The local database (`aturuang_db`, schema version 2) comprises `Transactions` (enforcing `CHECK` constraints and indexing on `transactionDate` and `type`), `UserSettingsTable`, and `SavingsGoals`. The application provides an onboarding flow (Splash Screen and Welcome Screen) leading to four primary navigation menus: Home (total balance, financial summary, monthly budget progress, and daily spending limit recommendations), Transactions (create, edit, delete, search, filter, and input validation), Statistics (custom bar charts comparing income versus expenses and category-based spending breakdowns), and Profile (user name, monthly budget, next allowance date, and light/dark theme settings). Black Box Testing was conducted across nine core functional scenarios on Flutter Web (Chrome), covering income recording, expense recording, empty amount validation, balance updates, transaction history, statistics, budget recommendations, dark mode, and profile settings. All nine scenarios passed as expected (9 passed, 0 failed, 100% success rate). Consequently, SAKUKU demonstrates reliable functional readiness for supporting structured student pocket money tracking and monitoring.

**Keywords:** black box testing; drift sqlite; flutter; pocket money management; student finance application

---

## 1. PENDAHULUAN

Kemampuan mengelola keuangan pribadi sejak masa perkuliahan merupakan bagian penting dari investasi modal manusia agar individu mampu mengambil keputusan finansial secara rasional [1]. Bagi mahasiswa—khususnya yang menerima uang saku berkala dalam jumlah terbatas—keseimbangan antara pemasukan, kebutuhan hidup, dan pengeluaran konsumtif sangat menentukan kestabilan finansial mereka [2], [3]. Sejumlah kajian empiris pada mahasiswa di Indonesia menunjukkan bahwa literasi keuangan, besaran uang saku, lingkungan teman sebaya, penggunaan uang elektronik, gaya hidup hedonis, serta pengendalian diri memiliki keterkaitan erat terhadap perilaku pengelolaan keuangan dan kecenderungan konsumtif mahasiswa [4]–[7].

Untuk mengukur perilaku pengelolaan keuangan secara komprehensif, instrumen *Financial Management Behavior Scale* (FMBS) menempatkan pengelolaan arus kas, konsumsi, dan tabungan sebagai indikator utama [8], [9]. Selain faktor pengetahuan dan instrumen perilaku, aspek psikologis seperti *financial self-efficacy* dan *locus of control* juga berperan mendorong kedisiplinan individu dalam mengatur keuangannya [10]–[12]. Dari sudut pandang ekonomi perilaku, konsep *mental accounting* menjelaskan bagaimana individu mengelompokkan dan memantau dana ke dalam pos-pos terpisah berdasarkan sumber dan tujuan penggunaannya [13]. Konsep penganggaran mental (*mental budgeting*) dan pengendalian diri ini terbukti berkorelasi dengan kesejahteraan finansial serta perilaku menabung kaum muda [14]–[16]. Di era transaksi digital, kemudahan pembayaran nontunai sering kali memengaruhi persepsi nilai uang dan pola konsumsi generasi muda [17]–[19], sehingga mahasiswa membutuhkan mekanisme pencatatan konkret untuk mengendalikan pengeluaran harian (*daily expenses*) secara terukur [20]–[23].

Permasalahan utama yang sering muncul di lapangan adalah metode pencatatan keuangan secara manual—baik melalui buku catatan maupun ingatan semata—dianggap kurang praktis, menyita waktu di tengah jadwal perkuliahan, dan rentan terhadap kehilangan data [24]. Selain itu, penelitian terdahulu menemukan bahwa pada kelompok mahasiswa tertentu, literasi keuangan tidak selalu otomatis membentuk perilaku pengelolaan keuangan yang baik tanpa adanya dukungan alat bantu praktis yang mengonversi sisa uang saku menjadi batasan belanja nyata [2]. Oleh karena itu, rumusan masalah dalam penelitian ini adalah: (1) bagaimana merancang dan mengimplementasikan aplikasi pengelolaan uang saku mahasiswa berbasis Flutter dengan penyimpanan lokal Drift/SQLite yang mendukung pencatatan pemasukan, pengeluaran, pemantauan saldo, statistik, rekomendasi batas pengeluaran harian, dan pengaturan profil; serta (2) bagaimana memastikan keandalan fungsionalitas utama aplikasi tersebut melalui pengujian *Black Box Testing*.

Sejumlah penelitian terdahulu telah mengembangkan sistem pencatatan maupun pemantauan keuangan. Darwis dkk. [24] mengembangkan aplikasi *MyNeeds* berbasis Flutter dan Dart dengan basis data MySQL melalui pendekatan berorientasi objek (UML) dan pengujian *Black Box* pada tiga skenario utama. Dharmawan [25] menerapkan sistem informasi akuntansi pengelolaan keuangan berbasis web, sementara Rosidi dan Afriyudi [26] merancang aplikasi pencatatan keuangan pribadi berbasis web mobile. Pada studi terdahulu lainnya yang dirujuk dalam [24], Putra [27] merancang aplikasi keuangan mahasiswa berbasis mobile, Hariyani dan Prasetio [28] menelaah penggunaan aplikasi keuangan digital berbasis Android, Setiadi [29] membangun sistem monitoring keuangan operasional berbasis web, dan Lamada dkk. [30] merancang aplikasi pengelolaan keuangan keluarga internal UMKM berbasis Android. Ringkasan perbandingan penelitian terdahulu disajikan pada Tabel 1.

**Tabel 1. Perbandingan Penelitian Terdahulu dengan Aplikasi SAKUKU**

| Penulis & Tahun | Judul Penelitian | Metode Pengembangan / Pengujian | Teknologi / Platform | Hasil Penelitian | Persamaan dengan SAKUKU | Perbedaan dengan SAKUKU |
|---|---|---|---|---|---|---|
| Darwis dkk. (2023) [24] | Pengembangan Aplikasi MyNeeds Berorientasi Objek Untuk Memantau Keuangan Mahasiswa | Berorientasi Objek (UML: *Use Case*, *Class*, *Activity*) dan *Black Box Testing* (3 skenario) | Flutter, Dart, MySQL (Android / *prototipe*) | Prototipe *MyNeeds* berjalan sukses pada seluruh 3 skenario uji untuk login, perencanaan, dan realisasi pengeluaran mahasiswa. | Sama-sama menyasar mahasiswa, menggunakan Flutter/Dart, dan menguji fungsionalitas dengan *Black Box Testing*. | *MyNeeds* memakai MySQL dan fitur autentikasi login; SAKUKU memakai basis data lokal Drift/SQLite lintas platform (Web/Android/Windows) tanpa wajib login, serta menambah grafik statistik, mode gelap, dan rekomendasi pengeluaran harian. |
| Dharmawan (2023) [25] | Penerapan Sistem Informasi Akuntansi Pengelolaan Keuangan Berbasis Website | Pengembangan sistem informasi akuntansi berbasis web (*detail metode lengkap pada naskah asli: [PERLU LENGKAPI]*) | Sistem berbasis Website | Meningkatkan kerapian administrasi dan pelaporan transaksi keuangan secara terstruktur. | Sama-sama berfokus pada pencatatan dan pelaporan transaksi keuangan. | Berfokus pada akuntansi usaha/lembaga berbasis web; SAKUKU berfokus pada uang saku mahasiswa berbasis Flutter dengan rekomendasi belanja harian. |
| Rosidi & Afriyudi (2023) [26] | Aplikasi Pencatatan Keuangan Pribadi Berbasis Web Mobile | Rancang bangun aplikasi web mobile (*detail metode lengkap pada naskah asli: [PERLU LENGKAPI]*) | Web Mobile | Menghasilkan aplikasi pencatatan keuangan pribadi yang fleksibel diakses melalui peramban perangkat bergerak. | Sama-sama memfasilitasi pencatatan pemasukan dan pengeluaran pribadi secara fleksibel. | Dibangun sebagai aplikasi web mobile umum; SAKUKU dibangun dengan Flutter serta menyediakan kalkulasi batas pengeluaran harian berbasis sisa anggaran dan sisa hari dalam bulan berjalan. |
| Putra (2017) [27] *(dirujuk dalam [24])* | Perancangan Aplikasi Keuangan Mahasiswa Berbasis Mobile | Perancangan aplikasi mobile | Aplikasi Mobile | Menghasilkan rancangan aplikasi untuk membantu pengelolaan keuangan mahasiswa. | Sama-sama menargetkan pengelolaan keuangan mahasiswa pada perangkat bergerak. | Merujuk [24], fokus utama pada pencatatan pengeluaran tanpa pemetaan sumber dana dan analisis statistik interaktif; SAKUKU mencatat pemasukan sekaligus pengeluaran serta menyediakan visualisasi statistik dan mode tema adaptif. |
| Hariyani & Prasetio (2021) [28] *(dirujuk dalam [24])* | Penggunaan Aplikasi Keuangan Digital Berbasis Android untuk Manajemen Keuangan Pribadi | Analisis penggunaan aplikasi Android | Android | Mendeskripsikan pemanfaatan aplikasi keuangan digital dalam manajemen keuangan pribadi. | Sama-sama menyoroti manajemen keuangan pribadi pada platform digital. | Bersifat studi penggunaan/pemanfaatan aplikasi yang sudah ada; SAKUKU merupakan pengembangan perangkat lunak langsung hingga tahap implementasi basis data dan pengujian *Black Box*. |
| Setiadi (2021) [29] *(dirujuk dalam [24])* | Aplikasi Monitoring Keuangan Bagian Operasional di Starindo Berbasis Web | Pengembangan aplikasi web | Web | Menghasilkan sistem monitoring keuangan operasional perusahaan. | Sama-sama memiliki fungsi pemantauan arus kas masuk dan keluar. | Ditujukan untuk operasional perusahaan; SAKUKU dirancang khusus untuk anggaran uang saku individu mahasiswa. |
| Lamada dkk. (2023) [30] *(dirujuk dalam [24])* | Perancangan Aplikasi Pengelolaan Keuangan Keluarga Internal UMKM Berbasis Android | Perancangan aplikasi Android | Android | Menghasilkan rancangan aplikasi pencatatan keuangan keluarga/UMKM berbasis Android. | Sama-sama memanfaatkan platform mobile untuk pencatatan transaksi keuangan. | Berfokus pada keuangan keluarga/UMKM; SAKUKU difokuskan pada uang saku mahasiswa dan mendukung kompilasi Web, Android, dan desktop Windows dengan Drift/SQLite. |

Berdasarkan Tabel 1, terdapat celah antara kajian empiris perilaku keuangan mahasiswa [2]–[7], [21] yang berhenti pada analisis statistik faktor penentu dan kebutuhan akan aplikasi praktis yang menerjemahkan sisa anggaran bulanan menjadi panduan batas pengeluaran harian. Sebagian besar aplikasi pencatatan sebelumnya juga berfokus pada perekaman transaksi masa lalu atau membutuhkan server basis data eksternal seperti MySQL [24]. Oleh sebab itu, tujuan penelitian ini adalah merancang, mengimplementasikan, dan menguji aplikasi **SAKUKU** sebagai pengelola uang saku mahasiswa berbasis Flutter dan Drift/SQLite dengan lingkup batasan masalah mencakup: (1) pencatatan transaksi pemasukan dan pengeluaran beserta validasi nominal, (2) perhitungan saldo otomatis dan riwayat transaksi dengan pencarian serta filter jenis, (3) visualisasi statistik keuangan berbasis periode dan kategori, (4) perhitungan rekomendasi batas pengeluaran harian berdasarkan sisa anggaran bulanan terhadap sisa hari dalam bulan berjalan, (5) pengaturan profil pengguna, anggaran bulanan, tanggal uang saku berikutnya, serta mode terang/gelap, dan (6) pengujian fungsional menggunakan metode *Black Box Testing* pada 9 skenario utama. Manfaat penelitian ini adalah menyediakan sarana pencatatan uang saku mahasiswa yang terstruktur, cepat diakses secara lokal tanpa ketergantungan koneksi server eksternal, serta terdokumentasi kelayakan fungsionalnya. Kontribusi objektif penelitian ini terletak pada integrasi arsitektur penyimpanan lokal *cross-platform* berbasis Drift/SQLite (mendukung native SQLite pada Android/Windows serta `sqlite3.wasm` dan `drift_worker.js` pada Flutter Web) dengan fitur rekomendasi batas belanja harian mahasiswa dalam satu aplikasi terpadu.

---

## 2. METODE PENELITIAN

Penelitian ini merupakan penelitian rekayasa perangkat lunak terapan (*applied software engineering*) yang dilaksanakan melalui tahapan sistematis mulai dari identifikasi permasalahan hingga pengujian fungsional aplikasi. [PERLU LENGKAPI: Waktu dan tempat pelaksanaan penelitian secara spesifik, misalnya bulan/tahun dan program studi/laboratorium tempat pengembangan dan pengujian dilakukan].

### 2.1. Alat dan Bahan Penelitian

Pengembangan dan pengujian aplikasi SAKUKU memanfaatkan perangkat lunak dan pustaka aktual yang tercatat pada konfigurasi proyek (`pubspec.yaml` dan `pubspec.lock`), meliputi:
1. **Flutter SDK versi 3.47.9** (saluran *stable*) dan bahasa pemrograman **Dart versi 3.13.7** (`sdk: >=3.0.0 <4.0.0`) dengan desain antarmuka **Material 3**.
2. **Pustaka Basis Data Lokal:** `drift` (v2.35.4), `drift_flutter` (v0.3.1), dan `sqlite3` (v3.5.2), serta *dev dependencies* `build_runner` (v2.10.4) dan `drift_dev` (v2.35.3) untuk *code generation* skema basis data.
3. **Pustaka Pendukung:** `intl` (v0.19.0) untuk pemformatan tanggal lokal Indonesia (`id_ID`) dan `path_provider` (v2.1.6) untuk akses direktori penyimpanan platform *native*.
4. **Dukungan WebAssembly untuk Flutter Web:** berkas `sqlite3.wasm` dan `drift_worker.js` pada direktori `web/`.
5. **Lingkungan Eksekusi & Pengujian:** Peramban Google Chrome (`localhost:57915`) untuk pengujian fungsional *Black Box*, serta unit test memori menggunakan `flutter_test` dan `NativeDatabase.memory()`. [PERLU LENGKAPI: Spesifikasi perangkat keras komputer/laptop pengembangan dan pengujian].

### 2.2. Tahapan Pengembangan Aplikasi

Proses pengembangan aplikasi SAKUKU dilaksanakan dalam lima tahap berurutan sebagai berikut:

#### 2.2.1. Identifikasi Permasalahan dan Analisis Kebutuhan
Tahap pertama mengidentifikasi kebutuhan mahasiswa dalam mengelola uang saku bulanan agar tidak mengalami kehabisan dana sebelum jadwal uang saku berikutnya. [PERLU LENGKAPI: Metode pengumpulan data kebutuhan pengguna secara rinci, misalnya apakah dilakukan observasi atau wawancara terhadap sejumlah mahasiswa beserta jumlah dan karakteristik respondennya]. Berdasarkan kebutuhan fungsional yang dirumuskan pada basis kode proyek, sistem harus mampu:
- Menyimpan data transaksi pemasukan dan pengeluaran secara persisten pada penyimpanan lokal perangkat.
- Menolak input transaksi dengan nominal kosong, nol, bernilai negatif, atau kategori kosong.
- Menghitung total pemasukan, total pengeluaran, dan saldo bersih secara otomatis.
- Menampilkan riwayat transaksi yang dapat dicari (*search*) dan disaring (*filter*) berdasarkan jenis transaksi.
- Menyajikan statistik perbandingan pemasukan–pengeluaran serta proporsi pengeluaran per kategori.
- Menghitung rekomendasi batas pengeluaran harian dari sisa anggaran bulanan yang tersedia.
- Menyediakan pengaturan profil (nama pengguna, anggaran bulanan, tanggal uang saku berikutnya) serta pergantian tema terang (*light*) dan gelap (*dark*) yang tersimpan permanen.

#### 2.2.2. Perancangan Sistem dan Basis Data
Perancangan arsitektur aplikasi memisahkan lapisan data (`lib/database/`), model (`lib/models/`), pengendali tema (`lib/theme/`), utilitas (`lib/utils/`), dan antarmuka pengguna (`lib/screens/`). Untuk menjaga konsistensi lintas platform (Android, Windows, dan Web), sistem menggunakan pola *Singleton* pada kelas `DatabaseHelper` yang mengelola satu basis data SQLite lokal bernama `aturuang_db` (`schemaVersion = 2`) melalui Drift.

Rancangan skema basis data terdiri atas tiga tabel utama:
1. **Tabel `Transactions` (`transactions`):** menyimpan riwayat transaksi dengan kolom `id` (`INTEGER PRIMARY KEY AUTOINCREMENT`), `type` (`TEXT NOT NULL CHECK (type IN ('income', 'expense'))`), `amount` (`INTEGER NOT NULL CHECK (amount > 0)`), `category` (`TEXT`), `description` (`TEXT NULLABLE`), `transactionDate` (`TEXT`, format `YYYY-MM-DD`), dan `createdAt` (`TEXT`, format ISO 8601). Tabel ini dilengkapi indeks pada kolom `transactionDate` dan `type` untuk mempercepat pencarian dan penyaringan data.
2. **Tabel `UserSettingsTable` (`user_settings_table`):** menyimpan pengaturan utama pengguna pada `id = 1`, meliputi kolom `user_name` (`TEXT`), `monthly_budget` (`INTEGER`, bawaan `0`), `next_allowance_date` (`TEXT NULLABLE`), dan `theme_mode` (`TEXT`, bawaan `'light'`).
3. **Tabel `SavingsGoals` (`savings_goals`):** ditambahkan pada migrasi skema versi 2 untuk menyimpan target tabungan (`id`, `title`, `targetAmount`, `savedAmount`, `createdAt`).

[PERLU LENGKAPI: Diagram perancangan sistem seperti *Use Case Diagram*, *Activity Diagram*, atau *Entity Relationship Diagram (ERD)* jika diperlukan untuk melengkapi dokumentasi visual perancangan sesuai praktik penulisan skripsi/artikel RPL].

#### 2.2.3. Implementasi Aplikasi Menggunakan Flutter
Implementasi kode dilakukan secara modular di dalam direktori `lib/`:
- `main.dart` menginisialisasi binding Flutter, format tanggal lokal `id_ID`, memuat preferensi tema pengguna dari `DatabaseHelper.instance.getUserSettings()`, lalu menjalankan `AturUangApp` yang dibungkus `ValueListenableBuilder<ThemeMode>` pada `appThemeMode`.
- Alur antarmuka diawali oleh `SplashScreen` (animasi *fade* dan *scale* berdurasi 1.200 ms dengan perpindahan otomatis setelah 3 detik), dilanjutkan ke `WelcomeScreen`, dan masuk ke `HomeScreen` yang menyediakan bilah navigasi bawah (*Bottom Navigation Bar* / `NavigationBar` Material 3) berisi empat tab: **Beranda**, **Transaksi**, **Statistik**, dan **Profil**.

#### 2.2.4. Pengujian Menggunakan Metode Black Box Testing
Pengujian perangkat lunak dilakukan dengan metode *Black Box Testing*, yaitu teknik pengujian fungsional yang berfokus pada kesesuaian antara masukan pengguna dan keluaran yang dihasilkan sistem tanpa memeriksa rincian internal alur kode saat skenario dijalankan. Berdasarkan instrumen pengujian yang telah ditetapkan, disusun **9 skenario pengujian** yang mencakup: (1) penambahan transaksi pemasukan, (2) penambahan transaksi pengeluaran, (3) validasi nominal kosong, (4) perubahan saldo setelah transaksi, (5) tampilan riwayat transaksi, (6) tampilan statistik keuangan, (7) fitur rekomendasi anggaran, (8) pengaktifan mode gelap, dan (9) halaman profil.

Tingkat keberhasilan pengujian dihitung menggunakan persamaan persentase keberhasilan (1):

$$\text{Persentase Keberhasilan} = \left(\frac{\text{Jumlah Skenario Berhasil}}{\text{Jumlah Seluruh Skenario}}\right) \times 100\% \quad (1)$$

---

## 3. HASIL DAN PEMBAHASAN

### 3.1. Hasil Implementasi Arsitektur dan Basis Data Lokal

Aplikasi **SAKUKU** (bernama paket `atur_uang` pada konfigurasi proyek dan berlabel versi `1.0.0` pada antarmuka aplikasi) berhasil diimplementasikan menggunakan *framework* Flutter dengan pemisahan struktur kode di dalam folder `lib/` sebagaimana terlihat pada struktur modul berikut:
- **Lapisan Basis Data (`lib/database/database_helper.dart` & `database_helper.g.dart`):** Mengelola seluruh operasi CRUD (*Create, Read, Update, Delete*) dan agregasi transaksi secara *asynchronous*. Total pemasukan (`getTotalIncome()`) dan total pengeluaran (`getTotalExpense()`) dihitung melalui kueri SQL `SELECT COALESCE(SUM(amount), 0) AS total FROM transactions WHERE type = ?` dengan parameter terikat (*parameterized query*), sedangkan saldo (`getBalance()`) diperoleh dari selisih antara total pemasukan dan total pengeluaran. Untuk dukungan Flutter Web, `driftDatabase()` dikonfigurasi menggunakan `DriftWebOptions` yang menunjuk langsung ke berkas `sqlite3.wasm` dan `drift_worker.js`.
- **Lapisan Model dan Utilitas (`lib/models/`, `lib/utils/`, `lib/theme/`):** Kelas `TransactionModel` dan `UserSettings` berfungsi sebagai representasi objek Dart dengan metode konversi `fromMap()` dan `toMap()`. `CurrencyFormatter` memformat angka bulat Rupiah menggunakan pemisah ribuan titik (`.`), `DateHelper` menangani konversi format `YYYY-MM-DD`, dan `theme_controller.dart` menyediakan `ValueNotifier<ThemeMode>` agar perubahan mode terang/gelap langsung memperbarui tema aplikasi secara reaktif.

Pada tingkat basis data versi 2, terdapat pula unit pengujian otomatis pada `test/database_helper_test.dart` berbasis `NativeDatabase.memory()` yang menguji penyimpanan serta pengambilan transaksi, perhitungan agregasi saldo, dan pembaruan pengaturan pengguna. [PERLU LENGKAPI: Hasil eksekusi perintah `flutter test` terbaru jika ingin melaporkan verifikasi *unit test* terpisah sebagai data pendukung tambahan].

### 3.2. Hasil Implementasi Antarmuka dan Fitur Aplikasi

Secara fungsional, alur penggunaan SAKUKU dimulai dari `SplashScreen` bertema gradasi ungu yang menampilkan ikon dompet, judul **SAKUKU**, dan indikator pemuatan sebelum berpindah otomatis ke `WelcomeScreen`. Setelah pengguna menekan tombol *"Mulai →"*, aplikasi menampilkan `HomeScreen` dengan empat menu utama pada bilah navigasi bawah.

#### a. Halaman Utama (Beranda) dan Rekomendasi Batas Pengeluaran Harian
Pada tab **Beranda** (`home_screen.dart`), aplikasi memuat data saldo, pemasukan, pengeluaran, pengaturan pengguna, dan 5 transaksi terbaru secara *asynchronous* melalui `FutureBuilder` serta menyediakan mekanisme `RefreshIndicator` dan tampilan galat (*_ErrorView*) dengan tombol *"Coba Lagi"* apabila pemuatan basis data gagal. Komponen utama pada Beranda mencakup:
1. **Header dan Kartu Total Saldo:** Menampilkan sapaan, nama pengguna dari `UserSettings`, tanggal hari ini berformat lokal Indonesia, serta kartu gradasi ungu yang merangkum `Total Saldo Kamu`, `Pemasukan`, dan `Pengeluaran`.
2. **Ringkasan Keuangan dan Menu Pintasan:** Menyajikan dua kartu ringkasan dan 6 tombol pintasan (*Kelola Saldo*, *Pemasukan*, *Pengeluaran*, *Laporan*, *Tips Hemat*, dan *Target Tabungan*). Secara objektif berdasarkan kode sumber saat ini, pintasan *Pemasukan* dan *Pengeluaran* mengarahkan pengguna ke tab Transaksi, *Laporan* mengarahkan ke tab Statistik, sedangkan *Kelola Saldo*, *Tips Hemat*, dan *Target Tabungan* menampilkan dialog informasi. Meskipun modul `SavingsScreen` (`lib/screens/savings_screen.dart`) dan tabel `SavingsGoals` sudah tersedia di kode sumber, fitur tersebut belum ditautkan secara langsung ke tombol pintasan Beranda maupun bilah navigasi utama. Demikian pula berkas `lib/services/budget_service.dart` dan widget pada `lib/widgets/` masih berupa *placeholder* karena komponen antarmuka diimplementasikan langsung pada masing-masing berkas di `lib/screens/`.
3. **Kartu Anggaran Bulanan dan Rekomendasi SAKUKU:** Menampilkan perbandingan pengeluaran terhadap `monthlyBudget` melalui `LinearProgressIndicator`. Selanjutnya, kartu **Rekomendasi SAKUKU** menghitung batas pengeluaran harian yang disarankan dengan membagi sisa anggaran (`monthlyBudget - expense`) terhadap jumlah hari tersisa hingga awal bulan berikutnya:

$$\text{Batas Harian} = \left\lfloor \frac{\text{Sisa Anggaran Bulanan}}{\text{Sisa Hari hingga Akhir Bulan}} \right\rfloor \quad (2)$$

Apabila `monthlyBudget <= 0`, kartu menampilkan arahan untuk mengatur anggaran melalui halaman Profil; sedangkan apabila pengeluaran melebihi anggaran (`remainingBudget < 0`), sistem menampilkan peringatan agar mengurangi pengeluaran yang tidak penting.

> **[PERLU LENGKAPI — Gambar 1. Tampilan Halaman Utama (Beranda) Aplikasi SAKUKU beserta Kartu Saldo dan Kartu Rekomendasi SAKUKU]:**  
> *Screenshot tab Beranda belum tersedia di folder `artikel riset/artikel/ss pengujian/`. Tambahkan tangkapan layar tab Beranda agar kartu Total Saldo, Anggaran Bulanan, dan Rekomendasi SAKUKU dapat ditampilkan sebagai bukti visual.*

#### b. Pencatatan Pemasukan, Pengeluaran, Validasi Input, Saldo, dan Riwayat Transaksi
Tab **Transaksi** (`transaction_screen.dart`) menyediakan pengelolaan transaksi lengkap (tambah, lihat, cari, saring, ubah, dan hapus). Pengguna dapat menekan tombol *"Tambah Transaksi"* untuk membuka formulir modal (*modal bottom sheet*) yang berisi pilihan jenis transaksi (*Pemasukan* atau *Pengeluaran*), kolom *Nominal (Rp)*, *Kategori*, *Deskripsi*, dan pemilih *Tanggal Transaksi*.

Pada kolom nominal, sistem menerapkan validasi masukan menggunakan `int.tryParse` sehingga masukan kosong, bukan angka, atau bernilai `<= 0` akan ditolak dan memunculkan pesan peringatan berwarna merah *"Masukkan nominal yang valid"*. Kolom kategori juga divalidasi agar tidak kosong (`"Kategori wajib diisi"`). Bukti validasi nominal kosong pada formulir modal transaksi ditunjukkan pada Gambar 2.

![Validasi nominal kosong pada formulir Tambah Transaksi SAKUKU](ss%20pengujian/mengosongkan%20kolom%20ominal.png)  
**Gambar 2.** Pengujian validasi kolom nominal kosong pada formulir Tambah Transaksi (sistem menolak masukan dan menampilkan pesan *"Masukkan nominal yang valid"*).

Ketika pengguna memasukkan nominal yang valid dan menekan *"Simpan Transaksi"*, data disimpan ke tabel `Transactions` di Drift/SQLite dan daftar transaksi serta saldo bersih diperbarui secara otomatis. Pada tangkapan layar pengujian di browser Chrome (`localhost:57915`), Gambar 3 menunjukkan perubahan saldo bersih menjadi `Rp 450.000` (berasal dari pemasukan `Rp 550.000` dikurangi pengeluaran `Rp 100.000`) beserta tampilan *Riwayat Transaksi* pada filter *Semua*.

![Saldo bersih dan riwayat transaksi pada tab Transaksi](ss%20pengujian/pengujian%20nominal%20valid.png)  
**Gambar 3.** Tampilan saldo bersih (`Rp 450.000`), ringkasan pemasukan/pengeluaran, dan riwayat transaksi pada filter *Semua*.

Pengguna juga dapat menyaring daftar transaksi menggunakan `ChoiceChip` untuk menampilkan transaksi **Pemasukan** saja (Gambar 4) atau **Pengeluaran** saja (Gambar 5), serta mencari berdasarkan kata kunci kategori, deskripsi, atau nominal. Pada Gambar 4 dan Gambar 5 terlihat pula pembaruan agregasi setelah transaksi lanjutan dicatat (`Pemasukan Rp 550.000` dari kategori *beasiswa* sebesar `+Rp 500.000` dan `+Rp 50.000`, serta `Pengeluaran Rp 125.000` dari kategori *makanan* sebesar `-Rp 100.000` dan `-Rp 25.000`).

![Riwayat transaksi filter Pemasukan](ss%20pengujian/pemasukan.png)  
**Gambar 4.** Daftar riwayat transaksi dengan filter *Pemasukan* aktif (menampilkan dua transaksi pemasukan berjumlah total `Rp 550.000`).  
*[PERLU LENGKAPI: Jika dibutuhkan bukti visual pengisian form modal khusus tipe Pemasukan sebelum disimpan, tambahkan screenshot form pemasukan bernilai valid.]*

![Riwayat transaksi filter Pengeluaran](ss%20pengujian/pengeluaran%20%282%29.png)  
**Gambar 5.** Daftar riwayat transaksi dengan filter *Pengeluaran* aktif (menampilkan dua transaksi pengeluaran berjumlah total `Rp 125.000`).  
*[PERLU LENGKAPI: Screenshot formulir modal dengan tipe Pengeluaran terpilih sebelum disimpan belum tersedia di folder `ss pengujian/`.]*

#### c. Statistik Keuangan
Tab **Statistik** (`statistics_screen.dart`) menampilkan ringkasan kondisi keuangan berdasarkan rentang waktu **7 Hari**, **Bulan Ini**, atau **Semua**. Berbeda dengan aplikasi yang bergantung pada pustaka grafik eksternal, grafik batang *Perbandingan Keuangan* pada SAKUKU dibangun menggunakan komponen tata letak bawaan Flutter (`Row`, `Column`, `Expanded`, dan `Container`) yang menskalakan tinggi batang pemasukan (hijau) dan pengeluaran (merah) secara proporsional terhadap nilai maksimum pada periode berjalan (`M1`–`M5` untuk filter *Bulan Ini*, `Min`–`Sab` untuk *7 Hari*, dan 6 bulan terakhir untuk *Semua*). Di bawah grafik batang terdapat kartu *Pengeluaran per Kategori* yang mengurutkan kategori dari pengeluaran terbesar beserta `LinearProgressIndicator` persentasenya, serta kartu *Analisis Keuangan*. Gambar 6 memperlihatkan tampilan halaman Statistik saat periode *Bulan Ini* menampilkan perbandingan pemasukan terhadap pengeluaran `makanan` sebesar `Rp 125.000` (`100.0%`).

![Halaman Statistik keuangan aplikasi SAKUKU](ss%20pengujian/statistik.png)  
**Gambar 6.** Tampilan tab Statistik yang menampilkan grafik batang *Perbandingan Keuangan* dan rincian *Pengeluaran per Kategori*.

#### d. Profil, Pengaturan Anggaran, Tanggal Uang Saku, dan Mode Terang/Gelap
Tab **Profil** (`profile_screen.dart`) memuat identitas pengguna (*avatar* inisial dan tombol *Edit Profil*), kartu *Anggaran Uang Saku Bulanan*, menu ubah *Anggaran Bulanan*, menu pilih *Tanggal Uang Saku* melalui `showDatePicker`, sakelar *Mode Gelap*, dan kartu *Tentang Aplikasi* (`SAKUKU – Pengelola Uang Saku Mahasiswa Versi 1.0.0`). Seluruh perubahan pada halaman Profil disimpan langsung ke `UserSettingsTable` pada `id = 1`.

Pada kondisi awal mode terang (Gambar 7), anggaran bulanan tercatat `Rp 0` dan tanggal uang saku bertuliskan *"Belum diatur"*. Ketika sakelar *Mode Gelap* diaktifkan, `appThemeMode.value` berubah menjadi `ThemeMode.dark` dan tampilan halaman Profil beralih menjadi tema gelap secara langsung (Gambar 8). Pengaturan anggaran bulanan menjadi `Rp 1.000.000` dan penetapan tanggal uang saku berikutnya menjadi `17/01/2027` ditunjukkan pada Gambar 9 dan Gambar 10.

![Halaman Profil dalam mode terang](ss%20pengujian/profil.png)  
**Gambar 7.** Tampilan tab Profil pada mode terang (*light mode*) dengan kondisi awal anggaran `Rp 0`.

![Halaman Profil dengan Mode Gelap aktif](ss%20pengujian/mode%20gelap.png)  
**Gambar 8.** Tampilan tab Profil setelah sakelar *Mode Gelap* diaktifkan beserta kartu *Tentang Aplikasi* versi `1.0.0`.

![Pengaturan Anggaran Bulanan pada Profil](ss%20pengujian/anggaran%20bulanan.png)  
**Gambar 9.** Perubahan nilai *Anggaran Uang Saku Bulanan* menjadi `Rp 1.000.000` pada tab Profil mode gelap.

![Pengaturan Tanggal Uang Saku berikutnya](ss%20pengujian/tgl%20uang%20saku.png)  
**Gambar 10.** Penetapan *Tanggal Uang Saku* berikutnya (`17/01/2027`) yang tersimpan pada kartu anggaran dan daftar informasi keuangan.

*(Catatan implementasi objektif: Berdasarkan pembacaan kode sumber, adaptasi penuh `Theme.of(context)` pada tema gelap diterapkan pada konfigurasi `MaterialApp` dan `ProfileScreen`, sedangkan sebagian komponen pada `HomeScreen`, `TransactionScreen`, dan `StatisticsScreen` masih menggunakan konstanta warna latar terang secara eksplisit.)*

---

### 3.3. Hasil Pengujian Black Box Testing

Pengujian fungsional dilakukan menggunakan metode *Black Box Testing* terhadap sembilan skenario utama pada aplikasi SAKUKU yang dijalankan pada peramban Chrome (`localhost:57915`). Rekapitulasi skenario, hasil yang diharapkan, hasil aktual, dan status pengujian disajikan pada Tabel 2 sesuai dokumen hasil pengujian resmi proyek.

**Tabel 2. Hasil Pengujian Black Box Testing Aplikasi SAKUKU**

| No. | Fitur yang Diuji | Skenario Pengujian | Hasil yang Diharapkan | Hasil Aktual | Status |
|---|---|---|---|---|---|
| 1 | Pemasukan | Menambahkan transaksi pemasukan | Data tersimpan | Data tersimpan | Berhasil |
| 2 | Pengeluaran | Menambahkan transaksi pengeluaran | Data tersimpan | Data tersimpan | Berhasil |
| 3 | Validasi nominal | Mengosongkan kolom nominal | Sistem menolak input | Sistem menolak input | Berhasil |
| 4 | Saldo | Memeriksa perubahan saldo setelah transaksi | Saldo diperbarui sesuai transaksi | Saldo berubah | Berhasil |
| 5 | Riwayat transaksi | Membuka halaman riwayat transaksi | Data transaksi ditampilkan | Data ditampilkan | Berhasil |
| 6 | Statistik | Membuka halaman statistik | Grafik keuangan ditampilkan | Grafik ditampilkan | Berhasil |
| 7 | Rekomendasi anggaran | Membuka fitur rekomendasi anggaran | Rekomendasi batas pengeluaran ditampilkan | Rekomendasi ditampilkan | Berhasil |
| 8 | Mode gelap | Mengaktifkan mode gelap | Tampilan berubah menjadi gelap | Tampilan berubah | Berhasil |
| 9 | Profil | Membuka dan menggunakan halaman profil | Fitur profil dapat digunakan | Fitur berjalan | Berhasil |

Berdasarkan Persamaan (1), persentase keberhasilan dari 9 skenario pengujian di atas adalah:

$$\text{Persentase Keberhasilan} = \left(\frac{9}{9}\right) \times 100\% = 100\%$$

Seluruh 9 skenario uji berstatus **Berhasil** (9 berhasil, 0 gagal). Meskipun demikian, persentase 100% tersebut hanya merepresentasikan sembilan skenario fungsional utama yang diuji pada dokumen pengujian dan tidak mencakup seluruh kemungkinan kondisi ekstrem (*edge cases*) aplikasi. [PERLU LENGKAPI: Rincian data input uji spesifik untuk masing-masing skenario—misalnya nominal dan kategori uji pada skenario 1, 2, dan 7—serta hasil pengujian lintas perangkat pada build Android APK dan Windows desktop apabila hendak dilaporkan sebagai pengujian multiplatform penuh].

---

### 3.4. Pembahasan Komparatif

Dibandingkan dengan aplikasi *MyNeeds* oleh Darwis dkk. [24] yang menggunakan pendekatan basis data terpusat MySQL dan fitur autentikasi login, SAKUKU memilih pendekatan *offline-first* dengan basis data lokal SQLite berbasis Drift. Pemilihan arsitektur ini memungkinkan mahasiswa langsung mencatat transaksi pemasukan dan pengeluaran secara cepat tanpa proses registrasi maupun ketergantungan koneksi internet ke server eksternal, sekaligus mendukung kompilasi untuk Web (`sqlite3.wasm` + `drift_worker.js`), Android, dan Windows dari satu basis kode Dart/Flutter.

Dari perspektif teori ekonomi perilaku, fitur pengelompokan transaksi berdasarkan kategori dan jenis (*income* vs *expense*) serta pemantauan sisa anggaran bulanan selaras dengan penerapan konsep *mental accounting* [13], [21]–[23]. Fitur **Rekomendasi SAKUKU** juga menjawab celah yang dikemukakan Santi Wati dkk. [2], yakni mengubah informasi sisa uang saku menjadi acuan batas pengeluaran harian yang lebih konkret bagi mahasiswa.

Meskipun seluruh skenario *Black Box Testing* berjalan sesuai harapan, penelitian ini memiliki beberapa keterbatasan objektif yang perlu dicatat:
1. Pengujian baru berfokus pada verifikasi fungsional (*Black Box Testing*) terhadap 9 skenario inti dan belum mencakup evaluasi kebergunaan pengguna akhir oleh responden mahasiswa (misalnya menggunakan *System Usability Scale* atau wawancara kepuasan pengguna).
2. Modul *Target Tabungan* (`SavingsScreen` dan tabel `SavingsGoals`) telah tersedia di lapisan kode dan basis data versi 2, tetapi belum terhubung ke navigasi utama antarmuka sehingga belum masuk dalam cakupan skenario pengujian.
3. Dukungan tema gelap secara menyeluruh perlu diseragamkan pada layar Beranda, Transaksi, dan Statistik yang saat ini masih mendefinisikan beberapa konstanta warna latar terang secara statis.

---

## 4. KESIMPULAN

Penelitian ini telah menghasilkan aplikasi **SAKUKU** sebagai pengelola uang saku mahasiswa berbasis *framework* Flutter dan bahasa Dart dengan basis data lokal SQLite melalui Drift (`aturuang_db`, skema versi 2). Fitur utama yang berhasil diimplementasikan dan terverifikasi dalam kode sumber meliputi alur pembuka (*Splash Screen* dan *Welcome Screen*), pencatatan serta pengelolaan transaksi pemasukan dan pengeluaran beserta validasi input, perhitungan saldo otomatis, pencarian dan penyaringan riwayat transaksi, visualisasi statistik keuangan berbasis periode dan kategori, perhitungan rekomendasi batas pengeluaran harian berdasarkan sisa anggaran bulanan, serta pengaturan profil pengguna dan mode tema terang/gelap.

Berdasarkan pengujian fungsional menggunakan metode *Black Box Testing* terhadap 9 skenario utama—yaitu penambahan pemasukan, penambahan pengeluaran, validasi nominal kosong, pembaruan saldo, tampilan riwayat transaksi, statistik keuangan, rekomendasi anggaran, mode gelap, dan halaman profil—diperoleh hasil **9 skenario berhasil dan 0 skenario gagal** dengan persentase keberhasilan **100%** untuk skenario yang diuji. Untuk penelitian lanjutan, disarankan agar pengembangan berikutnya menghubungkan modul *Target Tabungan* (`SavingsScreen`) ke navigasi utama, menyeragamkan dukungan mode gelap di seluruh halaman, serta melaksanakan pengujian langsung pada perangkat Android dan Windows disertai evaluasi pengalaman pengguna pada mahasiswa secara empiris.

---

## UCAPAN TERIMA KASIH

[PERLU LENGKAPI: Ucapan terima kasih kepada institusi, dosen pembimbing, atau pihak pendukung penelitian apabila ada.]

---

## DAFTAR PUSTAKA

[1] A. Lusardi and O. S. Mitchell, “The economic importance of financial literacy: Theory and evidence,” *Journal of Economic Literature*, vol. 52, no. 1, pp. 5–44, 2014, doi: 10.1257/jel.52.1.5.

[2] Santi Wati, S. Nurwati, B. Frista, A. A. Suharna, A. Firnanda, and J. Jodie, “Pengaruh literasi keuangan, uang saku, gaya hidup hedonisme terhadap pengelolaan keuangan mahasiswa Universitas Palangka Raya,” *EKOMA: Jurnal Ekonomi, Manajemen, Akuntansi*, vol. 4, no. 6, pp. 8524–8540, 2025, doi: 10.56799/ekoma.v4i6.9883.

[3] J. B. Halik, M. Y. Halik, I. F. Latiep, and E. Balaba, “Pengaruh literasi keuangan, gaya hidup, uang saku mahasiswa dalam pengelolaan keuangan pribadi pada mahasiswa Universitas Kristen Indonesia Paulus Makassar,” *Accounting Profession Journal (APAJI)*, vol. 5, no. 1, pp. 51–67, 2023.

[4] F. Herlina and I. A. Sari, “Pengaruh literasi keuangan, pengelolaan uang saku dan kontrol diri terhadap perilaku konsumtif mahasiswa Pendidikan Ekonomi Universitas PGRI Semarang,” *Jurnal Spirit Edukasia*, vol. 3, no. 2, pp. 1–10, 2023.

[5] I. I. Haq, N. Tubastuvi, W. Purwidianti, and H. Widhidanono, “Pengaruh literasi keuangan, teman sebaya, electronic money, gaya hidup, dan kontrol diri terhadap perilaku konsumtif mahasiswa,” *Jurnal Manajemen dan Bisnis Indonesia*, vol. 9, no. 1, pp. 73–89, 2023, doi: 10.32528/jmbi.v9i1.349.

[6] S. F. Wahyuni, R. Radiman, and D. Kinanti, “Pengaruh literasi keuangan, lifestyle hedonis dan sikap keuangan pribadi terhadap perilaku keuangan mahasiswa,” *Owner*, vol. 7, no. 1, pp. 656–671, 2023, doi: 10.33395/owner.v7i1.1304.

[7] S. N. Ariska, J. Jusman, and A. Asriany, “Pengaruh literasi keuangan, financial teknologi dan gaya hidup hedonisme terhadap perilaku keuangan mahasiswa,” *Owner*, vol. 7, no. 3, pp. 2662–2673, 2023, doi: 10.33395/owner.v7i3.1234.

[8] J. Dew and J. J. Xiao, “The Financial Management Behavior Scale: Development and validation,” *Journal of Financial Counseling and Planning*, vol. 22, no. 1, pp. 43–59, 2011.

[9] V. Mathew, M. A. Sanjeev, K. Goyal, A. V. Biju, and J. J. Xiao, “Financial Management Behavior Scale: A re-conceptualization for emerging markets,” *Financial Services Review*, p. e003, 2026, doi: 10.61190/chts3t53.

[10] J. S. N. Arifa and R. Setiyani, “Pengaruh pendidikan keuangan di keluarga, pendapatan, dan literasi keuangan terhadap financial management behavior melalui financial self-efficacy sebagai variabel mediasi,” *Economic Education Analysis Journal*, vol. 9, no. 2, pp. 552–568, 2020, doi: 10.15294/eeaj.v9i2.39431.

[11] N. Mahmuda and S. Anwar, “Literasi keuangan, pendidikan keuangan di keluarga, dan teman sebaya terhadap manajemen keuangan pribadi dengan locus of control sebagai variabel intervening,” *Journal of Economic, Bussines and Accounting (COSTING)*, vol. 7, no. 5, pp. 662–671, 2024, doi: 10.31539/costing.v7i5.8202.

[12] R. Susanti and R. Wangdra, “Pengaruh literasi keuangan, sikap keuangan dan locus of control terhadap perilaku manajemen keuangan mahasiswa jurusan akuntansi,” *ECo-Buss*, vol. 6, no. 3, pp. 1152–1164, 2024, doi: 10.32877/eb.v6i3.1090.

[13] R. H. Thaler, “Mental accounting matters,” *Journal of Behavioral Decision Making*, vol. 12, no. 3, pp. 183–206, 1999.

[14] R. Bai, “Impact of financial literacy, mental budgeting and self control on financial wellbeing: Mediating impact of investment decision making,” *PLOS ONE*, vol. 18, no. 11, p. e0294466, 2023, doi: 10.1371/journal.pone.0294466.

[15] A. S. Alshebami and T. H. H. Aldhyani, “The interplay of social influence, financial literacy, and saving behaviour among Saudi youth and the moderating effect of self-control,” *Sustainability*, vol. 14, no. 14, p. 8780, 2022, doi: 10.3390/su14148780.

[16] J. L. Mawad, S. A. Athari, D. Khalife, and N. Mawad, “Examining the impact of financial literacy, financial self-control, and demographic determinants on individual financial performance and behavior: An insight from the Lebanese crisis period,” *Sustainability*, vol. 14, no. 22, p. 15129, 2022, doi: 10.3390/su142215129.

[17] M. A. M. A. Daqar, S. Arqawi, and S. A. Karsh, “Fintech in the eyes of Millennials and Generation Z (the financial behavior and Fintech perception),” *Banks and Bank Systems*, vol. 15, no. 3, pp. 20–28, 2020, doi: 10.21511/bbs.15(3).2020.03.

[18] L. Hou, S. C. Hsueh, and S. Zhang, “Digital payments and households' consumption: A mental accounting interpretation,” *Emerging Markets Finance and Trade*, vol. 57, no. 7, pp. 2079–2093, 2021, doi: 10.1080/1540496X.2021.1887727.

[19] B. Foster, Sukono, and M. D. Johansyah, “Analysis of the effect of financial literacy, practicality and consumer lifestyle on the use of chip-based electronic money using SEM,” *Sustainability*, vol. 14, no. 1, 2022, doi: 10.3390/su14010032.

[20] A. Ardimansyah, E. Yulindisti, and R. Ginting, “Mental accounting dengan memaknai kondisi keuangan mahasiswa pasca pandemi Covid-19,” *Jurnal Pendidikan Akuntansi (JPAK)*, vol. 11, no. 1, pp. 29–38, 2023, doi: 10.26740/jpak.v11n1.p29-38.

[21] F. Yuliza and Fachruzzaman, “Perilaku mental accounting dalam mengelola daily expenses dari sisi gaya hidup sehari-hari mahasiswa indekos,” *Reslaj: Religion Education Social Laa Roiba Journal*, vol. 6, no. 4, pp. 2007–2017, 2024, doi: 10.47467/reslaj.v6i4.1188.

[22] R. A. Rismarina and A. Maulana, “Pengaruh gaya hidup, literasi keuangan, mental accounting dan locus of control terhadap pengelolaan keuangan Gen-Z,” *Jurnal Ilmiah Akuntansi dan Finansial Indonesia*, vol. 8, no. 1, pp. 52–66, 2024.

[23] S. U. Nuha, R. Meilan, and A. Qoni'ah, “The concept of ‘mental accounting’ as the spirit of personal financial management for millennial women,” *Assets: Jurnal Ilmiah Ilmu Akuntansi Keuangan dan Pajak*, vol. 8, no. 1, pp. 48–55, 2024, doi: 10.30741/assets.v8i1.1226.

[24] M. Darwis, D. Apriani, D. Islamiyati, and R. Agam, “Pengembangan Aplikasi MyNeeds Berorientasi Objek Untuk Memantau Keuangan Mahasiswa,” *Syntax: Jurnal Informatika*, vol. 12, no. 02, pp. 16–26, 2023.

[25] W. S. Dharmawan, “Penerapan sistem informasi akuntansi pengelolaan keuangan berbasis website,” *JUSTIAN: Jurnal Sistem Informasi Akuntansi*, vol. 4, no. 1, pp. 74–83, 2023.

[26] A. Rosidi and A. Afriyudi, “Aplikasi pencatatan keuangan pribadi berbasis web mobile,” *Jurnal Teknologi Informatika dan Komputer*, vol. 9, no. 1, pp. 100–113, 2023.

[27] I. G. N. A. C. Putra, “Perancangan aplikasi keuangan mahasiswa berbasis mobile,” *J. Ilmu Komput.*, vol. 9, no. 2, pp. 9–14, 2017.

[28] R. Hariyani and T. Prasetio, “Penggunaan aplikasi keuangan digital berbasis android untuk manajemen keuangan pribadi,” *Proc. Univ. Pamulang*, vol. 1, no. 1, pp. 57–63, 2021.

[29] B. Setiadi, “Aplikasi monitoring keuangan bagian operasional di starindo berbasis web,” *J. Ind. Eng. Oper. Manag.*, vol. 4, no. 1, pp. 24–29, 2021, doi: 10.31602/jieom.v4i1.5437.

[30] M. S. Lamada, J. M. Parenreng, and T. S. Budi, “Perancangan aplikasi pengelolaan keuangan keluarga internal usaha mikro kecil dan menengah berbasis android (umkm),” *J. MediaTIK*, vol. 6, no. 2, pp. 115–120, 2023.

---

## BIOGRAFI PENULIS

[PERLU LENGKAPI: Foto ukuran 3x4 cm serta biografi singkat masing-masing penulis meliputi riwayat pendidikan, afiliasi program studi/institusi, minat riset, dan alamat email kontak sesuai format template IJERE.]

