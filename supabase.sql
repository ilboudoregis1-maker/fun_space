-- FUN-SPACE : comptes + photos. Supabase > SQL Editor > Run (les données sont conservées)
create table if not exists public.posts (
  id bigint generated always as identity primary key,
  auteur text not null,
  texte text not null,
  likes int not null default 0,
  created_at timestamptz not null default now()
);
create table if not exists public.commentaires (
  id bigint generated always as identity primary key,
  post_id bigint not null references public.posts(id) on delete cascade,
  texte text not null,
  created_at timestamptz not null default now()
);
alter table public.posts enable row level security;
alter table public.commentaires enable row level security;

-- remplace toutes les anciennes règles de ces deux tables
do $$ declare r record; begin
  for r in select policyname, tablename from pg_policies
    where schemaname = 'public' and tablename in ('posts','commentaires') loop
    execute format('drop policy %I on public.%I', r.policyname, r.tablename);
  end loop;
end $$;
grant select on public.posts, public.commentaires to anon, authenticated;
grant insert on public.posts, public.commentaires to authenticated;
create policy "lire posts" on public.posts for select using (true);
create policy "publier" on public.posts for insert to authenticated
  with check (likes = 0 and lower(auteur) = split_part(auth.jwt()->>'email', '@', 1));
create policy "lire commentaires" on public.commentaires for select using (true);
create policy "commenter" on public.commentaires for insert to authenticated with check (true);

drop function if exists public.aimer(int);
drop function if exists public.aimer(bigint);
create function public.aimer(pid bigint) returns void
language sql security definer set search_path = public as
$$ update posts set likes = likes + 1 where id = pid $$;
revoke execute on function public.aimer(bigint) from public, anon;
grant execute on function public.aimer(bigint) to authenticated;

-- photos de profil : visibles par tous, chacun ne modifie que la sienne
insert into storage.buckets (id, name, public) values ('avatars', 'avatars', true)
  on conflict (id) do update set public = true;
drop policy if exists "avatar lire" on storage.objects;
create policy "avatar lire" on storage.objects for select to authenticated
  using (bucket_id = 'avatars');
drop policy if exists "avatar ajouter" on storage.objects;
create policy "avatar ajouter" on storage.objects for insert to authenticated
  with check (bucket_id = 'avatars' and name = split_part(auth.jwt()->>'email', '@', 1) || '.jpg');
drop policy if exists "avatar changer" on storage.objects;
create policy "avatar changer" on storage.objects for update to authenticated
  using (bucket_id = 'avatars' and name = split_part(auth.jwt()->>'email', '@', 1) || '.jpg');
notify pgrst, 'reload schema';
