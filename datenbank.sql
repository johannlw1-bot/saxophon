-- Saxophon-App: gesicherter Übungsstand, ein Eintrag je Code. Berührt keine anderen Tabellen.
create table if not exists public.saxophon_stand (
  code text primary key check (code ~ '^[A-HJ-NP-Z2-9]{8}$'),
  daten jsonb not null,
  rev integer not null default 1,
  geaendert timestamptz not null default now()
);
alter table public.saxophon_stand enable row level security;
revoke all on public.saxophon_stand from anon, authenticated;

-- Einziger Zugang: nur wer den Code kennt, kommt an seinen Stand
create or replace function public.saxophon_sync(p_code text, p_rev integer default null, p_daten jsonb default null)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare z public.saxophon_stand;
begin
  if p_code is null or p_code !~ '^[A-HJ-NP-Z2-9]{8}$' then raise exception 'falscher_code'; end if;
  if p_daten is not null then
    if jsonb_typeof(p_daten) <> 'object' or length(p_daten::text) > 300000 then raise exception 'zu_gross'; end if;
    if coalesce(p_rev, 0) = 0 then
      if (select count(*) from public.saxophon_stand) >= 500 then raise exception 'voll'; end if;
      insert into public.saxophon_stand (code, daten) values (p_code, p_daten) on conflict (code) do nothing returning * into z;
    else
      update public.saxophon_stand set daten = p_daten, rev = rev + 1, geaendert = now() where code = p_code and rev = p_rev returning * into z;
    end if;
    if found then return jsonb_build_object('ok', true, 'rev', z.rev); end if;
  end if;
  select * into z from public.saxophon_stand where code = p_code;
  if not found then return jsonb_build_object('ok', p_daten is null, 'rev', 0, 'daten', null); end if;
  return jsonb_build_object('ok', p_daten is null, 'rev', z.rev, 'daten', z.daten);
end $$;
revoke all on function public.saxophon_sync(text, integer, jsonb) from public;
grant execute on function public.saxophon_sync(text, integer, jsonb) to anon, authenticated;
