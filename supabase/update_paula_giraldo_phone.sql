-- ==============================================================================
-- ACTUALIZAR TELÉFONO: Paula Giraldo
-- Anterior: +573172202704  ->  Nuevo: +573162202704
-- Ejecutar en Supabase SQL Editor:
-- https://supabase.com/dashboard/project/nwsxbilhvfdezlnucnyg/sql/new
--
-- Rollback: ejecutar este mismo script intercambiando los dos números.
-- ==============================================================================

begin;

update guests
set phone = '+573162202704'
where name = 'Paula Giraldo' and phone = '+573172202704';

-- Si ya confirmó asistencia con el número anterior, se corrige también ahí
update rsvps
set phone = '+573162202704', updated_at = now()
where guest_id in (select id from guests where name = 'Paula Giraldo')
  and normalize_phone(phone) in ('573172202704', '3172202704');

commit;

-- Verificación: debe devolver una sola fila con guest_phone = +573162202704
select g.name, g.phone as guest_phone, r.phone as rsvp_phone
from guests g
left join rsvps r on r.guest_id = g.id
where g.name = 'Paula Giraldo';
