-- Guardian contact fields migration
-- Run this in Supabase SQL Editor to add guardian_email and guardian_phone to students

ALTER TABLE students
  ADD COLUMN IF NOT EXISTS guardian_email text DEFAULT '',
  ADD COLUMN IF NOT EXISTS guardian_phone text DEFAULT '';
