# Audit Riwayat Repository — Week 8

Tanggal audit: 13 Desember 2026
Perintah yang dijalankan: `git log --oneline -15`, `git branch -a`, `git status`.

## Output `git log --oneline -15`

```
d04b292 feat(week-06): update report documentation, screenshot firebase console
cf65259 feat(week-06): update report documentation fcm firebase console
117ace3 feat(week-07): refactor week 5 projects and report documentation
1005d6b feat(week-05): implement cache-first posts, offline sync toggle, settings
1695dfd feat(week-06): add mock auth and secure token guard
...
```

Riwayat lengkap memuat commit dari minggu 1 sampai 6 (before week-8 work), mayoritas sudah mengikuti format Conventional Commits dengan scope.

## Output `git branch -a`

```
* feature/week-8   (branch kerja minggu ini)
  main             (branch utama; sebelum week-8 belum ada develop)
```

## Output `git status` (sebelum pekerjaan week-8)

```
On branch main
Changes not staged for commit:
  modified:   07-week-7-clean-architecture/docs/ai_challenge.md
Untracked files:
  .DS_Store
  .agents/
```

## Temuan

| # | Temuan | Dampak | Tindak lanjut |
| --- | --- | --- | --- |
| 1 | Semua commit langsung ke `main`, tidak ada branch `develop` | Tidak ada lapisan integrasi sebelum rilis | Mulai week 8, semua pekerjaan lewat branch kerja `feature/*` dan merge ke `main` setelah verifikasi |
| 2 | Pesan commit lama bermakna samar (`feat: Complete Week 04...`, `update`) | Sulit dilacak dan di-review | Contoh perbaikan tertulis di tabel commit week 8 |
| 3 | File metadata OS (`.DS_Store`) belum masuk `.gitignore` | Risiko commit sampah | Tambahkan ke `.gitignore` |
| 4 | Folder `.agents/` belum terlacak | Status repo tidak bersih | Tentukan: commit atau tambahkan ke `.gitignore` |
