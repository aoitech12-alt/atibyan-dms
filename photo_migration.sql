-- Photo URL, Address, and Weekly Progress migration
-- Run this in Supabase SQL Editor

-- Students table updates
ALTER TABLE students
  ADD COLUMN IF NOT EXISTS photo_url text DEFAULT NULL;

ALTER TABLE students
  ADD COLUMN IF NOT EXISTS address text DEFAULT NULL;

-- Profiles table updates
ALTER TABLE profiles
  ADD COLUMN IF NOT EXISTS photo_url text DEFAULT NULL;

-- Weekly Tech: new score columns (Assignment 1, Assignment 2, Weekly Challenge)
ALTER TABLE weekly_tech
  ADD COLUMN IF NOT EXISTS assignment1 int DEFAULT 0;

ALTER TABLE weekly_tech
  ADD COLUMN IF NOT EXISTS assignment2 int DEFAULT 0;

ALTER TABLE weekly_tech
  ADD COLUMN IF NOT EXISTS weekly_challenge int DEFAULT 0;

-- Weekly Arabic: new score column (Weekly Test)
ALTER TABLE weekly_arabic
  ADD COLUMN IF NOT EXISTS weekly_test int DEFAULT 0;

-- App Settings table (stores notification config so all visitors can access it)
CREATE TABLE IF NOT EXISTS app_settings (
  key text PRIMARY KEY,
  value text NOT NULL
);

ALTER TABLE app_settings ENABLE ROW LEVEL SECURITY;

-- Anyone can read settings (needed for registration page email verification)
CREATE POLICY "Public read settings" ON app_settings
  FOR SELECT USING (true);

-- Authenticated users with admin role can write settings
CREATE POLICY "Admin write settings" ON app_settings
  FOR ALL USING (
    auth.uid() IN (SELECT id FROM profiles WHERE role = 'admin')
  );

-- Instructor assignment system
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS specialty text DEFAULT NULL;
ALTER TABLE students ADD COLUMN IF NOT EXISTS instructor_id uuid REFERENCES profiles(id) ON DELETE SET NULL;
-- Index for faster instructor_id lookups
CREATE INDEX IF NOT EXISTS idx_students_instructor_id ON students(instructor_id);

-- Multiple program support for instructors
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS program_ids int[] DEFAULT NULL;

-- Multiple program support for students
ALTER TABLE students ADD COLUMN IF NOT EXISTS program_ids int[] DEFAULT NULL;

-- Multi-class enrollment table (student can enroll in multiple programs)
CREATE TABLE IF NOT EXISTS student_enrollments (
  id serial PRIMARY KEY,
  student_id int REFERENCES students(id) ON DELETE CASCADE,
  program_id int REFERENCES programs(id),
  instructor_id uuid REFERENCES profiles(id) ON DELETE SET NULL,
  status text DEFAULT 'active',
  created_at timestamptz DEFAULT now(),
  UNIQUE(student_id, program_id)
);
ALTER TABLE student_enrollments ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Auth read enrollments" ON student_enrollments FOR SELECT USING (auth.role()='authenticated');
CREATE POLICY "Admin instructor manage enrollments" ON student_enrollments FOR ALL USING (auth.uid() IN (SELECT id FROM profiles WHERE role IN ('admin','instructor')));

-- Sub-program hierarchy (e.g. Full-Stack → Frontend, Backend)
ALTER TABLE programs ADD COLUMN IF NOT EXISTS parent_id int REFERENCES programs(id) ON DELETE CASCADE;
