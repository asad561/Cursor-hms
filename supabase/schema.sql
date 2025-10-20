-- Enable extensions
create extension if not exists "uuid-ossp";

-- Roles enum-like via check constraints
create table if not exists public.restaurants (
  id uuid primary key default uuid_generate_v4(),
  name text not null,
  address text,
  phone text,
  email text,
  logo_url text,
  is_blocked boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.users (
  id uuid primary key references auth.users(id) on delete cascade,
  name text,
  email text unique,
  role text not null check (role in ('super_admin','admin','waiter','cashier','kitchen')),
  restaurant_id uuid references public.restaurants(id),
  status text not null default 'active',
  created_at timestamptz not null default now()
);

create or replace function public.is_super_admin() returns boolean language sql stable as $$
  select exists (
    select 1 from public.users u
    where u.id = auth.uid() and u.role = 'super_admin'
  );
$$;

create table if not exists public.halls (
  id uuid primary key default uuid_generate_v4(),
  restaurant_id uuid not null references public.restaurants(id) on delete cascade,
  name text not null
);

create table if not exists public.waiters (
  id uuid primary key default uuid_generate_v4(),
  restaurant_id uuid not null references public.restaurants(id) on delete cascade,
  name text not null,
  wage_type text not null check (wage_type in ('daily','hourly','commission')),
  wage_rate numeric(12,2) not null
);

create table if not exists public.tables (
  id uuid primary key default uuid_generate_v4(),
  hall_id uuid not null references public.halls(id) on delete cascade,
  restaurant_id uuid not null references public.restaurants(id) on delete cascade,
  name text not null,
  seats int not null default 2,
  status text not null default 'available' check (status in ('available','occupied','reserved')),
  assigned_waiter_id uuid references public.waiters(id)
);

create table if not exists public.menu_categories (
  id uuid primary key default uuid_generate_v4(),
  restaurant_id uuid not null references public.restaurants(id) on delete cascade,
  name text not null
);

create table if not exists public.menu_items (
  id uuid primary key default uuid_generate_v4(),
  category_id uuid not null references public.menu_categories(id) on delete cascade,
  restaurant_id uuid not null references public.restaurants(id) on delete cascade,
  name text not null,
  price numeric(12,2) not null,
  description text,
  image_url text,
  in_stock boolean not null default true
);

create table if not exists public.orders (
  id uuid primary key default uuid_generate_v4(),
  restaurant_id uuid not null references public.restaurants(id) on delete cascade,
  table_id uuid references public.tables(id),
  waiter_id uuid references public.waiters(id),
  type text not null check (type in ('dine_in','counter','takeaway','online')),
  status text not null default 'pending' check (status in ('pending','in_kitchen','served','billed','paid')),
  subtotal numeric(12,2) not null default 0,
  tax numeric(12,2) not null default 0,
  discount numeric(12,2) not null default 0,
  total numeric(12,2) not null default 0,
  created_at timestamptz not null default now(),
  closed_at timestamptz
);

create table if not exists public.order_items (
  id uuid primary key default uuid_generate_v4(),
  order_id uuid not null references public.orders(id) on delete cascade,
  item_id uuid not null references public.menu_items(id),
  quantity int not null default 1,
  price numeric(12,2) not null,
  notes text
);

create table if not exists public.wages (
  id uuid primary key default uuid_generate_v4(),
  waiter_id uuid not null references public.waiters(id) on delete cascade,
  restaurant_id uuid not null references public.restaurants(id) on delete cascade,
  date date not null,
  total_hours numeric(10,2) default 0,
  commission numeric(12,2) default 0,
  total_pay numeric(12,2) not null default 0
);

create table if not exists public.notifications (
  id uuid primary key default uuid_generate_v4(),
  restaurant_id uuid not null references public.restaurants(id) on delete cascade,
  type text not null,
  message text not null,
  created_at timestamptz not null default now()
);

-- Indexes
create index if not exists idx_users_restaurant on public.users(restaurant_id);
create index if not exists idx_halls_restaurant on public.halls(restaurant_id);
create index if not exists idx_tables_restaurant on public.tables(restaurant_id);
create index if not exists idx_menu_categories_restaurant on public.menu_categories(restaurant_id);
create index if not exists idx_menu_items_restaurant on public.menu_items(restaurant_id);
create index if not exists idx_orders_restaurant on public.orders(restaurant_id);
create index if not exists idx_waiters_restaurant on public.waiters(restaurant_id);
create index if not exists idx_wages_restaurant on public.wages(restaurant_id);
create index if not exists idx_notifications_restaurant on public.notifications(restaurant_id);
