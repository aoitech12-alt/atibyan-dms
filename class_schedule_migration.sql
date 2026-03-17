-- Migration: Add class_schedule to students table
-- This stores each student's chosen schedule(s) as comma-separated values
-- Values: 'mw_10_2' (Mon/Wed 10am-2pm), 'tt_10_2' (Tue/Thu 10am-2pm), 'sat_10_2' (Sat 10am-2pm), 'sun_12_4' (Sun 12pm-4pm)
-- Multiple schedules stored as e.g. 'mw_10_2,sat_10_2'

ALTER TABLE students ADD COLUMN IF NOT EXISTS class_schedule text;
