Membuat dan menyimpan keystore untuk signed release (GitHub Actions)

1) Buat keystore lokal (di komputer Anda)

```bash
keytool -genkey -v -keystore keystore.jks -alias nama_alias -keyalg RSA -keysize 2048 -validity 10000
```

Anda akan diminta memasukkan password untuk keystore dan key alias. Ingat nilai tersebut.

2) Encode keystore sebagai base64 (untuk di-upload sebagai GitHub Secret)

Linux/Mac:
```bash
base64 keystore.jks | pbcopy   # macOS (salin ke clipboard)
# atau
base64 keystore.jks > keystore.base64
```

Windows (PowerShell):
```powershell
Get-Content .\\keystore.jks -Encoding Byte -ReadCount 0 | [Convert]::ToBase64String > keystore.base64
Get-Content .\\keystore.base64 | Set-Clipboard
```

3) Tambahkan Secrets ke GitHub repo Anda
- Buka repository → Settings → Secrets and variables → Actions → New repository secret
- Tambahkan secret dengan nama dan isi berikut:
  - `ANDROID_KEYSTORE_BASE64` : (isi dari `keystore.base64` atau clipboard)
  - `ANDROID_KEYSTORE_PASSWORD` : password yang Anda pakai saat membuat keystore
  - `ANDROID_KEY_ALIAS` : alias key (contoh: `nama_alias`)
  - `ANDROID_KEY_PASSWORD` : password untuk key alias (sering sama dengan keystore password)

4) Trigger workflow
- Setelah secret ditambahkan, push ke branch `main` atau jalankan workflow manual di tab Actions → pilih `Build APK (release, signed)` → Run workflow.

5) Setelah selesai
- Buka run → download artifact `app-release-apk`.

Catatan keamanan:
- Jangan commit `keystore.jks` atau `keystore.base64` ke repository.
- Hanya simpan keystore di tempat yang aman; gunakan GitHub Secrets untuk CI.
