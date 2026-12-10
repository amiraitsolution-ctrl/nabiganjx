-- Keep shop approval, verification and aggregate rating fields under admin/database control.
-- Sellers may edit their public shop details but cannot self-approve or self-verify.

CREATE OR REPLACE FUNCTION private.nx_protect_shop_trust_fields()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
  IF auth.uid() IS NOT NULL AND NOT (SELECT public.is_admin()) THEN
    IF TG_OP = 'INSERT' THEN
      NEW.approval_status := 'pending';
      NEW.is_verified := false;
      NEW.rating := 0;
    ELSE
      NEW.id := OLD.id;
      NEW.owner_id := OLD.owner_id;
      NEW.approval_status := OLD.approval_status;
      NEW.is_verified := OLD.is_verified;
      NEW.rating := OLD.rating;
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION private.nx_protect_shop_trust_fields() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS nx_protect_shop_trust_fields ON public.shops;
CREATE TRIGGER nx_protect_shop_trust_fields
BEFORE INSERT OR UPDATE ON public.shops
FOR EACH ROW
EXECUTE FUNCTION private.nx_protect_shop_trust_fields();
