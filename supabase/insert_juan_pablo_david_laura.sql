-- ==============================================================================
-- INSERTAR INVITADOS: Juan Pablo Esguerra, David Ocampo y Laura Bernal
-- Ejecutar en Supabase SQL Editor:
-- https://supabase.com/dashboard/project/nwsxbilhvfdezlnucnyg/sql/new
--
-- Es seguro ejecutarlo más de una vez: si el nombre o el teléfono ya existe
-- (con o sin +57 / espacios), ese invitado no se vuelve a insertar.
-- max_companions = 0: sin acompañantes. Cambiar el número si llevan.
-- ==============================================================================

insert into guests (name, phone, max_companions, token)
select v.name, v.phone, v.max_companions, encode(gen_random_bytes(6), 'hex')
from (values
  ('Juan Pablo Esguerra', '314 6340574', 0),
  ('David Ocampo',        '312 2053277', 0),
  ('Laura Bernal',        '312 7671838', 0)
) as v(name, phone, max_companions)
where not exists (
  select 1 from guests g
  where lower(trim(g.name)) = lower(v.name)
     or normalize_phone(g.phone) in (normalize_phone(v.phone), '57' || normalize_phone(v.phone))
);

-- Verificación: debe devolver tres filas, una por invitado, con su enlace personal
select
  name,
  phone,
  max_companions,
  'https://invitacion-manuela-maciej.vercel.app/?g=' || token as enlace_personal
from guests
where right(normalize_phone(phone), 10) in ('3146340574', '3122053277', '3127671838')
   or name in ('Juan Pablo Esguerra', 'David Ocampo', 'Laura Bernal')
order by name;
