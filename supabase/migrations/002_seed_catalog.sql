-- Clothify — Curated Apparel Catalog Seed Data (12 products across MEN, WOMEN, KIDS)
-- Includes multiple sizes (XS..XXL), colours, and intentional 0-stock variants for testing F3 & F5.

INSERT INTO public.products (product_id, title, description, price, category, image_url, average_rating) VALUES
  ('11111111-1111-4111-8111-111111111101', 'Oxford Tailored Shirt', 'Crisp 100% organic cotton Oxford weave with mother-of-pearl buttons and a relaxed modern collar.', 54.00, 'MEN', 'https://images.unsplash.com/photo-1602810318383-e386cc2a3ccf?w=600', 4.50),
  ('11111111-1111-4111-8111-111111111102', 'Selvedge Slim Chino', 'Stretch Japanese twill chinos built for daily movement with reinforced pocket bags.', 68.00, 'MEN', 'https://images.unsplash.com/photo-1473966968600-fa801b869a1a?w=600', 4.00),
  ('11111111-1111-4111-8111-111111111103', 'Merino Crewneck Sweater', 'Fine-gauge extra-soft Australian merino knit for breathable all-season layering.', 85.00, 'MEN', 'https://images.unsplash.com/photo-1620799140408-edc6dcb6d633?w=600', 0.00),
  ('11111111-1111-4111-8111-111111111104', 'Canvas Field Jacket', 'Weather-resistant waxed cotton utility jacket with four-pocket front and quilted lining.', 129.00, 'MEN', 'https://images.unsplash.com/photo-1551028719-00167b16eac5?w=600', 0.00),

  ('22222222-2222-4222-8222-222222222201', 'Linen Wrap Midi Dress', 'Breezy European flax linen dress with adjustable waist tie and side seam pockets.', 78.00, 'WOMEN', 'https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=600', 5.00),
  ('22222222-2222-4222-8222-222222222202', 'Ribbed Cashmere Cardigan', 'Lightweight combed cashmere-blend cardigan with sculpted horn buttons.', 96.00, 'WOMEN', 'https://images.unsplash.com/photo-1434389677669-e08b4cac3105?w=600', 0.00),
  ('22222222-2222-4222-8222-222222222203', 'High-Rise Tailored Trousers', 'Fluid drape crepe trousers with front pleats and tailored ankle finish.', 72.00, 'WOMEN', 'https://images.unsplash.com/photo-1594633312681-425c7b97ccd1?w=600', 0.00),
  ('22222222-2222-4222-8222-222222222204', 'Oversized Denim Trench', 'Washed indigo organic denim coat with storm flap and belted waist.', 135.00, 'WOMEN', 'https://images.unsplash.com/photo-1544022613-e87ca75a784a?w=600', 0.00),

  ('33333333-3333-4333-8333-333333333301', 'Organic Fleece Hoodie', 'Brushed French terry pullover hoodie designed for playground durability and softness.', 38.00, 'KIDS', 'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?w=600', 0.00),
  ('33333333-3333-4333-8333-333333333302', 'Striped Breton Tee', 'Heavyweight combed jersey long-sleeve tee in classic nautical yarn-dyed stripes.', 26.00, 'KIDS', 'https://images.unsplash.com/photo-1503919545889-aef636e10ad4?w=600', 0.00),
  ('33333333-3333-4333-8333-333333333303', 'Corduroy Pinafore Overall', 'Soft cotton corduroy overalls with adjustable brass straps and deep front bib pocket.', 44.00, 'KIDS', 'https://images.unsplash.com/photo-1519457431-44ccd64a579b?w=600', 0.00),
  ('33333333-3333-4333-8333-333333333304', 'Quilted Packable Puffer', 'Recycled-fill lightweight quilted jacket with water-repellent shell and chin guard.', 58.00, 'KIDS', 'https://images.unsplash.com/photo-1518831959646-742c3a14ebf7?w=600', 0.00)
ON CONFLICT (product_id) DO NOTHING;

