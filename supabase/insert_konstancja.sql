-- ==============================================================================
-- INSERTAR INVITADO: Konstancja
-- Ejecutar en Supabase SQL Editor:
-- https://supabase.com/dashboard/project/nwsxbilhvfdezlnucnyg/sql/new
-- ==============================================================================

insert into guests (name, phone, max_companions, token)
select 'Konstancja', '+17863522316', 0, '1631451c054c'
where not exists (
  select 1 from guests where name = 'Konstancja' or phone = '+17863522316'
);

-- Consulta para verificar y ver el enlace personal de Konstancja:
select 
  id, 
  name, 
  phone, 
  max_companions, 
  token,
  'https://invitacion-manuela-maciej.vercel.app/?g=' || token as enlace_personal
from guests 
where name = 'Konstancja';

