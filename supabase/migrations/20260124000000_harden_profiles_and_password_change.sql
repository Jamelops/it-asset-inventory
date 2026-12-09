-- =====================================================
-- HARDEN PROFILES: only admins can change the approval status
-- =====================================================
-- The policy "Users can update their own profile" allows a user to update any
-- column of their own row, including profiles.status (pending/approved/rejected).
-- This trigger blocks changes to profiles.status unless the caller is an admin.
--
-- profiles.status is the only approval/role column in profiles: roles live in
-- public.user_roles, which only admins can write to.
--
-- SECURITY INVOKER (the default) on purpose: current_user is then the role of
-- the request (anon / authenticated / service_role / postgres).
-- Requests made with a user JWT run as anon or authenticated and must be admin.
-- Trusted server-side roles (service_role, or postgres in the SQL editor) have no
-- auth.uid() and are allowed, so the first admin can be approved from SQL.

CREATE OR REPLACE FUNCTION public.prevent_profile_status_change()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = public
AS $$
BEGIN
  IF NEW.status IS DISTINCT FROM OLD.status THEN
    IF current_user IN ('anon', 'authenticated') THEN
      IF auth.uid() IS NULL OR NOT public.has_role(auth.uid(), 'admin') THEN
        RAISE EXCEPTION 'Only admins can change the profile status'
          USING ERRCODE = 'insufficient_privilege';
      END IF;
    END IF;
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS prevent_profile_status_change ON public.profiles;
CREATE TRIGGER prevent_profile_status_change
BEFORE UPDATE ON public.profiles
FOR EACH ROW
EXECUTE FUNCTION public.prevent_profile_status_change();
