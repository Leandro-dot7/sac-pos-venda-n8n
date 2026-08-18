-- Tabela de controle de sessão da conversa.
-- Substitui, no n8n, o que plataformas no-code (como o Hyperflow) oferecem
-- automaticamente através de uma variável de sessão (ex: "flow.*").
--
-- Cada execução de workflow no n8n é isolada — não existe memória nativa entre
-- uma mensagem do WhatsApp e a próxima. Esta tabela é a "memória" manual da conversa.

create table public.sessoes_conversa (
  telefone text primary key,       -- identifica o cliente pelo número do WhatsApp
  etapa_atual text not null default 'inicio',  -- em que ponto da conversa o cliente está
  dados jsonb not null default '{}',           -- dados temporários (e-mail, código, etc.)
  atualizado_em timestamptz not null default now()
);

alter table public.sessoes_conversa enable row level security;

-- Sem policy pública de leitura/escrita: o acesso a esta tabela é feito
-- diretamente pelo n8n via conexão Postgres autenticada (usuário "dono" do schema),
-- não pela anon key exposta ao bot/cliente final.
