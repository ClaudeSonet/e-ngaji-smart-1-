Android Command-Line Tools setup (Windows, hemat data)

Ringkasan: menggunakan Android Command-Line Tools lebih ringan daripada full Android Studio.

1) Tentang ukuran
- Command-line tools ZIP: ~120-600 MB tergantung versi
- Platform tools + build-tools + platform SDK: tambahan ~500-1500 MB

2) Langkah singkat (PowerShell)

```powershell
# pilih folder instalasi SDK (contoh)
$env:ANDROID_SDK_ROOT = "$env:USERPROFILE\AppData\Local\Android\Sdk"
New-Item -ItemType Directory -Force -Path $env:ANDROID_SDK_ROOT | Out-Null

# download manual dari: https://developer.android.com/studio#command-tools
# unzip ke: $env:ANDROID_SDK_ROOT\cmdline-tools\latest

# contoh: jalankan sdkmanager dari folder tersebut untuk install komponen yang diperlukan
%ANDROID_SDK_ROOT%\cmdline-tools\latest\bin\sdkmanager.bat "platform-tools" "platforms;android-33" "build-tools;33.0.2"

# terima lisensi
%ANDROID_SDK_ROOT%\cmdline-tools\latest\bin\sdkmanager.bat --licenses

# set environment variables (persist di PowerShell profile atau System env vars)
setx ANDROID_SDK_ROOT $env:ANDROID_SDK_ROOT
setx PATH "%USERPROFILE%\AppData\Local\Android\Sdk\platform-tools;%USERPROFILE%\AppData\Local\Android\Sdk\cmdline-tools\latest\bin;%PATH%"

# Verifikasi (restart terminal lalu):
flutter doctor --android-licenses
flutter doctor
```

3) Build APK lokal
- Setelah instalasi minimal selesai, dari root project Flutter jalankan:

```powershell
flutter pub get
flutter build apk --debug
```

Catatan:
- Build `--debug` kecil dan otomatis ditandatangani dengan debug key sehingga bisa diinstall.
- Jika ingin `--release` untuk signed release, Anda perlu menyiapkan keystore.
