-- ============================================================
--  ATIBYAN TECH ACADEMY — SUPABASE DATABASE SCHEMA
--  Run this entire file in Supabase SQL Editor (supabase.com)
-- ============================================================

-- ── 1. PROFILES (extends Supabase auth.users) ────────────────
create table public.profiles (
  id          uuid primary key references auth.users(id) on delete cascade,
  name        text not null,
  phone       text,
  role        text not null check (role in ('admin','instructor','student')),
  program_id  int,
  batch       text,
  guardian    text,
  created_at  timestamptz default now()
);

-- ── 2. PROGRAMS ──────────────────────────────────────────────
create table public.programs (
  id          serial primary key,
  name        text not null,
  code        text not null,
  duration    text,
  instructor  text,
  schedule    text,
  cohort      text,
  status      text default 'active',
  capacity    int default 20,
  color       text default 'blue',
  created_at  timestamptz default now()
);

-- ── 3. STUDENTS ───────────────────────────────────────────────
create table public.students (
  id          serial primary key,
  user_id     uuid references public.profiles(id) on delete set null,
  name        text not null,
  email       text,
  phone       text,
  program_id  int references public.programs(id),
  batch       text,
  status      text default 'active' check (status in ('active','suspended','graduated')),
  total_fee   numeric(12,2) default 0,
  paid        numeric(12,2) default 0,
  guardian    text,
  created_at  timestamptz default now()
);

-- ── 4. PAYMENTS ───────────────────────────────────────────────
create table public.payments (
  id          serial primary key,
  student_id  int references public.students(id) on delete cascade,
  amount      numeric(12,2) not null,
  date        date default current_date,
  method      text default 'Bank Transfer',
  note        text,
  recorded_by uuid references public.profiles(id),
  created_at  timestamptz default now()
);

-- ── 5. ATTENDANCE ─────────────────────────────────────────────
create table public.attendance (
  id          serial primary key,
  student_id  int references public.students(id) on delete cascade,
  date        date default current_date,
  status      text not null check (status in ('P','A','L')),
  marked_by   uuid references public.profiles(id),
  created_at  timestamptz default now(),
  unique (student_id, date)
);

-- ── 6. GRADES ─────────────────────────────────────────────────
create table public.grades (
  id            serial primary key,
  student_id    int references public.students(id) on delete cascade,
  assignments   int default 0,
  project       int default 0,
  presentation  int default 0,
  assessment    int default 0,
  recorded_by   uuid references public.profiles(id),
  updated_at    timestamptz default now(),
  unique (student_id)
);

-- ── 7. EXPENSES ───────────────────────────────────────────────
create table public.expenses (
  id          serial primary key,
  title       text not null,
  category    text not null,
  amount      numeric(12,2) not null,
  date        date default current_date,
  paid_by     text,
  note        text,
  recurring   boolean default false,
  recorded_by uuid references public.profiles(id),
  created_at  timestamptz default now()
);

-- ============================================================
--  ROW LEVEL SECURITY (RLS)
-- ============================================================

alter table public.profiles   enable row level security;
alter table public.programs   enable row level security;
alter table public.students   enable row level security;
alter table public.payments   enable row level security;
alter table public.attendance enable row level security;
alter table public.grades     enable row level security;
alter table public.expenses   enable row level security;

-- Helper: get current user role
create or replace function public.get_my_role()
returns text language sql stable security definer as $$
  select role from public.profiles where id = auth.uid();
$$;

-- PROFILES: everyone can read their own; admin reads all
create policy "profiles_select" on public.profiles for select
  using (id = auth.uid() or public.get_my_role() = 'admin');
create policy "profiles_insert" on public.profiles for insert
  with check (id = auth.uid());
create policy "profiles_update" on public.profiles for update
  using (id = auth.uid() or public.get_my_role() = 'admin');

-- PROGRAMS: everyone can read; only admin writes
create policy "programs_select" on public.programs for select using (true);
create policy "programs_write"  on public.programs for all
  using (public.get_my_role() = 'admin');

-- STUDENTS: admin sees all; instructor sees own program; student sees self
create policy "students_select" on public.students for select
  using (
    public.get_my_role() = 'admin'
    or (public.get_my_role() = 'instructor' and program_id = (select program_id from public.profiles where id = auth.uid()))
    or user_id = auth.uid()
  );
create policy "students_write" on public.students for all
  using (public.get_my_role() = 'admin');

-- PAYMENTS: admin sees all; student sees own
create policy "payments_select" on public.payments for select
  using (
    public.get_my_role() = 'admin'
    or student_id in (select id from public.students where user_id = auth.uid())
  );
create policy "payments_write" on public.payments for all
  using (public.get_my_role() = 'admin');

-- ATTENDANCE: admin sees all; instructor sees own program; student sees own
create policy "attendance_select" on public.attendance for select
  using (
    public.get_my_role() = 'admin'
    or (public.get_my_role() = 'instructor')
    or student_id in (select id from public.students where user_id = auth.uid())
  );
create policy "attendance_write" on public.attendance for all
  using (public.get_my_role() in ('admin','instructor'));

-- GRADES: admin sees all; instructor sees own program; student sees own
create policy "grades_select" on public.grades for select
  using (
    public.get_my_role() = 'admin'
    or (public.get_my_role() = 'instructor')
    or student_id in (select id from public.students where user_id = auth.uid())
  );
create policy "grades_write" on public.grades for all
  using (public.get_my_role() in ('admin','instructor'));

-- EXPENSES: admin only
create policy "expenses_select" on public.expenses for select
  using (public.get_my_role() = 'admin');
create policy "expenses_write" on public.expenses for all
  using (public.get_my_role() = 'admin');

-- ============================================================
--  SEED DATA — Programs
-- ============================================================

insert into public.programs (name, code, duration, instructor, schedule, cohort, status, capacity, color) values
  ('Full-Stack Web Development', 'FSWD',  '6 months',  'Ibrahim Musa',  'Mon-Fri 9am-1pm',       'Batch 3', 'active', 20, 'blue'),
  ('Data Analysis',              'DA',    '4 months',  'Amina Yusuf',   'Mon-Wed-Fri 2pm-5pm',   'Batch 2', 'active', 20, 'green'),
  ('Cybersecurity',              'CYBER', '5 months',  'Umar Aliyu',    'Tue-Thu 9am-1pm',       'Batch 1', 'active', 20, 'red'),
  ('UI/UX Design',               'UIUX',  '4 months',  'Fatima Sani',   'Mon-Wed 2pm-5pm',       'Batch 2', 'active', 20, 'pink'),
  ('Techmaster (Tech + Arabic)', 'TM',    '12 months', 'Sheikh Hassan', 'Daily 8am-4pm',         'Batch 1', 'active', 20, 'purple');

-- ============================================================
--  FUNCTION: auto-create profile on signup
-- ============================================================

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer as $$
begin
  insert into public.profiles (id, name, phone, role, program_id, batch, guardian)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'name', new.email),
    new.raw_user_meta_data->>'phone',
    coalesce(new.raw_user_meta_data->>'role', 'student'),
    (new.raw_user_meta_data->>'program_id')::int,
    new.raw_user_meta_data->>'batch',
    new.raw_user_meta_data->>'guardian'
  );
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
