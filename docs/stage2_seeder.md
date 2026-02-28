# Stage 2: Seeder & Data Initialization

## Overview
Stage 2 menyediakan infrastruktur untuk menginisialisasi data Al-Qur'an ke Firestore dan menyediakan tools untuk testing dan development.

## Features Implemented

### 1. Quran Data Service (`lib/services/quran_data_service.dart`)
- **seedSampleQuran():** Membuat sample data untuk Juz 1-2 dengan struktur lengkap:
  - Surah name, ayat number
  - Teks Arab + transliterasi
  - Terjemahan multi-bahasa (ID, English, Arabic)
  - Tafsir (Kemenag & Ibnu Katsir)
  - Audio URLs untuk berbagai qari'
  
- **getJuzAyat(juzNumber):** Mengambil semua ayat dalam satu juz
- **searchAyat(keyword):** Pencarian ayat berdasarkan teks Arab atau terjemahan
- **isSeedDataPresent():** Cek apakah data sudah di-seed

### 2. Admin Debug Screen (`lib/screens/admin_debug_screen.dart`)
- **Seed Quran Data button:** Trigger seeding (cek duplikat otomatis)
- **Test Search button:** Verifikasi search functionality
- **Fetch Juz button:** Test ambil data dari Firestore
- **Sign Out button:** Logout dari app
- **Status messages:** Real-time feedback untuk setiap operasi

### 3. Integration
- New route `/admin` di `lib/main.dart`
- Mini FAB di QuranViewerScreen untuk akses admin panel (development only)
- Imports & routing sudah ter-setup

## Firestore Structure
```
quran/
  ├── juz_1/
  │   └── ayat/{doc_id}
  │       ├── surah: string
  │       ├── ayatNumber: number
  │       ├── arabicText: string
  │       ├── transliteration: string
  │       ├── translation: { id, en, ar }
  │       ├── tafsir: { kemenag, ibn_katsir }
  │       └── audioUrls: array
  ├── juz_2/
  │   └── ayat/{...}
  └── ...juz_30
```

## Data Scope
- **Current MVP:** Sample data untuk Juz 1-2 (4 ayat demo)
- **Full 30 Juz:** Dapat dimuat dari extended JSON file (see `docs/quran_data_full.json` untuk template)

## Usage

### Development/Testing
1. Login ke app
2. Tap settings icon (gear) → goes to `/admin`
3. Click "Seed Quran Data (Juz 1-2)" button
4. Verify in Firebase Console Firestore tab

### Production
- Seed data sekali di `main.dart` initialization flow (on first app launch)
- Atau manual trigger via Firebase Admin SDK / Cloud Functions
- Store check: `isSeedDataPresent()` untuk avoid duplicate seeding

## Security Considerations
- Admin screen hanya accessible via app (no direct API endpoint)
- Implement role check di Firestore rules untuk restrict seeding:
  ```firestore
  match /quran/{document=**} {
    allow read: if request.auth != null;
    allow write: if request.auth.token.admin == true;
  }
  ```

## Next Steps (Stage 3)
- Cloud Functions untuk:
  - Enqueue audio processing jobs saat submission dibuat
  - Trigger STT + forced alignment + tajwid ML model
  - Update `submissions.result` dengan score & feedback
  
## Files Created/Modified
- `lib/services/quran_data_service.dart` — Quran CRUD + search
- `lib/screens/admin_debug_screen.dart` — Admin panel UI
- `lib/main.dart` — Route `/admin` + import AdminDebugScreen
- `lib/screens/quran_viewer.dart` — Mini FAB for admin access

## Notes
- Data seed menggunakan batch writes untuk efficiency
- Search menggunakan collectionGroup query (dapat slow untuk 30 juz tanpa indexing)
- Untuk production, consider denormalization atau implement Algolia/Elasticsearch
