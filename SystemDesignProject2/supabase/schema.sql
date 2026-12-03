create table if not exists public.clothing_items (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  type text not null,
  brand text not null default '',
  colours text[] not null default '{}',
  image_path text,
  created_at timestamptz not null default now()
);

create table if not exists public.outfits (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  name text not null,
  formality text not null default '',
  clothes jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now()
);

alter table public.clothing_items enable row level security;
alter table public.outfits enable row level security;

grant select, insert, update, delete on public.clothing_items, public.outfits to authenticated;

drop policy if exists "Users manage their clothing items" on public.clothing_items;
create policy "Users manage their clothing items"
  on public.clothing_items
  for all
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "Users manage their outfits" on public.outfits;
create policy "Users manage their outfits"
  on public.outfits
  for all
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

insert into storage.buckets (id, name, public)
values ('clothing-images', 'clothing-images', false)
on conflict (id) do update set public = false;

drop policy if exists "Users read their clothing images" on storage.objects;
create policy "Users read their clothing images"
  on storage.objects
  for select
  to authenticated
  using (
    bucket_id = 'clothing-images'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

drop policy if exists "Users upload their clothing images" on storage.objects;
create policy "Users upload their clothing images"
  on storage.objects
  for insert
  to authenticated
  with check (
    bucket_id = 'clothing-images'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

drop policy if exists "Users update their clothing images" on storage.objects;
create policy "Users update their clothing images"
  on storage.objects
  for update
  to authenticated
  using (
    bucket_id = 'clothing-images'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  )
  with check (
    bucket_id = 'clothing-images'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

drop policy if exists "Users delete their clothing images" on storage.objects;
create policy "Users delete their clothing images"
  on storage.objects
  for delete
  to authenticated
  using (
    bucket_id = 'clothing-images'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );
