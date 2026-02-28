CI build (GitHub Actions) — cara mendapatkan APK

> **Catatan tugas kuliah:** Anda tidak perlu membuat paket resmi atau mendaftar ke Play Store. Hanya perlu file APK yang bisa diunduh/diinstal. Workflow debug sudah memenuhi kebutuhan ini.
>
> Jika tujuan hanya membagikan aplikasi untuk demonstrasi tugas, cukup gunakan APK debug; Anda dapat mengabaikan semua instruksi tentang keystore.
>
>1) Ringkasan
>- Saya menambahkan workflow CI yang akan membangun `app-debug-apk` dan mengunggahnya sebagai artifact.
>- Workflow: [.github/workflows/build-apk.yml](.github/workflows/build-apk.yml)

2) Cara memicu build
- Pastikan repository Anda ter-push ke GitHub dan branch `main` berisi commit terbaru.
- Setelah push, buka tab `Actions` di GitHub repo Anda, pilih workflow `Build APK (debug)`.
- Anda juga dapat memicu manual lewat `Run workflow` (button `workflow_dispatch`).

3) Mengunduh APK
- Setelah workflow selesai, buka run terbaru → bagian `Artifacts` → klik `app-debug-apk` untuk mendownload file `app-debug-apk`.
- File APK biasanya bernama `app-debug.apk` dan sudah ditandatangani oleh debug key sehingga bisa diinstall pada perangkat Android.

4) Catatan penting
- Workflow membangun APK dalam mode `--debug` untuk menghindari keystore signing. Ini sudah cukup untuk keperluan tugas kuliah dan demonstrasi; tidak perlu menambahkan keystore atau membuat rilis resmi.
- Jika suatu saat Anda ingin membuat build release yang ditandatangani (misalnya untuk Play Store), silakan lihat [RELEASE_KEYSTORE.md](RELEASE_KEYSTORE.md) dan workflow signed release.
- Pastikan `firebase_options.dart` dan file konfigurasi lain sudah committed jika Anda ingin fungsi Firebase bekerja pada build CI.
