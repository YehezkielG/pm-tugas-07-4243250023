# Tugas Rutin 7: Planner Tugas Kuliah

> Aplikasi Flutter pencatat tugas kuliah berbasis **Material Design 3** dengan kombinasi *ephemeral state* (`setState`) dan *app state* (`Provider` / `ChangeNotifier`) serta navigasi multi-screen (`go_router`).

---

## Profil Mahasiswa

| Keterangan | Detail |
| :--- | :--- |
| **Nama Lengkap** | Yehezkiel Haganta Tarigan |
| **NIM** | 4243250023 |
| **Kelas** | PSIK 24C |
| **Mata Kuliah** | Pemrograman Mobile (3KOM40215) |
| **Topik** | Tugas Rutin 7 — State Management |
| **Nama Paket** | `planner_tugas_kuliah` |

---

## Arsitektur & Peta Letak State

Aplikasi memisahkan data bersama (*app state*) dan data sementara (*ephemeral state*) sesuai kebutuhan masing-masing halaman:

```mermaid
flowchart TD
    P["ChangeNotifierProvider&lt;TugasModel&gt;<br/>App State (Bersama)"] --> APP["MaterialApp.router"]
    APP --> NAV["KerangkaNavigasi<br/>context.select(jumlahAktif) → Badge"]
    APP --> FORM["HalamanForm<br/>TextEditingController (initState/dispose)<br/>context.read → tambah()"]
    NAV --> DAFTAR["HalamanDaftar<br/>context.watch + Filter Lokal (setState)"]
    NAV --> STAT["HalamanStatistik<br/>context.watch → Total, Aktif, Selesai, %"]

    classDef shared fill:#ccfbf1,stroke:#0f766e,color:#134e4a
    classDef local fill:#fef3c7,stroke:#d97706,color:#78350f
    class P shared
    class DAFTAR,FORM local
```

- **State Bersama (`TugasModel` via Provider):** Menyimpan daftar tugas serta operasi `tambah`, `alihSelesai`, dan `hapus`. Ditempatkan di atas `MaterialApp.router` karena diakses lintas halaman oleh `HalamanDaftar`, `HalamanStatistik`, dan badge pada `KerangkaNavigasi`.
- **State Lokal Filter (`_HalamanDaftarState` via `setState`):** Menyimpan pilihan `FilterChip` (*Semua*, *Aktif*, *Selesai*) karena hanya memengaruhi tampilan halaman daftar.
- **State Lokal Form (`_HalamanFormState` via `TextEditingController` & `setState`):** Menyimpan teks input dan tanggal tenggat yang hanya aktif selama form dibuka.

---

## Penjelasan Lifecycle & Pemilihan Provider

Pengelolaan state pada aplikasi ini memisahkan data lintas halaman dari data lokal agar struktur kode tetap bersih dan mudah dirawat. Data tugas kuliah disimpan dalam `TugasModel` yang mewarisi `ChangeNotifier` dan disediakan melalui `ChangeNotifierProvider`. Saya memilih **Provider** dibanding Cubit karena cakupan fitur aplikasi masih ringkas sehingga tidak memerlukan *boilerplate* kelas state immutable terpisah, cukup memanggil `notifyListeners()` setiap kali daftar tugas berubah. Meski ringkas, logika bisnis tetap terpisah dari UI sehingga mudah diverifikasi melalui unit test.

Pada lapisan tampilan, `context.watch` digunakan di `HalamanDaftar` dan `HalamanStatistik` agar UI otomatis mengikuti pembaruan data, `context.read` dipakai pada callback `onPressed` dan `onChanged`, sedangkan `context.select` diterapkan pada badge navigasi supaya rebuild hanya terjadi ketika nilai `jumlahAktif` berubah.

Untuk pengelolaan *lifecycle* `StatefulWidget` di `HalamanForm`, ketiga `TextEditingController` diinisialisasi satu kali di `initState()` dan wajib dilepas pada `dispose()` guna mencegah kebocoran memori (*memory leak*). Selain itu, setelah proses asinkron `await showDatePicker`, pemeriksaan `if (!mounted) return;` selalu dijalankan sebelum `setState()` agar tidak menimbulkan error apabila halaman telah ditutup pengguna.

---

## Tangkapan Layar Aplikasi

### 1. Halaman Daftar Tugas
Menampilkan daftar tugas kuliah, `FilterChip` (*Semua/Aktif/Selesai*), checkbox penyelesaian, tombol hapus, serta badge jumlah tugas aktif.

<img src="screenshots/daftar.png" alt="Halaman Daftar Tugas" width="280" />

### 2. Halaman Form Tambah Tugas
Menampilkan form input judul, mata kuliah, dan pemilih tanggal tenggat beserta validasi input.

<img src="screenshots/form.png" alt="Halaman Form Tambah Tugas" width="280" />

### 3. Halaman Statistik
Menampilkan progres bar penyelesaian beserta ringkasan total tugas, tugas aktif, tugas selesai, dan persentase.

<img src="screenshots/statistik.png" alt="Halaman Statistik" width="280" />

---

## Menjalankan & Menguji Proyek

```bash
# Mengunduh dependensi
flutter pub get

# Menjalankan aplikasi di browser
flutter run -d chrome

# Analisis statis & unit/widget test
flutter analyze
flutter test
```

---

## Pernyataan Penggunaan AI

AI dimanfaatkan sebagai asisten pendukung dalam merapikan tampilan Material Design 3, menyusun struktur dokumentasi README, serta memverifikasi hasil analisis dan pengujian otomatis. Proses menjalankan aplikasi, pengambilan tangkapan layar, dan validasi akhir dilakukan secara langsung oleh mahasiswa.
