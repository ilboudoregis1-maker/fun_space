-- À coller dans Supabase > SQL Editor > Run (peut être relancé sans perdre de données)
create table if not exists public.posts (
  id bigint generated always as identity primary key,
  auteur text not null check (char_length(auteur) <= 30),
  texte text not null check (char_length(texte) <= 500),
  likes int not null default 0,
  created_at timestamptz not null default now()
);
create table if not exists public.commentaires (
  id bigint generated always as identity primary key,
  post_id bigint not null references public.posts(id) on delete cascade,
  texte text not null check (char_length(texte) <= 300),
  created_at timestamptz not null default now()
);
alter table public.posts enable row level security;
alter table public.commentaires enable row level security;
grant select, insert on public.posts, public.commentaires to anon, authenticated;

drop policy if exists "lire posts" on public.posts;
create policy "lire posts" on public.posts for select using (true);
drop policy if exists "publier" on public.posts;
create policy "publier" on public.posts for insert with check (likes = 0);
drop policy if exists "lire commentaires" on public.commentaires;
create policy "lire commentaires" on public.commentaires for select using (true);
drop policy if exists "commenter" on public.commentaires;
create policy "commenter" on public.commentaires for insert with check (true);

drop function if exists public.aimer(int);
drop function if exists public.aimer(bigint);
create function public.aimer(pid bigint) returns void
language sql security definer set search_path = public as
$$ update posts set likes = likes + 1 where id = pid $$;
grant execute on function public.aimer(bigint) to anon, authenticated;
notify pgrst, 'reload schema';
