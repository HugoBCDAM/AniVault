-- ==========================================================
-- AniVault - Esquema Multi-Usuario para Supabase (PostgreSQL + Auth + RLS)
-- Ejecuta este script completo en el SQL Editor de tu proyecto Supabase
-- ==========================================================

-- 1. Tabla Principal de Animes (aislada por user_id)
create table if not exists public.animes (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null,
  title text not null,
  alt_title text,
  studio text,
  genres text,
  status text not null default 'airing', -- 'airing', 'completed', 'planning', 'dropped'
  cover_url text,
  banner_url text,
  seasons jsonb not null default '[]'::jsonb,
  movies jsonb not null default '[]'::jsonb,
  rating numeric(3,1) default 0.0,
  favorite boolean default false,
  notes text default '',
  created_at timestamptz default timezone('utc'::text, now()),
  updated_at timestamptz default timezone('utc'::text, now()),
  primary key (user_id, id)
);

-- Migración segura si la tabla public.animes ya existía sin user_id:
alter table public.animes add column if not exists user_id uuid references auth.users(id) on delete cascade default auth.uid();
delete from public.animes where user_id is null;
alter table public.animes alter column user_id set not null;
alter table public.animes drop constraint if exists animes_pkey;
alter table public.animes add primary key (user_id, id);

create index if not exists idx_animes_user_updated on public.animes (user_id, updated_at desc);

-- 2. Tabla de Ajustes de Usuario y Perfil (1 fila por usuario autenticado)
drop table if exists public.user_settings cascade;
create table public.user_settings (
  id uuid primary key references auth.users(id) on delete cascade default auth.uid(),
  username text default 'Usuario AniVault',
  avatar_url text,
  level_title text default 'Otaku Curator',
  telegram_chat_id text,
  telegram_enabled boolean default true,
  last_sync timestamptz default timezone('utc'::text, now()),
  updated_at timestamptz default timezone('utc'::text, now())
);

-- 3. Permisos de Esquema y Tablas (solo usuarios autenticados + service_role)
grant usage on schema public to anon, authenticated, service_role;
revoke all on table public.animes from anon;
revoke all on table public.user_settings from anon;
grant all on table public.animes to authenticated, service_role;
grant all on table public.user_settings to authenticated, service_role;
grant all on all sequences in schema public to authenticated, service_role;

-- 4. Habilitar Seguridad a Nivel de Fila (RLS)
alter table public.animes enable row level security;
alter table public.user_settings enable row level security;

-- 5. Políticas Estrictas por Usuario (nadie puede ver ni editar animes de otra cuenta)
drop policy if exists "Permitir lectura publica animes" on public.animes;
drop policy if exists "Permitir insercion animes" on public.animes;
drop policy if exists "Permitir actualizacion animes" on public.animes;
drop policy if exists "Permitir borrado animes" on public.animes;

drop policy if exists "Usuarios ven sus propios animes" on public.animes;
create policy "Usuarios ven sus propios animes"
  on public.animes for select
  to authenticated
  using (auth.uid() = user_id);

drop policy if exists "Usuarios insertan sus propios animes" on public.animes;
create policy "Usuarios insertan sus propios animes"
  on public.animes for insert
  to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "Usuarios actualizan sus propios animes" on public.animes;
create policy "Usuarios actualizan sus propios animes"
  on public.animes for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Usuarios borran sus propios animes" on public.animes;
create policy "Usuarios borran sus propios animes"
  on public.animes for delete
  to authenticated
  using (auth.uid() = user_id);

-- Políticas para user_settings
drop policy if exists "Permitir todo user_settings" on public.user_settings;
drop policy if exists "Usuarios gestionan su propio perfil" on public.user_settings;
create policy "Usuarios gestionan su propio perfil"
  on public.user_settings for all
  to authenticated
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- 6. Trigger para actualizar updated_at automáticamente
create or replace function public.handle_updated_at()
returns trigger as $$
begin
  new.updated_at = timezone('utc'::text, now());
  return new;
end;
$$ language plpgsql;

drop trigger if exists set_animes_updated_at on public.animes;
create trigger set_animes_updated_at
  before update on public.animes
  for each row execute function public.handle_updated_at();

-- ¡Listo! Cada usuario registrado (Google o Email) tendrá su propia bóveda privada.
