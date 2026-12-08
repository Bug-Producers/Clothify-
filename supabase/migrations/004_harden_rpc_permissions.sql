-- Clothify Security Hardening — Restrict SECURITY DEFINER function EXECUTE grants.
-- Revokes PUBLIC and anon EXECUTE on all SECURITY DEFINER functions,
-- revokes authenticated EXECUTE on internal trigger functions, and
-- grants authenticated EXECUTE only on callable application RPCs.

REVOKE EXECUTE ON FUNCTION public.admin_get_dashboard_metrics() FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.admin_set_user_role(uuid, public.user_role) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.admin_update_order_status(uuid, public.order_status) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.admin_upsert_product(uuid, text, text, numeric, public.clothing_category, text) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.admin_upsert_variant(uuid, uuid, public.clothing_size, text, integer) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.place_order(text) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.cancel_order(uuid) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.is_admin() FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.admin_get_dashboard_metrics() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_set_user_role(uuid, public.user_role) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_update_order_status(uuid, public.order_status) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_upsert_product(uuid, text, text, numeric, public.clothing_category, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_upsert_variant(uuid, uuid, public.clothing_size, text, integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.place_order(text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.cancel_order(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.is_admin() TO authenticated;

REVOKE EXECUTE ON FUNCTION public.handle_new_user() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.prevent_non_admin_role_change() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.recalculate_product_rating() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.rls_auto_enable() FROM PUBLIC, anon, authenticated;
