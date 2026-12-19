-- Run this once in Supabase > SQL Editor

-- Only ULAB emails can sign up
create or replace function public.only_ulab() returns trigger language plpgsql security definer as $$
begin
  if lower(new.email) not like '%@ulab.edu.bd' then
    raise exception 'Only @ulab.edu.bd emails allowed';
  end if;
  return new;
end $$;
drop trigger if exists only_ulab_trg on auth.users;
create trigger only_ulab_trg before insert on auth.users for each row execute function public.only_ulab();

create table public.messages (
  id uuid primary key default gen_random_uuid(),
  nick text not null check (char_length(nick) between 1 and 30),
  body text not null check (char_length(body) between 1 and 500),
  created_at timestamptz not null default now()
);
-- Private: who wrote what (for moderators only, nobody can read it from the website)
create table public.message_authors (
  message_id uuid primary key references public.messages(id) on delete cascade,
  user_id uuid not null
);
create table public.reports (
  id bigserial primary key,
  message_id uuid not null,
  reporter uuid default auth.uid(),
  created_at timestamptz default now()
);

create or replace function public.log_author() returns trigger language plpgsql security definer as $$
begin
  insert into public.message_authors(message_id,user_id) values (new.id, auth.uid());
  return new;
end $$;
create trigger log_author_trg after insert on public.messages for each row execute function public.log_author();

alter table public.messages enable row level security;
alter table public.message_authors enable row level security;
alter table public.reports enable row level security;

create policy "read messages" on public.messages for select to authenticated using (true);
create policy "send messages" on public.messages for insert to authenticated with check (true);
create policy "send reports" on public.reports for insert to authenticated with check (true);
-- no policies on message_authors or reports select = hidden from everyone except you in the dashboard

alter publication supabase_realtime add table public.messages;
