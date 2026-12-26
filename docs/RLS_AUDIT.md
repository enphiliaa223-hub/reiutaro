# Audit RLS Supabase — laporan & rencana perbaikan

Tanggal: 2026-10-10
Project: `reiutaro` (`ghlpxfclctvbmxvegvrm`)
Status: **RENCANA — belum di-apply ke production.** Review dulu, lalu jalankan
`supabase/migrations/0013_rate_limits_rls.sql` secara manual.

## Ringkasan temuan

| Tingkat | Temuan |
| ------- | ------ |
| **Tinggi** | `public.rate_limits` **RLS disabled** → anon bisa `SELECT` dan `DELETE`. Isi baris = PII (`login:<email>`, `login:ip:<ip>`). Terverifikasi live. |
| **Sedang** | `public.bump_rate_limit(...)` masih bisa dieksekusi `anon` (grant `EXECUTE` bawaan PUBLIC). Meski bukan kebocoran baca, anon bisa menulis/menabrak tabel rate limit lewat RPC. |
| Info | 20 tabel lain sudah RLS-enabled dan berperilaku sesuai policy. |

## Metodologi

1. **Sumber deklaratif** — baca semua `supabase/migrations/*.sql`.
   `0001_initial_schema.sql` meng-`enable row level security` untuk 20 tabel;
   `rate_limits` tidak ikut (terlewat). Tidak ada `create table` lain di migrasi
   setelahnya, jadi total skema = 21 tabel.
2. **Probe live** — bandingkan jumlah baris yang terlihat oleh **anon key** vs
   **service_role key** via PostgREST (`Prefer: count=exact`). Anon bisa melihat
   baris pada tabel yang RLS-off, sedangkan RLS-on + tanpa policy → 0 baris.
3. **Bukti kode** — telusuri semua akses `rate_limits` di repo.

## Hasil audit per tabel (21 tabel)

| # | Tabel | Kolom | RLS | Anon bisa baca? | Catatan |
| - | ----- | ----- | --- | --------------- | ------- |
| 1 | **rate_limits** | key, count, window_start | **DISABLED** | **YA (4 baris)** | **BOCOR — PII.** Perbaiki di 0013. |
| 2 | audit_logs | id, actor_id, action, target_type, target_id, metadata, created_at | enabled | tidak | admin-only |
| 3 | cart_items | id, cart_id, product_id, quantity | enabled | tidak | owner via policy |
| 4 | carts | id, user_id, created_at, updated_at | enabled | tidak | owner; service lihat 2, anon 0 |
| 5 | categories | id, name, slug, description, type, sort_order, created_at | enabled | ya (18) | public-read (memang publik) |
| 6 | comments | id, post_id, author_id, parent_id, content, status, created_at, updated_at | enabled | tidak | — |
| 7 | media | id, type, filename, storage_path, url, mime_type, size_bytes, bucket, uploaded_by, created_at | enabled | tidak | policy public-read ada; tabel kosong |
| 8 | music_tracks | id, title, artist, cover_url, audio_url, duration, sort_order, active, created_at | enabled | tidak | service lihat 8, anon 0 |
| 9 | notifications | id, user_id, type, title, body, data, read, created_at | enabled | tidak | owner-only |
| 10 | order_items | id, order_id, product_id, product_name, unit_price, quantity, subtotal | enabled | tidak | service lihat 1, anon 0 |
| 11 | orders | id, order_number, user_id, status, payment_status, customer_name, customer_email, customer_phone, customer_address, notes, subtotal, total, currency, created_at, updated_at | enabled | tidak | service lihat 1, anon 0; berisi data pelanggan |
| 12 | pages | id, slug, title, content, published, created_at, updated_at | enabled | tidak | published-only policy |
| 13 | post_likes | id, user_id, post_id, created_at | enabled | tidak | — |
| 14 | posts | id, author_id, category_id, title, content, image_url, status, is_pinned, likes_count, comments_count, created_at, updated_at | enabled | tidak | — |
| 15 | product_images | id, product_id, url, sort_order | enabled | ya (1) | public-read |
| 16 | products | id, name, slug, description, price, stock, type, category_id, status, featured, created_at, updated_at | enabled | ya (1, status active) | public-read untuk produk aktif |
| 17 | profiles | id, username, display_name, avatar_url, bio, role, status, social_links, education, skills, interests, created_at, updated_at | enabled | ya (3, status active) | public-read untuk profil aktif |
| 18 | project_images | id, project_id, url, sort_order | enabled | tidak | published-only |
| 19 | projects | id, title, slug, category, description, body, technology, github_url, demo_url, cover_image, status, featured, sort_order, created_at, updated_at | enabled | tidak | published-only |
| 20 | reports | id, reporter_id, target_type, target_id, reason, detail, status, handled_by, created_at, updated_at | enabled | tidak | admin-only |
| 21 | site_settings | key, value, updated_at | enabled | ya (16) | public-read (`using true`) |

