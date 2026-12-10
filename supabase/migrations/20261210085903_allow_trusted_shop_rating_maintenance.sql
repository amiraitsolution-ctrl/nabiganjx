create or replace function private.nx_protect_shop_trust_fields()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  -- Trusted SECURITY DEFINER functions owned by postgres may maintain derived ratings.
  -- Normal authenticated users still cannot self-approve, self-verify, or set a shop rating.
  if auth.uid() is not null
     and current_user <> 'postgres'
     and not (select public.is_admin()) then
    if tg_op = 'INSERT' then
      new.approval_status := 'pending';
      new.is_verified := false;
      new.rating := 0;
    else
      new.id := old.id;
      new.owner_id := old.owner_id;
      new.approval_status := old.approval_status;
      new.is_verified := old.is_verified;
      new.rating := old.rating;
    end if;
  end if;
  return new;
end;
$$;
revoke all on function private.nx_protect_shop_trust_fields() from public, anon, authenticated;