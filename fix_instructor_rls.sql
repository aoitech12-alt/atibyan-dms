-- ============================================================
-- Fix: Instructor RLS policy on students table
-- Run this in your Supabase SQL Editor
-- ============================================================
--
-- Problem: The old policy only lets instructors see students whose program_id
-- matches the instructor's profile program_id. With multi-program enrollment
-- via student_enrollments, this breaks — instructors see 0 students.
--
-- Solution: Allow instructors to see students assigned to them in student_enrollments.

-- 1. Drop the old restrictive select policy
DROP POLICY IF EXISTS "students_select" ON public.students;

-- 2. Create new policy: admin sees all, instructor sees assigned students, student sees self
CREATE POLICY "students_select" ON public.students FOR SELECT
  USING (
    public.get_my_role() = 'admin'
    OR (
      public.get_my_role() = 'instructor'
      AND id IN (
        SELECT student_id FROM public.student_enrollments WHERE instructor_id = auth.uid()
      )
    )
    OR user_id = auth.uid()
  );

-- 3. Also fix weekly record delete policies so instructors can delete their own records
DROP POLICY IF EXISTS "wtech_delete" ON public.weekly_tech;
CREATE POLICY "wtech_delete" ON public.weekly_tech FOR DELETE
  USING (public.get_my_role() IN ('admin','instructor'));

DROP POLICY IF EXISTS "warabic_delete" ON public.weekly_arabic;
CREATE POLICY "warabic_delete" ON public.weekly_arabic FOR DELETE
  USING (public.get_my_role() IN ('admin','instructor'));
