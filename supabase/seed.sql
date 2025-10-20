-- Seed data: 2 restaurants, halls, tables, waiters, categories, items
insert into public.restaurants (id, name, address, phone, email)
values
  ('00000000-0000-0000-0000-000000000001','Ocean Breeze','123 Seaside Ave','+1-202-555-0101','ocean@example.com'),
  ('00000000-0000-0000-0000-000000000002','Mountain View','789 Hilltop Rd','+1-202-555-0133','mountain@example.com')
on conflict (id) do nothing;

-- Halls (2 per restaurant)
insert into public.halls (id, restaurant_id, name) values
  (uuid_generate_v4(),'00000000-0000-0000-0000-000000000001','Main Hall'),
  (uuid_generate_v4(),'00000000-0000-0000-0000-000000000001','Outdoor'),
  (uuid_generate_v4(),'00000000-0000-0000-0000-000000000002','Main Hall'),
  (uuid_generate_v4(),'00000000-0000-0000-0000-000000000002','VIP')
returning id, restaurant_id into temp table tmp_halls;

-- Tables (4 per hall)
insert into public.tables (id, hall_id, restaurant_id, name, seats)
select uuid_generate_v4(), h.id, h.restaurant_id, 'T-' || (row_number() over (partition by h.id order by h.id)), 4
from tmp_halls h, generate_series(1,4);

-- Waiters (2 per restaurant)
insert into public.waiters (id, restaurant_id, name, wage_type, wage_rate) values
  (uuid_generate_v4(),'00000000-0000-0000-0000-000000000001','Alice','hourly',12.50),
  (uuid_generate_v4(),'00000000-0000-0000-0000-000000000001','Bob','daily',80),
  (uuid_generate_v4(),'00000000-0000-0000-0000-000000000002','Charlie','hourly',11.00),
  (uuid_generate_v4(),'00000000-0000-0000-0000-000000000002','Dana','commission',0.00);

-- Menu categories (5 per restaurant)
insert into public.menu_categories (id, restaurant_id, name) values
  (uuid_generate_v4(),'00000000-0000-0000-0000-000000000001','Starters'),
  (uuid_generate_v4(),'00000000-0000-0000-0000-000000000001','Mains'),
  (uuid_generate_v4(),'00000000-0000-0000-0000-000000000001','Desserts'),
  (uuid_generate_v4(),'00000000-0000-0000-0000-000000000001','Beverages'),
  (uuid_generate_v4(),'00000000-0000-0000-0000-000000000001','Specials'),
  (uuid_generate_v4(),'00000000-0000-0000-0000-000000000002','Starters'),
  (uuid_generate_v4(),'00000000-0000-0000-0000-000000000002','Mains'),
  (uuid_generate_v4(),'00000000-0000-0000-0000-000000000002','Desserts'),
  (uuid_generate_v4(),'00000000-0000-0000-0000-000000000002','Beverages'),
  (uuid_generate_v4(),'00000000-0000-0000-0000-000000000002','Specials')
returning id, restaurant_id into temp table tmp_cats;

-- Menu items (2 per category)
insert into public.menu_items (id, category_id, restaurant_id, name, price, description) 
select uuid_generate_v4(), c.id, c.restaurant_id, c.name || ' Item A', 9.99, 'Sample item'
from tmp_cats c
union all
select uuid_generate_v4(), c.id, c.restaurant_id, c.name || ' Item B', 12.99, 'Sample item'
from tmp_cats c;

-- Create a placeholder super admin mapping row (link to auth user later)
-- Replace '11111111-1111-1111-1111-111111111111' with the auth.users UUID of your super admin
insert into public.users (id, name, email, role)
values ('11111111-1111-1111-1111-111111111111','Super Admin','admin@example.com','super_admin')
on conflict (id) do nothing;
