-- TU MANILLA CHECKTIVA · NUBE NUEVA Y SEPARADA
-- Ejecutar una sola vez en SQL Editor de un proyecto Supabase NUEVO,
-- creado solamente para Tu Manilla Checktiva.
-- No ejecutar en el proyecto de otra aplicación.
--
-- Una sola tabla y una sola fila principal guardan todo el sistema:
-- Administrador, Pendientes, Administrador de lecturas, Lector,
-- Reservar manilla, Mi cuenta, Manillas, QRs, Control de ventas, Registros,
-- Registros de ventas, precios, cuentas de pago y configuración.

create table if not exists public.tu_manilla_checktiva_sync (
  id text primary key,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  device_id text
);

alter table public.tu_manilla_checktiva_sync enable row level security;

grant select, insert, update on public.tu_manilla_checktiva_sync to anon, authenticated;

drop policy if exists "tu_manilla_checktiva_sync_select" on public.tu_manilla_checktiva_sync;
drop policy if exists "tu_manilla_checktiva_sync_insert" on public.tu_manilla_checktiva_sync;
drop policy if exists "tu_manilla_checktiva_sync_update" on public.tu_manilla_checktiva_sync;

create policy "tu_manilla_checktiva_sync_select"
on public.tu_manilla_checktiva_sync
for select
to anon, authenticated
using (true);

create policy "tu_manilla_checktiva_sync_insert"
on public.tu_manilla_checktiva_sync
for insert
to anon, authenticated
with check (true);

create policy "tu_manilla_checktiva_sync_update"
on public.tu_manilla_checktiva_sync
for update
to anon, authenticated
using (true)
with check (true);

create or replace function public.tu_manilla_checktiva_touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists tu_manilla_checktiva_touch_updated_at
on public.tu_manilla_checktiva_sync;

create trigger tu_manilla_checktiva_touch_updated_at
before update on public.tu_manilla_checktiva_sync
for each row
execute function public.tu_manilla_checktiva_touch_updated_at();

insert into public.tu_manilla_checktiva_sync (id, data)
values ('principal-tu-manilla-checktiva', '{}'::jsonb)
on conflict (id) do nothing;

-- Deja la tabla lista para Realtime del proyecto nuevo, sin depender de otra app.
do $$
begin
  alter publication supabase_realtime add table public.tu_manilla_checktiva_sync;
exception
  when duplicate_object then null;
  when undefined_object then null;
end;
$$;
