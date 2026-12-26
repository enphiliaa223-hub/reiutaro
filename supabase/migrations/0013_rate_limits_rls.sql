-- ============================================================================
-- REIUTAROU — 0013_rate_limits_rls
-- Security hardening: tabel internal `rate_limits` terlewat di 0001 (tidak
-- ikut `enable row level security`), sehingga anon/authenticated bisa membaca
-- & menghapus barisnya lewat PostgREST. Isi tabel memuat PII karena key =
-- `login:<email>` / `login:ip:<ip>`.
--
-- Perubahan:
--   1. Aktifkan RLS pada public.rate_limits TANPA policy untuk anon/authenticated
--      → tidak ada akses langsung baca/tulis dari API.
--      service_role (server) bypass RLS; RPC security-definer tetap jalan
--      (owner tabel bypass RLS).
--   2. Defense-in-depth: cabut hak tabel langsung dari anon/authenticated
--      (sehingga aman walau RLS suatu saat dimatikan lagi).
--   3. Cabut EXECUTE bawaan PUBLIC pada RPC rate limit → hanya service_role
--      (dipakai lib/rate-limit.ts via createAdminClient) yang boleh eksekusi.
--
-- Tidak mengubah data. Idempotent (aman dijalankan ulang).
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. RLS ON, tanpa policy (sengaja: tabel internal, server-only).
-- ----------------------------------------------------------------------------
alter table public.rate_limits enable row level security;

-- ----------------------------------------------------------------------------
-- 2. Bersihkan bila ada policy publik yang pernah dibuat manual.
--    (Di repo tidak ada; ini jaring pengaman.)
-- ----------------------------------------------------------------------------
drop policy if exists "rate_limits_public_read" on public.rate_limits;
drop policy if exists "rate_limits_anon_all" on public.rate_limits;
drop policy if exists "rate_limits_authenticated_all" on public.rate_limits;

-- ----------------------------------------------------------------------------
-- 3. Cabut hak akses tabel langsung dari role publik (defense-in-depth).
-- ----------------------------------------------------------------------------
revoke all privileges on table public.rate_limits from anon, authenticated;

-- ----------------------------------------------------------------------------
-- 4. RPC pembatas laju: buang EXECUTE bawaan PUBLIC, hanya service_role.
--    (Postgres memberi EXECUTE ke PUBLIC secara default; itulah sebabnya anon
--    sempat bisa memanggil bump_rate_limit.)
-- ----------------------------------------------------------------------------
revoke execute on function public.bump_rate_limit(text, integer, integer)
  from public, anon, authenticated;
grant execute on function public.bump_rate_limit(text, integer, integer)
  to service_role;

revoke execute on function app.bump_rate_limit(text, integer, integer)
  from public, anon, authenticated;
grant execute on function app.bump_rate_limit(text, integer, integer)
  to service_role;
