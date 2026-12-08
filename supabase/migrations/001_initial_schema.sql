-- Clothify (Smart Clothing Store v1.2) — Initial PostgreSQL Schema, RLS, Triggers, and RPCs
-- Follows Clothify Class Diagram (Fig. 2), Relationships (Table II), Sequence Diagram (Fig. 3),
-- and ECC postgres-patterns best practices.

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- =============================================================================
-- 1. ENUMERATIONS (Fig. 2)
-- =============================================================================

CREATE TYPE clothing_category AS ENUM ('MEN', 'WOMEN', 'KIDS');
CREATE TYPE clothing_size AS ENUM ('XS', 'S', 'M', 'L', 'XL', 'XXL');
CREATE TYPE order_status AS ENUM ('PENDING', 'CONFIRMED', 'SHIPPED', 'DELIVERED', 'CANCELLED');

-- =============================================================================
-- 2. DOMAIN TABLES (8 classes -> 8 tables)
-- =============================================================================

CREATE TABLE public.users (
  user_id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email text NOT NULL UNIQUE,
  full_name text NOT NULL DEFAULT '',
  phone text NOT NULL DEFAULT '',
  default_address text NOT NULL DEFAULT '',
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE public.products (
  product_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL,
  description text NOT NULL DEFAULT '',
  price numeric(10, 2) NOT NULL CHECK (price >= 0),
  category clothing_category NOT NULL,
  image_url text NOT NULL DEFAULT '',
  average_rating numeric(3, 2) NOT NULL DEFAULT 0 CHECK (average_rating >= 0 AND average_rating <= 5),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE public.product_variants (
  variant_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  product_id uuid NOT NULL REFERENCES public.products(product_id) ON DELETE CASCADE,
  size clothing_size NOT NULL,
  color text NOT NULL,
  stock_qty integer NOT NULL DEFAULT 0 CHECK (stock_qty >= 0),
  UNIQUE (product_id, size, color)
);

CREATE TABLE public.carts (
  cart_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL UNIQUE REFERENCES public.users(user_id) ON DELETE CASCADE,
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE public.cart_items (
  cart_item_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  cart_id uuid NOT NULL REFERENCES public.carts(cart_id) ON DELETE CASCADE,
  variant_id uuid NOT NULL REFERENCES public.product_variants(variant_id) ON DELETE RESTRICT,
  quantity integer NOT NULL CHECK (quantity > 0),
  unit_price numeric(10, 2) NOT NULL CHECK (unit_price >= 0),
  UNIQUE (cart_id, variant_id)
);

CREATE TABLE public.orders (
  order_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES public.users(user_id) ON DELETE CASCADE,
  order_date timestamptz NOT NULL DEFAULT now(),
  shipping_address text NOT NULL CHECK (length(trim(shipping_address)) > 0),
  total_amount numeric(10, 2) NOT NULL CHECK (total_amount >= 0),
  status order_status NOT NULL DEFAULT 'PENDING',
  tracking_id text NOT NULL UNIQUE
);

CREATE TABLE public.order_items (
  order_item_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid NOT NULL REFERENCES public.orders(order_id) ON DELETE CASCADE,
  variant_id uuid NOT NULL REFERENCES public.product_variants(variant_id) ON DELETE RESTRICT,
  quantity integer NOT NULL CHECK (quantity > 0),
  price_at_purchase numeric(10, 2) NOT NULL CHECK (price_at_purchase >= 0)
);

CREATE TABLE public.reviews (
  review_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES public.users(user_id) ON DELETE CASCADE,
  product_id uuid NOT NULL REFERENCES public.products(product_id) ON DELETE CASCADE,
  rating integer NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comment text NOT NULL DEFAULT '',
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, product_id)
);

-- =============================================================================
-- 3. INDEXES (All FKs + Filter/Sort columns)
-- =============================================================================

CREATE INDEX idx_products_category_price ON public.products (category, price);
CREATE INDEX idx_product_variants_product_size_color ON public.product_variants (product_id, size, color);
CREATE INDEX idx_cart_items_cart_id ON public.cart_items (cart_id);
CREATE INDEX idx_cart_items_variant_id ON public.cart_items (variant_id);
CREATE INDEX idx_orders_user_date ON public.orders (user_id, order_date DESC);
CREATE INDEX idx_order_items_order_id ON public.order_items (order_id);
CREATE INDEX idx_order_items_variant_id ON public.order_items (variant_id);
CREATE INDEX idx_reviews_product_created ON public.reviews (product_id, created_at DESC);
CREATE INDEX idx_reviews_user_id ON public.reviews (user_id);

-- =============================================================================
-- 4. ROW LEVEL SECURITY (RLS) POLICIES
-- Optimized (SELECT auth.uid()) wrappers per ECC postgres-patterns
-- =============================================================================

ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_variants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.carts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cart_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;

-- users: customer can read & update their own profile
CREATE POLICY users_select_own ON public.users
  FOR SELECT TO authenticated
  USING ((SELECT auth.uid()) = user_id);

CREATE POLICY users_insert_own ON public.users
  FOR INSERT TO authenticated
  WITH CHECK ((SELECT auth.uid()) = user_id);

CREATE POLICY users_update_own ON public.users
  FOR UPDATE TO authenticated
  USING ((SELECT auth.uid()) = user_id)
  WITH CHECK ((SELECT auth.uid()) = user_id);

-- products & product_variants: readable by authenticated and anon users
CREATE POLICY products_select_all ON public.products
  FOR SELECT TO anon, authenticated
  USING (true);

CREATE POLICY product_variants_select_all ON public.product_variants
  FOR SELECT TO anon, authenticated
  USING (true);

-- carts: 1-to-1 per user
CREATE POLICY carts_select_own ON public.carts
  FOR SELECT TO authenticated
  USING ((SELECT auth.uid()) = user_id);

CREATE POLICY carts_insert_own ON public.carts
  FOR INSERT TO authenticated
  WITH CHECK ((SELECT auth.uid()) = user_id);

CREATE POLICY carts_update_own ON public.carts
  FOR UPDATE TO authenticated
  USING ((SELECT auth.uid()) = user_id)
  WITH CHECK ((SELECT auth.uid()) = user_id);

-- cart_items: owned via parent cart
CREATE POLICY cart_items_all_own ON public.cart_items
  FOR ALL TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.carts c
      WHERE c.cart_id = cart_items.cart_id
        AND c.user_id = (SELECT auth.uid())
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.carts c
      WHERE c.cart_id = cart_items.cart_id
        AND c.user_id = (SELECT auth.uid())
    )
  );

