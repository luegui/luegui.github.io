-- =====================================================================
-- Cole tudo isto no Supabase: menu "SQL Editor" → "New query" → Run
-- =====================================================================

-- ---------- PRESENTES ----------
create table if not exists public.presentes (
  id         uuid primary key default gen_random_uuid(),
  emoji      text not null default '🎁',
  nome       text not null check (char_length(nome) between 1 and 120),
  descricao  text not null default '' check (char_length(descricao) <= 300),
  valor      numeric(10,2) not null check (valor > 0 and valor < 100000),
  imagem_url text,
  ordem      int  not null default 0,
  ativo      boolean not null default true,
  criado_em  timestamptz not null default now()
);
alter table public.presentes enable row level security;

drop policy if exists "convidados veem presentes ativos" on public.presentes;
create policy "convidados veem presentes ativos" on public.presentes
  for select to anon using (ativo);

drop policy if exists "admin gerencia presentes" on public.presentes;
create policy "admin gerencia presentes" on public.presentes
  for all to authenticated using (true) with check (true);

-- ---------- RECADOS ----------
create table if not exists public.recados (
  id            uuid primary key default gen_random_uuid(),
  presente_id   uuid references public.presentes(id) on delete set null,
  presente_nome text check (char_length(presente_nome) <= 1000),
  valor         numeric(10,2) check (valor >= 0 and valor < 100000),
  nome          text not null check (char_length(nome) between 1 and 80),
  mensagem      text not null default '' check (char_length(mensagem) <= 1000),
  itens         jsonb check (itens is null or (jsonb_typeof(itens) = 'array' and jsonb_array_length(itens) <= 100)),
  lido          boolean not null default false,
  criado_em     timestamptz not null default now()
);
alter table public.recados enable row level security;

-- convidados só podem ENVIAR recados (não leem os dos outros)
drop policy if exists "convidados enviam recados" on public.recados;
create policy "convidados enviam recados" on public.recados
  for insert to anon with check (lido = false);

drop policy if exists "admin gerencia recados" on public.recados;
create policy "admin gerencia recados" on public.recados
  for all to authenticated using (true) with check (true);

-- ---------- IMAGENS (Storage) ----------
insert into storage.buckets (id, name, public)
values ('presentes', 'presentes', true)
on conflict (id) do nothing;

drop policy if exists "admin envia imagens" on storage.objects;
create policy "admin envia imagens" on storage.objects
  for insert to authenticated with check (bucket_id = 'presentes');

drop policy if exists "admin altera imagens" on storage.objects;
create policy "admin altera imagens" on storage.objects
  for update to authenticated using (bucket_id = 'presentes');

drop policy if exists "admin apaga imagens" on storage.objects;
create policy "admin apaga imagens" on storage.objects
  for delete to authenticated using (bucket_id = 'presentes');

-- ---------- PERMISSÕES (projetos novos não liberam por padrão) ----------
grant usage on schema public to anon, authenticated;
grant select on public.presentes to anon;
grant select, insert, update, delete on public.presentes to authenticated;
grant insert on public.recados to anon;
grant select, insert, update, delete on public.recados to authenticated;

-- ---------- PRESENTES INICIAIS (os que já estão no site) ----------
insert into public.presentes (emoji, nome, descricao, valor, ordem)
select * from (values
  ('☕', 'Primeiro café da manhã de casados', 'Com pão de queijo. Ele paga dessa vez.', 80, 1),
  ('🙉', 'Fundo anti-ronco', 'Tampões de ouvido vitalícios para a noiva.', 60, 2),
  ('🪑', 'Montar o primeiro móvel sem brigar', 'Inclui terapia de casal pós-manual de instruções.', 120, 3),
  ('🕺', 'Garantia de que o noivo vai dançar', 'Pelo menos uma música. Prometido em cartório.', 100, 4),
  ('🍽️', 'Seguro contra discussão pela louça', 'Cobertura total. Franquia: lavar as panelas.', 90, 5),
  ('✈️', 'Upgrade pra janelinha no avião', 'Pra lua de mel começar com vista.', 150, 6),
  ('🕯️', 'Jantar à luz de velas na lua de mel', 'Vinho incluso, a conta não.', 250, 7),
  ('🤿', 'Mergulho na lua de mel', 'Ela vai ver peixes. Ele vai fingir que não tem medo.', 400, 8),
  ('🐶', 'Ajuda para adotar nosso futuro pet', 'Nome ainda em votação (aceitamos sugestões).', 300, 9),
  ('📺', 'Um ano de streaming', 'Decidir o que assistir não está incluso.', 240, 10),
  ('🙊', 'Vale-taxa de "eu avisei"', 'Uso único. Escolha bem o momento.', 50, 11),
  ('🧾', 'Pra noiva não ver o boleto do buffet', 'Paz conjugal não tem preço. Mas tem valor.', 500, 12)
) as v(emoji, nome, descricao, valor, ordem)
where not exists (select 1 from public.presentes);
