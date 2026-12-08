-- Clothify Production Upgrade — Admin RBAC, Role-Protected RLS, and Admin RPCs
-- Run after 001_initial_schema.sql and 002_seed_catalog.sql.
--
-- To promote your first admin account after registering in the app, run:
--   UPDATE public.users SET role = 'ADMIN' WHERE email = 'your-admin@example.com';

-- =============================================================================
-- 1. USER ROLE ENUM & COLUMN
-- =============================================================================

CREATE TYPE user_role AS ENUM ('CUSTOMER', 'ADMIN');

ALTER TABLE public.users
  ADD COLUMN IF NOT EXISTS role user_role NOT NULL DEFAULT 'CUSTOMER';

CREATE INDEX IF NOT EXISTS idx_users_role ON public.users (role);

-- =============================================================================
-- 2. ADMIN CHECK HELPER & SELF-ESCALATION GUARD
-- =============================================================================

CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.users
    WHERE user_id = (SELECT auth.uid())
      AND role = 'ADMIN'
  );
$$;

-- Prevent customers from changing their own role via direct table updates.
-- Allows service_role / postgres SQL Editor (auth.uid() IS NULL) and existing admins.
CREATE OR REPLACE FUNCTION public.prevent_non_admin_role_change()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF NEW.role IS DISTINCT FROM OLD.role THEN
    IF auth.uid() IS NOT NULL AND NOT public.is_admin() THEN
      RAISE EXCEPTION 'FORBIDDEN: Only administrators can modify user roles'
        USING ERRCODE = '42501';
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_prevent_non_admin_role_change ON public.users;
CREATE TRIGGER trg_prevent_non_admin_role_change
  BEFORE UPDATE ON public.users
  FOR EACH ROW
  EXECUTE FUNCTION public.prevent_non_admin_role_change();

-- =============================================================================
-- 3. ADMIN RLS POLICIES
-- =============================================================================

CREATE POLICY users_select_admin ON public.users
  FOR SELECT TO authenticated
  USING (public.is_admin());

CREATE POLICY products_admin_insert ON public.products
  FOR INSERT TO authenticated
  WITH CHECK (public.is_admin());

CREATE POLICY products_admin_update ON public.products
  FOR UPDATE TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

CREATE POLICY products_admin_delete ON public.products
  FOR DELETE TO authenticated
  USING (public.is_admin());

CREATE POLICY product_variants_admin_insert ON public.product_variants
  FOR INSERT TO authenticated
  WITH CHECK (public.is_admin());

CREATE POLICY product_variants_admin_update ON public.product_variants
  FOR UPDATE TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

CREATE POLICY product_variants_admin_delete ON public.product_variants
  FOR DELETE TO authenticated
  USING (public.is_admin());

CREATE POLICY orders_select_admin ON public.orders
  FOR SELECT TO authenticated
  USING (public.is_admin());

CREATE POLICY order_items_select_admin ON public.order_items
  FOR SELECT TO authenticated
  USING (public.is_admin());

-- =============================================================================
-- 4. ADMIN DASHBOARD & OPERATIONS RPCs
-- =============================================================================

