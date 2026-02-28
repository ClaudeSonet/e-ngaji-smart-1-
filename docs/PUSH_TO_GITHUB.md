Cara otomatis commit & push dari mesin Anda (PowerShell)

1) Persiapan autentikasi
- Rekomendasi: gunakan SSH key atau Git Credential Manager untuk Windows.
- Untuk SSH: buat key dan tambahkan public key ke GitHub Account → Settings → SSH and GPG keys.

2) Gunakan script helper
- Saya sudah menambahkan `scripts/push_changes.ps1` yang menjalankan `git add .`, commit, dan push.
- Cara menjalankan:

```powershell
# dari root project
.
\scripts\push_changes.ps1 -branch main -message "Add CI workflows and keystore docs"
```

3) Jika push gagal
- Pastikan remote `origin` sudah di-set: `git remote -v`
- Jika perlu set remote:
  ```powershell
  git remote add origin git@github.com:username/repo.git
  ```
- Jika menggunakan HTTPS, Anda akan diminta memasukkan username/password atau PAT (personal access token). Gunakan Git Credential Manager untuk menyimpan kredensial.

Catatan keamanan:
- Script ini tidak menyimpan kredensial; autentikasi dikelola oleh Git/GitHub client di mesin Anda.
