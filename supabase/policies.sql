-- Enable RLS
alter table public.restaurants enable row level security;
alter table public.users enable row level security;
alter table public.halls enable row level security;
alter table public.tables enable row level security;
alter table public.menu_categories enable row level security;
alter table public.menu_items enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.waiters enable row level security;
alter table public.wages enable row level security;
alter table public.notifications enable row level security;

-- Helpers
create or replace function public.user_restaurant_id() returns uuid language sql stable as $$
  select u.restaurant_id from public.users u where u.id = auth.uid()
$$;

-- Restaurants
create policy if not exists restaurants_select on public.restaurants
for select using (
  public.is_super_admin() or id = public.user_restaurant_id()
);

create policy if not exists restaurants_update_super on public.restaurants
for update using (public.is_super_admin());

create policy if not exists restaurants_insert_super on public.restaurants
for insert with check (public.is_super_admin());

create policy if not exists restaurants_delete_super on public.restaurants
for delete using (public.is_super_admin());

-- Users
create policy if not exists users_select on public.users
for select using (
  public.is_super_admin() or restaurant_id = public.user_restaurant_id() or id = auth.uid()
);

create policy if not exists users_update_self_or_super on public.users
for update using (
  public.is_super_admin() or id = auth.uid()
);

create policy if not exists users_insert_super on public.users
for insert with check (public.is_super_admin());

-- Halls
create policy if not exists halls_select on public.halls
for select using (public.is_super_admin() or restaurant_id = public.user_restaurant_id());
create policy if not exists halls_cud on public.halls
for all using (public.is_super_admin() or restaurant_id = public.user_restaurant_id())
with check (public.is_super_admin() or restaurant_id = public.user_restaurant_id());

-- Tables
create policy if not exists tables_select on public.tables
for select using (public.is_super_admin() or restaurant_id = public.user_restaurant_id());
create policy if not exists tables_cud on public.tables
for all using (public.is_super_admin() or restaurant_id = public.user_restaurant_id())
with check (public.is_super_admin() or restaurant_id = public.user_restaurant_id());

-- Menu categories
create policy if not exists menu_categories_select on public.menu_categories
for select using (public.is_super_admin() or restaurant_id = public.user_restaurant_id());
create policy if not exists menu_categories_cud on public.menu_categories
for all using (public.is_super_admin() or restaurant_id = public.user_restaurant_id())
with check (public.is_super_admin() or restaurant_id = public.user_restaurant_id());

-- Menu items
create policy if not exists menu_items_select on public.menu_items
for select using (public.is_super_admin() or restaurant_id = public.user_restaurant_id());
create policy if not exists menu_items_cud on public.menu_items
for all using (public.is_super_admin() or restaurant_id = public.user_restaurant_id())
with check (public.is_super_admin() or restaurant_id = public.user_restaurant_id());

-- Orders and order_items
create policy if not exists orders_select on public.orders
for select using (public.is_super_admin() or restaurant_id = public.user_restaurant_id());
create policy if not exists orders_cud on public.orders
for all using (public.is_super_admin() or restaurant_id = public.user_restaurant_id())
with check (public.is_super_admin() or restaurant_id = public.user_restaurant_id());

create policy if not exists order_items_select on public.order_items
for select using (
  public.is_super_admin() or exists (
    select 1 from public.orders o where o.id = order_id and o.restaurant_id = public.user_restaurant_id()
  )
);
create policy if not exists order_items_cud on public.order_items
for all using (
  public.is_super_admin() or exists (
    select 1 from public.orders o where o.id = order_id and o.restaurant_id = public.user_restaurant_id()
  )
) with check (
  public.is_super_admin() or exists (
    select 1 from public.orders o where o.id = order_id and o.restaurant_id = public.user_restaurant_id()
  )
);

-- Waiters & wages
create policy if not exists waiters_select on public.waiters
for select using (public.is_super_admin() or restaurant_id = public.user_restaurant_id());
create policy if not exists waiters_cud on public.waiters
for all using (public.is_super_admin() or restaurant_id = public.user_restaurant_id())
with check (public.is_super_admin() or restaurant_id = public.user_restaurant_id());

create policy if not exists wages_select on public.wages
for select using (public.is_super_admin() or restaurant_id = public.user_restaurant_id());
create policy if not exists wages_cud on public.wages
for all using (public.is_super_admin() or restaurant_id = public.user_restaurant_id())
with check (public.is_super_admin() or restaurant_id = public.user_restaurant_id());

-- Notifications
create policy if not exists notifications_select on public.notifications
for select using (public.is_super_admin() or restaurant_id = public.user_restaurant_id());
create policy if not exists notifications_insert on public.notifications
for insert with check (public.is_super_admin() or restaurant_id = public.user_restaurant_id());
