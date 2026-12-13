-- Rode isto no SQL Editor do Supabase (New query → colar → Run)
grant usage on schema public to anon, authenticated;
grant select on public.presentes to anon;
grant select, insert, update, delete on public.presentes to authenticated;
grant insert on public.recados to anon;
grant select, insert, update, delete on public.recados to authenticated;
