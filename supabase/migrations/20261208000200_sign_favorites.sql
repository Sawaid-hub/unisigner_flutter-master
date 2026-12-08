-- Per-user favorites for published dictionary signs.

create table public.sign_favorites (
  user_id uuid not null references auth.users (id) on delete cascade,
  sign_id uuid not null references public.signs (id) on delete cascade,
  created_at timestamptz not null default pg_catalog.now(),
  primary key (user_id, sign_id)
);

create index sign_favorites_sign_id_idx on public.sign_favorites (sign_id);

alter table public.sign_favorites enable row level security;

grant select, insert, delete on public.sign_favorites to authenticated;

create policy "Users can read their own sign favorites"
  on public.sign_favorites for select to authenticated
  using ((select auth.uid()) = user_id);

create policy "Users can favorite published signs"
  on public.sign_favorites for insert to authenticated
  with check (
    (select auth.uid()) = user_id
    and exists (
      select 1 from public.signs
      where signs.id = sign_id and signs.published
    )
  );

create policy "Users can remove their own sign favorites"
  on public.sign_favorites for delete to authenticated
  using ((select auth.uid()) = user_id);
