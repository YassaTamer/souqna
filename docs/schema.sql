-- ============================================
-- Table: profiles
-- Extends auth.users with additional user data
-- ============================================
create table profiles (
  id uuid references auth.users(id) primary key,
  full_name text,
  avatar_url text,
  phone_number text,
  address text,
  bio text,
  created_at timestamptz default now()
);

-- Row Level Security policies
create policy "Public profiles are viewable by everyone"
on profiles for select
using (true);

create policy "Users can insert their own profile"
on profiles for insert
with check (auth.uid() = id);

create policy "Users can update their own profile"
on profiles for update
using (auth.uid() = id);
-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- 
-- ============================================
-- Table: products
-- Items listed for sale by users
-- ============================================
create table products (
  id uuid default gen_random_uuid() primary key,
  seller_id uuid references profiles(id) not null,
  title text not null,
  description text,
  price numeric not null,
  category text,
  images text[],
  status text default 'available',
  created_at timestamptz default now()
);
-- القراءة متاحة للجميع
create policy "Products are viewable by everyone"
on products for select
using (true);

-- الإضافة: المستخدم يقدر يضيف منتج بس لو seller_id بتاعه هو                                                                                                
create policy "Users can insert their own products"
on products for insert
with check (auth.uid() = seller_id);

-- التعديل: البائع يقدر يعدّل منتجاته هو بس
create policy "Users can update their own products"
on products for update
using (auth.uid() = seller_id);

-- الحذف: البائع يقدر يمسح منتجاته هو بس
create policy "Users can delete their own products"
on products for delete
using (auth.uid() = seller_id);
-- -- -- -- -- -- -- -- --  -- -- -- -- -- -- 
-- الدالة اللي بتاخد بيانات المستخدم الجديد وتعمل profile ليه
create function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, phone_number)
  values (
    new.id,
    new.raw_user_meta_data ->> 'full_name',
    new.raw_user_meta_data ->> 'phone_number'
  );
  return new;
end;
$$;

-- الـ Trigger اللي بيشغّل الدالة أوتوماتيك بعد أي تسجيل جديد
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();



  ---------------------------
  alter table profiles 
  drop constraint profiles_id_fkey,
  add constraint profiles_id_fkey 
    foreign key (id) references auth.users(id) on delete cascade;

alter table products 
  drop constraint products_seller_id_fkey,
  add constraint products_seller_id_fkey 
    foreign key (seller_id) references profiles(id) on delete cascade;




 -- - - - - - - - - -Storage - - - - - - 

 -- -- -- -- 
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'product-images',
  'product-images',
  true,
  5242880,
  array['image/jpeg', 'image/png', 'image/webp']
); 


-- الرفع: المستخدم يرفع بس جوه فولدره
create policy "Users can upload to their own folder"
on storage.objects for insert
to authenticated
with check (
  bucket_id = 'product-images'
  and (storage.foldername(name))[1] = auth.uid()::text
);

-- المسح: المستخدم يمسح بس من فولدره
create policy "Users can delete from their own folder"
on storage.objects for delete
to authenticated
using (
  bucket_id = 'product-images'
  and (storage.foldername(name))[1] = auth.uid()::text
);
---- - -- - -- ----

-- ============================================
-- Table: orders
-- One order per seller (a cart with 2 sellers = 2 orders)
-- ============================================
create table orders (
  id uuid default gen_random_uuid() primary key,
  buyer_id uuid not null references profiles(id) on delete cascade,
  seller_id uuid not null references profiles(id) on delete cascade,
  status text not null default 'pending'
    check (status in ('pending', 'preparing', 'delivered', 'cancelled')),
  total numeric not null check (total >= 0),
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  check (buyer_id <> seller_id)
);

-- ============================================
-- Table: order_items
-- Snapshot of what was bought, at the price it was bought
-- ============================================
create table order_items (
  id uuid default gen_random_uuid() primary key,
  order_id uuid not null references orders(id) on delete cascade,
  product_id uuid references products(id) on delete set null,
  title text not null,
  price numeric not null check (price >= 0),
  image text,
  quantity int not null default 1 check (quantity > 0)
);

-- Indexes: the two main queries filter by buyer or seller
create index orders_buyer_id_idx on orders(buyer_id);
create index orders_seller_id_idx on orders(seller_id);
create index order_items_order_id_idx on order_items(order_id);

--------
alter table orders enable row level security;
alter table order_items enable row level security;

-- ===== orders =====
create policy "Buyer and seller can view their orders"
on orders for select
using (auth.uid() = buyer_id or auth.uid() = seller_id);

create policy "Buyer can create an order"
on orders for insert
with check (auth.uid() = buyer_id and status = 'pending');

create policy "Buyer and seller can update their orders"
on orders for update
using (auth.uid() = buyer_id or auth.uid() = seller_id);
-- مفيش DELETE: الطلب بيتلغي (cancelled) مش بيتمسح

-- ===== order_items =====
create policy "Order parties can view items"
on order_items for select
using (exists (
  select 1 from orders o
  where o.id = order_items.order_id
    and (o.buyer_id = auth.uid() or o.seller_id = auth.uid())
));

create policy "Buyer can add items to their order"
on order_items for insert
with check (exists (
  select 1 from orders o
  where o.id = order_items.order_id and o.buyer_id = auth.uid()
));
-- مفيش UPDATE ولا DELETE: العناصر لقطة ثابتة

-- ===== قواعد التعديل =====
create or replace function public.enforce_order_update()
returns trigger
language plpgsql
as $$
declare
  uid uuid := auth.uid();
begin
  -- الـ Dashboard وservice role (مفيش مستخدم): نسمح
  if uid is null then
    new.updated_at := now();
    return new;
  end if;

  if new.id <> old.id
     or new.buyer_id <> old.buyer_id
     or new.seller_id <> old.seller_id
     or new.total <> old.total
     or new.created_at <> old.created_at then
    raise exception 'Only the status can be changed';
  end if;

  if new.status <> old.status then
    if uid = old.seller_id then
      if not (
        (old.status = 'pending'   and new.status in ('preparing', 'cancelled')) or
        (old.status = 'preparing' and new.status in ('delivered', 'cancelled'))
      ) then
        raise exception 'Invalid status change for seller: % -> %', old.status, new.status;
      end if;
    elsif uid = old.buyer_id then
      if not (old.status = 'pending' and new.status = 'cancelled') then
        raise exception 'Buyer can only cancel a pending order';
      end if;
    end if;
  end if;

  new.updated_at := now();
  return new;
end;
$$;

create trigger orders_enforce_update
before update on orders
for each row execute procedure public.enforce_order_update();

----=====----
alter publication supabase_realtime add table orders;
--
select tablename from pg_publication_tables where pubname = 'supabase_realtime';
-----test data---
with new_order as (
  insert into orders (buyer_id, seller_id, total)
  values ('ID_حساب_B', 'ID_حساب_A', 1600)   -- المشتري ثم البائع
  returning id
)
insert into order_items (order_id, product_id, title, price, image, quantity)
select id, 'ID_منتج_A', 'Oak dining table', 1600, 'رابط_صورة_المنتج', 1
from new_order;