-- orders: customer can read own orders; creation/cancellation via RPC
CREATE POLICY orders_select_own ON public.orders
  FOR SELECT TO authenticated
  USING ((SELECT auth.uid()) = user_id);

-- order_items: readable via parent order
CREATE POLICY order_items_select_own ON public.order_items
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.orders o
      WHERE o.order_id = order_items.order_id
        AND o.user_id = (SELECT auth.uid())
    )
  );

-- reviews: public read; authenticated users can create/update/delete their own
CREATE POLICY reviews_select_all ON public.reviews
  FOR SELECT TO anon, authenticated
  USING (true);

CREATE POLICY reviews_insert_own ON public.reviews
  FOR INSERT TO authenticated
  WITH CHECK ((SELECT auth.uid()) = user_id);

CREATE POLICY reviews_update_own ON public.reviews
  FOR UPDATE TO authenticated
  USING ((SELECT auth.uid()) = user_id)
  WITH CHECK ((SELECT auth.uid()) = user_id);

CREATE POLICY reviews_delete_own ON public.reviews
  FOR DELETE TO authenticated
  USING ((SELECT auth.uid()) = user_id);

-- =============================================================================
-- 5. TRIGGERS
-- =============================================================================

-- Automatically provision public.users + 1-to-1 public.carts on Supabase Auth signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.users (user_id, email, full_name, phone, default_address)
  VALUES (
    NEW.id,
    COALESCE(NEW.email, ''),
    COALESCE(NEW.raw_user_meta_data ->> 'full_name', ''),
    COALESCE(NEW.raw_user_meta_data ->> 'phone', ''),
    COALESCE(NEW.raw_user_meta_data ->> 'default_address', '')
  )
  ON CONFLICT (user_id) DO NOTHING;

  INSERT INTO public.carts (user_id)
  VALUES (NEW.id)
  ON CONFLICT (user_id) DO NOTHING;

  RETURN NEW;
END;
$$;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_new_user();

-- Keep products.average_rating updated whenever reviews change (F7)
CREATE OR REPLACE FUNCTION public.recalculate_product_rating()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_product_id uuid;
BEGIN
  v_product_id := COALESCE(NEW.product_id, OLD.product_id);

  UPDATE public.products p
  SET average_rating = COALESCE(
    (SELECT ROUND(AVG(r.rating)::numeric, 2)
     FROM public.reviews r
     WHERE r.product_id = v_product_id),
    0.00
  )
  WHERE p.product_id = v_product_id;

  RETURN COALESCE(NEW, OLD);
END;
$$;

CREATE TRIGGER on_review_changed
  AFTER INSERT OR UPDATE OR DELETE ON public.reviews
  FOR EACH ROW
  EXECUTE FUNCTION public.recalculate_product_rating();

-- =============================================================================
-- 6. ATOMIC TRANSACTIONAL RPCs (F5 Checkout & Order Cancellation)
-- =============================================================================

