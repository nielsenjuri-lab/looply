-- ============================================================
-- Looply — схема базы данных Supabase
-- Выполнить в: Supabase Dashboard → SQL Editor → New query
-- ============================================================

-- ─── Extensions ─────────────────────────────────────────────
create extension if not exists "uuid-ossp";

-- ─── Profiles (расширяет auth.users) ────────────────────────
create table public.profiles (
  id            uuid references auth.users(id) on delete cascade primary key,
  name          text not null default '',
  avatar_url    text,
  phone         text,
  district      text,
  trust_score   int not null default 50,
  rating        numeric(3,2) not null default 0,
  review_count  int not null default 0,
  is_verified   boolean not null default false,
  created_at    timestamptz not null default now()
);

alter table public.profiles enable row level security;

create policy "Профиль виден всем" on public.profiles
  for select using (true);

create policy "Пользователь редактирует свой профиль" on public.profiles
  for update using (auth.uid() = id);

-- Автосоздание профиля при регистрации
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer as $$
begin
  insert into public.profiles (id, phone)
  values (new.id, new.phone);
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ─── Categories ─────────────────────────────────────────────
create table public.categories (
  id    text primary key,
  name  text not null,
  icon  text not null,
  sort  int not null default 0
);

alter table public.categories enable row level security;
create policy "Категории видны всем" on public.categories for select using (true);

insert into public.categories (id, name, icon, sort) values
  ('cameras',    'Камеры',           '📷', 1),
  ('gaming',     'Игровые консоли',  '🎮', 2),
  ('projectors', 'Проекторы',        '📽', 3),
  ('drones',     'Дроны',            '🚁', 4),
  ('dj',         'DJ оборудование',  '🎧', 5),
  ('tools',      'Инструменты',      '🔧', 6),
  ('bikes',      'Велосипеды',       '🚲', 7),
  ('camping',    'Camping',          '⛺', 8);

-- ─── Items ──────────────────────────────────────────────────
create table public.items (
  id            uuid default uuid_generate_v4() primary key,
  owner_id      uuid references public.profiles(id) on delete cascade not null,
  category_id   text references public.categories(id) not null,
  title         text not null,
  description   text not null default '',
  price_per_day numeric(10,2) not null,
  deposit       numeric(10,2),
  district      text not null,
  rules         text,
  image_urls    text[] not null default '{}',
  status        text not null default 'moderation'
                check (status in ('draft','moderation','published','archived')),
  rating        numeric(3,2) not null default 0,
  review_count  int not null default 0,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

alter table public.items enable row level security;

create policy "Опубликованные вещи видны всем" on public.items
  for select using (status = 'published' or owner_id = auth.uid());

create policy "Владелец создаёт вещь" on public.items
  for insert with check (auth.uid() = owner_id);

create policy "Владелец редактирует свою вещь" on public.items
  for update using (auth.uid() = owner_id);

-- ─── Bookings ────────────────────────────────────────────────
create table public.bookings (
  id               uuid default uuid_generate_v4() primary key,
  item_id          uuid references public.items(id) on delete cascade not null,
  renter_id        uuid references public.profiles(id) on delete cascade not null,
  owner_id         uuid references public.profiles(id) on delete cascade not null,
  start_date       date not null,
  end_date         date not null,
  total_amount     numeric(10,2) not null,
  deposit_amount   numeric(10,2),
  status           text not null default 'pending'
                   check (status in (
                     'pending','confirmed','ready_for_handover',
                     'handover_confirmed','active','return_pending',
                     'return_confirmed','completed','cancelled','disputed'
                   )),
  renter_confirmed boolean not null default false,
  owner_confirmed  boolean not null default false,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);

alter table public.bookings enable row level security;

create policy "Бронь видна участникам" on public.bookings
  for select using (auth.uid() = renter_id or auth.uid() = owner_id);

create policy "Арендатор создаёт бронь" on public.bookings
  for insert with check (auth.uid() = renter_id);

create policy "Участники обновляют бронь" on public.bookings
  for update using (auth.uid() = renter_id or auth.uid() = owner_id);

-- ─── Reviews ─────────────────────────────────────────────────
create table public.reviews (
  id          uuid default uuid_generate_v4() primary key,
  booking_id  uuid references public.bookings(id) on delete cascade not null,
  reviewer_id uuid references public.profiles(id) not null,
  reviewee_id uuid references public.profiles(id) not null,
  rating      int not null check (rating between 1 and 5),
  comment     text,
  created_at  timestamptz not null default now()
);

alter table public.reviews enable row level security;
create policy "Отзывы видны всем" on public.reviews for select using (true);
create policy "Автор создаёт отзыв" on public.reviews
  for insert with check (auth.uid() = reviewer_id);

-- ─── Storage bucket для фото вещей ───────────────────────────
insert into storage.buckets (id, name, public)
values ('items', 'items', true)
on conflict do nothing;

create policy "Фото вещей видны всем" on storage.objects
  for select using (bucket_id = 'items');

create policy "Авторизованный пользователь загружает фото" on storage.objects
  for insert with check (bucket_id = 'items' and auth.role() = 'authenticated');

create policy "Владелец удаляет фото" on storage.objects
  for delete using (bucket_id = 'items' and auth.uid()::text = (storage.foldername(name))[1]);

-- ─── Realtime ────────────────────────────────────────────────
alter publication supabase_realtime add table public.bookings;
