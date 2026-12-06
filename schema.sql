-- AESTHETIC OS V5: run once in Supabase → SQL Editor → New query → Run
create table if not exists public.records(
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  kind text not null check (kind in ('wk','fd','wt','sl','hb','hl','ms','plan','cfg')),
  data jsonb not null default '{}' check (pg_column_size(data) < 200000),
  updated_at timestamptz not null,
  deleted boolean not null default false,
  synced_at timestamptz not null default clock_timestamp()
);
create index if not exists records_user_sync on public.records(user_id, synced_at);
alter table public.records enable row level security;
revoke all on public.records from anon;
grant select, insert, update, delete on public.records to authenticated;
create policy "own select" on public.records for select to authenticated using (user_id = (select auth.uid()));
create policy "own insert" on public.records for insert to authenticated with check (user_id = (select auth.uid()));
create policy "own update" on public.records for update to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "own delete" on public.records for delete to authenticated using (user_id = (select auth.uid()));

create or replace function public.touch_record() returns trigger language plpgsql as $$
begin
  new.synced_at := clock_timestamp();
  if tg_op = 'UPDATE' then new.user_id := old.user_id; end if;
  return new;
end $$;
drop trigger if exists records_touch on public.records;
create trigger records_touch before insert or update on public.records for each row execute function public.touch_record();

-- Push: inserts, or updates only when the incoming record is NEWER than the cloud copy (never silently overwrites newer data).
create or replace function public.sync_push(rows jsonb) returns setof public.records
language plpgsql security invoker set search_path = public as $$
declare r jsonb;
begin
  if jsonb_array_length(rows) > 200 then raise exception 'too many rows'; end if;
  for r in select * from jsonb_array_elements(rows) loop
    insert into public.records(id, kind, data, updated_at, deleted)
    values ((r->>'id')::uuid, r->>'kind', coalesce(r->'data','{}'::jsonb), (r->>'updated_at')::timestamptz, coalesce((r->>'deleted')::boolean,false))
    on conflict (id) do update set kind = excluded.kind, data = excluded.data, updated_at = excluded.updated_at, deleted = excluded.deleted
    where public.records.updated_at < excluded.updated_at and public.records.user_id = auth.uid();
  end loop;
  return query select * from public.records where id in (select (x->>'id')::uuid from jsonb_array_elements(rows) x) and user_id = auth.uid();
end $$;
revoke all on function public.sync_push(jsonb) from public, anon;
grant execute on function public.sync_push(jsonb) to authenticated;

-- Lets a signed-in user delete their own account (no service-role key in the app).
create or replace function public.delete_my_account() returns void language sql security definer set search_path = '' as $$
  delete from auth.users where id = auth.uid();
$$;
revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;