INSERT INTO public.product_variants (product_id, size, color, stock_qty) VALUES
  -- Men 1: Oxford Tailored Shirt
  ('11111111-1111-4111-8111-111111111101', 'S', 'White', 12),
  ('11111111-1111-4111-8111-111111111101', 'M', 'White', 8),
  ('11111111-1111-4111-8111-111111111101', 'L', 'White', 0),
  ('11111111-1111-4111-8111-111111111101', 'M', 'Sky Blue', 6),
  ('11111111-1111-4111-8111-111111111101', 'XL', 'Sky Blue', 4),

  -- Men 2: Selvedge Slim Chino
  ('11111111-1111-4111-8111-111111111102', 'M', 'Khaki', 10),
  ('11111111-1111-4111-8111-111111111102', 'L', 'Khaki', 5),
  ('11111111-1111-4111-8111-111111111102', 'M', 'Navy', 7),
  ('11111111-1111-4111-8111-111111111102', 'XL', 'Navy', 0),

  -- Men 3: Merino Crewneck Sweater
  ('11111111-1111-4111-8111-111111111103', 'S', 'Charcoal', 4),
  ('11111111-1111-4111-8111-111111111103', 'M', 'Charcoal', 9),
  ('11111111-1111-4111-8111-111111111103', 'L', 'Olive', 6),
  ('11111111-1111-4111-8111-111111111103', 'XXL', 'Olive', 3),

  -- Men 4: Canvas Field Jacket
  ('11111111-1111-4111-8111-111111111104', 'M', 'Terracotta', 3),
  ('11111111-1111-4111-8111-111111111104', 'L', 'Terracotta', 5),
  ('11111111-1111-4111-8111-111111111104', 'XL', 'Charcoal', 2),

  -- Women 1: Linen Wrap Midi Dress
  ('22222222-2222-4222-8222-222222222201', 'XS', 'Terracotta', 6),
  ('22222222-2222-4222-8222-222222222201', 'S', 'Terracotta', 9),
  ('22222222-2222-4222-8222-222222222201', 'M', 'Ivory', 5),
  ('22222222-2222-4222-8222-222222222201', 'L', 'Ivory', 0),

  -- Women 2: Ribbed Cashmere Cardigan
  ('22222222-2222-4222-8222-222222222202', 'XS', 'Oatmeal', 4),
  ('22222222-2222-4222-8222-222222222202', 'S', 'Oatmeal', 7),
  ('22222222-2222-4222-8222-222222222202', 'M', 'Black', 8),

  -- Women 3: High-Rise Tailored Trousers
  ('22222222-2222-4222-8222-222222222203', 'S', 'Black', 11),
  ('22222222-2222-4222-8222-222222222203', 'M', 'Black', 6),
  ('22222222-2222-4222-8222-222222222203', 'L', 'Sage', 4),

  -- Women 4: Oversized Denim Trench
  ('22222222-2222-4222-8222-222222222204', 'S', 'Indigo', 3),
  ('22222222-2222-4222-8222-222222222204', 'M', 'Indigo', 5),
  ('22222222-2222-4222-8222-222222222204', 'L', 'Indigo', 0),

  -- Kids 1: Organic Fleece Hoodie
  ('33333333-3333-4333-8333-333333333301', 'XS', 'Sage', 14),
  ('33333333-3333-4333-8333-333333333301', 'S', 'Sage', 10),
  ('33333333-3333-4333-8333-333333333301', 'M', 'Coral', 7),

  -- Kids 2: Striped Breton Tee
  ('33333333-3333-4333-8333-333333333302', 'XS', 'Navy', 15),
  ('33333333-3333-4333-8333-333333333302', 'S', 'Navy', 9),
  ('33333333-3333-4333-8333-333333333302', 'M', 'Red', 0),

  -- Kids 3: Corduroy Pinafore Overall
  ('33333333-3333-4333-8333-333333333303', 'XS', 'Mustard', 5),
  ('33333333-3333-4333-8333-333333333303', 'S', 'Mustard', 8),
  ('33333333-3333-4333-8333-333333333303', 'M', 'Forest', 4),

  -- Kids 4: Quilted Packable Puffer
  ('33333333-3333-4333-8333-333333333304', 'XS', 'Sky Blue', 6),
  ('33333333-3333-4333-8333-333333333304', 'S', 'Sky Blue', 4),
  ('33333333-3333-4333-8333-333333333304', 'M', 'Coral', 5)
ON CONFLICT (product_id, size, color) DO NOTHING;
