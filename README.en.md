<div align="center">

**English** | [Bahasa Indonesia](README.md)

![REIUTAROU banner](assets/banner.svg)

![TypeScript](https://img.shields.io/badge/TypeScript-3178C6?style=for-the-badge&logo=typescript&logoColor=white) ![Next.js](https://img.shields.io/badge/Next.js-000000?style=for-the-badge&logo=nextdotjs&logoColor=white) ![React](https://img.shields.io/badge/React-087EA4?style=for-the-badge&logo=react&logoColor=white) ![Tailwind CSS](https://img.shields.io/badge/Tailwind%20CSS-06B6D4?style=for-the-badge&logo=tailwindcss&logoColor=white) ![Supabase](https://img.shields.io/badge/Supabase-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white) ![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white) ![Vercel](https://img.shields.io/badge/Vercel-000000?style=for-the-badge&logo=vercel&logoColor=white)

</div>

## About

REIUTAROU is Muhammad Reinaldi's **personal digital universe**: a personal website, project portfolio, community, online store, music player, and admin panel in one **Next.js 16 (App Router) + TypeScript + Tailwind CSS v4 + Supabase** application. Authentication, database, storage, and row-level security (RLS) are handled by Supabase; the app is deployed on Vercel and live at [reiutaro.vercel.app](https://reiutaro.vercel.app).

**Live demo:** https://reiutaro.vercel.app

## More Docs

- `docs/ARCHITECTURE.md` — architecture & technology decisions
- `docs/DATABASE.md` — database schema & relationships
- `docs/PHASES.md` — development phases
- `docs/RLS_AUDIT.md` — Supabase RLS audit & remediation plan
- `docs/SECURITY.md` — security policies & controls
- `docs/SUPABASE_SETUP.md` — Supabase setup guide

## Key Features

- **Website & portfolio** — about page, projects (slug), user profiles, and search.
- **Community** — post feed, comments, likes, reports, and admin moderation.
- **Store** — product catalog, cart, checkout, order history & details, and admin product management.
- **Music player** — track list, persistent player, track upload and management in the admin panel.
- **Admin panel** — users, products, projects, posts, comments, music, orders, transactions, reports, settings.
- **Authentication & account** — register, login, forgot/reset password, change password, delete account, Supabase callback.
- **Security** — Supabase RLS, rate limiting, RLS audit (`docs/RLS_AUDIT.md`), service-role guard (`0012`) and rate-limit RLS (`0013`) migrations.

## Languages & Tech Stack

| Language / Technology | Role |
|---|---|
| Next.js 16 (App Router) | Full-stack web framework (RSC, Server Actions, routing) |
| React 19 + TypeScript 5 (strict) | UI & type safety |
| Tailwind CSS v4 | Design-token based styling |
| Supabase (Postgres, Auth, Storage, RLS) | Database, authentication, storage, row-level security |
| Zod v4 | Input validation |
| Motion | UI animation |
| Vitest | Unit tests |
| Vercel | Production hosting & deployment |

## Preview

![REIUTAROU preview](assets/preview.svg)

## Project Structure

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

## Run Locally

```bash
git clone https://github.com/enphiliaa223-hub/reiutaro.git
cd reiutaro
npm install
cp .env.example .env.local   # isi kredensial Supabase milikmu
npm run dev                  # http://localhost:3000
npm test                     # unit test (vitest)
npm run build                # build produksi
```

- Open [http://localhost:3000](http://localhost:3000) after `npm run dev`.
- Environment variables are documented in `.env.example`; put real values only in `.env.local` (never committed).
- Supabase migrations live in `supabase/migrations/`; apply them in order (see `docs/SUPABASE_SETUP.md`).

## Security & Notes

This repository is **PUBLIC**. `.env`/`.env.local` are never committed — only `.env.example` with placeholders. The Supabase URL and anon key are public by design and protected by RLS; `SUPABASE_SERVICE_ROLE_KEY` is server-only and not included. The RLS audit and migrations `0012_guard_allow_service_role.sql` and `0013_rate_limits_rls.sql` are included; there are no real tokens, passwords, or API keys in the repo (the `12345678` value in `tests/misc.test.ts` is only a unit-test fixture).

## Download

- **Source code (zip / tar.gz):** open the [Releases](https://github.com/enphiliaa223-hub/reiutaro/releases) tab → latest release → download **Source code (zip)** or **Source code (tar.gz)**.
- **Clone the repository:**
  ```bash
  git clone https://github.com/enphiliaa223-hub/reiutaro.git
  ```
- **Release asset:** each release includes a ready-to-download zip asset.

## Metadata

| Detail | Information |
|---|---|
| Created | 20 September 2026 (GitHub repository) |
| Backup snapshot | 27 December 2026 |
| Author | Muhammad Reinaldi ([@enphiliaa223-hub](https://github.com/enphiliaa223-hub)) |
| Status | Personal web application (Vercel production) |
| Visibility | Public |
| License | Not specified — contact the author before use |

---

<div align="center"><sub>Built by Muhammad Reinaldi · 27 December 2026</sub></div>
