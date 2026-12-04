-- ==============================================================================
-- CORREGIR DUPLICADO: "Konstancja" y "Konstancja Szymańska-Calvimontes"
-- son la misma persona. Se conserva el registro original (2 acompañantes),
-- se le asigna el teléfono +17863522316 y se elimina el duplicado.
-- Ejecutar en Supabase SQL Editor:
-- https://supabase.com/dashboard/project/nwsxbilhvfdezlnucnyg/sql/new
--
-- Es seguro ejecutarlo más de una vez, y funciona aunque el duplicado no exista.
-- Si algo no cuadra, se detiene con un error y no cambia nada.
-- ==============================================================================

do $$
declare
  v_original uuid;
  v_duplicates uuid[];
begin
  -- STRICT: falla si no hay exactamente un registro original
  select id into strict v_original
  from guests
  where name = 'Konstancja Szymańska-Calvimontes';

  select coalesce(array_agg(id), '{}') into v_duplicates
  from guests
  where id <> v_original
    and (name = 'Konstancja' or normalize_phone(phone) = '17863522316');

  if cardinality(v_duplicates) > 1 then
    raise exception 'Hay más de un posible duplicado: revisar a mano';
  end if;

  if cardinality(v_duplicates) = 1 then
    if exists (select 1 from rsvps where guest_id = v_original)
       and exists (select 1 from rsvps where guest_id = v_duplicates[1]) then
      raise exception 'Ambos registros tienen confirmación: decidir cuál se conserva';
    end if;

    -- Conservar la confirmación, el correo y las notas del duplicado, si los hay
    update rsvps set guest_id = v_original where guest_id = v_duplicates[1];

    update guests as o
    set email = coalesce(o.email, d.email),
        notes = coalesce(o.notes, d.notes)
    from guests as d
    where o.id = v_original and d.id = v_duplicates[1];

    delete from guests where id = v_duplicates[1];
  end if;

  update guests set phone = '+17863522316' where id = v_original;
end $$;

-- Verificación: debe devolver una sola fila, con el nombre completo,
-- phone = +17863522316 y max_companions = 2
select
  g.name,
  g.phone,
  g.max_companions,
  r.attending,
  r.companions,
  'https://invitacion-manuela-maciej.vercel.app/?g=' || g.token as enlace_personal
from guests g
left join rsvps r on r.guest_id = g.id
where g.name ilike 'Konstancja%';
