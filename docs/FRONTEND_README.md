# TemuIn: Frontend (versi dengan logo, filter email UNESA, dan animasi)

- Login memakai Firebase Auth. Hanya email @mhs.unesa.ac.id yang diterima
  (diatur di lib/core/constants/app_config.dart > allowedEmailDomains).
- Tidak ada lagi verifikasi lewat email.
- Data laporan, klaim, chat, dan notifikasi masih disimpan di memori (mode demo).
- Aset logo: assets/images/logo.png (dengan tulisan) dan logo_mark.png (ikon saja).
- Ikon tab browser: web/favicon.png dan web/icons/.

## Saat back-end siap
Ganti isi method di lib/data/data_store.dart dengan pemanggilan Firestore atau
REST API, lalu matikan AppConfig.demoMode.
