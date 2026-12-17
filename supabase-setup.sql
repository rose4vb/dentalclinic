-- Appointment requests for Dr. Berenjian's site
-- Run in Supabase: SQL Editor. Then put the project URL and the *anon* key in CFG inside the HTML.
-- Visitors can only INSERT pending requests; only signed-in staff can read or change them.

create table public.appointments (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  service text not null,
  date date not null,
  time text not null,
  full_name text not null check (char_length(full_name) between 3 and 120),
  mobile text not null check (mobile ~ '^09[0-9]{9}$'),
  notes text not null default '' check (char_length(notes) <= 500),
  status text not null default 'pending'
    check (status in ('pending','confirmed','cancelled','done'))
);

alter table public.appointments enable row level security;

create policy "visitors can request" on public.appointments
  for insert to anon with check (status = 'pending');

create policy "staff can read" on public.appointments
  for select to authenticated using (true);

create policy "staff can update status" on public.appointments
  for update to authenticated using (true) with check (true);

-- Staff manage requests (change status) in Supabase Table Editor, or via a small admin page later.
