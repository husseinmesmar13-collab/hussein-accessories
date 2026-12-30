-- Run this in Supabase SQL Editor after creating a free Supabase project.
-- Public catalog fields only. Wholesale prices live in a separate admin-only table.
create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  category text not null,
  retail_price numeric(10,2) not null default 0 check (retail_price >= 0),
  image_url text,
  description text,
  stock integer not null default 0 check (stock >= 0),
  active boolean not null default true,
  created_at timestamptz not null default now()
);
create table if not exists public.product_wholesale (
  product_id uuid primary key references public.products(id) on delete cascade,
  wholesale_price numeric(10,2) not null check (wholesale_price >= 0),
  updated_at timestamptz not null default now()
);
create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);
create table if not exists public.customers (
  id uuid primary key default gen_random_uuid(),
  full_name text not null,
  phone text,
  notes text,
  created_at timestamptz not null default now()
);
create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid references public.customers(id),
  total numeric(10,2) not null default 0,
  payment_status text not null default 'unpaid' check (payment_status in ('unpaid','partial','paid')),
  notes text,
  created_at timestamptz not null default now()
);
create table if not exists public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  product_id uuid references public.products(id),
  product_name text not null,
  quantity integer not null check (quantity > 0),
  unit_retail_price numeric(10,2) not null check (unit_retail_price >= 0)
);

alter table public.products enable row level security;
alter table public.product_wholesale enable row level security;
alter table public.admin_users enable row level security;
alter table public.customers enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;

create or replace function public.is_store_admin()
returns boolean language sql stable security definer set search_path = public
as $$ select exists(select 1 from public.admin_users where user_id = auth.uid()); $$;

-- Visitors can read active retail catalog rows; only admins can write products.
create policy "public read active products" on public.products for select using (active = true or public.is_store_admin());
create policy "admins manage products" on public.products for all using (public.is_store_admin()) with check (public.is_store_admin());
-- Wholesale and customer/order data are admin-only, never public.
create policy "admins manage wholesale" on public.product_wholesale for all using (public.is_store_admin()) with check (public.is_store_admin());
create policy "admins read admin users" on public.admin_users for select using (public.is_store_admin());
create policy "admins manage customers" on public.customers for all using (public.is_store_admin()) with check (public.is_store_admin());
create policy "admins manage orders" on public.orders for all using (public.is_store_admin()) with check (public.is_store_admin());
create policy "admins manage order items" on public.order_items for all using (public.is_store_admin()) with check (public.is_store_admin());

-- After creating your own account in Supabase Authentication, replace the UUID below
-- with that account's auth.users.id, then run this insert to grant admin access:
-- insert into public.admin_users(user_id) values ('YOUR-AUTH-USER-UUID');
