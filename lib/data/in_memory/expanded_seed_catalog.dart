import 'package:clothify/domain/enums/category.dart';
import 'package:clothify/domain/enums/clothing_size.dart';
import 'package:clothify/domain/models/product.dart';
import 'package:clothify/domain/models/product_variant.dart';

/**
 * Provides the expanded 138-product catalog (46 MEN, 46 WOMEN, 46 KIDS)
 * mirroring `supabase/migrations/006_seed_expanded_catalog.sql` so offline
 * Demo Mode displays all 150 items alongside [SeedData].
 */
abstract final class ExpandedSeedCatalog {
  static const List<String> _primaryColors = [
    'Black',
    'Navy',
    'White',
    'Charcoal',
    'Oatmeal',
    'Olive',
    'Khaki',
    'Ivory',
  ];

  static const List<String> _secondaryColors = [
    'Slate',
    'Forest',
    'Terracotta',
    'Sky Blue',
    'Sand',
    'Burgundy',
    'Sage',
    'Coral',
  ];

  static const _menSpecs = <(String id, String title, String desc, double price, String img, double rating)>[
    ('11111111-1111-4111-8111-111111111105', 'Heavyweight Pima Crew Tee', '240gsm combed Peruvian Pima cotton tee with bound collar and boxy everyday drape.', 34.00, 'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=600', 4.60),
    ('11111111-1111-4111-8111-111111111106', 'Selvedge Denim Overshirt', 'Indigo rope-dyed 11oz denim shacket with dual chest pockets and corozo buttons.', 92.00, 'https://images.unsplash.com/photo-1576566588028-4147f3842f27?w=600', 4.40),
    ('11111111-1111-4111-8111-111111111107', 'Linen Camp Collar Shirt', 'Airy European linen short-sleeve camp shirt tailored for warm-weather layering.', 62.00, 'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?w=600', 4.70),
    ('11111111-1111-4111-8111-111111111108', 'Brushed Flannel Workshirt', 'Double-brushed yarn-dyed cotton flannel with gusseted hem and utility pockets.', 64.00, 'https://images.unsplash.com/photo-1602810318383-e386cc2a3ccf?w=600', 4.30),
    ('11111111-1111-4111-8111-111111111109', 'Waffle Henley Long Sleeve', 'Thermal honeycomb cotton henley featuring a three-button placket and ribbed cuffs.', 46.00, 'https://images.unsplash.com/photo-1583743814966-8936f5b7be1a?w=600', 4.20),
    ('11111111-1111-4111-8111-111111111110', 'Tailored Wool Blend Blazer', 'Unstructured hopsack wool-blend blazer with patch pockets and half-butterfly lining.', 185.00, 'https://images.unsplash.com/photo-1507679799987-c73779587ccf?w=600', 4.80),
    ('11111111-1111-4111-8111-111111111111', 'Relaxed Pleated Wool Trouser', 'Single-pleat drape trouser cut from crisp Italian virgin wool with side adjusters.', 118.00, 'https://images.unsplash.com/photo-1473966968600-fa801b869a1a?w=600', 4.50),
    ('11111111-1111-4111-8111-111111111112', 'Loopback French Terry Hoodie', '420gsm organic cotton fleece pullover hoodie with cross-grain side panels.', 74.00, 'https://images.unsplash.com/photo-1556821840-3a63f95609a7?w=600', 4.70),
    ('11111111-1111-4111-8111-111111111113', 'Quarter-Zip Merino Pullover', 'Midweight ribbed-collar quarter-zip sweater knitted from extra-fine merino wool.', 94.00, 'https://images.unsplash.com/photo-1620799140408-edc6dcb6d633?w=600', 4.60),
    ('11111111-1111-4111-8111-111111111114', 'Ripstop Cargo Utility Pant', 'Articulated knee cotton ripstop cargo trousers with concealed snap bellows pockets.', 78.00, 'https://images.unsplash.com/photo-1542272604-787c3835535d?w=600', 4.10),
    ('11111111-1111-4111-8111-111111111115', 'Raw Tapered Japanese Denim', '13.5oz Kaihara mill stretch denim in clean dark rinse with copper hardware.', 112.00, 'https://images.unsplash.com/photo-1541099649105-f69ad21f3246?w=600', 4.80),
    ('11111111-1111-4111-8111-111111111116', 'Quilted Ripstop Bomber Jacket', 'Recycled PrimaLoft insulated flight bomber with matte water-resistant nylon shell.', 142.00, 'https://images.unsplash.com/photo-1551028719-00167b16eac5?w=600', 4.60),
    ('11111111-1111-4111-8111-111111111117', 'Double-Faced Wool Overcoat', 'Full-length tailored topcoat crafted in soft double-faced Melton wool.', 245.00, 'https://images.unsplash.com/photo-1539533018447-63fcce2678e3?w=600', 4.90),
    ('11111111-1111-4111-8111-111111111118', 'Organic Pique Knit Polo', 'Breathable textured cotton pique polo with flat-knit collar and two-button placket.', 48.00, 'https://images.unsplash.com/photo-1586363104862-3a5e2ab60d99?w=600', 4.40),
    ('11111111-1111-4111-8111-111111111119', 'Linen Drawstring Lounge Short', '7-inch inseam stonewashed linen shorts with elasticated waist and cotton drawcord.', 44.00, 'https://images.unsplash.com/photo-1591195853828-11db59a44f6b?w=600', 4.30),
    ('11111111-1111-4111-8111-111111111120', 'Technical Stretch Golf Short', 'Four-way stretch moisture-wicking tailored shorts with silicone shirt-grip waistband.', 56.00, 'https://images.unsplash.com/photo-1591195853828-11db59a44f6b?w=600', 4.20),
    ('11111111-1111-4111-8111-111111111121', 'Garment-Dyed Raglan Sweatshirt', 'Vintage-washed 380gsm French terry crewneck sweatshirt with flatlock seams.', 66.00, 'https://images.unsplash.com/photo-1578587018452-892bacefd3f2?w=600', 4.50),
    ('11111111-1111-4111-8111-111111111122', 'Corduroy Chore Coat', '8-wale cotton corduroy work coat with horn buttons and interior phone pocket.', 134.00, 'https://images.unsplash.com/photo-1551028719-00167b16eac5?w=600', 4.70),
    ('11111111-1111-4111-8111-111111111123', 'Lightweight Packable Rain Anorak', 'Seam-sealed 3-layer breathable waterproof shell that packs into its front pouch.', 115.00, 'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=600', 4.50),
    ('11111111-1111-4111-8111-111111111124', 'Cashmere Silk Mockneck Knit', 'Fine-gauge luxury cashmere-silk blend mockneck ideal beneath tailored outerwear.', 148.00, 'https://images.unsplash.com/photo-1620799140408-edc6dcb6d633?w=600', 4.80),
    ('11111111-1111-4111-8111-111111111125', 'Striped Poplin Dress Shirt', 'Two-ply crisp 100s Egyptian cotton poplin dress shirt with Bengal stripe weave.', 72.00, 'https://images.unsplash.com/photo-1602810318383-e386cc2a3ccf?w=600', 4.40),
    ('11111111-1111-4111-8111-111111111126', 'Chambray Utility Button-Down', 'Light indigo cotton chambray shirt triple-stitched for casual durability.', 58.00, 'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?w=600', 4.30),
    ('11111111-1111-4111-8111-111111111127', 'Fleece-Lined Sherpa Trucker', 'Rigid cotton canvas trucker jacket with plush shearling fleece collar and body.', 149.00, 'https://images.unsplash.com/photo-1551028719-00167b16eac5?w=600', 4.60),
    ('11111111-1111-4111-8111-111111111128', 'Athletic Tech Tapered Jogger', 'Scuba-knit interlock jogger pants with zippered side pockets and ankle cuffs.', 62.00, 'https://images.unsplash.com/photo-1552902865-b72c031ac5ea?w=600', 4.40),
    ('11111111-1111-4111-8111-111111111129', 'Relaxed Wide-Leg Linen Pant', 'Breathable linen-cotton blend trousers with crisp center crease and relaxed leg.', 76.00, 'https://images.unsplash.com/photo-1473966968600-fa801b869a1a?w=600', 4.50),
    ('11111111-1111-4111-8111-111111111130', 'Drop-Shoulder Boxy Hoodie', 'Super-heavyweight 480gsm brushed fleece hoodie with double-lined hood.', 82.00, 'https://images.unsplash.com/photo-1556821840-3a63f95609a7?w=600', 4.70),
    ('11111111-1111-4111-8111-111111111131', 'Cable-Knit Fisherman Cardigan', 'Chunky organic cotton-wool shawl collar cardigan knit in traditional Aran stitch.', 128.00, 'https://images.unsplash.com/photo-1620799140408-edc6dcb6d633?w=600', 4.80),
    ('11111111-1111-4111-8111-111111111132', 'Quilted Insulated Puffer Vest', '700-fill recycled down layering gilet with brushed tricot handwarmer pockets.', 98.00, 'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=600', 4.50),
    ('11111111-1111-4111-8111-111111111133', 'Suede Harrington Jacket', 'Supple matte goat-suede blouson with two-way brass zip and tartan lining.', 295.00, 'https://images.unsplash.com/photo-1551028719-00167b16eac5?w=600', 4.90),
    ('11111111-1111-4111-8111-111111111134', 'Slub Cotton Pocket Tee', 'Textured slub-yarn organic cotton t-shirt with reinforced chest pocket.', 29.00, 'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=600', 4.20),
    ('11111111-1111-4111-8111-111111111135', 'Merino Wool Knit Polo', 'Long-sleeve silky merino knit polo with full-fashioned raglan shoulders.', 88.00, 'https://images.unsplash.com/photo-1586363104862-3a5e2ab60d99?w=600', 4.60),
    ('11111111-1111-4111-8111-111111111136', 'Straight-Fit Vintage Jeans', 'Enzyme-washed 12.5oz cotton denim in classic mid-blue straight silhouette.', 95.00, 'https://images.unsplash.com/photo-1542272604-787c3835535d?w=600', 4.40),
    ('11111111-1111-4111-8111-111111111137', 'Brush-Back Fleece Track Pant', 'Tapered lounge sweatpants with stitched pintuck front and embroidered logo.', 54.00, 'https://images.unsplash.com/photo-1552902865-b72c031ac5ea?w=600', 4.30),
    ('11111111-1111-4111-8111-111111111138', 'Tartan Cotton Sleep Pant', 'Soft twill yarn-dyed tartan pajama trousers with functional fly and drawstring.', 39.00, 'https://images.unsplash.com/photo-1473966968600-fa801b869a1a?w=600', 4.10),
    ('11111111-1111-4111-8111-111111111139', 'Performance Compression Tee', 'Seamless four-way stretch base-layer training top with laser-cut ventilation.', 38.00, 'https://images.unsplash.com/photo-1583743814966-8936f5b7be1a?w=600', 4.50),
    ('11111111-1111-4111-8111-111111111140', 'Double-Breasted Trench Coat', 'Water-repellent cotton gabardine mac coat with storm belt and horn buttons.', 220.00, 'https://images.unsplash.com/photo-1539533018447-63fcce2678e3?w=600', 4.80),
    ('11111111-1111-4111-8111-111111111141', 'Mandarin Collar Linen Shirt', 'Minimalist band-collar shirt in stonewashed coastal linen for clean tailoring.', 60.00, 'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?w=600', 4.50),
    ('11111111-1111-4111-8111-111111111142', 'Padded Down Parka Coat', 'Sub-zero expedition parka with detachable faux-fur hood trim and storm cuffs.', 235.00, 'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=600', 4.70),
    ('11111111-1111-4111-8111-111111111143', 'Full-Zip Fleece Track Jacket', 'Mock-neck athletic track top in brushed poly-cotton tricot with contrast piping.', 68.00, 'https://images.unsplash.com/photo-1578587018452-892bacefd3f2?w=600', 4.30),
    ('11111111-1111-4111-8111-111111111144', 'Moleskin Overshirt Jacket', 'Velvety Portuguese brushed cotton moleskin overshirt in rich earth tones.', 96.00, 'https://images.unsplash.com/photo-1576566588028-4147f3842f27?w=600', 4.60),
    ('11111111-1111-4111-8111-111111111145', 'Twill Chino Utility Short', '8-inch mid-thigh stretch twill shorts garment-washed for broken-in softness.', 49.00, 'https://images.unsplash.com/photo-1591195853828-11db59a44f6b?w=600', 4.40),
    ('11111111-1111-4111-8111-111111111146', 'Silk-Blend Tuxedo Shirt', 'Crisp bib-front formal evening shirt with French cuffs and hidden placket.', 98.00, 'https://images.unsplash.com/photo-1602810318383-e386cc2a3ccf?w=600', 4.70),
    ('11111111-1111-4111-8111-111111111147', 'Ribbed Cotton Tank Three-Pack', 'Soft modal-cotton ribbed undershirts tailored for breathable everyday comfort.', 32.00, 'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=600', 4.30),
    ('11111111-1111-4111-8111-111111111148', 'Checkered Wool Suit Trouser', 'Subtle Prince of Wales check trousers with tailored taper and heel tape.', 110.00, 'https://images.unsplash.com/photo-1507679799987-c73779587ccf?w=600', 4.60),
    ('11111111-1111-4111-8111-111111111149', 'Waterproof Trail Windbreaker', 'Ultralight ripstop running shell with underarm vents and reflective trim.', 84.00, 'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=600', 4.40),
    ('11111111-1111-4111-8111-111111111150', 'Washed Leather Moto Jacket', 'Drum-dyed full-grain lambskin biker jacket with asymmetric zip and snap lapels.', 340.00, 'https://images.unsplash.com/photo-1551028719-00167b16eac5?w=600', 4.90),
  ];

