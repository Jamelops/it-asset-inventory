-- =====================================================
-- CREATE ADMIN FUNCTION TO CONFIRM EMAIL WITHOUT VERIFICATION
-- =====================================================
-- SECURITY DEFINER: runs with the owner's privileges so it can update auth.users.
-- Because of that, it checks the caller's role itself and only runs for admins
-- (the only role that can open the Profiles screen that calls it).

CREATE OR REPLACE FUNCTION public.confirm_user_email(user_email TEXT)
RETURNS JSON
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth
AS $$
DECLARE
  user_id UUID;
BEGIN
  -- Authorization: only admins may confirm another user's email.
  IF auth.uid() IS NULL OR NOT public.has_role(auth.uid(), 'admin') THEN
    RAISE EXCEPTION 'Not authorized: admin role required'
      USING ERRCODE = 'insufficient_privilege';
  END IF;

  BEGIN
    -- Get user_id from email
    SELECT id INTO user_id FROM auth.users WHERE email = user_email;

    IF user_id IS NULL THEN
      RETURN JSON_BUILD_OBJECT('error', 'User not found', 'success', false);
    END IF;

    -- Update user to mark email as confirmed
    UPDATE auth.users
    SET email_confirmed_at = NOW(),
        updated_at = NOW()
    WHERE id = user_id;

    RETURN JSON_BUILD_OBJECT(
      'success', true,
      'user_id', user_id,
      'message', 'Email confirmed successfully'
    );
  EXCEPTION WHEN OTHERS THEN
    RETURN JSON_BUILD_OBJECT(
      'success', false,
      'error', SQLERRM
    );
  END;
END;
$$;

-- Functions are executable by PUBLIC by default: remove that, then grant explicitly.
REVOKE EXECUTE ON FUNCTION public.confirm_user_email(TEXT) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.confirm_user_email(TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.confirm_user_email(TEXT) TO service_role;
