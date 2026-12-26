-- ============================================================================
-- REIUTAROU — 0012_guard_allow_service_role
-- Perbaiki guard_profile_privileged_change agar TIDAK memblokir jalur service
-- role (dipakai panel admin: buat akun via createUser, sinkron status via
-- setUserStatus). Sebelumnya: untuk request service role, auth.uid() = NULL
-- sehingga app.is_admin() = false → semua update role/status dari server action
-- ditolak ('forbidden_profile_change').
--
-- Aturan akhir:
--   * service role  → diizinkan (jalur server action/panel admin).
--   * user login    → hanya admin yang boleh mengubah role/status (orang lain,
--                     termasuk pemilik akun, diblokir).
-- ============================================================================

create or replace function app.guard_profile_privileged_change()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.role() = 'service_role' then
    return new;
  end if;
  if (new.role is distinct from old.role or new.status is distinct from old.status) then
    if not app.is_admin() then
      raise exception 'forbidden_profile_change';
    end if;
  end if;
  return new;
end;
$$;