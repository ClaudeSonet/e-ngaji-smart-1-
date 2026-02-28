# Quick Android Studio Setup untuk Build APK

## Step 1: Download Android Studio (3 menit)
1. Buka: https://developer.android.com/studio
2. Click **"Download Android Studio"**
3. Buka file `.exe` yang terdownload
4. Tunggu installer membuka

## Step 2: Install Android Studio (3 menit)
- Pilih "Next" terus sampai selesai
- Pilih lokasi default: `C:\Program Files\Android\Android Studio`
- Selesai? Klik "Finish"

## Step 3: Buka Android Studio—Auto SDK Setup (3 menit)
- Android Studio membuka → pilihan setup wizard
- Pilih "Standard" installation
- Klik "Next" → "Finish"
- **Tunggu** sambil download SDK (2-3 menit, bisa sambil main HP)

## Step 4: Close Android Studio
- Tutup Android Studio (sudah selesai!)

## Step 5: Build APK (2 menit)
Kembali ke terminal Flutter:

```powershell
cd C:\Users\User\Documents\My.Portofolio\flutter_application_1
flutter clean
flutter build apk --release
```

Selesai! File APK akan ada di:
```
build\app\outputs\flutter-apk\app-release.apk
```

---

## Alternatif Cepat (Tanpa Android Studio)

Jika ingin lebih cepat (no UI), download SDK command-line tools:

```powershell
# 1. Download dari https://developer.android.com/studio#command-tools
# 2. Extract ke: C:\android-sdk\cmdline-tools\latest\
# 3. Run:
$env:ANDROID_SDK_ROOT = "C:\android-sdk"
flutter config --android-sdk "C:\android-sdk"
flutter build apk --release
```

---

**Rekomendasi:** Gunakan Android Studio (lebih mudah, semua auto-setup).

Sudah siap? Atau butuh bantuan lebih detail? 🚀
