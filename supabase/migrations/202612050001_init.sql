-- Duit Bulanan — skema awal
-- Jalankan di Supabase Dashboard → SQL Editor, atau lewat `supabase db push`.
-- Semua tabel memakai RLS dan hanya bisa diakses pemilik data (auth.uid()).

create extension if not exists pgcrypto;

-- ---------------------------------------------------------------------------
-- Profil
-- ---------------------------------------------------------------------------
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  email text,
  display_name text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

drop policy if exists "profiles_select_own" on public.profiles;
create policy "profiles_select_own"
  on public.profiles for select
  to authenticated
  using (auth.uid() = id);

drop policy if exists "profiles_update_own" on public.profiles;
create policy "profiles_update_own"
  on public.profiles for update
  to authenticated
  using (auth.uid() = id)
  with check (auth.uid() = id);

drop policy if exists "profiles_insert_own" on public.profiles;
create policy "profiles_insert_own"
  on public.profiles for insert
  to authenticated
  with check (auth.uid() = id);

grant select, insert, update on public.profiles to authenticated;

-- ---------------------------------------------------------------------------
-- Kategori (bisa ditambah, diubah, diarsipkan sendiri oleh pengguna)
-- ---------------------------------------------------------------------------
create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name text not null check (length(trim(name)) > 0),
  type text not null default 'expense' check (type in ('expense', 'income')),
  icon text not null default 'more_horiz',
  color text not null default '#0E7C66',
  sort_order integer not null default 0,
  is_archived boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists categories_user_idx
  on public.categories (user_id, type, sort_order);

alter table public.categories enable row level security;

drop policy if exists "categories_owner_all" on public.categories;
create policy "categories_owner_all"
  on public.categories for all
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

grant select, insert, update, delete on public.categories to authenticated;

-- ---------------------------------------------------------------------------
-- Transaksi
-- ---------------------------------------------------------------------------
create table if not exists public.transactions (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  category_id uuid references public.categories (id) on delete set null,
  type text not null check (type in ('expense', 'income')),
  amount numeric(16, 2) not null check (amount > 0),
  note text,
  occurred_on date not null default current_date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists transactions_user_date_idx
  on public.transactions (user_id, occurred_on desc, created_at desc);

alter table public.transactions enable row level security;

drop policy if exists "transactions_owner_all" on public.transactions;
create policy "transactions_owner_all"
  on public.transactions for all
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

grant select, insert, update, delete on public.transactions to authenticated;

-- ---------------------------------------------------------------------------
-- Target bulanan
-- ---------------------------------------------------------------------------
create table if not exists public.monthly_goals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  month date not null,
  savings_target numeric(16, 2) not null default 0 check (savings_target >= 0),
  spending_budget numeric(16, 2) not null default 0 check (spending_budget >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, month)
);

alter table public.monthly_goals enable row level security;

drop policy if exists "monthly_goals_owner_all" on public.monthly_goals;
create policy "monthly_goals_owner_all"
  on public.monthly_goals for all
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

grant select, insert, update, delete on public.monthly_goals to authenticated;

-- ---------------------------------------------------------------------------
-- Budget per kategori per bulan
-- ---------------------------------------------------------------------------
create table if not exists public.category_budgets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  category_id uuid not null references public.categories (id) on delete cascade,
  month date not null,
  amount numeric(16, 2) not null check (amount >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, category_id, month)
);

alter table public.category_budgets enable row level security;

drop policy if exists "category_budgets_owner_all" on public.category_budgets;
create policy "category_budgets_owner_all"
  on public.category_budgets for all
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

grant select, insert, update, delete on public.category_budgets to authenticated;

