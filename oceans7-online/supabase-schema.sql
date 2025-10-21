-- Profile mit Bezug zu auth.users
create table if not exists public.profiles (
  id uuid primary key references auth.users on delete cascade,
  full_name text,
  role text check (role in ('admin','manager','staff')) default 'staff'
);

create table if not exists public.tasks (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  area text not null,
  frequency text not null,
  due_date date not null,
  assignee uuid references auth.users,
  status text check (status in ('offen','erledigt','überfällig')) default 'offen',
  notes text,
  attachments jsonb default '[]'::jsonb,
  completed_at timestamp with time zone,
  completed_by uuid references auth.users,
  gf_signed_off boolean default false,
  gf_signed_at timestamp with time zone
);

create table if not exists public.breaklog (
  id uuid primary key default gen_random_uuid(),
  created_at timestamp with time zone default now(),
  area text,
  item text,
  cause text,
  actions text,
  waste_container text,
  supervisor text,
  released boolean default false
);

alter table public.profiles enable row level security;
alter table public.tasks enable row level security;
alter table public.breaklog enable row level security;

create policy "profiles_self_or_admin" on public.profiles
for select using (auth.uid() = id or exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'));

create policy "tasks_read_mine_or_admin" on public.tasks
for select using (assignee = auth.uid() or exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'));

create policy "tasks_update_mine_or_admin" on public.tasks
for update using (assignee = auth.uid() or exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'));

create policy "tasks_insert_admin_manager" on public.tasks
for insert with check (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role in ('admin','manager')));

create policy "breaklog_all_auth" on public.breaklog
for all using (auth.role() = 'authenticated') with check (auth.role() = 'authenticated');