  static const _womenSpecs = <(String id, String title, String desc, double price, String img, double rating)>[
    ('22222222-2222-4222-8222-222222222205', 'Silk Bias-Cut Slip Dress', 'Lustrous 19-momme mulberry silk slip dress with adjustable spaghetti straps.', 128.00, 'https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=600', 4.80),
    ('22222222-2222-4222-8222-222222222206', 'Belted Wool Wrap Coat', 'Handmade double-faced virgin wool wrap coat with wide notched lapel and tie belt.', 240.00, 'https://images.unsplash.com/photo-1544022613-e87ca75a784a?w=600', 4.90),
    ('22222222-2222-4222-8222-222222222207', 'Organic Poplin Crisp Shirt', 'Relaxed boyfriend-cut cotton poplin button-down with dropped shoulder.', 64.00, 'https://images.unsplash.com/photo-1551163943-3f6a855d1153?w=600', 4.60),
    ('22222222-2222-4222-8222-222222222208', 'Pleated Satin Midi Skirt', 'High-waisted accordion-pleated fluid satin skirt with concealed side zip.', 76.00, 'https://images.unsplash.com/photo-1583496661160-fb5886a0aaaa?w=600', 4.50),
    ('22222222-2222-4222-8222-222222222209', 'High-Waisted Straight Jeans', 'Vintage non-stretch 100% organic cotton denim with flattering straight leg.', 94.00, 'https://images.unsplash.com/photo-1541099649105-f69ad21f3246?w=600', 4.70),
    ('22222222-2222-4222-8222-222222222210', 'Cropped Merino Knit Sweater', 'Boxy fisherman-rib crewneck jumper in 100% extra-fine Australian merino.', 89.00, 'https://images.unsplash.com/photo-1434389677669-e08b4cac3105?w=600', 4.60),
    ('22222222-2222-4222-8222-222222222211', 'Tailored Double-Breasted Blazer', 'Structured linen-viscose blazer with tortoiseshell buttons and welt pockets.', 148.00, 'https://images.unsplash.com/photo-1591369822096-ffd140ec948f?w=600', 4.80),
    ('22222222-2222-4222-8222-222222222212', 'Sculpt Seamless Yoga Legging', 'High-compression buttery matte nylon leggings with zero front seam.', 58.00, 'https://images.unsplash.com/photo-1506629082955-511b1aa562c8?w=600', 4.70),
    ('22222222-2222-4222-8222-222222222213', 'Longline Sculpt Sports Bra', 'Medium-support cross-back studio bra in breathable brushed interlock knit.', 42.00, 'https://images.unsplash.com/photo-1518611012118-696072aa579a?w=600', 4.50),
    ('22222222-2222-4222-8222-222222222214', 'Floral Tiered Maxi Sundress', 'Smocked-bodice airy cotton voile tiered dress in botanical meadow print.', 88.00, 'https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=600', 4.60),
    ('22222222-2222-4222-8222-222222222215', 'Ribbed Modal Mockneck Top', 'Second-skin stretch beechwood modal long-sleeve fitted base layer.', 36.00, 'https://images.unsplash.com/photo-1503342217505-b0a15ec3261c?w=600', 4.40),
    ('22222222-2222-4222-8222-222222222216', 'Wide-Leg Linen Culottes', 'Cropped ankle-length relaxed linen trousers with elastic back waistband.', 68.00, 'https://images.unsplash.com/photo-1594633312681-425c7b97ccd1?w=600', 4.50),
    ('22222222-2222-4222-8222-222222222217', 'Quilted Short Puffer Jacket', 'Featherless recycled down cropped puffer coat with stand funnel collar.', 124.00, 'https://images.unsplash.com/photo-1544022613-e87ca75a784a?w=600', 4.70),
    ('22222222-2222-4222-8222-222222222218', 'Puff-Sleeve Linen Blouse', 'Romantic square-neck European flax blouse with elasticated puff sleeves.', 62.00, 'https://images.unsplash.com/photo-1551163943-3f6a855d1153?w=600', 4.60),
    ('22222222-2222-4222-8222-222222222219', 'A-Line Cotton Utility Skirt', 'Knee-length heavyweight organic twill skirt with contrast topstitching.', 64.00, 'https://images.unsplash.com/photo-1583496661160-fb5886a0aaaa?w=600', 4.30),
    ('22222222-2222-4222-8222-222222222220', 'Cashmere Turtleneck Tunic', 'Relaxed side-slit pure Mongolian cashmere sweater with rolled neck.', 158.00, 'https://images.unsplash.com/photo-1434389677669-e08b4cac3105?w=600', 4.90),
    ('22222222-2222-4222-8222-222222222221', 'Belted Utility Jumpsuit', 'Garment-washed Tencel twill short-sleeve boiler jumpsuit with waist tie.', 114.00, 'https://images.unsplash.com/photo-1515886657613-9f3515b0c78f?w=600', 4.50),
    ('22222222-2222-4222-8222-222222222222', 'High-Rise Tailored Denim Short', '5-inch relaxed A-line denim shorts with raw hem and vintage wash.', 52.00, 'https://images.unsplash.com/photo-1541099649105-f69ad21f3246?w=600', 4.20),
    ('22222222-2222-4222-8222-222222222223', 'Cropped Denim Jacket', 'Classic rigid indigo cotton trucker jacket cut slightly cropped at waist.', 98.00, 'https://images.unsplash.com/photo-1544022613-e87ca75a784a?w=600', 4.60),
    ('22222222-2222-4222-8222-222222222224', 'Wrap-Front Knit Bodysuit', 'Soft bamboo-jersey wrap bodysuit with snap gusset and slim long sleeves.', 46.00, 'https://images.unsplash.com/photo-1503342217505-b0a15ec3261c?w=600', 4.40),
    ('22222222-2222-4222-8222-222222222225', 'Satin Cowl-Neck Camisole', 'Drape-front matte crepe satin cami with bias hem for desk-to-dinner looks.', 48.00, 'https://images.unsplash.com/photo-1564257631407-4deb1f99d992?w=600', 4.50),
    ('22222222-2222-4222-8222-222222222226', 'Oversized Boucle Knit Cardigan', 'Textured alpaca-blend relaxed cardigan with deep patch pockets.', 112.00, 'https://images.unsplash.com/photo-1434389677669-e08b4cac3105?w=600', 4.70),
    ('22222222-2222-4222-8222-222222222227', 'Tailored Pleated Mini Skort', 'Preppy wool-blend pleated wrap skort with hidden inner shorts.', 58.00, 'https://images.unsplash.com/photo-1583496661160-fb5886a0aaaa?w=600', 4.30),
    ('22222222-2222-4222-8222-222222222228', 'Ribbed Racerback Tank Duo', 'Heavyweight organic cotton-elastane racerback tanks built for layering.', 34.00, 'https://images.unsplash.com/photo-1503342217505-b0a15ec3261c?w=600', 4.60),
    ('22222222-2222-4222-8222-222222222229', 'Faux-Shearling Teddy Coat', 'Plush curly borg fleece mid-length cocoon coat with satin lining.', 156.00, 'https://images.unsplash.com/photo-1544022613-e87ca75a784a?w=600', 4.70),
    ('22222222-2222-4222-8222-222222222230', 'Velvet Evening Cocktail Dress', 'Rich stretch silk-velvet wrap midi dress with fluted three-quarter sleeves.', 142.00, 'https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=600', 4.80),
    ('22222222-2222-4222-8222-222222222231', 'Cotton Fleece Lounger Set', 'Relaxed boxy sweatshirt and drawstring jogger co-ord in organic fleece.', 86.00, 'https://images.unsplash.com/photo-1515886657613-9f3515b0c78f?w=600', 4.50),
    ('22222222-2222-4222-8222-222222222232', 'High-Neck Broderie Blouse', 'Delicate cotton eyelet lace blouse with keyhole back button closure.', 68.00, 'https://images.unsplash.com/photo-1551163943-3f6a855d1153?w=600', 4.60),
    ('22222222-2222-4222-8222-222222222233', 'Leather Biker Moto Jacket', 'Supple buttery lambskin moto coat with silver zippers and belted hem.', 285.00, 'https://images.unsplash.com/photo-1551028719-00167b16eac5?w=600', 4.90),
    ('22222222-2222-4222-8222-222222222234', 'Wide-Leg Palazzo Lounge Pant', 'Fluid bamboo-viscose drape trousers with fold-over comfort waistband.', 59.00, 'https://images.unsplash.com/photo-1594633312681-425c7b97ccd1?w=600', 4.40),
    ('22222222-2222-4222-8222-222222222235', 'Sleeveless Tailored Waistcoat', 'Single-breasted linen blend vest with adjustable back cinch tab.', 66.00, 'https://images.unsplash.com/photo-1591369822096-ffd140ec948f?w=600', 4.50),
    ('22222222-2222-4222-8222-222222222236', 'Jersey Wrap Ballet Top', 'Long-sleeve tie-waist soft cotton modal top inspired by studio warm-ups.', 44.00, 'https://images.unsplash.com/photo-1564257631407-4deb1f99d992?w=600', 4.50),
    ('22222222-2222-4222-8222-222222222237', 'Storm-Flap Waterproof Trench', 'Classic tailored rain trench in bonded water-resistant twill.', 168.00, 'https://images.unsplash.com/photo-1539533018447-63fcce2678e3?w=600', 4.80),
    ('22222222-2222-4222-8222-222222222238', 'Flared Ribbed Knit Pant', 'Pull-on space-dye stretch knit trousers with gentle flare below knee.', 64.00, 'https://images.unsplash.com/photo-1506629082955-511b1aa562c8?w=600', 4.30),
    ('22222222-2222-4222-8222-222222222239', 'Shirtwaist Striped Midi Dress', 'Crisp cotton-poplin shirt dress with removable braided rope waist belt.', 84.00, 'https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=600', 4.60),
    ('22222222-2222-4222-8222-222222222240', 'Fleece Quarter-Zip Pullover', 'Cosy high-pile micro-fleece pullover with stand collar and kangaroo pocket.', 69.00, 'https://images.unsplash.com/photo-1556821840-3a63f95609a7?w=600', 4.60),
    ('22222222-2222-4222-8222-222222222241', 'Merino Wool Midi Sweater Dress', 'Body-skimming ribbed fine merino midi dress with side slit hem.', 118.00, 'https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=600', 4.70),
    ('22222222-2222-4222-8222-222222222242', 'High-Waisted Cargo Linen Pant', 'Relaxed tapered linen utility pants with cuffed hems and side cargo pockets.', 78.00, 'https://images.unsplash.com/photo-1594633312681-425c7b97ccd1?w=600', 4.40),
    ('22222222-2222-4222-8222-222222222243', 'Padded Reversible Quilted Liner', 'Collarless onion-quilted lightweight jacket reversible to smooth matte shell.', 104.00, 'https://images.unsplash.com/photo-1544022613-e87ca75a784a?w=600', 4.60),
    ('22222222-2222-4222-8222-222222222244', 'Sculpted Off-Shoulder Top', 'Double-lined stretch jersey asymmetric neckline fitted evening top.', 49.00, 'https://images.unsplash.com/photo-1564257631407-4deb1f99d992?w=600', 4.50),
    ('22222222-2222-4222-8222-222222222245', 'Organic Cotton Piped Pajama Set', 'Breathable sateen weave button-up shirt and relaxed trouser sleepwear set.', 74.00, 'https://images.unsplash.com/photo-1515886657613-9f3515b0c78f?w=600', 4.80),
    ('22222222-2222-4222-8222-222222222246', 'Chunky Cable-Knit Jumper', 'Relaxed drop-shoulder heritage cable knit sweater in soft cotton-alpaca.', 98.00, 'https://images.unsplash.com/photo-1434389677669-e08b4cac3105?w=600', 4.70),
    ('22222222-2222-4222-8222-222222222247', 'Drawstring Tennis Pleated Dress', 'Moisture-wicking A-line court dress with built-in ball shorties.', 79.00, 'https://images.unsplash.com/photo-1518611012118-696072aa579a?w=600', 4.60),
    ('22222222-2222-4222-8222-222222222248', 'Cropped Tailored Wool Trouser', 'Cigarette-cut stretch wool-blend ankle pants for polished office wear.', 88.00, 'https://images.unsplash.com/photo-1591369822096-ffd140ec948f?w=600', 4.50),
    ('22222222-2222-4222-8222-222222222249', 'Chambray Tied Shirt Dress', 'Washed light-indigo chambray relaxed A-line mini dress with roll sleeves.', 72.00, 'https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=600', 4.40),
    ('22222222-2222-4222-8222-222222222250', 'Longline Insulated Down Parka', 'Below-the-knee thermal winter coat with storm hood and two-way zip.', 225.00, 'https://images.unsplash.com/photo-1539533018447-63fcce2678e3?w=600', 4.90),
  ];

