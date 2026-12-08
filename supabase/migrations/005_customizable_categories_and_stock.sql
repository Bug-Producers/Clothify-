-- Clothify Feature Upgrade — Customizable Categories & SKU Stock Management
-- Adds public.categories, migrates products.category from enum to FK text,
-- adds admin_upsert_category, admin_delete_category, and admin_adjust_variant_stock RPCs,
-- and locks down SECURITY DEFINER EXECUTE grants.

-- =============================================================================
-- 1. CUSTOMIZABLE CATEGORIES TABLE & RLS
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.categories (
  slug text PRIMARY KEY CHECK (slug ~ '^[A-Z0-9_]+$' AND length(slug) BETWEEN 2 AND 40),
  label text NOT NULL CHECK (length(trim(label)) BETWEEN 2 AND 50),
  sort_order integer NOT NULL DEFAULT 100,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_categories_label_lower
  ON public.categories (lower(trim(label)));

INSERT INTO public.categories (slug, label, sort_order)
VALUES
  ('MEN', 'Men', 1),
  ('WOMEN', 'Women', 2),
  ('KIDS', 'Kids', 3)
ON CONFLICT (slug) DO NOTHING;

ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;

CREATE POLICY categories_select_all ON public.categories
  FOR SELECT TO anon, authenticated
  USING (true);

CREATE POLICY categories_admin_insert ON public.categories
  FOR INSERT TO authenticated
  WITH CHECK (public.is_admin());

CREATE POLICY categories_admin_update ON public.categories
  FOR UPDATE TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

CREATE POLICY categories_admin_delete ON public.categories
  FOR DELETE TO authenticated
  USING (public.is_admin());

-- =============================================================================
-- 2. MIGRATE products.category FROM ENUM TO FK TEXT
-- =============================================================================

DROP INDEX IF EXISTS public.idx_products_category_price;

ALTER TABLE public.products
  ALTER COLUMN category TYPE text USING category::text;

ALTER TABLE public.products
  ADD CONSTRAINT fk_products_category
  FOREIGN KEY (category)
  REFERENCES public.categories(slug)
  ON UPDATE CASCADE
  ON DELETE RESTRICT;

CREATE INDEX idx_products_category_price
  ON public.products (category, price);

-- Replace enum-typed admin_upsert_product with text-typed version before dropping enum
DROP FUNCTION IF EXISTS public.admin_upsert_product(uuid, text, text, numeric, public.clothing_category, text);

DROP TYPE IF EXISTS public.clothing_category;

CREATE OR REPLACE FUNCTION public.admin_upsert_product(
  p_product_id uuid,
  p_title text,
  p_description text,
  p_price numeric,
  p_category text,
  p_image_url text
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_id uuid;
  v_category text;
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

  v_category := trim(both '_' from regexp_replace(upper(trim(COALESCE(p_category, ''))), '[^A-Z0-9]+', '_', 'g'));
  IF NOT EXISTS (SELECT 1 FROM public.categories WHERE slug = v_category) THEN
    RAISE EXCEPTION 'VALIDATION_ERROR: Category does not exist'
      USING ERRCODE = '22023';
  END IF;

  IF p_product_id IS NULL THEN
    INSERT INTO public.products (title, description, price, category, image_url)
    VALUES (
      trim(p_title),
      COALESCE(trim(p_description), ''),
      p_price,
      v_category,
      COALESCE(trim(p_image_url), '')
    )
    RETURNING product_id INTO v_id;
  ELSE
    UPDATE public.products
    SET
      title = trim(p_title),
      description = COALESCE(trim(p_description), ''),
      price = p_price,
      category = v_category,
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

-- =============================================================================
-- 3. CUSTOMIZABLE CATEGORY & STOCK MANAGEMENT RPCs
-- =============================================================================

CREATE OR REPLACE FUNCTION public.admin_upsert_category(
  p_slug text,
  p_label text,
  p_sort_order integer DEFAULT 100
)
RETURNS text
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_label text;
  v_slug text;
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'FORBIDDEN: Admin access required' USING ERRCODE = '42501';
  END IF;

  v_label := trim(COALESCE(p_label, ''));
  IF length(v_label) < 2 OR length(v_label) > 50 THEN
    RAISE EXCEPTION 'VALIDATION_ERROR: Category label must be between 2 and 50 characters'
      USING ERRCODE = '22023';
  END IF;

  IF p_slug IS NULL OR length(trim(p_slug)) = 0 THEN
    v_slug := trim(both '_' from regexp_replace(upper(v_label), '[^A-Z0-9]+', '_', 'g'));
  ELSE
    v_slug := trim(both '_' from regexp_replace(upper(trim(p_slug)), '[^A-Z0-9]+', '_', 'g'));
  END IF;

  IF v_slug !~ '^[A-Z0-9_]+$' OR length(v_slug) < 2 OR length(v_slug) > 40 THEN
    RAISE EXCEPTION 'VALIDATION_ERROR: Category slug must be 2-40 uppercase alphanumeric/underscore characters'
      USING ERRCODE = '22023';
  END IF;

  IF EXISTS (
    SELECT 1 FROM public.categories
    WHERE lower(trim(label)) = lower(v_label)
      AND slug <> v_slug
  ) THEN
    RAISE EXCEPTION 'VALIDATION_ERROR: Another category already uses that label'
      USING ERRCODE = '23505';
  END IF;

  INSERT INTO public.categories (slug, label, sort_order)
  VALUES (v_slug, v_label, COALESCE(p_sort_order, 100))
  ON CONFLICT (slug)
  DO UPDATE SET
    label = EXCLUDED.label,
    sort_order = EXCLUDED.sort_order;

  RETURN v_slug;
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_delete_category(p_slug text)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_slug text;
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'FORBIDDEN: Admin access required' USING ERRCODE = '42501';
  END IF;

  v_slug := trim(both '_' from regexp_replace(upper(trim(COALESCE(p_slug, ''))), '[^A-Z0-9]+', '_', 'g'));

  IF EXISTS (SELECT 1 FROM public.products WHERE category = v_slug) THEN
    RAISE EXCEPTION 'VALIDATION_ERROR: Cannot delete a category that still has products assigned'
      USING ERRCODE = '22023';
  END IF;

  DELETE FROM public.categories WHERE slug = v_slug;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'NOT_FOUND: Category not found' USING ERRCODE = 'P0002';
  END IF;

  RETURN true;
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_adjust_variant_stock(
  p_variant_id uuid,
  p_delta integer DEFAULT NULL,
  p_new_stock_qty integer DEFAULT NULL
)
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_current integer;
  v_next integer;
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'FORBIDDEN: Admin access required' USING ERRCODE = '42501';
  END IF;

  SELECT stock_qty INTO v_current
  FROM public.product_variants
  WHERE variant_id = p_variant_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'NOT_FOUND: Variant not found' USING ERRCODE = 'P0002';
  END IF;

  IF p_new_stock_qty IS NOT NULL THEN
    v_next := p_new_stock_qty;
  ELSIF p_delta IS NOT NULL THEN
    v_next := v_current + p_delta;
  ELSE
    RAISE EXCEPTION 'VALIDATION_ERROR: Provide either a stock delta or new quantity'
      USING ERRCODE = '22023';
  END IF;

  IF v_next < 0 THEN
    RAISE EXCEPTION 'VALIDATION_ERROR: Stock quantity cannot be negative'
      USING ERRCODE = '22023';
  END IF;

  UPDATE public.product_variants
  SET stock_qty = v_next
  WHERE variant_id = p_variant_id;

  RETURN v_next;
END;
$$;

-- =============================================================================
-- 4. LOCK DOWN FUNCTION EXECUTE GRANTS
-- =============================================================================

REVOKE EXECUTE ON FUNCTION public.admin_upsert_product(uuid, text, text, numeric, text, text) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.admin_upsert_category(text, text, integer) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.admin_delete_category(text) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.admin_adjust_variant_stock(uuid, integer, integer) FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.admin_upsert_product(uuid, text, text, numeric, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_upsert_category(text, text, integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_delete_category(text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_adjust_variant_stock(uuid, integer, integer) TO authenticated;
