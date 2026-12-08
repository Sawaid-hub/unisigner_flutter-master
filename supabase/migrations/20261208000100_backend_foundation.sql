-- Base schema for Unisigner's first backend milestone.
-- Camera frames are intentionally not stored by this schema.

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name varchar(80),
  created_at timestamptz not null default pg_catalog.now(),
  updated_at timestamptz not null default pg_catalog.now()
);

create table public.user_preferences (
  user_id uuid primary key references auth.users (id) on delete cascade,
  dark_mode boolean not null default false,
  save_translation_history boolean not null default false,
  share_analytics boolean not null default false,
  updated_at timestamptz not null default pg_catalog.now()
);

create table public.signs (
  id uuid primary key default gen_random_uuid(),
  language_code text not null default 'psl',
  term varchar(120) not null,
  description varchar(1000) not null,
  category varchar(80) not null,
  difficulty text not null check (difficulty in ('beginner', 'intermediate', 'advanced')),
  media_path text,
  published boolean not null default false,
  created_at timestamptz not null default pg_catalog.now(),
  constraint signs_language_term_unique unique (language_code, term)
);

create table public.saved_phrases (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  phrase varchar(1000) not null check (pg_catalog.length(pg_catalog.btrim(phrase)) > 0),
  category varchar(100) not null default 'General',
  is_favorite boolean not null default false,
  created_at timestamptz not null default pg_catalog.now()
);

create table public.translation_history (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  result_text varchar(1000) not null check (pg_catalog.length(pg_catalog.btrim(result_text)) > 0),
  language_code text not null default 'psl',
  source_mode text not null check (source_mode in ('deafToHearing', 'hearingToDeaf')),
  confidence numeric(4, 3) check (confidence between 0 and 1),
  created_at timestamptz not null default pg_catalog.now()
);

create index saved_phrases_user_created_at_idx
  on public.saved_phrases (user_id, created_at desc);

create index translation_history_user_created_at_idx
  on public.translation_history (user_id, created_at desc);

alter table public.profiles enable row level security;
alter table public.user_preferences enable row level security;
alter table public.signs enable row level security;
alter table public.saved_phrases enable row level security;
alter table public.translation_history enable row level security;

grant select, update on public.profiles to authenticated;
grant select, insert, update, delete on public.user_preferences to authenticated;
grant select on public.signs to anon, authenticated;
grant select, insert, update, delete on public.saved_phrases to authenticated;
grant select, insert, delete on public.translation_history to authenticated;

create policy "Users can read their own profile"
  on public.profiles for select to authenticated
  using ((select auth.uid()) = id);

create policy "Users can update their own profile"
  on public.profiles for update to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

create policy "Users can read their own preferences"
  on public.user_preferences for select to authenticated
  using ((select auth.uid()) = user_id);

create policy "Users can create their own preferences"
  on public.user_preferences for insert to authenticated
  with check ((select auth.uid()) = user_id);

create policy "Users can update their own preferences"
  on public.user_preferences for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "Users can delete their own preferences"
  on public.user_preferences for delete to authenticated
  using ((select auth.uid()) = user_id);

create policy "Anyone can read published signs"
  on public.signs for select to anon, authenticated
  using (published);

create policy "Users can read their own saved phrases"
  on public.saved_phrases for select to authenticated
  using ((select auth.uid()) = user_id);

create policy "Users can create their own saved phrases"
  on public.saved_phrases for insert to authenticated
  with check ((select auth.uid()) = user_id);

create policy "Users can update their own saved phrases"
  on public.saved_phrases for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "Users can delete their own saved phrases"
  on public.saved_phrases for delete to authenticated
  using ((select auth.uid()) = user_id);

create policy "Users can read their own translation history"
  on public.translation_history for select to authenticated
  using ((select auth.uid()) = user_id);

create policy "Users can create history when opted in"
  on public.translation_history for insert to authenticated
  with check (
    (select auth.uid()) = user_id
    and exists (
      select 1
      from public.user_preferences
      where user_id = (select auth.uid())
        and save_translation_history
    )
  );

create policy "Users can delete their own translation history"
  on public.translation_history for delete to authenticated
  using ((select auth.uid()) = user_id);

create function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = pg_catalog.now();
  return new;
end;
$$;

create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

create trigger user_preferences_set_updated_at
  before update on public.user_preferences
  for each row execute function public.set_updated_at();

create function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name)
  values (
    new.id,
    nullif(pg_catalog.btrim(new.raw_user_meta_data ->> 'display_name'), '')
  )
  on conflict (id) do nothing;

  insert into public.user_preferences (user_id)
  values (new.id)
  on conflict (user_id) do nothing;

  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
