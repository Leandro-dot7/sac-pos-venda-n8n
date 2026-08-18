-- Tabelas de negócio: usuários e pedidos
-- Executar no SQL Editor do Supabase, nesta ordem (antes do 02 e 03)

create table public.usuarios (
  id bigint generated always as identity primary key,
  nome text not null,
  email text not null unique,
  telefone text
);

create table public.pedidos (
  id bigint generated always as identity primary key,
  numero_pedido text not null,
  usuario_id bigint references public.usuarios(id),
  data_compra timestamptz,
  status text,
  previsao_entrega timestamptz
);

-- RLS ativo, sem policy de leitura pública.
-- O único acesso permitido é através da função validar_pedido (ver 02_functions.sql),
-- que exige e-mail + número do pedido corretos ao mesmo tempo.
alter table public.usuarios enable row level security;
alter table public.pedidos enable row level security;