-- Sequence Diagram Fig. 3 + Flowchart n14-n17:
-- Validates session, locks variants FOR UPDATE, verifies stock, inserts order & items,
-- decrements stock, clears cart, and returns {order_id, tracking_id} in one transaction.
CREATE OR REPLACE FUNCTION public.place_order(p_shipping_address text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id uuid;
  v_cart_id uuid;
  v_order_id uuid;
  v_tracking_id text;
  v_total numeric(10, 2) := 0;
  v_item record;
  v_unavailable text[] := '{}';
BEGIN
  v_user_id := auth.uid();
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'SESSION_EXPIRED: User is not authenticated' USING ERRCODE = '42501';
  END IF;

  IF p_shipping_address IS NULL OR length(trim(p_shipping_address)) < 5 THEN
    RAISE EXCEPTION 'VALIDATION_ERROR: Shipping address must be at least 5 characters' USING ERRCODE = '22023';
  END IF;

  SELECT cart_id INTO v_cart_id
  FROM public.carts
  WHERE user_id = v_user_id;

  IF v_cart_id IS NULL THEN
    RAISE EXCEPTION 'CART_EMPTY: No cart found for user' USING ERRCODE = 'P0002';
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.cart_items WHERE cart_id = v_cart_id) THEN
    RAISE EXCEPTION 'CART_EMPTY: Cart is empty' USING ERRCODE = 'P0002';
  END IF;

  -- Lock all variant rows in deterministic order to avoid deadlocks and verify stock
  FOR v_item IN
    SELECT
      ci.cart_item_id,
      ci.variant_id,
      ci.quantity,
      p.title AS product_title,
      p.price AS current_price,
      pv.size,
      pv.color,
      pv.stock_qty
    FROM public.cart_items ci
    JOIN public.product_variants pv ON pv.variant_id = ci.variant_id
    JOIN public.products p ON p.product_id = pv.product_id
    WHERE ci.cart_id = v_cart_id
    ORDER BY ci.variant_id
    FOR UPDATE OF pv
  LOOP
    IF v_item.stock_qty < v_item.quantity THEN
      v_unavailable := array_append(
        v_unavailable,
        format('%s (%s/%s): requested %s, available %s',
          v_item.product_title, v_item.size, v_item.color, v_item.quantity, v_item.stock_qty)
      );
    END IF;
    v_total := v_total + (v_item.current_price * v_item.quantity);
  END LOOP;

  IF array_length(v_unavailable, 1) IS NOT NULL THEN
    RAISE EXCEPTION 'OUT_OF_STOCK:%', array_to_string(v_unavailable, '; ') USING ERRCODE = 'P0001';
  END IF;

  v_tracking_id := 'CLF-' || to_char(now(), 'YYYYMMDD') || '-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 6));

  INSERT INTO public.orders (user_id, shipping_address, total_amount, status, tracking_id)
  VALUES (v_user_id, trim(p_shipping_address), v_total, 'PENDING', v_tracking_id)
  RETURNING order_id INTO v_order_id;

  INSERT INTO public.order_items (order_id, variant_id, quantity, price_at_purchase)
  SELECT v_order_id, ci.variant_id, ci.quantity, p.price
  FROM public.cart_items ci
  JOIN public.product_variants pv ON pv.variant_id = ci.variant_id
  JOIN public.products p ON p.product_id = pv.product_id
  WHERE ci.cart_id = v_cart_id;

  UPDATE public.product_variants pv
  SET stock_qty = pv.stock_qty - ci.quantity
  FROM public.cart_items ci
  WHERE ci.cart_id = v_cart_id
    AND pv.variant_id = ci.variant_id;

  DELETE FROM public.cart_items WHERE cart_id = v_cart_id;
  UPDATE public.carts SET updated_at = now() WHERE cart_id = v_cart_id;

  RETURN jsonb_build_object(
    'order_id', v_order_id,
    'tracking_id', v_tracking_id,
    'total_amount', v_total
  );
END;
$$;

-- Cancel a PENDING order and atomically restore variant stock
CREATE OR REPLACE FUNCTION public.cancel_order(p_order_id uuid)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id uuid;
  v_status order_status;
BEGIN
  v_user_id := auth.uid();
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'SESSION_EXPIRED: User is not authenticated' USING ERRCODE = '42501';
  END IF;

  SELECT status INTO v_status
  FROM public.orders
  WHERE order_id = p_order_id AND user_id = v_user_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'NOT_FOUND: Order not found' USING ERRCODE = 'P0002';
  END IF;

  IF v_status <> 'PENDING' THEN
    RAISE EXCEPTION 'VALIDATION_ERROR: Only PENDING orders can be cancelled' USING ERRCODE = '22023';
  END IF;

  UPDATE public.orders
  SET status = 'CANCELLED'
  WHERE order_id = p_order_id;

  UPDATE public.product_variants pv
  SET stock_qty = pv.stock_qty + oi.quantity
  FROM public.order_items oi
  WHERE oi.order_id = p_order_id
    AND pv.variant_id = oi.variant_id;

  RETURN true;
END;
$$;