**Kesimpulan:** hanya **1 tabel Unrestricted** = `rate_limits`. Tabel yang anon
bisa baca (categories, products, profiles, product_images, site_settings) memang
punya policy public-read sesuai desain.

> Catatan keterbatasan: status RLS tabel yang **kosong** tidak bisa dibedakan
> hanya dari probe jumlah baris (0 = 0). Status "enabled" di atas berasal dari
> deklarasi migrasi. Pakai query verifikasi di bawah untuk konfirmasi pasti
> satu-per-satu di SQL Editor.

## Query verifikasi (jalankan di Supabase SQL Editor — read-only)

```sql
select
  c.relname                                   as table_name,
  c.relrowsecurity                            as rls_enabled,
  c.relforcerowsecurity                       as rls_forced,
  coalesce(p.policy_count, 0)                 as policy_count,
  coalesce(p.policies, '')                    as policies
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
left join (
  select tablename,
         count(*)                                      as policy_count,
         string_agg(policyname || '[' || cmd || ']', ', ') as policies
  from pg_policies
  where schemaname = 'public'
  group by tablename
) p on p.tablename = c.relname
where n.nspname = 'public' and c.relkind = 'r'
order by c.relrowsecurity asc, c.relname;   -- tabel RLS-off muncul paling atas
```

Kolom `rls_enabled = false` = Unrestricted (harusnya kosong setelah 0013).

## Audit kode akses `rate_limits`

| Lokasi | Key yang dipakai | Verdict |
| ------ | ---------------- | ------- |
| `lib/rate-limit.ts` | `createAdminClient()` → `SUPABASE_SERVICE_ROLE_KEY` (server-only) | OK |
| RPC `bump_rate_limit` (definisi `app` + wrapper `public`) | `security definer`, seharusnya hanya `service_role` | grant `EXECUTE` PUBLIC bocor → diperbaiki di 0013 |
| Akses tabel langsung dari client/anon | **tidak ada** — `grep` `.from("rate_limits")` = 0 hasil | OK |
| Edge Functions (`supabase/functions/`) | **tidak ada** | OK |
| `presence-ping.tsx`, `users-table.tsx` | pakai browser/anon client, tapi hanya **Realtime presence channel** — bukan `rate_limits` | OK |

Tidak ada jalur frontend/anon yang menyentuh `rate_limits`. Satu-satunya jalur
adalah `lib/rate-limit.ts` (service role) lewat RPC.

## Rencana penerapan (manual, oleh kamu)

1. Review `supabase/migrations/0013_rate_limits_rls.sql`.
2. Jalankan isinya di Supabase SQL Editor (atau `supabase db push` bila sudah link).
3. Jalankan query verifikasi di atas → pastikan `rate_limits` = `rls_enabled true`.
4. Regresi cepat: lakukan checkout / request yang memicu rate limit → pastikan
   `bump_rate_limit` tetap mengembalikan hasil (tidak error).

## Opsional (belum termasuk di 0013 — butuh keputusanmu)

- `public.create_order` & `public.adjust_stock` juga punya grant `EXECUTE` bawaan
  PUBLIC. Keduanya `security definer` dengan guard internal
  (`create_order`: `auth.uid()` null → `E_NOT_AUTHENTICATED`; `adjust_stock`:
  `app.is_admin()`), jadi anon tidak bisa memakainya untuk data. Tapi untuk
  kebersihan, bisa ditambah `revoke execute ... from public, anon;` di migrasi
  terpisah setelah kamu review.