  static const _kidsSpecs = <(String id, String title, String desc, double price, String img, double rating)>[
    ('33333333-3333-4333-8333-333333333305', 'Graphic Dino Organic Tee', '100% GOTS organic jersey tee featuring water-based dinosaur illustration.', 22.00, 'https://images.unsplash.com/photo-1503919545889-aef636e10ad4?w=600', 4.70),
    ('33333333-3333-4333-8333-333333333306', 'Soft Denim Pull-On Jogger', 'Stretch cotton-blend indigo joggers with ribbed ankle cuffs and mock fly.', 32.00, 'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?w=600', 4.60),
    ('33333333-3333-4333-8333-333333333307', 'Fleece Zip-Up Track Hoodie', 'Cozy brushed fleece zip hoodie with chin protector and split kangaroo pocket.', 36.00, 'https://images.unsplash.com/photo-1519457431-44ccd64a579b?w=600', 4.80),
    ('33333333-3333-4333-8333-333333333308', 'Cotton Gingham Smock Dress', 'Breathable yarn-dyed gingham cotton sundress with flutter ruffle straps.', 38.00, 'https://images.unsplash.com/photo-1518831959646-742c3a14ebf7?w=600', 4.70),
    ('33333333-3333-4333-8333-333333333309', 'Waterproof Hooded Raincoat', 'PU-coated seam-welded rain slicker lined in soft striped cotton jersey.', 54.00, 'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?w=600', 4.90),
    ('33333333-3333-4333-8333-333333333310', 'French Terry Sweatshort', 'Pull-on play shorts in soft organic loopback cotton with deep pockets.', 24.00, 'https://images.unsplash.com/photo-1503919545889-aef636e10ad4?w=600', 4.50),
    ('33333333-3333-4333-8333-333333333311', 'Cable Knit School Cardigan', 'Soft combed-cotton button-up cardigan built for layering over uniforms.', 42.00, 'https://images.unsplash.com/photo-1519457431-44ccd64a579b?w=600', 4.60),
    ('33333333-3333-4333-8333-333333333312', 'Two-Pack Organic Leggings', 'Stretch cotton-jersey everyday leggings with gentle covered elastic waist.', 28.00, 'https://images.unsplash.com/photo-1518831959646-742c3a14ebf7?w=600', 4.70),
    ('33333333-3333-4333-8333-333333333313', 'Flannel Plaid Overshirt', 'Super-soft brushed cotton plaid shirt with snap buttons for easy dressing.', 34.00, 'https://images.unsplash.com/photo-1503919545889-aef636e10ad4?w=600', 4.50),
    ('33333333-3333-4333-8333-333333333314', 'Sherpa-Lined Fleece Vest', 'Warm teddy-fleece layering gilet with bound armholes and zip pockets.', 39.00, 'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?w=600', 4.60),
    ('33333333-3333-4333-8333-333333333315', 'Twill Cargo Play Pant', 'Reinforced double-knee cotton twill cargo trousers for outdoor adventures.', 36.00, 'https://images.unsplash.com/photo-1519457431-44ccd64a579b?w=600', 4.40),
    ('33333333-3333-4333-8333-333333333316', 'Starry Knit Sleepwear Set', 'Snug-fit 100% organic rib cotton two-piece bedtime pajama set.', 32.00, 'https://images.unsplash.com/photo-1518831959646-742c3a14ebf7?w=600', 4.80),
    ('33333333-3333-4333-8333-333333333317', 'Tulle Sparkle Party Dress', 'Soft cotton-bodice celebration dress with triple-layer soft tulle skirt.', 52.00, 'https://images.unsplash.com/photo-1518831959646-742c3a14ebf7?w=600', 4.70),
    ('33333333-3333-4333-8333-333333333318', 'Classic Chino Uniform Short', 'Adjustable-waist stain-resistant twill shorts tailored for active days.', 26.00, 'https://images.unsplash.com/photo-1503919545889-aef636e10ad4?w=600', 4.30),
    ('33333333-3333-4333-8333-333333333319', 'Colorblock Windbreaker Coat', 'Lightweight mesh-lined shell jacket with elastic cuffs and reflective badge.', 46.00, 'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?w=600', 4.60),
    ('33333333-3333-4333-8333-333333333320', 'Pique Cotton Polo Shirt', 'Soft honeycomb organic pique polo with ribbed collar and side vents.', 25.00, 'https://images.unsplash.com/photo-1503919545889-aef636e10ad4?w=600', 4.50),
    ('33333333-3333-4333-8333-333333333321', 'Ribbed Cotton Knit Romper', 'One-piece stretch rib cotton playsuit with wooden shoulder buttons.', 34.00, 'https://images.unsplash.com/photo-1519457431-44ccd64a579b?w=600', 4.80),
    ('33333333-3333-4333-8333-333333333322', 'Washed Denim Trucker Jacket', 'Broken-in stretch denim jacket with snap closures and soft jersey sleeves.', 48.00, 'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?w=600', 4.70),
    ('33333333-3333-4333-8333-333333333323', 'Brushed Fleece Sweatpant', 'Plush everyday track pants with drawstring waist and cuffed ankles.', 29.00, 'https://images.unsplash.com/photo-1519457431-44ccd64a579b?w=600', 4.60),
    ('33333333-3333-4333-8333-333333333324', 'Floral Corduroy Jumper Dress', 'Soft pinwale floral corduroy apron dress easy to layer over tees.', 42.00, 'https://images.unsplash.com/photo-1518831959646-742c3a14ebf7?w=600', 4.70),
    ('33333333-3333-4333-8333-333333333325', 'UPF50 Rashguard Swim Top', 'Quick-dry sun-protective long-sleeve surf shirt in chlorine-safe fabric.', 28.00, 'https://images.unsplash.com/photo-1503919545889-aef636e10ad4?w=600', 4.80),
    ('33333333-3333-4333-8333-333333333326', 'Board Swim Trunks', 'Quick-drying recycled swim shorts with mesh liner and drawstring waist.', 24.00, 'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?w=600', 4.50),
    ('33333333-3333-4333-8333-333333333327', 'Striped Crewneck Sweater', 'Chunky organic cotton knit pullover in cheerful colorblock stripes.', 39.00, 'https://images.unsplash.com/photo-1519457431-44ccd64a579b?w=600', 4.60),
    ('33333333-3333-4333-8333-333333333328', 'Adjustable Denim Overall', 'Classic soft denim bib dungarees with rollable cuffs to grow with kids.', 46.00, 'https://images.unsplash.com/photo-1519457431-44ccd64a579b?w=600', 4.80),
    ('33333333-3333-4333-8333-333333333329', 'Pointelle Cotton Cardigan', 'Lightweight open-knit cotton bolero cardigan for spring celebrations.', 36.00, 'https://images.unsplash.com/photo-1518831959646-742c3a14ebf7?w=600', 4.50),
    ('33333333-3333-4333-8333-333333333330', 'Thermal Waffle Base Set', 'Breathable cotton waffle-knit long johns top and pant cold-weather set.', 35.00, 'https://images.unsplash.com/photo-1503919545889-aef636e10ad4?w=600', 4.70),
    ('33333333-3333-4333-8333-333333333331', 'Oxford Button-Down Shirt', 'Soft brushed cotton Oxford shirt tailored for family occasions and school.', 34.00, 'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?w=600', 4.40),
    ('33333333-3333-4333-8333-333333333332', 'Tiered Chambray Skirt', 'Pull-on lightweight chambray twirl skirt with soft elastic waistband.', 29.00, 'https://images.unsplash.com/photo-1518831959646-742c3a14ebf7?w=600', 4.60),
    ('33333333-3333-4333-8333-333333333333', 'Fleece-Lined Snow Suit Bib', 'Waterproof insulated winter overalls with reinforced knees and boot gaiters.', 78.00, 'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?w=600', 4.90),
    ('33333333-3333-4333-8333-333333333334', 'Varsity Chenille Sweatshirt', 'Retro raglan-sleeve fleece pullover with soft chenille varsity patch.', 38.00, 'https://images.unsplash.com/photo-1519457431-44ccd64a579b?w=600', 4.60),
    ('33333333-3333-4333-8333-333333333335', 'Organic Cotton Three-Pack Tees', 'Crewneck everyday solid and heathered tees in extra-soft jersey.', 30.00, 'https://images.unsplash.com/photo-1503919545889-aef636e10ad4?w=600', 4.70),
    ('33333333-3333-4333-8333-333333333336', 'Linen Summer Shirt & Short', 'Coordinated breathable flax-cotton camp shirt and drawstring shorts set.', 48.00, 'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?w=600', 4.70),
    ('33333333-3333-4333-8333-333333333337', 'Hooded Towel Poncho', 'Absorbent organic Turkish terry beach cover-up with cozy kangaroo pocket.', 32.00, 'https://images.unsplash.com/photo-1518831959646-742c3a14ebf7?w=600', 4.80),
    ('33333333-3333-4333-8333-333333333338', 'Pleated Uniform Skort', 'Wrinkle-resistant twill box-pleat skirt with built-in bike shorts.', 28.00, 'https://images.unsplash.com/photo-1518831959646-742c3a14ebf7?w=600', 4.40),
    ('33333333-3333-4333-8333-333333333339', 'Padded Sherpa Bomber Jacket', 'Reversible quilted nylon and plush sherpa flight jacket for chilly mornings.', 56.00, 'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?w=600', 4.70),
    ('33333333-3333-4333-8333-333333333340', 'Stretch Skinny Twill Pant', 'Super-flex cotton twill trousers with internal adjustable button waist.', 34.00, 'https://images.unsplash.com/photo-1519457431-44ccd64a579b?w=600', 4.30),
    ('33333333-3333-4333-8333-333333333341', 'Embroidered Peasant Blouse', 'Boho cotton voile blouse with floral folk embroidery and elastic cuffs.', 36.00, 'https://images.unsplash.com/photo-1518831959646-742c3a14ebf7?w=600', 4.60),
    ('33333333-3333-4333-8333-333333333342', 'Raglan Baseball Henley', 'Contrast three-quarter sleeve cotton jersey henley built for active play.', 24.00, 'https://images.unsplash.com/photo-1503919545889-aef636e10ad4?w=600', 4.50),
    ('33333333-3333-4333-8333-333333333343', 'Velour Zip Hoodie & Pant Set', 'Plush cotton-blend velour two-piece loungewear co-ord set.', 45.00, 'https://images.unsplash.com/photo-1519457431-44ccd64a579b?w=600', 4.60),
    ('33333333-3333-4333-8333-333333333344', 'Quilted Sweatshirt Pullover', 'Diamond-quilted double-knit organic cotton crewneck with raglan sleeves.', 35.00, 'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?w=600', 4.50),
    ('33333333-3333-4333-8333-333333333345', 'Tailored Linen Suit Blazer', 'Lightweight notched-lapel boys linen blazer for special celebrations.', 68.00, 'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?w=600', 4.80),
    ('33333333-3333-4333-8333-333333333346', 'Printed Jersey Play Dress', 'Long-sleeve twirl skater dress in soft organic cotton with pocket.', 32.00, 'https://images.unsplash.com/photo-1518831959646-742c3a14ebf7?w=600', 4.70),
    ('33333333-3333-4333-8333-333333333347', 'Fleece Ear-Hooded Pram Suit', 'All-in-one footed fleece bunting with fold-over mittens for little ones.', 49.00, 'https://images.unsplash.com/photo-1519457431-44ccd64a579b?w=600', 4.90),
    ('33333333-3333-4333-8333-333333333348', 'Quick-Dry Gym Athletic Short', 'Lightweight perforated mesh training shorts with soft elastic waist.', 22.00, 'https://images.unsplash.com/photo-1503919545889-aef636e10ad4?w=600', 4.40),
    ('33333333-3333-4333-8333-333333333349', 'Wool-Blend Pea Coat', 'Double-breasted tailored winter coat lined in smooth quilted satin.', 76.00, 'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?w=600', 4.80),
    ('33333333-3333-4333-8333-333333333350', 'Rainbow Striped Knit Sweater', 'Playful cheerful multi-stripe soft cotton-knit jumper with ribbed trim.', 38.00, 'https://images.unsplash.com/photo-1518831959646-742c3a14ebf7?w=600', 4.70),
  ];

