-- Função segura de consulta de pedido.
-- Executar depois do 01_tabelas.sql.
--
-- Por que SECURITY DEFINER: a função roda com o privilégio de quem a criou (dono do schema),
-- não do usuário que chama (a anon key exposta no bot) — isso permite que a anon key
-- consulte dados MESMO com RLS bloqueando leitura direta nas tabelas.
--
-- Por que exigir p_numero_pedido E p_email juntos: evita que alguém enumere pedidos
-- de outros clientes só testando números sequenciais. Sem o e-mail certo, nada retorna.

create or replace function public.validar_pedido(p_numero_pedido text, p_email text)
returns table (nome text, status text, previsao_entrega timestamptz)
language sql
security definer
set search_path = public
as $$
  select u.nome, p.status, p.previsao_entrega
  from public.pedidos p
  join public.usuarios u on u.id = p.usuario_id
  where p.numero_pedido = p_numero_pedido
    and u.email = p_email;
$$;

-- Concede execução apenas da FUNÇÃO para o público (anon).
-- As tabelas em si continuam totalmente bloqueadas por RLS.
grant execute on function public.validar_pedido(text, text) to anon;
