-- FamilyFlow Mealplanner V1 seed data
-- Global food-first ingredient and supplement baseline.
-- Safe to run repeatedly after 003_familyflow_mealplanner_v1.sql.

-- =========================================================
-- Global ingredients
-- =========================================================

with seed (
  name,
  display_name,
  category,
  primary_component_type,
  secondary_component_tags,
  state_code,
  kcal_per_100g,
  protein_per_100g,
  carbs_per_100g,
  fat_per_100g,
  fiber_per_100g,
  sugar_per_100g,
  salt_per_100g,
  glycemic_index_level,
  satiety_level,
  protein_quality_level,
  micronutrient_density_level,
  longevity_tags,
  nutrient_tags,
  package_size_g
) as (
  values
    -- Protein
    ('Hähnchenbrust FR', 'Hähnchenbrust', 'Protein', 'PROTEIN', array['lean_protein','meal_prep'], 'FR', 110, 23.0, 0.0, 1.5, 0.0, 0.0, 0.18, 'low', 'high', 'high', 'medium', array['high_satiety'], array['protein','niacin','selenium'], 500),
    ('Putenbrust FR', 'Putenbrust', 'Protein', 'PROTEIN', array['lean_protein','meal_prep'], 'FR', 107, 24.0, 0.0, 1.2, 0.0, 0.0, 0.17, 'low', 'high', 'high', 'medium', array['high_satiety'], array['protein','b_vitamins','selenium'], 500),
    ('Rinderhack 5 % FR', 'Rinderhack 5 %', 'Protein', 'PROTEIN', array['lean_meat','iron'], 'FR', 137, 21.0, 0.0, 5.0, 0.0, 0.0, 0.18, 'low', 'high', 'high', 'medium', array['high_satiety'], array['protein','iron','zinc','b12'], 500),
    ('Rinderhack 10 % FR', 'Rinderhack 10 %', 'Protein', 'PROTEIN', array['meat','iron'], 'FR', 176, 20.0, 0.0, 10.0, 0.0, 0.0, 0.18, 'low', 'high', 'high', 'medium', array['high_satiety'], array['protein','iron','zinc','b12'], 500),
    ('Rindertatar FR', 'Rindertatar', 'Protein', 'PROTEIN', array['very_lean','iron'], 'FR', 112, 22.0, 0.0, 2.0, 0.0, 0.0, 0.16, 'low', 'high', 'high', 'medium', array['high_satiety'], array['protein','iron','zinc','b12'], 250),
    ('Rindersteak FR', 'Rindersteak', 'Protein', 'PROTEIN', array['iron','high_protein'], 'FR', 165, 21.5, 0.0, 8.0, 0.0, 0.0, 0.14, 'low', 'high', 'high', 'medium', array['high_satiety'], array['protein','iron','zinc','b12'], 300),
    ('Schweinefilet FR', 'Schweinefilet', 'Protein', 'PROTEIN', array['lean_protein'], 'FR', 110, 22.0, 0.0, 2.0, 0.0, 0.0, 0.15, 'low', 'high', 'high', 'medium', array['high_satiety'], array['protein','thiamin','selenium'], 500),
    ('Lachs FR', 'Lachs frisch', 'Protein', 'PROTEIN', array['fatty_fish','omega_3'], 'FR', 208, 20.0, 0.0, 13.0, 0.0, 0.0, 0.10, 'low', 'high', 'high', 'high', array['omega_3','anti_inflammatory'], array['protein','omega_3','vitamin_d','b12'], 300),
    ('Lachs TK', 'Lachs tiefgekühlt', 'Protein', 'PROTEIN', array['fatty_fish','omega_3','freezer'], 'TK', 208, 20.0, 0.0, 13.0, 0.0, 0.0, 0.10, 'low', 'high', 'high', 'high', array['omega_3','anti_inflammatory'], array['protein','omega_3','vitamin_d','b12'], 500),
    ('Kabeljau TK', 'Kabeljau', 'Protein', 'PROTEIN', array['lean_fish','freezer'], 'TK', 82, 18.0, 0.0, 0.7, 0.0, 0.0, 0.20, 'low', 'high', 'high', 'medium', array['high_satiety'], array['protein','iodine','selenium'], 400),
    ('Seelachs TK', 'Seelachs', 'Protein', 'PROTEIN', array['lean_fish','freezer'], 'TK', 77, 17.0, 0.0, 0.8, 0.0, 0.0, 0.20, 'low', 'high', 'high', 'medium', array['high_satiety'], array['protein','iodine','selenium'], 400),
    ('Garnelen TK', 'Garnelen', 'Protein', 'PROTEIN', array['lean_seafood','freezer'], 'TK', 85, 20.0, 0.2, 0.5, 0.0, 0.0, 0.45, 'low', 'high', 'high', 'medium', array['high_satiety'], array['protein','iodine','selenium'], 300),
    ('Thunfisch DO', 'Thunfisch in Wasser, abgetropft', 'Protein', 'PROTEIN', array['pantry','lean_fish'], 'DO', 116, 26.0, 0.0, 1.0, 0.0, 0.0, 0.80, 'low', 'high', 'high', 'medium', array['high_satiety'], array['protein','selenium','b12'], 150),
    ('Sardinen DO', 'Sardinen, abgetropft', 'Protein', 'PROTEIN', array['pantry','fatty_fish','omega_3'], 'DO', 208, 24.0, 0.0, 11.5, 0.0, 0.0, 0.75, 'low', 'high', 'high', 'high', array['omega_3','bone_health'], array['protein','omega_3','calcium','b12'], 125),
    ('Eier FR', 'Eier', 'Protein', 'PROTEIN', array['breakfast','complete_protein'], 'FR', 143, 12.6, 0.7, 9.5, 0.0, 0.4, 0.36, 'low', 'high', 'high', 'high', array['high_satiety'], array['protein','choline','selenium','b12'], 600),
    ('Eiklar FR', 'Eiklar', 'Protein', 'PROTEIN', array['lean_protein','breakfast'], 'FR', 52, 11.0, 0.7, 0.2, 0.0, 0.7, 0.40, 'low', 'high', 'high', 'low', array['high_satiety'], array['protein'], 500),
    ('Skyr FR', 'Skyr natur', 'Protein', 'PROTEIN', array['dairy','high_protein','breakfast'], 'FR', 63, 11.0, 4.0, 0.2, 0.0, 4.0, 0.10, 'low', 'high', 'high', 'medium', array['high_satiety','gut_friendly'], array['protein','calcium'], 500),
    ('Magerquark FR', 'Magerquark', 'Protein', 'PROTEIN', array['dairy','high_protein'], 'FR', 67, 12.0, 4.0, 0.3, 0.0, 4.0, 0.10, 'low', 'high', 'high', 'medium', array['high_satiety'], array['protein','calcium'], 500),
    ('Körniger Frischkäse FR', 'Körniger Frischkäse', 'Protein', 'PROTEIN', array['dairy','quick_protein'], 'FR', 98, 12.0, 3.0, 4.0, 0.0, 3.0, 0.90, 'low', 'high', 'high', 'medium', array['high_satiety'], array['protein','calcium'], 200),
    ('Griechischer Joghurt 2 % FR', 'Griechischer Joghurt 2 %', 'Protein', 'PROTEIN', array['dairy','breakfast'], 'FR', 73, 8.5, 3.8, 2.0, 0.0, 3.8, 0.10, 'low', 'medium', 'high', 'medium', array['gut_friendly'], array['protein','calcium'], 500),
    ('Griechischer Joghurt 10 % FR', 'Griechischer Joghurt 10 %', 'Protein', 'PROTEIN', array['dairy','higher_fat'], 'FR', 133, 6.5, 3.8, 10.0, 0.0, 3.8, 0.10, 'low', 'medium', 'high', 'medium', array['gut_friendly'], array['protein','calcium'], 500),
    ('Harzer Käse FR', 'Harzer Käse', 'Protein', 'PROTEIN', array['dairy','very_high_protein'], 'FR', 125, 30.0, 0.0, 0.5, 0.0, 0.0, 3.00, 'low', 'high', 'high', 'medium', array['high_satiety'], array['protein','calcium'], 200),
    ('Mozzarella Light FR', 'Mozzarella Light', 'Protein', 'PROTEIN', array['dairy','salad'], 'FR', 160, 20.0, 1.5, 8.0, 0.0, 1.5, 0.80, 'low', 'medium', 'high', 'medium', array['high_satiety'], array['protein','calcium'], 125),
    ('Tofu natur FR', 'Tofu natur', 'Protein', 'PROTEIN', array['plant_protein','soy'], 'FR', 124, 13.0, 1.5, 7.0, 1.0, 0.5, 0.03, 'low', 'medium', 'medium', 'medium', array['plant_forward'], array['protein','iron','calcium'], 400),
    ('Räuchertofu FR', 'Räuchertofu', 'Protein', 'PROTEIN', array['plant_protein','soy','smoked'], 'FR', 165, 17.0, 2.0, 9.0, 1.5, 0.8, 1.50, 'low', 'medium', 'medium', 'medium', array['plant_forward'], array['protein','iron'], 200),
    ('Tempeh FR', 'Tempeh', 'Protein', 'PROTEIN', array['plant_protein','fermented','soy'], 'FR', 192, 19.0, 9.0, 10.0, 5.0, 0.5, 0.03, 'low', 'high', 'medium', 'high', array['plant_forward','gut_friendly'], array['protein','fiber','iron','magnesium'], 200),
    ('Edamame TK', 'Edamame', 'Protein', 'PROTEIN', array['plant_protein','freezer','fiber'], 'TK', 122, 11.0, 10.0, 5.0, 5.0, 2.2, 0.02, 'low', 'high', 'medium', 'high', array['plant_forward','high_fiber'], array['protein','fiber','folate','magnesium'], 400),
    ('Linsen TR', 'Linsen trocken', 'Protein', 'PROTEIN', array['legume','dry','fiber'], 'TR', 352, 24.0, 52.0, 1.5, 11.0, 2.0, 0.02, 'low', 'high', 'medium', 'high', array['high_fiber','plant_forward'], array['protein','fiber','iron','folate'], 500),
    ('Rote Linsen TR', 'Rote Linsen trocken', 'Protein', 'PROTEIN', array['legume','dry','quick_cook'], 'TR', 350, 25.0, 52.0, 1.5, 11.0, 2.0, 0.02, 'low', 'high', 'medium', 'high', array['high_fiber','plant_forward'], array['protein','fiber','iron','folate'], 500),
    ('Kichererbsen DO', 'Kichererbsen, abgetropft', 'Protein', 'PROTEIN', array['legume','pantry','fiber'], 'DO', 120, 7.0, 18.0, 2.2, 5.0, 1.5, 0.35, 'low', 'high', 'medium', 'high', array['high_fiber','plant_forward'], array['fiber','folate','manganese'], 240),
    ('Kidneybohnen DO', 'Kidneybohnen, abgetropft', 'Protein', 'PROTEIN', array['legume','pantry','fiber'], 'DO', 115, 8.0, 16.0, 0.8, 6.0, 1.0, 0.35, 'low', 'high', 'medium', 'high', array['high_fiber','plant_forward'], array['protein','fiber','iron','folate'], 240),
    ('Schwarze Bohnen DO', 'Schwarze Bohnen, abgetropft', 'Protein', 'PROTEIN', array['legume','pantry','fiber'], 'DO', 120, 8.5, 17.0, 0.9, 6.5, 0.8, 0.35, 'low', 'high', 'medium', 'high', array['high_fiber','plant_forward'], array['protein','fiber','polyphenols','iron'], 240),

    -- Kohlenhydrate
    ('Kartoffeln FR', 'Kartoffeln', 'Kohlenhydrate', 'CARB', array['starchy_carb','high_satiety'], 'FR', 77, 2.0, 17.0, 0.1, 2.2, 0.8, 0.02, 'medium', 'high', 'low', 'medium', array['high_satiety'], array['potassium','vitamin_c'], 2000),
    ('Süßkartoffeln FR', 'Süßkartoffeln', 'Kohlenhydrate', 'CARB', array['starchy_carb','colorful'], 'FR', 86, 1.6, 20.0, 0.1, 3.0, 4.2, 0.05, 'medium', 'high', 'low', 'high', array['color_diversity'], array['beta_carotene','fiber','potassium'], 1000),
    ('Basmatireis TR', 'Basmatireis trocken', 'Kohlenhydrate', 'CARB', array['dry','meal_prep'], 'TR', 350, 7.5, 78.0, 0.7, 1.3, 0.2, 0.01, 'medium', 'medium', 'low', 'low', array['training_fuel'], array['carbs'], 1000),
    ('Vollkornreis TR', 'Vollkornreis trocken', 'Kohlenhydrate', 'CARB', array['dry','wholegrain'], 'TR', 360, 7.5, 76.0, 2.7, 3.5, 0.9, 0.01, 'medium', 'medium', 'low', 'medium', array['wholegrain'], array['fiber','magnesium','manganese'], 1000),
    ('Haferflocken TR', 'Haferflocken', 'Kohlenhydrate', 'CARB', array['wholegrain','breakfast','fiber'], 'TR', 372, 13.5, 58.0, 7.0, 10.0, 1.0, 0.02, 'low', 'high', 'medium', 'high', array['heart_health','high_fiber'], array['beta_glucan','magnesium','iron'], 1000),
    ('Vollkornnudeln TR', 'Vollkornnudeln trocken', 'Kohlenhydrate', 'CARB', array['dry','wholegrain'], 'TR', 350, 13.0, 65.0, 2.5, 8.0, 3.0, 0.02, 'medium', 'medium', 'medium', 'medium', array['wholegrain'], array['fiber','magnesium'], 500),
    ('Dinkelnudeln TR', 'Dinkelnudeln trocken', 'Kohlenhydrate', 'CARB', array['dry'], 'TR', 355, 13.0, 68.0, 2.0, 4.0, 3.0, 0.02, 'medium', 'medium', 'medium', 'medium', array['training_fuel'], array['protein','carbs'], 500),
    ('Linsennudeln TR', 'Linsennudeln trocken', 'Kohlenhydrate', 'CARB', array['dry','legume','high_protein'], 'TR', 340, 25.0, 50.0, 2.0, 8.0, 2.0, 0.02, 'low', 'high', 'medium', 'high', array['high_fiber','plant_forward'], array['protein','fiber','iron'], 250),
    ('Bulgur TR', 'Bulgur trocken', 'Kohlenhydrate', 'CARB', array['dry','wholegrain'], 'TR', 342, 12.0, 64.0, 1.3, 12.0, 0.4, 0.02, 'low', 'high', 'medium', 'medium', array['wholegrain','high_fiber'], array['fiber','magnesium'], 500),
    ('Couscous TR', 'Couscous trocken', 'Kohlenhydrate', 'CARB', array['dry','quick_cook'], 'TR', 360, 12.0, 72.0, 1.5, 4.0, 1.5, 0.02, 'medium', 'medium', 'medium', 'low', array['training_fuel'], array['carbs','selenium'], 500),
    ('Quinoa TR', 'Quinoa trocken', 'Kohlenhydrate', 'CARB', array['dry','pseudo_grain','gluten_free'], 'TR', 368, 14.0, 64.0, 6.0, 7.0, 0.5, 0.01, 'low', 'high', 'medium', 'high', array['plant_forward','mineral_dense'], array['protein','magnesium','iron','fiber'], 500),
    ('Hirse TR', 'Hirse trocken', 'Kohlenhydrate', 'CARB', array['dry','gluten_free'], 'TR', 360, 11.0, 69.0, 4.0, 4.0, 0.5, 0.01, 'medium', 'medium', 'medium', 'medium', array['mineral_dense'], array['magnesium','iron','carbs'], 500),
    ('Sauerteigbrot FR', 'Sauerteigbrot', 'Kohlenhydrate', 'CARB', array['bread','fermented'], 'FR', 240, 8.0, 47.0, 1.5, 4.0, 2.0, 1.20, 'medium', 'medium', 'medium', 'medium', array['gut_friendly'], array['fiber','b_vitamins'], 750),
    ('Vollkornbrot FR', 'Vollkornbrot', 'Kohlenhydrate', 'CARB', array['bread','wholegrain'], 'FR', 215, 8.5, 38.0, 3.0, 8.0, 3.0, 1.20, 'low', 'high', 'medium', 'medium', array['wholegrain','high_fiber'], array['fiber','magnesium'], 500),
    ('Wraps PK', 'Wraps', 'Kohlenhydrate', 'CARB', array['convenience','bread'], 'PK', 310, 8.5, 52.0, 7.0, 3.0, 3.0, 1.40, 'medium', 'medium', 'medium', 'low', array['convenience'], array['carbs'], 370),
    ('Banane FR', 'Banane', 'Kohlenhydrate', 'CARB', array['fruit','quick_energy'], 'FR', 89, 1.1, 22.8, 0.3, 2.6, 12.0, 0.01, 'medium', 'medium', 'low', 'medium', array['training_fuel'], array['potassium','vitamin_b6'], 120),
    ('Apfel FR', 'Apfel', 'Kohlenhydrate', 'CARB', array['fruit','snack'], 'FR', 52, 0.3, 14.0, 0.2, 2.4, 10.0, 0.00, 'low', 'medium', 'low', 'medium', array['polyphenols'], array['fiber','polyphenols','vitamin_c'], 150),
    ('Beeren TK', 'Beerenmix tiefgekühlt', 'Kohlenhydrate', 'CARB', array['fruit','freezer','polyphenols'], 'TK', 50, 1.0, 8.0, 0.5, 4.5, 6.0, 0.01, 'low', 'medium', 'low', 'high', array['polyphenols','low_glycemic'], array['fiber','vitamin_c','anthocyanins'], 750),
    ('Blaubeeren FR', 'Blaubeeren', 'Kohlenhydrate', 'CARB', array['fruit','polyphenols'], 'FR', 57, 0.7, 14.5, 0.3, 2.4, 10.0, 0.01, 'low', 'medium', 'low', 'high', array['polyphenols','low_glycemic'], array['anthocyanins','fiber','vitamin_c'], 250),
    ('Erdbeeren FR', 'Erdbeeren', 'Kohlenhydrate', 'CARB', array['fruit','low_calorie'], 'FR', 32, 0.7, 7.7, 0.3, 2.0, 4.9, 0.01, 'low', 'medium', 'low', 'high', array['polyphenols','low_glycemic'], array['vitamin_c','fiber','polyphenols'], 500),

    -- Gemüse / Volumen
    ('Brokkoli FR', 'Brokkoli', 'Gemüse / Volumen', 'VEGETABLE', array['cruciferous','volume'], 'FR', 34, 2.8, 6.6, 0.4, 2.6, 1.7, 0.08, 'low', 'high', 'low', 'high', array['cruciferous','high_fiber'], array['vitamin_c','vitamin_k','folate'], 500),
    ('Brokkoli TK', 'Brokkoli tiefgekühlt', 'Gemüse / Volumen', 'VEGETABLE', array['cruciferous','volume','freezer'], 'TK', 34, 2.8, 6.6, 0.4, 2.6, 1.7, 0.08, 'low', 'high', 'low', 'high', array['cruciferous','high_fiber'], array['vitamin_c','vitamin_k','folate'], 750),
    ('Blumenkohl FR', 'Blumenkohl', 'Gemüse / Volumen', 'VEGETABLE', array['cruciferous','volume'], 'FR', 25, 1.9, 5.0, 0.3, 2.0, 1.9, 0.08, 'low', 'high', 'low', 'high', array['cruciferous','low_calorie'], array['vitamin_c','folate'], 700),
    ('Blumenkohl TK', 'Blumenkohl tiefgekühlt', 'Gemüse / Volumen', 'VEGETABLE', array['cruciferous','volume','freezer'], 'TK', 25, 1.9, 5.0, 0.3, 2.0, 1.9, 0.08, 'low', 'high', 'low', 'high', array['cruciferous','low_calorie'], array['vitamin_c','folate'], 750),
    ('Zucchini FR', 'Zucchini', 'Gemüse / Volumen', 'VEGETABLE', array['volume','quick_cook'], 'FR', 17, 1.2, 3.1, 0.3, 1.0, 2.5, 0.02, 'low', 'medium', 'low', 'medium', array['low_calorie'], array['potassium','vitamin_c'], 500),
    ('Paprika FR', 'Paprika', 'Gemüse / Volumen', 'VEGETABLE', array['colorful','raw'], 'FR', 31, 1.0, 6.0, 0.3, 2.1, 4.2, 0.01, 'low', 'medium', 'low', 'high', array['color_diversity'], array['vitamin_c','carotenoids'], 500),
    ('Karotten FR', 'Karotten', 'Gemüse / Volumen', 'VEGETABLE', array['root','colorful'], 'FR', 41, 0.9, 9.6, 0.2, 2.8, 4.7, 0.07, 'low', 'medium', 'low', 'high', array['color_diversity'], array['beta_carotene','fiber'], 1000),
    ('Gurke FR', 'Gurke', 'Gemüse / Volumen', 'VEGETABLE', array['raw','hydrating'], 'FR', 15, 0.7, 3.6, 0.1, 0.5, 1.7, 0.01, 'low', 'low', 'low', 'low', array['hydration'], array['water'], 500),
    ('Tomaten FR', 'Tomaten', 'Gemüse / Volumen', 'VEGETABLE', array['raw','sauce_base'], 'FR', 18, 0.9, 3.9, 0.2, 1.2, 2.6, 0.01, 'low', 'medium', 'low', 'high', array['polyphenols'], array['lycopene','vitamin_c','potassium'], 500),
    ('Cherrytomaten FR', 'Cherrytomaten', 'Gemüse / Volumen', 'VEGETABLE', array['raw','snack'], 'FR', 20, 0.9, 4.0, 0.2, 1.2, 2.8, 0.01, 'low', 'medium', 'low', 'high', array['polyphenols'], array['lycopene','vitamin_c'], 250),
    ('Spinat FR', 'Spinat frisch', 'Gemüse / Volumen', 'VEGETABLE', array['leafy_green','volume'], 'FR', 23, 2.9, 3.6, 0.4, 2.2, 0.4, 0.08, 'low', 'medium', 'low', 'high', array['leafy_greens'], array['folate','vitamin_k','magnesium'], 200),
    ('Spinat TK', 'Spinat tiefgekühlt', 'Gemüse / Volumen', 'VEGETABLE', array['leafy_green','freezer'], 'TK', 23, 2.9, 3.6, 0.4, 2.2, 0.4, 0.08, 'low', 'medium', 'low', 'high', array['leafy_greens'], array['folate','vitamin_k','magnesium'], 750),
    ('Blattsalat FR', 'Blattsalat', 'Gemüse / Volumen', 'VEGETABLE', array['leafy_green','raw'], 'FR', 15, 1.4, 2.9, 0.2, 1.3, 0.8, 0.03, 'low', 'low', 'low', 'medium', array['leafy_greens'], array['folate','vitamin_k'], 150),
    ('Rucola FR', 'Rucola', 'Gemüse / Volumen', 'VEGETABLE', array['leafy_green','raw','peppery'], 'FR', 25, 2.6, 3.7, 0.7, 1.6, 2.1, 0.07, 'low', 'medium', 'low', 'high', array['leafy_greens'], array['vitamin_k','nitrates','calcium'], 125),
    ('Feldsalat FR', 'Feldsalat', 'Gemüse / Volumen', 'VEGETABLE', array['leafy_green','raw'], 'FR', 21, 2.0, 3.6, 0.4, 1.5, 0.7, 0.04, 'low', 'medium', 'low', 'high', array['leafy_greens'], array['folate','vitamin_c','iron'], 150),
    ('Champignons FR', 'Champignons', 'Gemüse / Volumen', 'VEGETABLE', array['mushroom','umami'], 'FR', 22, 3.1, 3.3, 0.3, 1.0, 2.0, 0.01, 'low', 'medium', 'low', 'medium', array['umami'], array['selenium','b_vitamins'], 400),
    ('Shiitake FR', 'Shiitake', 'Gemüse / Volumen', 'VEGETABLE', array['mushroom','umami'], 'FR', 34, 2.2, 6.8, 0.5, 2.5, 2.4, 0.01, 'low', 'medium', 'low', 'high', array['umami'], array['beta_glucans','b_vitamins'], 200),
    ('Zwiebeln FR', 'Zwiebeln', 'Gemüse / Volumen', 'VEGETABLE', array['aromatic'], 'FR', 40, 1.1, 9.3, 0.1, 1.7, 4.2, 0.01, 'low', 'medium', 'low', 'medium', array['prebiotic'], array['quercetin','prebiotic_fiber'], 1000),
    ('Knoblauch FR', 'Knoblauch', 'Gemüse / Volumen', 'VEGETABLE', array['aromatic'], 'FR', 149, 6.4, 33.0, 0.5, 2.1, 1.0, 0.04, 'low', 'low', 'low', 'high', array['allium','polyphenols'], array['allicin','manganese'], 100),
    ('Grüne Bohnen TK', 'Grüne Bohnen tiefgekühlt', 'Gemüse / Volumen', 'VEGETABLE', array['freezer','fiber'], 'TK', 31, 1.8, 7.0, 0.2, 3.4, 1.4, 0.01, 'low', 'high', 'low', 'medium', array['high_fiber'], array['fiber','vitamin_k','folate'], 750),
    ('Erbsen TK', 'Erbsen tiefgekühlt', 'Gemüse / Volumen', 'VEGETABLE', array['freezer','higher_carb','fiber'], 'TK', 81, 5.4, 14.0, 0.4, 5.0, 5.7, 0.01, 'low', 'high', 'medium', 'high', array['high_fiber'], array['protein','fiber','folate'], 750),
    ('Mais DO', 'Mais, abgetropft', 'Gemüse / Volumen', 'VEGETABLE', array['pantry','higher_carb'], 'DO', 96, 3.4, 19.0, 1.5, 2.7, 3.2, 0.35, 'medium', 'medium', 'low', 'medium', array['color_diversity'], array['carotenoids','fiber'], 285),
    ('Rotkohl FR', 'Rotkohl', 'Gemüse / Volumen', 'VEGETABLE', array['cruciferous','colorful'], 'FR', 31, 1.4, 7.4, 0.2, 2.1, 3.8, 0.03, 'low', 'high', 'low', 'high', array['cruciferous','polyphenols'], array['anthocyanins','vitamin_c','fiber'], 1000),
    ('Weißkohl FR', 'Weißkohl', 'Gemüse / Volumen', 'VEGETABLE', array['cruciferous','budget'], 'FR', 25, 1.3, 5.8, 0.1, 2.5, 3.2, 0.02, 'low', 'high', 'low', 'high', array['cruciferous','high_fiber'], array['vitamin_c','vitamin_k'], 1000),
    ('Spitzkohl FR', 'Spitzkohl', 'Gemüse / Volumen', 'VEGETABLE', array['cruciferous','quick_cook'], 'FR', 27, 1.5, 5.0, 0.2, 2.5, 3.0, 0.02, 'low', 'high', 'low', 'high', array['cruciferous'], array['vitamin_c','fiber'], 800),
    ('Wirsing FR', 'Wirsing', 'Gemüse / Volumen', 'VEGETABLE', array['cruciferous','leafy'], 'FR', 27, 2.0, 6.0, 0.1, 3.1, 2.3, 0.03, 'low', 'high', 'low', 'high', array['cruciferous','leafy_greens'], array['vitamin_c','vitamin_k','fiber'], 800),
    ('Aubergine FR', 'Aubergine', 'Gemüse / Volumen', 'VEGETABLE', array['volume','mediterranean'], 'FR', 25, 1.0, 5.9, 0.2, 3.0, 3.5, 0.01, 'low', 'medium', 'low', 'medium', array['polyphenols'], array['fiber','anthocyanins'], 500),
    ('Sellerie FR', 'Sellerie', 'Gemüse / Volumen', 'VEGETABLE', array['aromatic','volume'], 'FR', 16, 0.7, 3.0, 0.2, 1.6, 1.3, 0.08, 'low', 'medium', 'low', 'medium', array['low_calorie'], array['potassium','fiber'], 500),
    ('Lauch FR', 'Lauch', 'Gemüse / Volumen', 'VEGETABLE', array['allium','aromatic'], 'FR', 61, 1.5, 14.0, 0.3, 1.8, 3.9, 0.02, 'low', 'medium', 'low', 'medium', array['prebiotic','allium'], array['folate','vitamin_k'], 500),
    ('Spargel FR', 'Spargel', 'Gemüse / Volumen', 'VEGETABLE', array['seasonal','volume'], 'FR', 20, 2.2, 3.9, 0.1, 2.1, 1.9, 0.02, 'low', 'medium', 'low', 'high', array['prebiotic'], array['folate','vitamin_k'], 500),
    ('Grünkohl FR', 'Grünkohl frisch', 'Gemüse / Volumen', 'VEGETABLE', array['leafy_green','cruciferous'], 'FR', 49, 4.3, 8.8, 0.9, 3.6, 2.3, 0.04, 'low', 'high', 'low', 'high', array['leafy_greens','cruciferous'], array['vitamin_k','vitamin_c','calcium'], 500),
    ('Grünkohl TK', 'Grünkohl tiefgekühlt', 'Gemüse / Volumen', 'VEGETABLE', array['leafy_green','cruciferous','freezer'], 'TK', 49, 4.3, 8.8, 0.9, 3.6, 2.3, 0.04, 'low', 'high', 'low', 'high', array['leafy_greens','cruciferous'], array['vitamin_k','vitamin_c','calcium'], 750),

    -- Fette
    ('Olivenöl extra nativ GL', 'Olivenöl extra nativ', 'Fette', 'FAT', array['oil','monounsaturated'], 'GL', 884, 0.0, 0.0, 100.0, 0.0, 0.0, 0.00, 'low', 'low', 'low', 'medium', array['mediterranean','polyphenols'], array['oleic_acid','vitamin_e'], 500),
    ('Rapsöl GL', 'Rapsöl', 'Fette', 'FAT', array['oil','neutral'], 'GL', 884, 0.0, 0.0, 100.0, 0.0, 0.0, 0.00, 'low', 'low', 'low', 'low', array['cooking_fat'], array['omega_3_ala','vitamin_e'], 1000),
    ('Butter FR', 'Butter', 'Fette', 'FAT', array['dairy_fat'], 'FR', 717, 0.9, 0.1, 81.0, 0.0, 0.1, 0.02, 'low', 'low', 'low', 'low', array['cooking_fat'], array['vitamin_a'], 250),
    ('Avocado FR', 'Avocado', 'Fette', 'FAT', array['whole_food_fat','fiber'], 'FR', 160, 2.0, 8.5, 14.7, 6.7, 0.7, 0.01, 'low', 'high', 'low', 'high', array['heart_health','high_fiber'], array['potassium','fiber','vitamin_e'], 200),
    ('Mandeln TR', 'Mandeln', 'Fette', 'FAT', array['nuts','snack'], 'TR', 579, 21.0, 22.0, 50.0, 12.5, 4.4, 0.01, 'low', 'high', 'medium', 'high', array['heart_health'], array['magnesium','vitamin_e','fiber'], 200),
    ('Walnüsse TR', 'Walnüsse', 'Fette', 'FAT', array['nuts','omega_3_ala'], 'TR', 654, 15.0, 14.0, 65.0, 6.7, 2.6, 0.01, 'low', 'medium', 'medium', 'high', array['omega_3','polyphenols'], array['omega_3_ala','magnesium','polyphenols'], 200),
    ('Cashews TR', 'Cashews', 'Fette', 'FAT', array['nuts','creamy'], 'TR', 553, 18.0, 30.0, 44.0, 3.3, 5.9, 0.01, 'low', 'medium', 'medium', 'medium', array['mineral_dense'], array['magnesium','copper','zinc'], 200),
    ('Macadamia TR', 'Macadamia', 'Fette', 'FAT', array['nuts','monounsaturated'], 'TR', 718, 8.0, 14.0, 76.0, 8.6, 4.6, 0.01, 'low', 'medium', 'low', 'medium', array['heart_health'], array['monounsaturated_fat','manganese'], 200),
    ('Erdnussmus GL', 'Erdnussmus', 'Fette', 'FAT', array['nut_butter','spread'], 'GL', 590, 25.0, 20.0, 49.0, 6.0, 6.0, 0.05, 'low', 'high', 'medium', 'medium', array['high_satiety'], array['protein','magnesium','niacin'], 500),
    ('Mandelmus GL', 'Mandelmus', 'Fette', 'FAT', array['nut_butter','spread'], 'GL', 614, 21.0, 19.0, 56.0, 10.0, 4.0, 0.02, 'low', 'high', 'medium', 'high', array['heart_health'], array['vitamin_e','magnesium','fiber'], 250),
    ('Chiasamen TR', 'Chiasamen', 'Fette', 'FAT', array['seeds','fiber','omega_3_ala'], 'TR', 486, 17.0, 42.0, 31.0, 34.0, 0.0, 0.04, 'low', 'high', 'medium', 'high', array['high_fiber','omega_3'], array['fiber','omega_3_ala','calcium'], 300),
    ('Leinsamen TR', 'Leinsamen', 'Fette', 'FAT', array['seeds','fiber','omega_3_ala'], 'TR', 534, 18.0, 29.0, 42.0, 27.0, 1.5, 0.03, 'low', 'high', 'medium', 'high', array['high_fiber','omega_3'], array['fiber','lignans','omega_3_ala'], 500),
    ('Hanfsamen TR', 'Hanfsamen', 'Fette', 'FAT', array['seeds','protein'], 'TR', 553, 32.0, 9.0, 49.0, 4.0, 1.5, 0.01, 'low', 'high', 'medium', 'high', array['plant_forward'], array['protein','magnesium','omega_3_ala'], 250),
    ('Sonnenblumenkerne TR', 'Sonnenblumenkerne', 'Fette', 'FAT', array['seeds'], 'TR', 584, 21.0, 20.0, 51.0, 8.6, 2.6, 0.01, 'low', 'medium', 'medium', 'medium', array['mineral_dense'], array['vitamin_e','magnesium','selenium'], 500),
    ('Kürbiskerne TR', 'Kürbiskerne', 'Fette', 'FAT', array['seeds','protein'], 'TR', 559, 30.0, 11.0, 49.0, 6.0, 1.4, 0.02, 'low', 'high', 'medium', 'high', array['mineral_dense'], array['magnesium','zinc','iron'], 250),
    ('Kokosmilch DO', 'Kokosmilch', 'Fette', 'FAT', array['pantry','sauce_base'], 'DO', 190, 2.0, 3.0, 19.0, 2.0, 2.0, 0.03, 'low', 'medium', 'low', 'low', array['cooking_fat'], array['manganese'], 400),

    -- Saucen / Extras
    ('Passierte Tomaten PK', 'Passierte Tomaten', 'Saucen / Extras', 'SAUCE', array['tomato','sauce_base'], 'PK', 33, 1.6, 5.0, 0.2, 1.5, 4.0, 0.10, 'low', 'medium', 'low', 'high', array['polyphenols'], array['lycopene','vitamin_c'], 500),
    ('Tomatenmark PK', 'Tomatenmark', 'Saucen / Extras', 'SAUCE', array['tomato','concentrated'], 'PK', 82, 4.3, 14.0, 0.5, 4.0, 10.0, 0.20, 'low', 'medium', 'low', 'high', array['polyphenols'], array['lycopene','potassium'], 200),
    ('Sojasauce GL', 'Sojasauce', 'Saucen / Extras', 'SAUCE', array['umami','salty'], 'GL', 53, 8.0, 5.0, 0.1, 0.8, 0.5, 14.00, 'low', 'low', 'low', 'low', array['umami'], array['sodium'], 150),
    ('Senf GL', 'Senf', 'Saucen / Extras', 'SAUCE', array['low_calorie','condiment'], 'GL', 110, 6.0, 6.0, 6.0, 4.0, 2.0, 2.50, 'low', 'low', 'low', 'medium', array['low_calorie'], array['selenium'], 250),
    ('Sriracha GL', 'Sriracha', 'Saucen / Extras', 'SAUCE', array['spicy','condiment'], 'GL', 100, 1.5, 20.0, 0.5, 2.0, 17.0, 5.00, 'medium', 'low', 'low', 'low', array['spicy'], array['capsaicin'], 455),
    ('Harissa GL', 'Harissa', 'Saucen / Extras', 'SAUCE', array['spicy','condiment'], 'GL', 130, 3.0, 12.0, 7.0, 4.0, 4.0, 3.00, 'low', 'low', 'low', 'medium', array['spicy'], array['capsaicin','carotenoids'], 135),
    ('Pesto GL', 'Pesto', 'Saucen / Extras', 'SAUCE', array['fatty_sauce','herbs'], 'GL', 430, 5.0, 6.0, 42.0, 2.0, 2.0, 2.50, 'low', 'medium', 'low', 'medium', array['mediterranean'], array['monounsaturated_fat','herbs'], 190),
    ('Zitronensaft', 'Zitronensaft', 'Saucen / Extras', 'SAUCE', array['acid','freshness'], 'FR', 22, 0.4, 6.9, 0.2, 0.3, 2.5, 0.01, 'low', 'low', 'low', 'medium', array['flavor_booster'], array['vitamin_c'], 100),
    ('Limettensaft', 'Limettensaft', 'Saucen / Extras', 'SAUCE', array['acid','freshness'], 'FR', 25, 0.4, 8.4, 0.1, 0.4, 1.7, 0.01, 'low', 'low', 'low', 'medium', array['flavor_booster'], array['vitamin_c'], 100),
    ('Balsamico GL', 'Balsamico', 'Saucen / Extras', 'SAUCE', array['acid','sweet_sour'], 'GL', 88, 0.5, 17.0, 0.0, 0.0, 15.0, 0.05, 'medium', 'low', 'low', 'low', array['flavor_booster'], array['polyphenols'], 500),
    ('Apfelessig GL', 'Apfelessig', 'Saucen / Extras', 'SAUCE', array['acid','low_calorie'], 'GL', 21, 0.0, 0.9, 0.0, 0.0, 0.4, 0.01, 'low', 'low', 'low', 'low', array['flavor_booster'], array['acetic_acid'], 500),
    ('Frischkäse FR', 'Frischkäse', 'Saucen / Extras', 'SAUCE', array['dairy','creamy'], 'FR', 250, 6.0, 4.0, 24.0, 0.0, 3.5, 0.80, 'low', 'medium', 'medium', 'low', array['texture'], array['calcium'], 200),
    ('Light-Kochsahne FR', 'Light-Kochsahne', 'Saucen / Extras', 'SAUCE', array['dairy','creamy','light'], 'FR', 120, 3.0, 4.0, 10.0, 0.0, 3.5, 0.10, 'low', 'low', 'low', 'low', array['texture'], array['calcium'], 250),
    ('Honig GL', 'Honig', 'Saucen / Extras', 'EXTRA', array['sweetener'], 'GL', 304, 0.3, 82.0, 0.0, 0.2, 82.0, 0.01, 'high', 'low', 'low', 'low', array['use_sparingly'], array['sugar'], 500),
    ('Ahornsirup GL', 'Ahornsirup', 'Saucen / Extras', 'EXTRA', array['sweetener'], 'GL', 260, 0.0, 67.0, 0.0, 0.0, 60.0, 0.01, 'high', 'low', 'low', 'low', array['use_sparingly'], array['manganese','sugar'], 250),
    ('Kakao ungesüßt TR', 'Kakao ungesüßt', 'Saucen / Extras', 'EXTRA', array['polyphenols','baking'], 'TR', 228, 19.6, 58.0, 13.7, 33.0, 1.8, 0.05, 'low', 'medium', 'medium', 'high', array['polyphenols'], array['magnesium','polyphenols','fiber'], 250),
    ('Zimt TR', 'Zimt', 'Saucen / Extras', 'EXTRA', array['spice','sweet_spice'], 'TR', 247, 4.0, 81.0, 1.2, 53.0, 2.2, 0.03, 'low', 'low', 'low', 'medium', array['spice_polyphenols'], array['polyphenols','manganese'], 50),
    ('Kurkuma TR', 'Kurkuma', 'Saucen / Extras', 'EXTRA', array['spice','golden'], 'TR', 312, 9.7, 67.0, 3.3, 22.7, 3.2, 0.07, 'low', 'low', 'low', 'high', array['spice_polyphenols'], array['curcumin','manganese','iron'], 50),
    ('Ingwer FR', 'Ingwer', 'Saucen / Extras', 'EXTRA', array['aromatic','spice'], 'FR', 80, 1.8, 18.0, 0.8, 2.0, 1.7, 0.01, 'low', 'low', 'low', 'medium', array['flavor_booster'], array['gingerols'], 150),
    ('Grüner Tee TR', 'Grüner Tee', 'Saucen / Extras', 'EXTRA', array['tea','polyphenols'], 'TR', 1, 0.0, 0.0, 0.0, 0.0, 0.0, 0.00, 'low', 'low', 'low', 'medium', array['polyphenols','low_calorie'], array['catechins'], 100),
    ('Matcha TR', 'Matcha', 'Saucen / Extras', 'EXTRA', array['tea','polyphenols','caffeine'], 'TR', 324, 30.0, 38.0, 5.0, 30.0, 0.0, 0.01, 'low', 'low', 'medium', 'high', array['polyphenols','performance'], array['catechins','l_theanine','caffeine'], 30),

    -- Gewürze
    ('Salz', 'Salz', 'Gewürze', 'EXTRA', array['seasoning'], 'TR', 0, 0.0, 0.0, 0.0, 0.0, 0.0, 100.00, 'low', 'low', 'low', 'low', array['seasoning'], array['sodium'], 500),
    ('Pfeffer', 'Pfeffer', 'Gewürze', 'EXTRA', array['seasoning','spice'], 'TR', 251, 10.0, 64.0, 3.3, 25.0, 0.6, 0.05, 'low', 'low', 'low', 'medium', array['spice_polyphenols'], array['piperine'], 50),
    ('Paprika edelsüß', 'Paprika edelsüß', 'Gewürze', 'EXTRA', array['seasoning','spice'], 'TR', 282, 14.0, 54.0, 13.0, 35.0, 10.0, 0.10, 'low', 'low', 'low', 'high', array['spice_polyphenols'], array['carotenoids'], 50),
    ('Paprika geräuchert', 'Paprika geräuchert', 'Gewürze', 'EXTRA', array['seasoning','spice','smoky'], 'TR', 282, 14.0, 54.0, 13.0, 35.0, 10.0, 0.10, 'low', 'low', 'low', 'high', array['spice_polyphenols'], array['carotenoids'], 50),
    ('Curry', 'Curry', 'Gewürze', 'EXTRA', array['seasoning','spice_blend'], 'TR', 325, 14.0, 56.0, 14.0, 33.0, 2.8, 0.10, 'low', 'low', 'low', 'high', array['spice_polyphenols'], array['curcumin','polyphenols'], 50),
    ('Kurkuma', 'Kurkuma Gewürz', 'Gewürze', 'EXTRA', array['seasoning','spice'], 'TR', 312, 9.7, 67.0, 3.3, 22.7, 3.2, 0.07, 'low', 'low', 'low', 'high', array['spice_polyphenols'], array['curcumin','manganese','iron'], 50),
    ('Kreuzkümmel', 'Kreuzkümmel', 'Gewürze', 'EXTRA', array['seasoning','spice'], 'TR', 375, 18.0, 44.0, 22.0, 10.0, 2.3, 0.17, 'low', 'low', 'low', 'high', array['spice_polyphenols'], array['iron','polyphenols'], 50),
    ('Oregano', 'Oregano', 'Gewürze', 'EXTRA', array['seasoning','herb'], 'TR', 265, 9.0, 69.0, 4.3, 43.0, 4.0, 0.06, 'low', 'low', 'low', 'high', array['herbs','polyphenols'], array['vitamin_k','polyphenols'], 20),
    ('Basilikum', 'Basilikum', 'Gewürze', 'EXTRA', array['seasoning','herb'], 'TR', 233, 23.0, 48.0, 4.1, 37.0, 1.7, 0.08, 'low', 'low', 'low', 'high', array['herbs','polyphenols'], array['vitamin_k','polyphenols'], 20),
    ('Thymian', 'Thymian', 'Gewürze', 'EXTRA', array['seasoning','herb'], 'TR', 276, 9.0, 64.0, 7.4, 37.0, 1.7, 0.13, 'low', 'low', 'low', 'high', array['herbs','polyphenols'], array['vitamin_k','iron'], 20),
    ('Rosmarin', 'Rosmarin', 'Gewürze', 'EXTRA', array['seasoning','herb'], 'TR', 331, 4.9, 64.0, 15.0, 43.0, 0.0, 0.13, 'low', 'low', 'low', 'high', array['herbs','polyphenols'], array['polyphenols','iron'], 20),
    ('Zimt', 'Zimt Gewürz', 'Gewürze', 'EXTRA', array['seasoning','sweet_spice'], 'TR', 247, 4.0, 81.0, 1.2, 53.0, 2.2, 0.03, 'low', 'low', 'low', 'medium', array['spice_polyphenols'], array['polyphenols','manganese'], 50),
    ('Chiliflocken', 'Chiliflocken', 'Gewürze', 'EXTRA', array['seasoning','spicy'], 'TR', 318, 12.0, 57.0, 17.0, 27.0, 10.0, 0.08, 'low', 'low', 'low', 'high', array['spicy','polyphenols'], array['capsaicin','carotenoids'], 50),
    ('Knoblauchpulver', 'Knoblauchpulver', 'Gewürze', 'EXTRA', array['seasoning','allium'], 'TR', 331, 17.0, 73.0, 0.7, 9.0, 2.4, 0.15, 'low', 'low', 'low', 'medium', array['allium'], array['manganese','allicin'], 75),
    ('Zwiebelpulver', 'Zwiebelpulver', 'Gewürze', 'EXTRA', array['seasoning','allium'], 'TR', 341, 10.0, 79.0, 1.0, 15.0, 6.6, 0.15, 'low', 'low', 'low', 'medium', array['allium','prebiotic'], array['quercetin','fiber'], 75)
),
prepared as (
  select
    (
      substr(md5('familyflow_ingredient:' || name || ':' || state_code), 1, 8) || '-' ||
      substr(md5('familyflow_ingredient:' || name || ':' || state_code), 9, 4) || '-' ||
      substr(md5('familyflow_ingredient:' || name || ':' || state_code), 13, 4) || '-' ||
      substr(md5('familyflow_ingredient:' || name || ':' || state_code), 17, 4) || '-' ||
      substr(md5('familyflow_ingredient:' || name || ':' || state_code), 21, 12)
    )::uuid as id,
    *
  from seed
)
insert into public.ingredients (
  id,
  user_id,
  household_id,
  name,
  display_name,
  category,
  primary_component_type,
  secondary_component_tags,
  state_code,
  default_unit,
  kcal_per_100g,
  protein_per_100g,
  carbs_per_100g,
  fat_per_100g,
  fiber_per_100g,
  sugar_per_100g,
  salt_per_100g,
  glycemic_index_level,
  satiety_level,
  protein_quality_level,
  micronutrient_density_level,
  longevity_tags,
  nutrient_tags,
  package_size_g,
  package_price,
  price_per_100g,
  nutrition_source,
  price_source,
  verified_status,
  is_active
)
select
  id,
  null,
  null,
  name,
  display_name,
  category,
  primary_component_type,
  secondary_component_tags,
  state_code,
  'g',
  kcal_per_100g,
  protein_per_100g,
  carbs_per_100g,
  fat_per_100g,
  fiber_per_100g,
  sugar_per_100g,
  salt_per_100g,
  glycemic_index_level,
  satiety_level,
  protein_quality_level,
  micronutrient_density_level,
  longevity_tags,
  nutrient_tags,
  package_size_g,
  null,
  null,
  'average_reference',
  null,
  'estimated',
  true
