-- ============================================================
--  WEEKLY ACADEMIC RECORDS — Run in Supabase SQL Editor
-- ============================================================

-- Weekly Tech Records (assignments + tests per week)
create table if not exists public.weekly_tech (
  id          serial primary key,
  student_id  int references public.students(id) on delete cascade,
  week_label  text not null,           -- e.g. "Week 1", "Week 2"
  week_start  date not null,           -- Monday of that week
  assignment  int default 0 check (assignment between 0 and 100),
  test        int default 0 check (test between 0 and 100),
  note        text,
  recorded_by uuid references public.profiles(id),
  created_at  timestamptz default now(),
  unique (student_id, week_start)
);

-- Weekly Arabic Records (separate table for Arabic/Islamic studies)
create table if not exists public.weekly_arabic (
  id          serial primary key,
  student_id  int references public.students(id) on delete cascade,
  week_label  text not null,
  week_start  date not null,
  assignment  int default 0 check (assignment between 0 and 100),
  test        int default 0 check (test between 0 and 100),
  note        text,
  recorded_by uuid references public.profiles(id),
  created_at  timestamptz default now(),
  unique (student_id, week_start)
);

-- RLS
alter table public.weekly_tech   enable row level security;
alter table public.weekly_arabic enable row level security;

-- Tech records policies
create policy "wtech_select" on public.weekly_tech for select using (
  public.get_my_role() = 'admin'
  or public.get_my_role() = 'instructor'
  or student_id in (select id from public.students where user_id = auth.uid())
);
create policy "wtech_insert" on public.weekly_tech for insert with check (
  public.get_my_role() in ('admin','instructor')
);
create policy "wtech_update" on public.weekly_tech for update using (
  public.get_my_role() in ('admin','instructor')
);
create policy "wtech_delete" on public.weekly_tech for delete using (
  public.get_my_role() = 'admin'
);

-- Arabic records policies
create policy "warabic_select" on public.weekly_arabic for select using (
  public.get_my_role() = 'admin'
  or public.get_my_role() = 'instructor'
  or student_id in (select id from public.students where user_id = auth.uid())
);
create policy "warabic_insert" on public.weekly_arabic for insert with check (
  public.get_my_role() in ('admin','instructor')
);
create policy "warabic_update" on public.weekly_arabic for update using (
  public.get_my_role() in ('admin','instructor')
);
create policy "warabic_delete" on public.weekly_arabic for delete using (
  public.get_my_role() = 'admin'
);

-- Verify
select 'weekly_tech' as tbl, count(*) from public.weekly_tech
union all
select 'weekly_arabic', count(*) from public.weekly_arabic;
