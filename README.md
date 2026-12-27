<div align="center">

**Bahasa Indonesia** | [English](README.en.md)

![REIUTAROU banner](assets/banner.svg)

![TypeScript](https://img.shields.io/badge/TypeScript-3178C6?style=for-the-badge&logo=typescript&logoColor=white) ![Next.js](https://img.shields.io/badge/Next.js-000000?style=for-the-badge&logo=nextdotjs&logoColor=white) ![React](https://img.shields.io/badge/React-087EA4?style=for-the-badge&logo=react&logoColor=white) ![Tailwind CSS](https://img.shields.io/badge/Tailwind%20CSS-06B6D4?style=for-the-badge&logo=tailwindcss&logoColor=white) ![Supabase](https://img.shields.io/badge/Supabase-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white) ![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white) ![Vercel](https://img.shields.io/badge/Vercel-000000?style=for-the-badge&logo=vercel&logoColor=white)

</div>

## Tentang Proyek

REIUTAROU adalah **ruang digital pribadi** milik Muhammad Reinaldi: website pribadi, portofolio proyek, komunitas, toko online, pemutar musik, dan panel admin dalam satu aplikasi **Next.js 16 (App Router) + TypeScript + Tailwind CSS v4 + Supabase**. Autentikasi, database, penyimpanan, dan keamanan baris (RLS) ditangani Supabase; aplikasi di-deploy di Vercel dan dapat diakses di [reiutaro.vercel.app](https://reiutaro.vercel.app).

**Demo langsung:** https://reiutaro.vercel.app

## Dokumentasi Lain

- `docs/ARCHITECTURE.md` — arsitektur & keputusan teknologi
- `docs/DATABASE.md` — skema database & relasi
- `docs/PHASES.md` — fase pengembangan
- `docs/RLS_AUDIT.md` — audit RLS Supabase & rencana perbaikan
- `docs/SECURITY.md` — kebijakan & kontrol keamanan
- `docs/SUPABASE_SETUP.md` — panduan menyiapkan Supabase

## Fitur Utama

- **Website & portofolio** — halaman about, projects (slug), profile user, dan pencarian.
- **Komunitas** — feed posting, komentar, like, report, dan moderasi admin.
- **Toko** — katalog produk, keranjang, checkout, riwayat & detail order, serta pengelolaan produk admin.
- **Music player** — daftar lagu, pemutar persisten, upload dan kelola lagu di panel admin.
- **Panel admin** — users, products, projects, posts, comments, music, orders, transactions, reports, settings.
- **Autentikasi & akun** — register, login, lupa/reset password, ganti password, hapus akun, callback Supabase.
- **Keamanan** — RLS Supabase, rate limit, audit RLS (`docs/RLS_AUDIT.md`), migrasi guard service role (`0012`) dan RLS rate limits (`0013`).

## Teknologi & Bahasa yang Digunakan

| Bahasa / Teknologi | Peran |
|---|---|
| Next.js 16 (App Router) | Framework web full-stack (RSC, Server Actions, routing) |
| React 19 + TypeScript 5 (strict) | UI & type safety |
| Tailwind CSS v4 | Styling berbasis design token |
| Supabase (Postgres, Auth, Storage, RLS) | Database, autentikasi, penyimpanan, keamanan baris |
| Zod v4 | Validasi input |
| Motion | Animasi UI |
| Vitest | Unit test |
| Vercel | Hosting & deployment produksi |

## Pratinjau

![Pratinjau REIUTAROU](assets/preview.svg)

## Struktur Proyek

```text
reiutaro/
├── app/                     # route App Router: (site), (auth), (account), admin, auth/callback
├── components/              # ui, layout, site, store, community, admin, auth, music, motion, provider
├── lib/                     # actions, auth/session, queries, rate-limit, settings, supabase, validations
├── supabase/migrations/     # 0001 ... 0013 (skema, seed, keamanan, RLS)
├── docs/                    # ARCHITECTURE, DATABASE, PHASES, RLS_AUDIT, SECURITY, SUPABASE_SETUP
├── tests/                   # vitest (misc, settings)
├── types/                   # content, music, profile
├── public/                  # aset statis
├── assets/                  # banner.svg, preview.svg (dokumentasi repo)
├── README.md / README.en.md
└── .env.example             # template environment (tanpa nilai rahasia)
```

## Menjalankan Secara Lokal

```bash
git clone https://github.com/enphiliaa223-hub/reiutaro.git
cd reiutaro
npm install
cp .env.example .env.local   # isi kredensial Supabase milikmu
npm run dev                  # http://localhost:3000
npm test                     # unit test (vitest)
npm run build                # build produksi
```

- Buka [http://localhost:3000](http://localhost:3000) setelah `npm run dev`.
- Variabel lingkungan dijelaskan di `.env.example`; isi nilai sebenarnya hanya di `.env.local` (tidak di-commit).
- Migrasi Supabase ada di `supabase/migrations/`; terapkan sesuai urutan (lihat `docs/SUPABASE_SETUP.md`).

## Keamanan & Catatan

Repositori ini **PUBLIC**. `.env`/`.env.local` tidak pernah di-commit — hanya `.env.example` berisi placeholder. URL dan anon key Supabase bersifat publik dan dilindungi RLS; `SUPABASE_SERVICE_ROLE_KEY` hanya untuk server dan tidak disertakan di repo. Audit RLS dan migrasi `0012_guard_allow_service_role.sql` serta `0013_rate_limits_rls.sql` disertakan; tidak ada token, password, atau API key nyata di dalam repo (nilai `12345678` di `tests/misc.test.ts` hanyalah fixture unit test).

## Download

- **Source code (zip / tar.gz):** buka tab [Releases](https://github.com/enphiliaa223-hub/reiutaro/releases) → pilih rilis terbaru → unduh **Source code (zip)** atau **Source code (tar.gz)**.
- **Clone repositori:**
  ```bash
  git clone https://github.com/enphiliaa223-hub/reiutaro.git
  ```
- **Arsip rilis:** setiap rilis menyediakan berkas zip siap unduh sebagai lampiran.

## Metadata

| Keterangan | Detail |
|---|---|
| Dibuat | 20 September 2026 (repositori GitHub) |
| Snapshot backup | 27 Desember 2026 |
| Pembuat | Muhammad Reinaldi ([@enphiliaa223-hub](https://github.com/enphiliaa223-hub)) |
| Status | Aplikasi web pribadi (produksi Vercel) |
| Visibilitas | Publik |
| Lisensi | Belum ditentukan — hubungi pembuat sebelum menggunakan |

---

<div align="center"><sub>Dibuat oleh Muhammad Reinaldi · 27 Desember 2026</sub></div>