CREATE OR REPLACE FUNCTION public.admin_get_dashboard_metrics()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_total_revenue numeric(12, 2);
  v_total_orders integer;
  v_pending_orders integer;
  v_total_customers integer;
  v_total_products integer;
  v_low_stock integer;
  v_out_of_stock integer;
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'FORBIDDEN: Admin access required' USING ERRCODE = '42501';
  END IF;

  SELECT
    COALESCE(SUM(total_amount) FILTER (WHERE status <> 'CANCELLED'), 0),
    COUNT(*),
    COUNT(*) FILTER (WHERE status = 'PENDING')
  INTO v_total_revenue, v_total_orders, v_pending_orders
  FROM public.orders;

  SELECT COUNT(*) INTO v_total_customers FROM public.users;
  SELECT COUNT(*) INTO v_total_products FROM public.products;

  SELECT
    COUNT(*) FILTER (WHERE stock_qty > 0 AND stock_qty <= 5),
    COUNT(*) FILTER (WHERE stock_qty = 0)
  INTO v_low_stock, v_out_of_stock
  FROM public.product_variants;

  RETURN jsonb_build_object(
    'total_revenue', v_total_revenue,
    'total_orders', v_total_orders,
    'pending_orders', v_pending_orders,
    'total_customers', v_total_customers,
    'total_products', v_total_products,
    'low_stock_variants', v_low_stock,
    'out_of_stock_variants', v_out_of_stock
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_update_order_status(
  p_order_id uuid,
  p_new_status order_status
)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_current_status order_status;
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'FORBIDDEN: Admin access required' USING ERRCODE = '42501';
  END IF;

  SELECT status INTO v_current_status
  FROM public.orders
  WHERE order_id = p_order_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'NOT_FOUND: Order not found' USING ERRCODE = 'P0002';
  END IF;

  IF v_current_status = p_new_status THEN
    RETURN true;
  END IF;

  IF v_current_status IN ('CANCELLED', 'DELIVERED') THEN
    RAISE EXCEPTION 'VALIDATION_ERROR: Cannot change status of a % order', v_current_status
      USING ERRCODE = '22023';
  END IF;

  UPDATE public.orders
  SET status = p_new_status
  WHERE order_id = p_order_id;

  -- Restore stock atomically if the order is being cancelled
  IF p_new_status = 'CANCELLED' THEN
    UPDATE public.product_variants pv
    SET stock_qty = pv.stock_qty + oi.quantity
    FROM public.order_items oi
    WHERE oi.order_id = p_order_id
      AND pv.variant_id = oi.variant_id;
  END IF;

  RETURN true;
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_set_user_role(
  p_target_user_id uuid,
  p_role user_role
)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'FORBIDDEN: Admin access required' USING ERRCODE = '42501';
  END IF;

  IF p_target_user_id = (SELECT auth.uid()) AND p_role <> 'ADMIN' THEN
    RAISE EXCEPTION 'VALIDATION_ERROR: Cannot remove your own admin role'
      USING ERRCODE = '22023';
  END IF;

  UPDATE public.users
  SET role = p_role
  WHERE user_id = p_target_user_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'NOT_FOUND: User not found' USING ERRCODE = 'P0002';
  END IF;

  RETURN true;
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_upsert_product(
  p_product_id uuid,
  p_title text,
  p_description text,
  p_price numeric,
  p_category clothing_category,
  p_image_url text
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_id uuid;
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'FORBIDDEN: Admin access required' USING ERRCODE = '42501';
  END IF;

  IF length(trim(COALESCE(p_title, ''))) < 2 THEN
    RAISE EXCEPTION 'VALIDATION_ERROR: Product title must be at least 2 characters'
      USING ERRCODE = '22023';
  END IF;

  IF p_price IS NULL OR p_price < 0 THEN
    RAISE EXCEPTION 'VALIDATION_ERROR: Product price must be >= 0'
      USING ERRCODE = '22023';
  END IF;

  IF p_product_id IS NULL THEN
    INSERT INTO public.products (title, description, price, category, image_url)
    VALUES (
      trim(p_title),
      COALESCE(trim(p_description), ''),
      p_price,
      p_category,
      COALESCE(trim(p_image_url), '')
    )
    RETURNING product_id INTO v_id;
  ELSE
    UPDATE public.products
    SET
      title = trim(p_title),
      description = COALESCE(trim(p_description), ''),
      price = p_price,
      category = p_category,
      image_url = COALESCE(trim(p_image_url), '')
    WHERE product_id = p_product_id
    RETURNING product_id INTO v_id;

    IF v_id IS NULL THEN
      RAISE EXCEPTION 'NOT_FOUND: Product not found' USING ERRCODE = 'P0002';
    END IF;
  END IF;

  RETURN v_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_upsert_variant(
  p_variant_id uuid,
  p_product_id uuid,
  p_size clothing_size,
  p_color text,
  p_stock_qty integer
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_id uuid;
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'FORBIDDEN: Admin access required' USING ERRCODE = '42501';
  END IF;

  IF length(trim(COALESCE(p_color, ''))) = 0 THEN
    RAISE EXCEPTION 'VALIDATION_ERROR: Variant color is required'
      USING ERRCODE = '22023';
  END IF;

  IF p_stock_qty IS NULL OR p_stock_qty < 0 THEN
    RAISE EXCEPTION 'VALIDATION_ERROR: Stock quantity must be >= 0'
      USING ERRCODE = '22023';
  END IF;

  IF p_variant_id IS NULL THEN
    INSERT INTO public.product_variants (product_id, size, color, stock_qty)
    VALUES (p_product_id, p_size, trim(p_color), p_stock_qty)
    ON CONFLICT (product_id, size, color)
    DO UPDATE SET stock_qty = EXCLUDED.stock_qty
    RETURNING variant_id INTO v_id;
  ELSE
    UPDATE public.product_variants
    SET size = p_size, color = trim(p_color), stock_qty = p_stock_qty
    WHERE variant_id = p_variant_id
    RETURNING variant_id INTO v_id;

    IF v_id IS NULL THEN
      RAISE EXCEPTION 'NOT_FOUND: Variant not found' USING ERRCODE = 'P0002';
    END IF;
  END IF;

  RETURN v_id;
END;
$$;
