-- Run after 019. Safe to run more than once.
-- The USB sync keeps ONE status row (usb_sync_state, id = 1). When that row was missing (tables emptied or re-created):
--   * "Sync now" failed with: Could not build the student list: Cannot read properties of null (reading 'version')
--   * new students / teachers / schedule changes could not mark the USB as "needs rewriting", so they never reached Employee Form.xls
-- This puts the row back (marked as needing a rewrite, so the next plug-in writes every student) and makes the database
-- trigger create the row itself whenever it is missing.
insert into usb_sync_state (id, dirty, version) values (1, true, 1) on conflict (id) do update set dirty = true, version = usb_sync_state.version + 1;

create or replace function bump_usb() returns trigger language plpgsql as $$
begin
  insert into usb_sync_state (id, dirty, version) values (1, true, 1)
  on conflict (id) do update set dirty = true, version = usb_sync_state.version + 1;
  return null;
end $$;

-- the Windows app listens to this table live
do $$
begin
  if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'usb_sync_state') then
    alter publication supabase_realtime add table public.usb_sync_state;
  end if;
end $$;