-- ---------------------------------------------------------------------------
-- Perangkat (token FCM)
-- ---------------------------------------------------------------------------
create table if not exists public.devices (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  fcm_token text not null unique,
  platform text not null default 'android',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists devices_user_idx on public.devices (user_id);

alter table public.devices enable row level security;

drop policy if exists "devices_owner_all" on public.devices;
create policy "devices_owner_all"
  on public.devices for all
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

grant select, insert, update, delete on public.devices to authenticated;

-- ---------------------------------------------------------------------------
-- Log notifikasi (dipakai Edge Function, bukan aplikasi)
-- ---------------------------------------------------------------------------
create table if not exists public.notification_log (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  month date not null,
  kind text not null default 'threshold',
  total numeric(16, 2) not null default 0,
  previous_total numeric(16, 2) not null default 0,
  sent_at timestamptz not null default now(),
  unique (user_id, month, kind)
);

alter table public.notification_log enable row level security;

drop policy if exists "notification_log_select_own" on public.notification_log;
create policy "notification_log_select_own"
  on public.notification_log for select
  to authenticated
  using (auth.uid() = user_id);

grant select on public.notification_log to authenticated;

-- ---------------------------------------------------------------------------
-- updated_at otomatis
-- ---------------------------------------------------------------------------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

drop trigger if exists categories_set_updated_at on public.categories;
create trigger categories_set_updated_at
  before update on public.categories
  for each row execute function public.set_updated_at();

drop trigger if exists transactions_set_updated_at on public.transactions;
create trigger transactions_set_updated_at
  before update on public.transactions
  for each row execute function public.set_updated_at();

drop trigger if exists monthly_goals_set_updated_at on public.monthly_goals;
create trigger monthly_goals_set_updated_at
  before update on public.monthly_goals
  for each row execute function public.set_updated_at();

drop trigger if exists category_budgets_set_updated_at on public.category_budgets;
create trigger category_budgets_set_updated_at
  before update on public.category_budgets
  for each row execute function public.set_updated_at();

drop trigger if exists devices_set_updated_at on public.devices;
create trigger devices_set_updated_at
  before update on public.devices
  for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- Pengguna baru: buat profil + kategori bawaan
-- ---------------------------------------------------------------------------
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, email, display_name)
  values (
    new.id,
    new.email,
    coalesce(
      nullif(trim(new.raw_user_meta_data ->> 'display_name'), ''),
      split_part(coalesce(new.email, ''), '@', 1)
    )
  )
  on conflict (id) do nothing;

  insert into public.categories (user_id, name, type, icon, color, sort_order)
  values
    (new.id, 'Makan & Minum', 'expense', 'restaurant',      '#EF6C4D', 10),
    (new.id, 'Prioritas',     'expense', 'priority_high',   '#D9534F', 20),
    (new.id, 'Transport',     'expense', 'directions_car',  '#3B82F6', 30),
    (new.id, 'Jajan',         'expense', 'local_cafe',      '#F59E0B', 40),
    (new.id, 'Tagihan',       'expense', 'receipt_long',    '#64748B', 50),
    (new.id, 'Belanja',       'expense', 'shopping_bag',    '#EC4899', 60),
    (new.id, 'Kesehatan',     'expense', 'health_and_safety','#16A34A', 70),
    (new.id, 'Hiburan',       'expense', 'sports_esports',  '#8B5CF6', 80),
    (new.id, 'Pendidikan',    'expense', 'school',          '#0EA5E9', 90),
    (new.id, 'Lainnya',       'expense', 'more_horiz',      '#78716C', 100),
    (new.id, 'Gaji',          'income',  'payments',        '#16A34A', 10),
    (new.id, 'Bonus',         'income',  'card_giftcard',   '#0EA5E9', 20),
    (new.id, 'Lainnya',       'income',  'savings',         '#64748B', 30);

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------------------------------------------------------------------------
-- RPC: daftar bulan yang punya transaksi (untuk pemilih bulan)
-- ---------------------------------------------------------------------------
create or replace function public.available_months()
returns table (month date)
language sql
security invoker
set search_path = public
as $$
  select distinct date_trunc('month', occurred_on)::date as month
  from public.transactions
  where user_id = auth.uid()
  order by 1 desc;
$$;

grant execute on function public.available_months() to authenticated;
