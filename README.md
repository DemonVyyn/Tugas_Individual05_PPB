# TaskFlow — Tugas Individual Praktikum 05

Aplikasi Flutter **Manajemen Tugas & Produktivitas Mahasiswa** dengan **Global State Management** memakai pola **Cubit (`flutter_bloc`)**. Seluruh logika bisnis diisolasi di `TaskCubit`; widget hanya merender `TaskState` dan memicu method Cubit.

---

## 1. Prasyarat & cara menjalankan

**Flutter SDK >= 3.19 / Dart >= 3.3** (mendukung `sealed class` + pattern matching `switch`).

```bash
git clone https://github.com/DemonVyyn/Tugas_Individual05_PPB.git
cd Tugas_Individual05_PPB
flutter pub get
flutter run
```

Cek kualitas kode:

```bash
flutter analyze
```

> Dependensi `flutter_bloc: ^8.1.6` dipakai agar kompatibel dengan Dart 3.3. Jika proyek Anda sudah memakai Flutter terbaru, boleh diganti ke `^9.0.0` (API `Cubit`, `BlocProvider`, `BlocConsumer`, `BlocBuilder` tetap sama).

---

## 2. Struktur berkas

```
taskflow/
├── pubspec.yaml
├── analysis_options.yaml
├── README.md
└── lib/
    ├── main.dart                      # MultiBlocProvider di atas MaterialApp
    ├── models/
    │   └── task_model.dart            # Task + TaskPriority (murni, tanpa Flutter)
    ├── cubits/
    │   ├── task_state.dart            # sealed class: Initial/Loading/Loaded/Error
    │   └── task_cubit.dart            # 100% business logic (CRUD, filter, statistik)
    ├── pages/
    │   ├── home_page.dart             # 2 tab (IndexedStack) + Local State indeks tab
    │   ├── task_list_page.dart        # BlocConsumer + exhaustive switch
    │   └── statistics_page.dart       # BlocBuilder + exhaustive switch
    └── widgets/
        ├── add_task_sheet.dart        # Local State: FormKey + TextEditingController
        ├── task_tile.dart             # kartu tugas (cuma panggil Cubit)
        ├── priority_badge.dart        # badge warna prioritas
        └── empty_state.dart           # ilustrasi Empty State
```
