create table if not exists fs_sanctions (
  from_id uuid not null default auth.uid(),
  target_id uuid not null,
  created_at timestamptz default now(),
  primary key (from_id, target_id)
);
alter table fs_sanctions enable row level security;
drop policy if exists sanction_select on fs_sanctions;
drop policy if exists sanction_insert on fs_sanctions;
drop policy if exists sanction_delete on fs_sanctions;
drop policy if exists sanction_bloque_messages on fs_messages;
create policy sanction_select on fs_sanctions for select using (auth.uid() = from_id or auth.uid() = target_id);
create policy sanction_insert on fs_sanctions for insert with check (auth.uid() = from_id);
create policy sanction_delete on fs_sanctions for delete using (auth.uid() = from_id);
create policy sanction_bloque_messages on fs_messages as restrictive for insert with check (not exists (select 1 from fs_sanctions s where s.from_id::text = fs_messages.receiver_id::text and s.target_id::text = auth.uid()::text));
