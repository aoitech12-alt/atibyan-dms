-- ============================================================
--  DEFINITIVE FIX — Paste this in Supabase SQL Editor
--  This fixes everything in one shot
-- ============================================================

-- STEP 1: Disable RLS on profiles (breaks the chicken-egg loop)
alter table public.profiles disable row level security;
alter table public.students disable row level security;

-- STEP 2: Fix get_my_role function
create or replace function public.get_my_role()
returns text language sql stable security definer set search_path = public as $$
  select role from public.profiles where id = auth.uid() limit 1;
$$;

-- STEP 3: Drop and recreate trigger cleanly
drop trigger if exists on_auth_user_created on auth.users;
drop function if exists public.handle_new_user() cascade;

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  v_name text;
  v_role text;
  v_prog int;
begin
  v_name := coalesce(nullif(trim(new.raw_user_meta_data->>'name'),''), split_part(new.email,'@',1));
  v_role := coalesce(nullif(trim(new.raw_user_meta_data->>'role'),''), 'student');
  v_prog := nullif(nullif(trim(new.raw_user_meta_data->>'program_id'),''),'null')::int;

  insert into public.profiles(id, name, phone, role, program_id, batch, guardian)
  values(
    new.id, v_name,
    nullif(trim(new.raw_user_meta_data->>'phone'),''),
    v_role, v_prog,
    nullif(trim(new.raw_user_meta_data->>'batch'),''),
    nullif(trim(new.raw_user_meta_data->>'guardian'),'')
  ) on conflict(id) do nothing;

  if v_role = 'student' then
    insert into public.students(user_id, name, email, phone, program_id, batch, guardian, status, total_fee, paid)
    values(
      new.id, v_name, new.email,
      nullif(trim(new.raw_user_meta_data->>'phone'),''),
      v_prog,
      nullif(trim(new.raw_user_meta_data->>'batch'),''),
      nullif(trim(new.raw_user_meta_data->>'guardian'),''),
      'active', 0, 0
    ) on conflict do nothing;
  end if;

  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- STEP 4: Backfill profiles for ALL existing auth users
insert into public.profiles(id, name, phone, role, program_id, batch, guardian)
select
  u.id,
  coalesce(nullif(trim(u.raw_user_meta_data->>'name'),''), split_part(u.email,'@',1)),
  nullif(trim(u.raw_user_meta_data->>'phone'),''),
  coalesce(nullif(trim(u.raw_user_meta_data->>'role'),''), 'student'),
  nullif(nullif(trim(u.raw_user_meta_data->>'program_id'),''),'null')::int,
  nullif(trim(u.raw_user_meta_data->>'batch'),''),
  nullif(trim(u.raw_user_meta_data->>'guardian'),'')
from auth.users u
where not exists(select 1 from public.profiles p where p.id = u.id);

-- STEP 5: Backfill students table for all student-role users
insert into public.students(user_id, name, email, phone, program_id, batch, guardian, status, total_fee, paid)
select
  u.id,
  coalesce(nullif(trim(u.raw_user_meta_data->>'name'),''), split_part(u.email,'@',1)),
  u.email,
  nullif(trim(u.raw_user_meta_data->>'phone'),''),
  nullif(nullif(trim(u.raw_user_meta_data->>'program_id'),''),'null')::int,
  nullif(trim(u.raw_user_meta_data->>'batch'),''),
  nullif(trim(u.raw_user_meta_data->>'guardian'),''),
  'active', 0, 0
from auth.users u
where
  coalesce(nullif(trim(u.raw_user_meta_data->>'role'),''), 'student') = 'student'
  and not exists(select 1 from public.students s where s.user_id = u.id);

-- STEP 6: Re-enable RLS on students only (keep profiles open)
alter table public.students enable row level security;

-- STEP 7: Final verification — you should see all your users here
select p.name, p.role, p.created_at, u.email
from public.profiles p
join auth.users u on u.id = p.id
order by p.created_at;
