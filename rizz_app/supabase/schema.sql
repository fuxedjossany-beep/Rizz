-- RIZZ · schema do projecto Supabase usado pela app Flutter
-- Projecto: aoshfdkhecrmtfihzlus
--
-- Como aplicar: painel do Supabase > SQL Editor > New query > colar este
-- ficheiro > Run. Foi escrito para um projecto vazio; correr duas vezes falha
-- nas políticas (create policy), por isso aplica uma vez.
--
-- A app continua offline-first: nada disto é obrigatório para abrir o
-- marketplace. As tabelas preparam a sincronização de contas, lojas, produtos
-- e encomendas quando o cliente Supabase for usado.

create extension if not exists pgcrypto;

-- Contas ---------------------------------------------------------------

-- Espelha auth.users. name/phone são os campos que a app já guarda.
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  name text,
  phone text,
  email text,
  created_at timestamptz not null default now()
);

-- Lojas ----------------------------------------------------------------

-- Os ids são text porque a app cria ids legíveis (por exemplo "kula").
create table if not exists public.stores (
  id text primary key,
  owner_id uuid not null references public.profiles (id) on delete cascade,
  name text not null,
  bio text,
  city text,
  cover_url text,
  open boolean not null default true,
  created_at timestamptz not null default now()
);

-- Produtos -------------------------------------------------------------

create table if not exists public.products (
  id text primary key,
  store_id text not null references public.stores (id) on delete cascade,
  name text not null,
  brand text,
  description text,
  category text,
  price numeric not null check (price >= 0),
  old_price numeric,
  rating numeric not null default 0,
  reviews integer not null default 0,
  stock integer not null default 0 check (stock >= 0),
  colors text[] not null default '{}',
  sizes text[] not null default '{}',
  images text[] not null default '{}',
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create index if not exists products_store_idx on public.products (store_id);
create index if not exists products_active_idx on public.products (active);

-- Encomendas -----------------------------------------------------------

-- items/address ficam em jsonb: o checkout da app já trabalha com essas
-- estruturas e evita uma tabela por linha enquanto o formato não estabiliza.
create table if not exists public.orders (
  id text primary key,
  buyer_id uuid references public.profiles (id) on delete set null,
  store_id text not null references public.stores (id) on delete cascade,
  status text not null default 'novo',
  payment_method text,
  total numeric not null default 0,
  delivery_fee numeric not null default 0,
  address jsonb,
  items jsonb not null default '[]',
  created_at timestamptz not null default now()
);

create index if not exists orders_store_idx on public.orders (store_id);
create index if not exists orders_buyer_idx on public.orders (buyer_id);

-- Perfil automático ao registar ---------------------------------------

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, name, phone, email)
  values (
    new.id,
    new.raw_user_meta_data ->> 'name',
    new.raw_user_meta_data ->> 'phone',
    new.email
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- Row level security ---------------------------------------------------

alter table public.profiles enable row level security;
alter table public.stores enable row level security;
alter table public.products enable row level security;
alter table public.orders enable row level security;

-- Perfis: cada pessoa vê e edita o seu.
create policy "profiles select own" on public.profiles
  for select using (auth.uid() = id);
create policy "profiles update own" on public.profiles
  for update using (auth.uid() = id);
create policy "profiles insert own" on public.profiles
  for insert with check (auth.uid() = id);

-- Lojas: leitura pública das lojas abertas; o dono vê e gere a sua.
create policy "stores select open" on public.stores
  for select using (open = true);
create policy "stores insert own" on public.stores
  for insert with check (auth.uid() = owner_id);
create policy "stores update own" on public.stores
  for update using (auth.uid() = owner_id);
create policy "stores delete own" on public.stores
  for delete using (auth.uid() = owner_id);

-- Produtos: leitura pública dos ativos; o dono da loja gere os seus.
create policy "products select active" on public.products
  for select using (active = true);
create policy "products manage own" on public.products
  for all using (
    exists (
      select 1 from public.stores
      where stores.id = products.store_id
        and stores.owner_id = auth.uid()
    )
  )
  with check (
    exists (
      select 1 from public.stores
      where stores.id = products.store_id
        and stores.owner_id = auth.uid()
    )
  );

-- Encomendas: o comprador cria e acompanha as suas; a loja vê e actualiza.
create policy "orders select buyer" on public.orders
  for select using (buyer_id = auth.uid());
create policy "orders select store" on public.orders
  for select using (
    exists (
      select 1 from public.stores
      where stores.id = orders.store_id
        and stores.owner_id = auth.uid()
    )
  );
create policy "orders insert buyer" on public.orders
  for insert with check (buyer_id = auth.uid());
create policy "orders update store" on public.orders
  for update using (
    exists (
      select 1 from public.stores
      where stores.id = orders.store_id
        and stores.owner_id = auth.uid()
    )
  );