  /**
   * Builds all 138 additional seeded products (`46` per category) with 3–4
   * size/colour SKU variants each.
   */
  static List<Product> createProducts() {
    return [
      ..._buildCategoryProducts(Category.men, _menSpecs),
      ..._buildCategoryProducts(Category.women, _womenSpecs),
      ..._buildCategoryProducts(Category.kids, _kidsSpecs),
    ];
  }

  static List<Product> _buildCategoryProducts(
    Category category,
    List<(String id, String title, String desc, double price, String img, double rating)>
        specs,
  ) {
    final isKids = category == Category.kids;
    final sizes = isKids
        ? const [
            ClothingSize.xs,
            ClothingSize.s,
            ClothingSize.m,
            ClothingSize.l,
          ]
        : const [
            ClothingSize.s,
            ClothingSize.m,
            ClothingSize.l,
            ClothingSize.xl,
          ];

    return [
      for (var i = 0; i < specs.length; i++)
        _buildProduct(
          category: category,
          seq: i + 1,
          spec: specs[i],
          sizes: sizes,
        ),
    ];
  }

  static Product _buildProduct({
    required Category category,
    required int seq,
    required (
      String id,
      String title,
      String desc,
      double price,
      String img,
      double rating,
    ) spec,
    required List<ClothingSize> sizes,
  }) {
    final (productId, title, desc, price, img, rating) = spec;
    final variantCount = seq.isEven ? 4 : 3;
    final primaryColor = _primaryColors[(seq - 1) % _primaryColors.length];
    final secondaryColor =
        _secondaryColors[(seq + 2) % _secondaryColors.length];
    final tag = category.dbValue.toLowerCase();

    final variants = List<ProductVariant>.generate(variantCount, (slotIdx) {
      final slot = slotIdx + 1;
      final size = sizes[slotIdx];
      final color = slot <= 2 ? primaryColor : secondaryColor;
      final stock = switch (slot) {
        4 when seq % 4 == 0 => 0,
        3 when seq % 3 == 0 => 3,
        1 => 8 + ((seq * 3) % 15),
        2 => 6 + ((seq * 5) % 18),
        3 => 4 + ((seq * 2) % 12),
        _ => 5 + (seq % 10),
      };
      return ProductVariant(
        variantId: 'v-exp-$tag-$seq-$slot',
        productId: productId,
        size: size,
        color: color,
        stockQty: stock,
      );
    });

    return Product(
      productId: productId,
      title: title,
      description: desc,
      price: price,
      category: category,
      imageUrl: img,
      averageRating: rating,
      variants: variants,
    );
  }
}