from prepared
on conflict (id) do update set
  display_name = excluded.display_name,
  category = excluded.category,
  primary_component_type = excluded.primary_component_type,
  secondary_component_tags = excluded.secondary_component_tags,
  state_code = excluded.state_code,
  default_unit = excluded.default_unit,
  kcal_per_100g = excluded.kcal_per_100g,
  protein_per_100g = excluded.protein_per_100g,
  carbs_per_100g = excluded.carbs_per_100g,
  fat_per_100g = excluded.fat_per_100g,
  fiber_per_100g = excluded.fiber_per_100g,
  sugar_per_100g = excluded.sugar_per_100g,
  salt_per_100g = excluded.salt_per_100g,
  glycemic_index_level = excluded.glycemic_index_level,
  satiety_level = excluded.satiety_level,
  protein_quality_level = excluded.protein_quality_level,
  micronutrient_density_level = excluded.micronutrient_density_level,
  longevity_tags = excluded.longevity_tags,
  nutrient_tags = excluded.nutrient_tags,
  package_size_g = excluded.package_size_g,
  nutrition_source = excluded.nutrition_source,
  verified_status = excluded.verified_status,
  is_active = excluded.is_active,
  updated_at = now();

-- =========================================================
-- Global supplements
-- =========================================================

with seed (
  name,
  category,
  form,
  default_unit,
  description,
  primary_goal,
  evidence_level,
  requires_lab_check,
  requires_medical_note
) as (
  values
    ('Kreatin Monohydrat', 'Core', 'powder', 'g', 'Gut untersuchtes Supplement zur Unterstützung von Kraftleistung und Trainingsvolumen. Food-first bleibt die Basis.', 'performance', 'high', false, false),
    ('Whey Protein', 'Core', 'powder', 'g', 'Praktische Proteinergänzung, wenn der Tagesbedarf über normale Lebensmittel schwer erreichbar ist.', 'protein_intake', 'high', false, false),
    ('Vitamin D3', 'Core', 'capsule', 'IU', 'Gezielte Ergänzung bei geringer Sonnenexposition oder niedrigem Status. Sinnvollerweise über Blutwerte steuern.', 'micronutrient_status', 'high', true, false),
    ('Vitamin K2', 'Core', 'capsule', 'µg', 'Ergänzung im Kontext von Vitamin-D-Einnahme, Ernährung und individueller Situation. Keine Heilversprechen.', 'micronutrient_support', 'medium', false, true),
    ('Omega-3 EPA/DHA', 'Core', 'capsule', 'mg', 'Kann helfen, EPA/DHA-Zufuhr zu ergänzen, wenn fetter Fisch selten gegessen wird.', 'omega_3_intake', 'high', false, false),
    ('Magnesium', 'Core', 'capsule', 'mg', 'Ergänzung bei niedriger Zufuhr oder erhöhtem Bedarf. Lebensmittel wie Nüsse, Samen und Vollkorn bleiben bevorzugt.', 'mineral_intake', 'medium', false, false),
    ('Elektrolyte', 'Core', 'powder', 'g', 'Natrium, Kalium und weitere Elektrolyte als gezielte Ergänzung bei starkem Schwitzen oder langen Einheiten.', 'hydration', 'medium', false, false),
    ('Zink', 'Optional', 'capsule', 'mg', 'Gezielte Ergänzung nur bei Bedarf, niedriger Zufuhr oder bestätigtem Status sinnvoll.', 'micronutrient_status', 'medium', true, false),
    ('Selen', 'Optional', 'capsule', 'µg', 'Spurenelement mit engem sinnvollen Bereich. Dosierung vorsichtig und idealerweise statusorientiert.', 'micronutrient_status', 'medium', true, true),
    ('Jod', 'Optional', 'capsule', 'µg', 'Gezielte Ergänzung kann relevant sein, sollte bei Schilddrüsenthemen medizinisch abgeklärt werden.', 'micronutrient_status', 'medium', true, true),
    ('Vitamin B12', 'Optional', 'capsule', 'µg', 'Besonders bei veganer oder sehr pflanzenbetonter Ernährung relevant. Statuskontrolle ist sinnvoll.', 'micronutrient_status', 'high', true, false),
    ('Eisen', 'Optional', 'capsule', 'mg', 'Nur gezielt bei bestätigtem Bedarf ergänzen. Eisen sollte nicht ohne Diagnostik routinemäßig genommen werden.', 'micronutrient_status', 'high', true, true),
    ('Casein', 'Optional', 'powder', 'g', 'Langsam verdauliches Milchprotein als praktische Proteinergänzung, nicht als Ersatz für ausgewogene Mahlzeiten.', 'protein_intake', 'medium', false, false),
    ('Kollagen', 'Optional', 'powder', 'g', 'Kann als Ergänzung im Kontext von Sehnen-/Bindegewebetraining genutzt werden. Kein Ersatz für hochwertiges Gesamtprotein.', 'connective_tissue_support', 'medium', false, false),
    ('L-Theanin', 'Optional', 'capsule', 'mg', 'Aminosäure aus Tee, häufig zur Kombination mit Koffein für ruhigeren Fokus genutzt.', 'focus', 'medium', false, false),
    ('Koffein', 'Optional', 'tablet', 'mg', 'Akute Leistungs- und Fokusunterstützung. Dosierung, Schlaf und individuelle Verträglichkeit beachten.', 'focus_performance', 'high', false, false)
),
prepared as (
  select
    (
      substr(md5('familyflow_supplement:' || name), 1, 8) || '-' ||
      substr(md5('familyflow_supplement:' || name), 9, 4) || '-' ||
      substr(md5('familyflow_supplement:' || name), 13, 4) || '-' ||
      substr(md5('familyflow_supplement:' || name), 17, 4) || '-' ||
      substr(md5('familyflow_supplement:' || name), 21, 12)
    )::uuid as id,
    *
  from seed
)
insert into public.supplements (
  id,
  name,
  category,
  form,
  default_unit,
  description,
  primary_goal,
  evidence_level,
  requires_lab_check,
  requires_medical_note,
  is_active
)
select
  id,
  name,
  category,
  form,
  default_unit,
  description,
  primary_goal,
  evidence_level,
  requires_lab_check,
  requires_medical_note,
  true
from prepared
on conflict (id) do update set
  category = excluded.category,
  form = excluded.form,
  default_unit = excluded.default_unit,
  description = excluded.description,
  primary_goal = excluded.primary_goal,
  evidence_level = excluded.evidence_level,
  requires_lab_check = excluded.requires_lab_check,
  requires_medical_note = excluded.requires_medical_note,
  is_active = excluded.is_active,
  updated_at = now();

