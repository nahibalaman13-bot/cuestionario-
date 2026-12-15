-- Le Kam Estudio · Briefing — esquema Supabase
-- Pégalo en Supabase > SQL Editor > Run

create extension if not exists pgcrypto;

create table public.clientes (
  id uuid primary key default gen_random_uuid(),
  nombre_completo text not null,
  email text not null,
  telefono text not null,
  marca text not null,
  created_at timestamptz not null default now()
);

create table public.briefings (
  id uuid primary key default gen_random_uuid(),
  cliente_id uuid not null references public.clientes(id) on delete cascade,
  servicio text not null,
  respuestas jsonb not null,               -- todas las respuestas del cuestionario
  estado text not null default 'Nuevo' check (estado in ('Nuevo','En revisión','Completado')),
  notas_admin text,
  acepta_datos boolean not null default true,
  created_at timestamptz not null default now()   -- fecha y hora de envío
);

create index on public.briefings (created_at desc);
create index on public.briefings (cliente_id);

alter table public.clientes  enable row level security;
alter table public.briefings enable row level security;

-- El público (anon) solo puede ENVIAR; nunca leer ni modificar.
create policy "publico_inserta_clientes" on public.clientes
  for insert to anon with check (true);
create policy "publico_inserta_briefings" on public.briefings
  for insert to anon with check (estado = 'Nuevo' and acepta_datos);

-- Solo usuarios autenticados (administradora/or) ven, editan y eliminan.
create policy "admin_clientes" on public.clientes
  for all to authenticated using (true) with check (true);
create policy "admin_briefings" on public.briefings
  for all to authenticated using (true) with check (true);

-- IMPORTANTE: en Authentication > Providers > Email desactiva "Allow new users to sign up"
-- y crea manualmente el usuario administrador (Authentication > Users > Add user).
