# SAC Pós-Venda — Automação de Atendimento via WhatsApp

Atendimento de pós-venda automatizado via WhatsApp, construído com **n8n**, **Evolution API** e **Supabase**. O bot valida a identidade do cliente por e-mail + código de verificação antes de liberar qualquer dado, consulta pedidos em tempo real no banco, e transfere para atendimento humano quando necessário.

---

## Arquitetura

```
Webhook (Evolution API) 
   → Postgres: busca sessão da conversa (por telefone)
   → Decide: cliente novo ou já em atendimento?
        ├── Novo → cria sessão, pede e-mail
        └── Existente → roteia pela etapa atual:
              ├── validação de e-mail
              ├── validação de código
              ├── menu de opções
              ├── consulta de previsão de entrega (Supabase)
              └── transbordo para atendente humano
```

Cada etapa é um **sub-workflow independente** no n8n, chamado pelo workflow principal — abordagem escolhida para manter cada peça pequena, legível e testável isoladamente, em vez de um único workflow monolítico.

---

## Stack técnica

| Camada | Ferramenta | Papel |
|---|---|---|
| Orquestração | [n8n](https://n8n.io) (self-hosted) | Lógica de negócio, roteamento por estado de conversa |
| Canal WhatsApp | [Evolution API](https://doc.evolution-api.com) | Ponte entre WhatsApp e o webhook do n8n |
| Banco de dados | [Supabase](https://supabase.com) (Postgres) | Dados de usuários/pedidos, controle de sessão, RLS |
| E-mail | [Resend](https://resend.com) | Envio do código de verificação |
| Infraestrutura | Docker Compose | n8n + Evolution API + Redis rodando em containers |

---

## Funcionalidades

- ✅ Validação de identidade em dois fatores (e-mail cadastrado + código enviado por e-mail)
- ✅ Consulta de previsão de entrega — integração real com Supabase, protegida por Row Level Security e função `SECURITY DEFINER`
- ✅ Transbordo para atendimento humano
- ✅ Máquina de estados de conversa persistida em banco (sem depender de memória do próprio n8n)

---

## Como rodar localmente

### Pré-requisitos
- Docker e Docker Compose
- Conta no [Supabase](https://supabase.com) (free tier funciona)
- Conta no [Resend](https://resend.com) (free tier funciona)

### Passos

```bash
git clone https://github.com/Leandro-dot7/sac-pos-venda-n8n.git
cd sac-pos-venda-n8n

cp .env.example .env
# preenche o .env com suas credenciais reais (Supabase, Evolution API key, Resend)

docker compose up -d
```

Acesse o n8n em **http://localhost:5678**, crie seu usuário admin, e importe os workflows da pasta `workflows/` (menu **⋯ → Import from File**, um por vez, começando pelo `principal.json`).

### Banco de dados

Roda os scripts da pasta `sql/`, na ordem, dentro do **SQL Editor** do Supabase:
1. `01_tabelas.sql` — cria `usuarios` e `pedidos`
2. `02_functions.sql` — cria a função `validar_pedido` (com RLS e `SECURITY DEFINER`)
3. `03_sessoes_conversa.sql` — cria a tabela de controle de sessão da conversa

---

## Sobre a conexão com o WhatsApp

Durante o desenvolvimento, a conexão via Evolution API (protocolo não-oficial/Baileys) foi bloqueada pelo próprio WhatsApp após múltiplas tentativas de pareamento — um comportamento anti-abuso conhecido desse tipo de biblioteca, não uma falha de configuração. Toda a lógica de negócio foi validada de ponta a ponta simulando o payload exato que a Evolution API envia em produção.


## Autor

**Leandro Romano** — DevOps/SRE
[LinkedIn](https://linkedin.com/in/leandromrf) · [GitHub](https://github.com/Leandro-dot7)
