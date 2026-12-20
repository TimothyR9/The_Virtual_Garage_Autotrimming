create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  is_admin boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.vehicles (
  id uuid primary key default gen_random_uuid(),
  make text not null,
  model text not null,
  generation text,
  year_from int,
  year_to int,
  image_path text,
  blueprint_path text,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  vehicle_id uuid not null references public.vehicles(id),
  name text not null,
  description text,
  price_cents int check (price_cents >= 0),
  image_path text,
  colours text[] not null default '{}',
  materials text[] not null default '{}',
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.customers (
  id uuid primary key default gen_random_uuid(),
  first_name text not null,
  surname text not null,
  phone text not null,
  email text not null,
  country text,
  province text,
  city text,
  address text,
  postal_code text,
  created_at timestamptz not null default now()
);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  reference text unique not null,
  customer_id uuid references public.customers(id),
  status text not null default 'pending' check (status in ('pending','processing','paid','failed','cancelled','refunded')),
  subtotal_cents int not null check (subtotal_cents >= 0),
  currency text not null default 'ZAR',
  shipping_notice_acknowledged_at timestamptz,
  payfast_payment_id text,
  created_at timestamptz not null default now(),
  paid_at timestamptz
);

create table if not exists public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  product_id uuid references public.products(id),
  vehicle_label text not null,
  component_name text not null,
  quantity int not null check (quantity > 0),
  colour text,
  material text,
  unit_price_cents int not null check (unit_price_cents >= 0)
);

create table if not exists public.bookings (
  id uuid primary key default gen_random_uuid(),
  reference text unique not null,
  customer_id uuid references public.customers(id),
  vehicle_make text not null,
  vehicle_model text not null,
  vehicle_year int,
  registration text,
  work_description text not null,
  appointment_start timestamptz not null,
  appointment_end timestamptz not null,
  deposit_cents int not null default 500000 check (deposit_cents = 500000),
  status text not null default 'held' check (status in ('held','confirmed','cancelled','expired')),
  hold_expires_at timestamptz not null,
  payfast_payment_id text,
  created_at timestamptz not null default now(),
  paid_at timestamptz,
  check (appointment_end > appointment_start)
);

create table if not exists public.booking_photos (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references public.bookings(id) on delete cascade,
  storage_path text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.gallery_images (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  category text,
  storage_path text not null,
  alt_text text,
  sort_order int not null default 0,
  active boolean not null default true
);

create table if not exists public.contact_enquiries (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  email text not null,
  phone text,
  subject text not null,
  message text not null,
  created_at timestamptz not null default now()
);

create index if not exists bookings_start_idx on public.bookings(appointment_start);
create index if not exists orders_reference_idx on public.orders(reference);

-- Prevent overlapping held/confirmed bookings. Holds expire after 15 minutes.
create extension if not exists btree_gist;
alter table public.bookings
  drop constraint if exists bookings_no_overlap;
alter table public.bookings
  add constraint bookings_no_overlap
  exclude using gist (tstzrange(appointment_start, appointment_end, '[)') with &&)
  where (status in ('held','confirmed'));

alter table public.profiles enable row level security;
alter table public.vehicles enable row level security;
alter table public.products enable row level security;
alter table public.customers enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.bookings enable row level security;
alter table public.booking_photos enable row level security;
alter table public.gallery_images enable row level security;
alter table public.contact_enquiries enable row level security;

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public
as $$ select exists(select 1 from public.profiles p where p.id = auth.uid() and p.is_admin = true); $$;

create policy "public read active vehicles" on public.vehicles for select using (active = true or public.is_admin());
create policy "public read active products" on public.products for select using (active = true or public.is_admin());
create policy "public read active gallery" on public.gallery_images for select using (active = true or public.is_admin());
create policy "admins manage vehicles" on public.vehicles for all using (public.is_admin()) with check (public.is_admin());
create policy "admins manage products" on public.products for all using (public.is_admin()) with check (public.is_admin());
create policy "admins manage gallery" on public.gallery_images for all using (public.is_admin()) with check (public.is_admin());
create policy "admins manage profiles" on public.profiles for select using (id = auth.uid() or public.is_admin());
create policy "admins update profiles" on public.profiles for update using (public.is_admin()) with check (public.is_admin());
create policy "admins manage orders" on public.orders for select using (public.is_admin());
create policy "admins manage order items" on public.order_items for select using (public.is_admin());
create policy "admins manage bookings" on public.bookings for select using (public.is_admin());
create policy "admins manage booking photos" on public.booking_photos for select using (public.is_admin());
create policy "admins view customers" on public.customers for select using (public.is_admin());
create policy "admins view enquiries" on public.contact_enquiries for select using (public.is_admin());

-- Called only by a trusted server function using the service-role key.
create or replace function public.reserve_booking_slot(
  p_reference text, p_customer_id uuid, p_vehicle_make text, p_vehicle_model text,
  p_vehicle_year int, p_registration text, p_work_description text,
  p_start timestamptz, p_end timestamptz
) returns uuid language plpgsql security definer set search_path=public
as $$
declare new_id uuid;
begin
  update public.bookings set status='expired'
   where status='held' and hold_expires_at < now();
  insert into public.bookings(reference,customer_id,vehicle_make,vehicle_model,vehicle_year,registration,
    work_description,appointment_start,appointment_end,hold_expires_at)
  values(p_reference,p_customer_id,p_vehicle_make,p_vehicle_model,p_vehicle_year,p_registration,
    p_work_description,p_start,p_end,now()+interval '15 minutes')
  returning id into new_id;
  return new_id;
exception when exclusion_violation then
  raise exception 'This appointment slot is no longer available';
end; $$;
revoke all on function public.reserve_booking_slot(text,uuid,text,text,int,text,text,timestamptz,timestamptz) from public, anon, authenticated;
