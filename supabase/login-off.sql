-- Switches the dashboards' sign-in off: anyone who opens the site can view and
-- edit every city's and every state's data, with no login (Sriram's choice,
-- 2026-12-15). The pages skip the sign-in screen while LOGIN_REQUIRED is false
-- in ufrmp.html (and mitigation/programme.html, built from it).
-- Run in the Supabase dashboard: SQL Editor > New query > paste all of this > Run.
-- Safe to re-run.
--
-- Logins, passwords and the User Logins data are left as they are, and anon
-- still can't read them. To switch sign-in back on, set LOGIN_REQUIRED to true
-- and re-run supabase/schema.sql (and mitigation/supabase/schema.sql); both
-- remove the "open access" rules this file adds.

do $$
declare
  s text;
  t text;
begin
  -- "public" holds the UFRMP dashboard; the others are the mitigation programmes
  -- (mitigation/programmes.js). Schemas that don't exist yet are skipped.
  foreach s in array array['public','landslide','drought','erosion','resettlement','glof','riverine','earthquake','border_flood','coastal'] loop
    continue when not exists (select 1 from pg_namespace where nspname = s);
    execute format('grant usage on schema %I to anon', s);
    foreach t in array array['works','gantt_data','budget_matrix','kv_store'] loop
      continue when to_regclass(format('%I.%I', s, t)) is null;
      execute format('drop policy if exists "open access" on %I.%I', s, t);
      execute format('create policy "open access" on %I.%I for all to anon, authenticated using (true) with check (true)', s, t);
      execute format('grant select, insert, update, delete on %I.%I to anon', s, t);
    end loop;
  end loop;
end $$;
