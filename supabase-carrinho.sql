-- Rode isto no SQL Editor do Supabase (New query → colar → Run)
-- Prepara a tabela de recados para o carrinho (vários presentes num pedido)

alter table public.recados add column if not exists itens jsonb;

-- resumo dos itens pode ser maior que 120 caracteres
alter table public.recados drop constraint if exists recados_presente_nome_check;
alter table public.recados add constraint recados_presente_nome_check check (char_length(presente_nome) <= 1000);

-- recado passa a ser opcional
alter table public.recados drop constraint if exists recados_mensagem_check;
alter table public.recados add constraint recados_mensagem_check check (char_length(mensagem) <= 1000);

-- itens: no máximo 100 linhas
alter table public.recados drop constraint if exists recados_itens_check;
alter table public.recados add constraint recados_itens_check
  check (itens is null or (jsonb_typeof(itens) = 'array' and jsonb_array_length(itens) <= 100));
