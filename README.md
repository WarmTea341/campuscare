# CampusCare
![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white)
![GetX](https://img.shields.io/badge/GetX-%238A2BE2.svg?style=for-the-badge&logo=dart&logoColor=white)

**CampusCare** adalah aplikasi mobile pelaporan dan penanganan masalah fasilitas kampus berbasis **Flutter**, **GetX**, dan **Supabase** (PostgREST, Auth, dan Storage). Aplikasi ini mempermudah mahasiswa melaporkan kerusakan sarana kampus (seperti AC, Wi-Fi, kelistrikan, perabot, dan sanitasi) secara terstruktur serta membantu admin kampus memverifikasi, memprioritaskan, dan memperbarui progres perbaikan secara transparan.

---

## 1. Identitas Aplikasi & Anggota Kelompok

- **Nama Aplikasi:** CampusCare
- **Mata Kuliah:** Praktikum Mobile Programming (UAS)
- **Kelas:** `[Isi Kelas, misal: TI-A / Kelas B]`

### Anggota Kelompok & Pembagian Tugas
| No | Nama Lengkap | NIM | Role & Kontribusi |
| :--- | :--- | :--- | :--- |
| 1 | `[Sholeh Afandi Al Hakim]` | `[240605110162]` | **Backend, Architecture & Core UI:** Desain skema database & RLS Supabase, layanan REST API & Storage (`services/`), model & DTO (`models/`, `dtos/`), GetX controllers & routing (`controllers/`, `routes/`), `SplashView`, `LoginView`, `StudentHomeView`, `ReportFormView`, serta 106 unit & widget tests. |
| 2 | `[Ahmad Zaky Ilyas Fanani]` | `[240605110187]` | **Frontend UI & Shared Components:** Implementasi `AdminHomeView`, `ReportDetailView` (termasuk `StatusTimeline` & panel triage admin), `MyReportsView`, palet tema (`AppColors`), serta komponen bersama (`ReportCard`, `StatusBadge`). |

---

## 2. Fitur Utama & Ketentuan Teknis

### A. Daftar Halaman & Alur Navigasi (6 Layar Utama)
1. **`SplashView` (`/splash`):** Memulihkan sesi login Supabase secara otomatis saat aplikasi dibuka dan mengarahkan pengguna ke halaman sesuai role (`StudentHomeView` atau `AdminHomeView`), atau ke `LoginView` jika belum masuk.
2. **`LoginView` (`/login`):** Autentikasi pengguna menggunakan email dan password kampus melalui `AuthController`.
3. **`StudentHomeView` (`/student-home`):** Dasbor mahasiswa berisi tombol aksi utama **Report an Issue**, filter status laporan, serta daftar laporan milik mahasiswa.
4. **`AdminHomeView` (`/admin-home`):** Dasbor admin untuk memantau seluruh laporan masuk lintas gedung/mahasiswa lengkap dengan filter status dan indikator prioritas.
5. **`ReportFormView` (`/report-form`):** Formulir terpadu untuk membuat laporan baru (*Create*) maupun mengubah laporan yang masih berstatus `Pending` (*Edit*).
6. **`ReportDetailView` (`/report-detail`):** Halaman rincian laporan, bukti foto, riwayat perubahan status kronologis (`StatusTimeline`), tombol Edit/Delete khusus mahasiswa (saat status `Pending`), dan panel *triage* khusus Admin.

### B. Implementasi CRUD (Create, Read, Update, Delete)
- **Create:** Mahasiswa membuat laporan kerusakan baru dengan memilih gedung, ruangan, kategori, maksimal 3 *quick detail tags*, deskripsi opsional, dan foto bukti dari kamera/galeri.
- **Read:** Menampilkan daftar laporan dengan paginasi dan filter status (`All`, `Pending`, `Verified`, `In Progress`, `Resolved`), daftar gedung dan ruangan, detail lengkap laporan, *signed URL* foto privat, serta riwayat status (`report_status_history`).
- **Update:**
  - **Sisi Mahasiswa:** Mengubah isi laporan, mengganti foto, atau menghapus foto lama khusus selama status laporan masih `Pending`.
  - **Sisi Admin:** Melakukan *triage* dengan memajukan status laporan (`Pending` -> `Verified` -> `In Progress` -> `Resolved`), menetapkan tingkat prioritas (`Low`, `Medium`, `High`), dan menambahkan catatan admin (`admin_notes`).
- **Delete:** Mahasiswa dapat menghapus laporan miliknya selama status masih `Pending`, termasuk menghapus file bukti foto terkait dari Supabase Storage.

### C. Fitur Tambahan
1. **Role-Based Access Control (RBAC) & Row-Level Security (RLS):** Pemisahan hak akses otomatis antara **Student** dan **Admin** berdasarkan tabel `profiles` serta kebijakan RLS PostgreSQL.
2. **Filter Status & Paginasi:** Penyaringan daftar laporan berdasarkan status dan pemuatan data bertahap (`limit` & `offset`).
3. **Upload Foto Bukti & Private Signed URL:** Pengambilan gambar via kamera/galeri (`image_picker`), kompresi & validasi ukuran (`<= 5 MB`), penyimpanan di *private bucket* Supabase Storage, serta akses aman menggunakan *temporary signed URL*.
4. **Audit Trail (`StatusTimeline`):** Pelacakan riwayat perubahan status laporan secara kronologis beserta *timestamp*.

### D. Form & Validasi
- **Login Form (`LoginView`):** Validasi format email yang valid dan password tidak kosong sebelum mengirim permintaan ke Supabase Auth.
- **Create / Edit Report Form (`ReportFormView`):**
  - *Cascading dropdown* (`Building` -> `Room` terkunci hingga gedung dipilih).
  - Kategori wajib dipilih; opsi *quick detail tags* menyesuaikan kategori dan dibatasi maksimal **3 tag**.
  - Validasi DTO (`CreateReportRequest.validate()` & `UpdatePendingReportRequest.validate()`) sebelum pemanggilan API.
  - Tombol Edit/Delete disembunyikan dan diblokir otomatis bila status laporan bukan `Pending`.
- **Admin Triage Form (`ReportDetailView`):**
  - Opsi transisi status dibatasi satu arah melalui `ReportStatus.next(status)`.
  - Pemilihan `Priority` diwajibkan saat admin mengubah status dari `Pending` ke `Verified`.

---

## 3. Arsitektur & Teknologi yang Digunakan

### A. Tech Stack & Packages
- **Framework:** Flutter SDK (Dart)
- **State Management & Routing:** `get` (GetX `GetxController`, `.obs`, `Obx`, `GetPage`)
- **Backend & Database:** `supabase_flutter` (PostgreSQL PostgREST, Supabase Auth, Supabase Storage)
- **HTTP & Media:** `http`, `image_picker`
- **Testing:** `flutter_test`, `http/testing.dart` (`MockClient`)

### B. Informasi REST API (Supabase PostgREST, Auth & Storage)
- **Base URL:** `<SUPABASE_URL>` (dikonfigurasi melalui `env.json`)
- **Daftar Endpoint Utama:**

| Method | Endpoint | Fungsi |
| :--- | :--- | :--- |
| `POST` | `/auth/v1/token?grant_type=password` | Login pengguna & mendapatkan JWT session token |
| `POST` | `/auth/v1/logout` | Keluar dari sesi aktif |
| `GET` | `/rest/v1/profiles` | Mengambil profil & role pengguna (`student` / `admin`) |
| `GET` | `/rest/v1/buildings` | Mengambil daftar gedung kampus |
| `GET` | `/rest/v1/rooms` | Mengambil daftar ruangan berdasarkan `building_id` |
| `GET` | `/rest/v1/reports` | Mengambil daftar laporan (filter status, paginasi) & detail laporan |
| `POST` | `/rest/v1/reports` | Membuat laporan kerusakan baru |
| `PATCH` | `/rest/v1/reports?id=eq.{id}` | Memperbarui laporan `Pending` (mahasiswa) atau update *triage* (admin) |
| `DELETE` | `/rest/v1/reports?id=eq.{id}` | Menghapus laporan berstatus `Pending` |
| `GET` | `/rest/v1/report_status_history` | Mengambil riwayat perubahan status laporan |
| `POST` / `DELETE` | `/storage/v1/object/report-photos/{path}` | Mengunggah / menghapus bukti foto pada bucket privat |
| `POST` | `/storage/v1/object/sign/report-photos/{path}` | Membuat *temporary signed URL* untuk menampilkan bukti foto |

### C. Struktur Folder Project
```text
lib/
├── app_services.dart          # Service locator & inisialisasi bootstrapServices()
├── main.dart                  # Entry point aplikasi & konfigurasi GetMaterialApp
├── controllers/               # GetX controllers (Auth, ReportList, ReportForm, ReportDetail)
├── core/                      # Konstanta domain, error handling (ApiException), validator, & tema warna
├── dtos/                      # Payload & validasi request (Create, UpdatePending, AdminUpdate)
├── models/                    # Model data (Report, ReportStatusHistory, Profile, Building, Room)
├── routes/                    # Definisi nama route (app_routes.dart) & GetPage bindings (app_pages.dart)
├── services/                  # Komunikasi Supabase Auth, PostgREST API, Storage, & ImagePicker
└── views/                     # Seluruh halaman UI & komponen widget bersama (widgets/)
test/                          # 106 automated unit & widget tests
docs/                          # Kontrak antarmuka controller (controller_contract.md)

```

### D. Implementasi Konsep Wajib

* **Strict MVC & State Management (GetX):** Seluruh layar di `lib/views/` dilarang mengimpor `lib/services/` secara langsung. Semua state reaktif (`RxList`, `RxBool`, `RxString`, `Rxn`) dikelola di `GetxController` dan dirender secara efisien menggunakan `Obx`.
* **Model & JSON Serialization:** Setiap entitas (`ReportModel`, `ReportStatusHistoryModel`, `ProfileModel`, `BuildingModel`, `RoomModel`) mengimplementasikan factory `fromJson()` untuk memetakan respons JSON PostgREST (termasuk relasi nested `rooms`, `buildings`, dan `profiles`), serta DTO mengimplementasikan `toJson()` untuk pengiriman payload.
* **Asynchronous & Error Handling:** Seluruh panggilan jaringan berjalan secara asinkron (`Future` / `async-await`) dengan indikator loading (`CircularProgressIndicator` / `LinearProgressIndicator`) dan penanganan error terstruktur (`ApiException`, `AuthFailure`, `PhotoException`) yang menampilkan pesan ramah pengguna tanpa mengekspos *stack trace* mentah.

---

## 4. Dokumentasi / Screenshot Aplikasi

> Simpan file screenshot aplikasi di folder `assets/screenshots/` sesuai nama file di bawah ini agar tampil otomatis di GitHub:

| Login | New Report | Edit Report |
| :---: | :---: | :---: |
| ![Login](assets/screenshots/login.jpeg) | ![New Report](assets/screenshots/new_report.jpeg) | ![Edit Report](assets/screenshots/edit_report.jpeg) |
| *Halaman Autentikasi* | *Form Buat Laporan Baru* | *Form Edit Laporan (Pending)* |

| Report Detail (Student) | Report Timeline | Admin Dashboard |
| :---: | :---: | :---: |
| ![Report Detail](assets/screenshots/report_detail.jpeg) | ![Timeline](assets/screenshots/timeline.jpeg) | ![Admin Home](assets/screenshots/admin_home.jpeg) |
| *Detail Laporan & Foto* | *Status Timeline & Admin Notes* | *Dasbor Utama Admin* |

| Admin Triage (Top) | Admin Triage (Bottom) |
| :---: | :---: |
| ![Admin Triage Top](assets/screenshots/admin_triage_top.jpeg) | ![Admin Triage Bottom](assets/screenshots/admin_triage_bottom.jpeg) |
| *Panel Prioritas & Perubahan Status* | *Catatan Admin & Tombol Update* |

## 5. Cara Menjalankan Aplikasi (Installation & Run)

1. **Clone repository:**
```bash
git clone https://github.com/WarmTea341/campuscare/
cd campuscare

```


2. **Install dependencies:**
```bash
flutter pub get

```


3. **Konfigurasi environment keys:**
Salin `env.example.json` menjadi `env.json` di root folder proyek, lalu isi `SUPABASE_URL` dan `SUPABASE_PUBLISHABLE_KEY` dari dashboard Supabase proyek:
```bash
cp env.example.json env.json

```


*(File `env.json` sudah masuk `.gitignore` dan tidak diunggah ke repository.)*
4. **Jalankan aplikasi pada perangkat Android / emulator:**
```bash
flutter run --dart-define-from-file=env.json

```


5. **Jalankan static analysis dan automated tests:**
```bash
flutter analyze
flutter test

```