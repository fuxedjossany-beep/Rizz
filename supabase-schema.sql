-- Tabela de perfis de utilizadores
create table public.profiles (
  id uuid references auth.users on delete cascade primary key,
  full_name text,
  email text,
  role text default 'user',
  created_at timestamp with time zone default now()
);

-- Tabela de lojas
create table public.stores (
  id uuid default gen_random_uuid() primary key,
  store_name text not null,
  store_slug text not null unique,
  whatsapp_number text not null,
  description text,
  logo_url text,
  banner_url text,
  theme_color text default 'orange',
  plan text default 'free',
  plan_paid boolean default false,
  plan_expires_at timestamp with time zone,
  city text,
  delivery_zones text,
  business_hours text,
  instagram text,
  facebook text,
  category text,
  created_by uuid references public.profiles(id) on delete cascade,
  created_at timestamp with time zone default now()
);

-- Tabela de produtos
create table public.products (
  id uuid default gen_random_uuid() primary key,
  name text not null,
  price numeric not null,
  description text,
  image_url text,
  store_id uuid references public.stores(id) on delete cascade not null,
  active boolean default true,
  created_at timestamp with time zone default now()
);

-- Tabela de pedidos
create table public.orders (
  id uuid default gen_random_uuid() primary key,
  store_id uuid references public.stores(id) on delete cascade,
  product_id uuid references public.products(id),
  product_name text,
  product_price numeric,
  customer_name text,
  whatsapp_message text,
  status text default 'novo',
  created_at timestamp with time zone default now()
);

-- Trigger para criar perfil automaticamente ao registar
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, full_name, email)
  values (new.id, new.raw_user_meta_data->>'full_name', new.email);
  return new;
end;
$$ language plpgsql security definer;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- RLS (Row Level Security)
alter table public.profiles enable row level security;
alter table public.stores enable row level security;
alter table public.products enable row level security;
alter table public.orders enable row level security;

-- Policies para profiles
create policy "Utilizadores veem o seu perfil" on public.profiles for select using (auth.uid() = id);
create policy "Utilizadores editam o seu perfil" on public.profiles for update using (auth.uid() = id);

-- Policies para stores
create policy "Qualquer um vê lojas activas" on public.stores for select using (plan_paid = true or plan = 'free');
create policy "Dono vê a sua loja" on public.stores for select using (auth.uid() = created_by);
create policy "Dono cria loja" on public.stores for insert with check (auth.uid() = created_by);
create policy "Dono edita a sua loja" on public.stores for update using (auth.uid() = created_by);
create policy "Admin vê tudo" on public.stores for all using (
  exists (select 1 from public.profiles where id = auth.uid() and role = 'admin')
);

-- Policies para products
create policy "Qualquer um vê produtos activos" on public.products for select using (active = true);
create policy "Dono gere produtos" on public.products for all using (
  exists (select 1 from public.stores where id = store_id and created_by = auth.uid())
);

-- Policies para orders
create policy "Dono vê pedidos da sua loja" on public.orders for select using (
  exists (select 1 from public.stores where id = store_id and created_by = auth.uid())
);
create policy "Qualquer um cria pedido" on public.orders for insert with check (true);
create policy "Dono actualiza pedidos" on public.orders for update using (
  exists (select 1 from public.stores where id = store_id and created_by = auth.uid())
);
create policy "Admin vê todos os pedidos" on public.orders for all using (
  exists (select 1 from public.profiles where id = auth.uid() and role = 'admin')
);
