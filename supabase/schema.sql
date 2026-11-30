-- 1. Tabla de especies (Catálogo público)
create table public.especies (
  id serial primary key,
  nombre_comun text not null,
  nombre_cientifico text not null unique,
  grupo text not null check (grupo in ('ave','mamifero','reptil','anfibio','pez')),
  descripcion text not null,
  habitat text not null,
  datos_curiosos text,
  imagen_url text,
  fuente text not null
);

alter table public.especies enable row level security;

create policy "lectura pública" 
on public.especies for select 
using (true);

-- 2. Tabla de descubrimientos (Datos privados del usuario)
create table public.descubrimientos (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  especie_id int not null references public.especies(id),
  foto_path text,
  confianza numeric,
  created_at timestamptz not null default now(),
  unique (user_id, especie_id)
);

alter table public.descubrimientos enable row level security;

create policy "ver lo mío" 
on public.descubrimientos for select 
using (auth.uid() = user_id);

create policy "guardar lo mío" 
on public.descubrimientos for insert 
with check (auth.uid() = user_id);

create policy "borrar lo mío" 
on public.descubrimientos for delete 
using (auth.uid() = user_id);

-- 3. Políticas para el Bucket privado "fotos"
create policy "subir mis fotos" 
on storage.objects for insert to authenticated
with check (bucket_id = 'fotos' and (storage.foldername(name))[1] = auth.uid()::text);

create policy "ver mis fotos" 
on storage.objects for select to authenticated
using (bucket_id = 'fotos' and (storage.foldername(name))[1] = auth.uid()::text);