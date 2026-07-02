-- LifeFlow development seed data
-- Safe, non-destructive seed file for local/dev Supabase projects.
--
-- IMPORTANT: paste the real auth.users IDs below before running.
-- This seed intentionally does not create Supabase Auth users.
-- It assumes these two users already exist in auth.users.
--
-- Replace:
--   00000000-0000-0000-0000-000000000001 with Lucas' auth.users.id
--   00000000-0000-0000-0000-000000000002 with Leonie's auth.users.id
--
-- Notes about the current schema:
-- - ingredients does not currently include calories/protein/carbs/fat columns.
-- - nutrition_profiles does not currently include carbs/fat target columns.
-- - recipes does not currently include category or favorite columns.
-- - notification_preferences stores named preferences in a jsonb preferences column.

do $$
declare
  v_admin_user_id uuid := 'fccc3e6d-228d-431d-bb8c-fe7a6336c229';
  v_adult_user_id uuid := 'cb66268c-595c-496c-9915-f1cd30bd972a';
  v_household_id uuid := '11111111-1111-1111-1111-111111111111';
  v_shopping_list_id uuid := '66666666-6666-6666-6666-000000000001';
  v_meal_plan_id uuid := '55555555-5555-5555-5555-000000000001';
  v_week_start date := date_trunc('week', current_date)::date;
begin
  if v_admin_user_id = '00000000-0000-0000-0000-000000000001'
     or v_adult_user_id = '00000000-0000-0000-0000-000000000002' then
    raise exception 'Replace v_admin_user_id and v_adult_user_id with real auth.users IDs before running this seed.';
  end if;

  -- =========================================================
  -- Profiles
  -- =========================================================

  insert into public.profiles (id, display_name, avatar_url, timezone)
  values
    (v_admin_user_id, 'Lucas', null, 'Europe/Berlin'),
    (v_adult_user_id, 'Leonie', null, 'Europe/Berlin')
  on conflict (id) do nothing;

  -- =========================================================
  -- Household and members
  -- =========================================================

  insert into public.households (id, name, created_by)
  values (v_household_id, 'Familie Jehde', v_admin_user_id)
  on conflict (id) do nothing;

  insert into public.household_members (id, household_id, user_id, role)
  values
    ('11111111-1111-1111-1111-000000000001', v_household_id, v_admin_user_id, 'ADMIN'),
    ('11111111-1111-1111-1111-000000000002', v_household_id, v_adult_user_id, 'ADULT')
  on conflict (household_id, user_id) do nothing;

  -- =========================================================
  -- User settings, dashboard widgets, and widget preferences
  -- =========================================================

  insert into public.user_settings (user_id, locale, timezone, measurement_system, theme, settings)
  values
    (v_admin_user_id, 'de-DE', 'Europe/Berlin', 'metric', 'system', '{"theme_mode":"system","accent_color":"calm_blue","notifications_enabled":true}'::jsonb),
    (v_adult_user_id, 'de-DE', 'Europe/Berlin', 'metric', 'system', '{"theme_mode":"system","accent_color":"calm_blue","notifications_enabled":true}'::jsonb)
  on conflict (user_id) do nothing;

  insert into public.dashboard_widgets (id, user_id, widget_key, title, position, is_enabled)
  values
    ('22222222-2222-2222-2222-000000000001', v_admin_user_id, 'appointments', 'Termine', 1, true),
    ('22222222-2222-2222-2222-000000000002', v_admin_user_id, 'top_tasks', 'Top-Aufgaben', 2, true),
    ('22222222-2222-2222-2222-000000000003', v_admin_user_id, 'assistant_summary', 'Assistent', 3, true),
    ('22222222-2222-2222-2222-000000000004', v_admin_user_id, 'meals', 'Mahlzeiten', 4, true),
    ('22222222-2222-2222-2222-000000000005', v_admin_user_id, 'routines', 'Routinen', 5, true),
    ('22222222-2222-2222-2222-000000000006', v_admin_user_id, 'shopping_alerts', 'Einkauf', 6, true),
    ('22222222-2222-2222-2222-000000000007', v_admin_user_id, 'household_tasks', 'Haushalt', 7, true),
    ('22222222-2222-2222-2222-000000000008', v_admin_user_id, 'daily_progress', 'Tagesfortschritt', 8, true),
    ('22222222-2222-2222-2222-000000000101', v_adult_user_id, 'appointments', 'Termine', 1, true),
    ('22222222-2222-2222-2222-000000000102', v_adult_user_id, 'top_tasks', 'Top-Aufgaben', 2, true),
    ('22222222-2222-2222-2222-000000000103', v_adult_user_id, 'assistant_summary', 'Assistent', 3, true),
    ('22222222-2222-2222-2222-000000000104', v_adult_user_id, 'meals', 'Mahlzeiten', 4, true),
    ('22222222-2222-2222-2222-000000000105', v_adult_user_id, 'routines', 'Routinen', 5, true),
    ('22222222-2222-2222-2222-000000000106', v_adult_user_id, 'shopping_alerts', 'Einkauf', 6, true),
    ('22222222-2222-2222-2222-000000000107', v_adult_user_id, 'household_tasks', 'Haushalt', 7, true),
    ('22222222-2222-2222-2222-000000000108', v_adult_user_id, 'daily_progress', 'Tagesfortschritt', 8, true)
  on conflict (user_id, widget_key) do nothing;

  insert into public.widget_preferences (id, widget_id, user_id, preferences)
  values
    ('22222222-3333-3333-3333-000000000001', '22222222-2222-2222-2222-000000000001', v_admin_user_id, '{"enabled":true,"position":1}'::jsonb),
    ('22222222-3333-3333-3333-000000000002', '22222222-2222-2222-2222-000000000002', v_admin_user_id, '{"enabled":true,"position":2}'::jsonb),
    ('22222222-3333-3333-3333-000000000003', '22222222-2222-2222-2222-000000000003', v_admin_user_id, '{"enabled":true,"position":3}'::jsonb),
    ('22222222-3333-3333-3333-000000000004', '22222222-2222-2222-2222-000000000004', v_admin_user_id, '{"enabled":true,"position":4}'::jsonb),
    ('22222222-3333-3333-3333-000000000005', '22222222-2222-2222-2222-000000000005', v_admin_user_id, '{"enabled":true,"position":5}'::jsonb),
    ('22222222-3333-3333-3333-000000000006', '22222222-2222-2222-2222-000000000006', v_admin_user_id, '{"enabled":true,"position":6}'::jsonb),
    ('22222222-3333-3333-3333-000000000007', '22222222-2222-2222-2222-000000000007', v_admin_user_id, '{"enabled":true,"position":7}'::jsonb),
    ('22222222-3333-3333-3333-000000000008', '22222222-2222-2222-2222-000000000008', v_admin_user_id, '{"enabled":true,"position":8}'::jsonb),
    ('22222222-3333-3333-3333-000000000101', '22222222-2222-2222-2222-000000000101', v_adult_user_id, '{"enabled":true,"position":1}'::jsonb),
    ('22222222-3333-3333-3333-000000000102', '22222222-2222-2222-2222-000000000102', v_adult_user_id, '{"enabled":true,"position":2}'::jsonb),
    ('22222222-3333-3333-3333-000000000103', '22222222-2222-2222-2222-000000000103', v_adult_user_id, '{"enabled":true,"position":3}'::jsonb),
    ('22222222-3333-3333-3333-000000000104', '22222222-2222-2222-2222-000000000104', v_adult_user_id, '{"enabled":true,"position":4}'::jsonb),
    ('22222222-3333-3333-3333-000000000105', '22222222-2222-2222-2222-000000000105', v_adult_user_id, '{"enabled":true,"position":5}'::jsonb),
    ('22222222-3333-3333-3333-000000000106', '22222222-2222-2222-2222-000000000106', v_adult_user_id, '{"enabled":true,"position":6}'::jsonb),
    ('22222222-3333-3333-3333-000000000107', '22222222-2222-2222-2222-000000000107', v_adult_user_id, '{"enabled":true,"position":7}'::jsonb),
    ('22222222-3333-3333-3333-000000000108', '22222222-2222-2222-2222-000000000108', v_adult_user_id, '{"enabled":true,"position":8}'::jsonb)
  on conflict (widget_id, user_id) do nothing;

  -- =========================================================
  -- Calendar events and day plans
  -- =========================================================

  insert into public.calendar_events (id, household_id, user_id, title, starts_at, ends_at, all_day, location, notes, source_type, created_by)
  values
    ('33333333-3333-3333-3333-000000000001', null, v_admin_user_id, 'Fokusblock Arbeit', current_date + time '09:00', current_date + time '12:00', false, 'Homeoffice', 'Tiefe Arbeit ohne Meetings.', 'MANUAL', v_admin_user_id),
    ('33333333-3333-3333-3333-000000000002', v_household_id, null, 'Familientermin Kinderarzt', current_date + 1 + time '15:30', current_date + 1 + time '16:15', false, 'Praxis am Markt', 'Impfpass und Versichertenkarte mitnehmen.', 'HOUSEHOLD', v_adult_user_id),
    ('33333333-3333-3333-3333-000000000003', v_household_id, null, 'Wocheneinkauf Zeitfenster', current_date + 2 + time '17:15', current_date + 2 + time '18:15', false, 'REWE / dm', 'Einkaufsliste aus Meal Plan nutzen.', 'MEAL_PLAN', v_admin_user_id),
    ('33333333-3333-3333-3333-000000000004', null, v_admin_user_id, 'Gym Krafttraining', current_date + 3 + time '18:30', current_date + 3 + time '19:30', false, 'Fitnessstudio', 'Ganzkörpertraining, moderates Volumen.', 'MANUAL', v_admin_user_id),
    ('33333333-3333-3333-3333-000000000005', v_household_id, null, 'Meal Prep Abend', current_date + 4 + time '19:00', current_date + 4 + time '20:15', false, 'Küche', 'Reis, Hähnchen und Gemüse für zwei Tage vorbereiten.', 'MEAL_PLAN', v_adult_user_id)
  on conflict (id) do nothing;

  insert into public.day_plans (id, household_id, user_id, plan_date, notes, summary, created_by)
  values
    ('33333333-4444-4444-4444-000000000001', v_household_id, null, current_date, 'Ruhig starten, Küche abends zurücksetzen.', '{"daily_focus":"Tagesstruktur halten","energy":"medium"}'::jsonb, v_admin_user_id),
    ('33333333-4444-4444-4444-000000000002', v_household_id, null, current_date + 1, 'Familientermin rechtzeitig einplanen.', '{"daily_focus":"Termine ohne Stress","energy":"medium"}'::jsonb, v_adult_user_id),
    ('33333333-4444-4444-4444-000000000003', v_household_id, null, current_date + 2, 'Einkauf nach der Arbeit erledigen.', '{"daily_focus":"Wocheneinkauf abschliessen","energy":"high"}'::jsonb, v_admin_user_id),
    ('33333333-4444-4444-4444-000000000004', v_household_id, null, current_date + 3, 'Training und einfache Abendroutine.', '{"daily_focus":"Bewegung priorisieren","energy":"medium"}'::jsonb, v_admin_user_id),
    ('33333333-4444-4444-4444-000000000005', v_household_id, null, current_date + 4, 'Meal Prep als gemeinsamer Block.', '{"daily_focus":"Vorbereitung fuer das Wochenende","energy":"medium"}'::jsonb, v_adult_user_id),
    ('33333333-4444-4444-4444-000000000006', v_household_id, null, current_date + 5, 'Haushalt kurz halten, Familienzeit schuetzen.', '{"daily_focus":"Reset und Pause","energy":"low"}'::jsonb, v_admin_user_id),
    ('33333333-4444-4444-4444-000000000007', v_household_id, null, current_date + 6, 'Wochenplanung und Vorräte prüfen.', '{"daily_focus":"Neue Woche vorbereiten","energy":"medium"}'::jsonb, v_adult_user_id)
  on conflict (id) do nothing;

  -- =========================================================
  -- Tasks
  -- =========================================================

  insert into public.tasks (id, household_id, user_id, assignee_user_id, title, description, priority, status, source_type, due_at, created_by)
  values
    ('44444444-4444-4444-4444-000000000001', null, v_admin_user_id, v_admin_user_id, 'Morgen vorbereiten', 'Kalender checken, Tasche packen und Top 3 festlegen.', 'MEDIUM', 'OPEN', 'ROUTINE', current_date + time '21:30', v_admin_user_id),
    ('44444444-4444-4444-4444-000000000002', null, v_admin_user_id, v_admin_user_id, 'Stromrechnung bezahlen', 'Faelligkeit pruefen und Ueberweisung freigeben.', 'HIGH', 'IN_PROGRESS', 'MANUAL', current_date + 1 + time '18:00', v_admin_user_id),
    ('44444444-4444-4444-4444-000000000003', v_household_id, null, v_adult_user_id, 'Kueche reinigen', 'Arbeitsflaechen, Spuele und Herd zuruecksetzen.', 'MEDIUM', 'OPEN', 'HOUSEHOLD', current_date + time '20:30', v_adult_user_id),
    ('44444444-4444-4444-4444-000000000004', v_household_id, null, v_adult_user_id, 'Lunchboxen vorbereiten', 'Wraps und Skyr Bowl fuer morgen vorbereiten.', 'MEDIUM', 'OPEN', 'MEAL_PLAN', current_date + time '20:00', v_adult_user_id),
    ('44444444-4444-4444-4444-000000000005', v_household_id, null, v_admin_user_id, 'Wocheneinkauf erledigen', 'Liste Wocheneinkauf abhaken.', 'HIGH', 'OPEN', 'MEAL_PLAN', current_date + 2 + time '18:15', v_admin_user_id),
    ('44444444-4444-4444-4444-000000000006', v_household_id, null, null, 'Wochenplan pruefen', 'Mahlzeiten, Termine und Haushalt fuer die kommende Woche abstimmen.', 'LOW', 'OPEN', 'SYSTEM', current_date + 6 + time '17:00', v_admin_user_id)
  on conflict (id) do nothing;

  insert into public.task_subtasks (id, task_id, title, is_done, position)
  values
    ('44444444-5555-5555-5555-000000000001', '44444444-4444-4444-4444-000000000001', 'Kalender fuer morgen ansehen', false, 1),
    ('44444444-5555-5555-5555-000000000002', '44444444-4444-4444-4444-000000000001', 'Top 3 Aufgaben notieren', false, 2),
    ('44444444-5555-5555-5555-000000000003', '44444444-4444-4444-4444-000000000005', 'Frische Zutaten kaufen', false, 1),
    ('44444444-5555-5555-5555-000000000004', '44444444-4444-4444-4444-000000000005', 'Haushaltsartikel pruefen', false, 2)
  on conflict (id) do nothing;

  insert into public.task_activity_log (id, task_id, actor_user_id, action, metadata)
  values
    ('44444444-6666-6666-6666-000000000001', '44444444-4444-4444-4444-000000000002', v_admin_user_id, 'created', '{"source":"development_seed"}'::jsonb),
    ('44444444-6666-6666-6666-000000000002', '44444444-4444-4444-4444-000000000003', v_adult_user_id, 'created', '{"source":"development_seed"}'::jsonb)
  on conflict (id) do nothing;

  -- =========================================================
  -- Routines
  -- =========================================================

  insert into public.routines (id, household_id, user_id, name, routine_type, is_active, created_by)
  values
    ('55555555-1111-1111-1111-000000000001', null, v_admin_user_id, 'Lucas Morgenroutine', 'MORNING', true, v_admin_user_id),
    ('55555555-1111-1111-1111-000000000002', null, v_admin_user_id, 'Lucas Abendroutine', 'EVENING', true, v_admin_user_id),
    ('55555555-1111-1111-1111-000000000003', null, v_adult_user_id, 'Leonie Morgenroutine', 'MORNING', true, v_adult_user_id),
    ('55555555-1111-1111-1111-000000000004', v_household_id, null, 'Familien Abend-Reset', 'EVENING', true, v_adult_user_id)
  on conflict (id) do nothing;

  insert into public.routine_steps (id, routine_id, title, notes, duration_minutes, position)
  values
    ('55555555-2222-2222-2222-000000000001', '55555555-1111-1111-1111-000000000001', 'Wasser trinken', 'Grosses Glas direkt nach dem Aufstehen.', 2, 1),
    ('55555555-2222-2222-2222-000000000002', '55555555-1111-1111-1111-000000000001', 'Kurze Mobility', 'Huefte, Ruecken, Schultern.', 8, 2),
    ('55555555-2222-2222-2222-000000000003', '55555555-1111-1111-1111-000000000001', 'Tagesuebersicht pruefen', 'Termine und Zeitbloecke ansehen.', 5, 3),
    ('55555555-2222-2222-2222-000000000004', '55555555-1111-1111-1111-000000000001', 'Top 3 Aufgaben planen', 'Nur die wichtigsten Ergebnisse notieren.', 5, 4),
    ('55555555-2222-2222-2222-000000000005', '55555555-1111-1111-1111-000000000002', 'Kleidung vorbereiten', null, 5, 1),
    ('55555555-2222-2222-2222-000000000006', '55555555-1111-1111-1111-000000000002', 'Kueche zuruecksetzen', null, 10, 2),
    ('55555555-2222-2222-2222-000000000007', '55555555-1111-1111-1111-000000000002', 'Morgen pruefen', 'Kalender und Einkauf ansehen.', 5, 3),
    ('55555555-2222-2222-2222-000000000008', '55555555-1111-1111-1111-000000000002', 'Bildschirm aus Erinnerung', 'Mindestens 30 Minuten vor dem Schlafen.', 1, 4),
    ('55555555-2222-2222-2222-000000000009', '55555555-1111-1111-1111-000000000003', 'Kaffee und Wasser', null, 5, 1),
    ('55555555-2222-2222-2222-000000000010', '55555555-1111-1111-1111-000000000003', 'Lunchbox checken', null, 4, 2),
    ('55555555-2222-2222-2222-000000000011', '55555555-1111-1111-1111-000000000003', 'Tagesplan ueberfliegen', null, 5, 3),
    ('55555555-2222-2222-2222-000000000012', '55555555-1111-1111-1111-000000000004', 'Wohnzimmer resetten', null, 8, 1),
    ('55555555-2222-2222-2222-000000000013', '55555555-1111-1111-1111-000000000004', 'Spuelmaschine starten', null, 5, 2),
    ('55555555-2222-2222-2222-000000000014', '55555555-1111-1111-1111-000000000004', 'Muell pruefen', null, 3, 3)
  on conflict (id) do nothing;

  insert into public.routine_schedules (id, routine_id, days_of_week, starts_at, timezone, is_active)
  values
    ('55555555-3333-3333-3333-000000000001', '55555555-1111-1111-1111-000000000001', array[1,2,3,4,5]::smallint[], '06:45', 'Europe/Berlin', true),
    ('55555555-3333-3333-3333-000000000002', '55555555-1111-1111-1111-000000000002', array[1,2,3,4,5,6,7]::smallint[], '21:15', 'Europe/Berlin', true),
    ('55555555-3333-3333-3333-000000000003', '55555555-1111-1111-1111-000000000003', array[1,2,3,4,5]::smallint[], '07:00', 'Europe/Berlin', true),
    ('55555555-3333-3333-3333-000000000004', '55555555-1111-1111-1111-000000000004', array[1,2,3,4,5,6,7]::smallint[], '20:30', 'Europe/Berlin', true)
  on conflict (id) do nothing;

  insert into public.routine_completions (id, routine_id, user_id, completed_on, notes)
  values
    ('55555555-4444-4444-4444-000000000001', '55555555-1111-1111-1111-000000000001', v_admin_user_id, current_date - 1, 'Guter Start, Mobility kurz gehalten.'),
    ('55555555-4444-4444-4444-000000000002', '55555555-1111-1111-1111-000000000003', v_adult_user_id, current_date - 1, 'Lunchbox direkt mitgenommen.')
  on conflict (routine_id, user_id, completed_on) do nothing;

  -- =========================================================
  -- Nutrition, dietary preferences, allergies, and dislikes
  -- =========================================================

  insert into public.nutrition_profiles (id, user_id, goal, daily_calorie_target, protein_grams_target, notes)
  values
    ('55555555-5555-5555-5555-000000000001', v_admin_user_id, 'LOSE_WEIGHT', 2000, 150, 'Requested carbs/fat targets: carbs 180g, fat 65g. Current schema has no carbs/fat columns.'),
    ('55555555-5555-5555-5555-000000000002', v_adult_user_id, 'HEALTHY_EATING', 1800, 110, 'Requested carbs/fat targets: carbs 190g, fat 60g. Current schema has no carbs/fat columns.')
  on conflict (user_id) do nothing;

  insert into public.dietary_preferences (id, user_id, name, notes)
  values
    ('55555555-6666-6666-6666-000000000001', v_admin_user_id, 'High Protein', 'Proteinreiche Mahlzeiten bevorzugt.'),
    ('55555555-6666-6666-6666-000000000002', v_admin_user_id, 'Schnelle Mahlzeiten', 'Unter der Woche maximal 30 Minuten.'),
    ('55555555-6666-6666-6666-000000000003', v_adult_user_id, 'Familienfreundlich', 'Einfache Gerichte, die gut vorbereitet werden koennen.'),
    ('55555555-6666-6666-6666-000000000004', v_adult_user_id, 'Mediterran', 'Viel Gemuese, leichte Saucen, gute Fette.')
  on conflict (user_id, name) do nothing;

  insert into public.allergies (id, user_id, name, severity, notes)
  values
    ('55555555-7777-7777-7777-000000000001', v_admin_user_id, 'Keine schwere Allergie bekannt', 'none', 'Platzhalter fuer Entwicklung.'),
    ('55555555-7777-7777-7777-000000000002', v_adult_user_id, 'Keine schwere Allergie bekannt', 'none', 'Platzhalter fuer Entwicklung.')
  on conflict (user_id, name) do nothing;

  insert into public.food_dislikes (id, user_id, name, notes)
  values
    ('55555555-8888-8888-8888-000000000001', v_admin_user_id, 'Oliven', 'Nicht in Bowls einplanen.'),
    ('55555555-8888-8888-8888-000000000002', v_admin_user_id, 'Pilze', 'Nur optional fuer Familiengerichte.'),
    ('55555555-8888-8888-8888-000000000003', v_adult_user_id, 'Sehr scharfe Saucen', 'Mild bevorzugt.'),
    ('55555555-8888-8888-8888-000000000004', v_adult_user_id, 'Rosinen', 'Nicht in Porridge verwenden.')
  on conflict (user_id, name) do nothing;

  -- =========================================================
  -- Ingredients
  -- =========================================================

  insert into public.ingredients (id, household_id, name, default_unit, aisle, created_by)
  values
    ('aaaaaaaa-aaaa-aaaa-aaaa-000000000001', v_household_id, 'Hähnchenbrust', 'g', 'Fleisch & Fisch', v_admin_user_id),
    ('aaaaaaaa-aaaa-aaaa-aaaa-000000000002', v_household_id, 'Rinderhackfleisch', 'g', 'Fleisch & Fisch', v_admin_user_id),
    ('aaaaaaaa-aaaa-aaaa-aaaa-000000000003', v_household_id, 'Lachsfilet', 'g', 'Fleisch & Fisch', v_adult_user_id),
    ('aaaaaaaa-aaaa-aaaa-aaaa-000000000004', v_household_id, 'Thunfisch', 'g', 'Fleisch & Fisch', v_adult_user_id),
    ('aaaaaaaa-aaaa-aaaa-aaaa-000000000005', v_household_id, 'Eier', 'Stk', 'Milchprodukte', v_admin_user_id),
    ('aaaaaaaa-aaaa-aaaa-aaaa-000000000006', v_household_id, 'Skyr', 'g', 'Milchprodukte', v_adult_user_id),
    ('aaaaaaaa-aaaa-aaaa-aaaa-000000000007', v_household_id, 'Hüttenkäse', 'g', 'Milchprodukte', v_adult_user_id),
    ('aaaaaaaa-aaaa-aaaa-aaaa-000000000008', v_household_id, 'Reis', 'g', 'Trockenware', v_admin_user_id),
    ('aaaaaaaa-aaaa-aaaa-aaaa-000000000009', v_household_id, 'Kartoffeln', 'g', 'Obst & Gemüse', v_admin_user_id),
    ('aaaaaaaa-aaaa-aaaa-aaaa-000000000010', v_household_id, 'Süßkartoffeln', 'g', 'Obst & Gemüse', v_adult_user_id),
    ('aaaaaaaa-aaaa-aaaa-aaaa-000000000011', v_household_id, 'Haferflocken', 'g', 'Trockenware', v_adult_user_id),
    ('aaaaaaaa-aaaa-aaaa-aaaa-000000000012', v_household_id, 'Vollkornnudeln', 'g', 'Trockenware', v_admin_user_id),
    ('aaaaaaaa-aaaa-aaaa-aaaa-000000000013', v_household_id, 'Wraps', 'Stk', 'Trockenware', v_adult_user_id),
    ('aaaaaaaa-aaaa-aaaa-aaaa-000000000014', v_household_id, 'Brokkoli', 'g', 'Obst & Gemüse', v_admin_user_id),
    ('aaaaaaaa-aaaa-aaaa-aaaa-000000000015', v_household_id, 'Paprika', 'g', 'Obst & Gemüse', v_adult_user_id),
    ('aaaaaaaa-aaaa-aaaa-aaaa-000000000016', v_household_id, 'Zucchini', 'g', 'Obst & Gemüse', v_adult_user_id),
    ('aaaaaaaa-aaaa-aaaa-aaaa-000000000017', v_household_id, 'Karotten', 'g', 'Obst & Gemüse', v_admin_user_id),
    ('aaaaaaaa-aaaa-aaaa-aaaa-000000000018', v_household_id, 'Gurke', 'g', 'Obst & Gemüse', v_adult_user_id),
    ('aaaaaaaa-aaaa-aaaa-aaaa-000000000019', v_household_id, 'Tomaten', 'g', 'Obst & Gemüse', v_adult_user_id),
    ('aaaaaaaa-aaaa-aaaa-aaaa-000000000020', v_household_id, 'Spinat', 'g', 'Obst & Gemüse', v_admin_user_id),
    ('aaaaaaaa-aaaa-aaaa-aaaa-000000000021', v_household_id, 'Olivenöl', 'ml', 'Trockenware', v_admin_user_id),
    ('aaaaaaaa-aaaa-aaaa-aaaa-000000000022', v_household_id, 'Griechischer Joghurt', 'g', 'Milchprodukte', v_adult_user_id),
    ('aaaaaaaa-aaaa-aaaa-aaaa-000000000023', v_household_id, 'Tomatensauce', 'g', 'Trockenware', v_adult_user_id),
    ('aaaaaaaa-aaaa-aaaa-aaaa-000000000024', v_household_id, 'Teriyaki Sauce', 'ml', 'Trockenware', v_admin_user_id),
    ('aaaaaaaa-aaaa-aaaa-aaaa-000000000025', v_household_id, 'Light Käse', 'g', 'Milchprodukte', v_adult_user_id),
    ('aaaaaaaa-aaaa-aaaa-aaaa-000000000026', v_household_id, 'Erdnussbutter', 'g', 'Trockenware', v_admin_user_id),
    ('aaaaaaaa-aaaa-aaaa-aaaa-000000000027', v_household_id, 'Beerenmix', 'g', 'Tiefkühl', v_adult_user_id)
  on conflict (household_id, name) do nothing;

  -- Macro examples requested by the product brief, not inserted because the current schema has no nutrition columns:
  -- Hähnchenbrust per 100g: 165 kcal, 31g protein, 0g carbs, 3.6g fat.
  -- Reis cooked per 100g: 130 kcal, 2.7g protein, 28g carbs, 0.3g fat.
  -- Skyr per 100g: 63 kcal, 11g protein, 4g carbs, 0.2g fat.

  -- =========================================================
  -- Recipes, components, and recipe ingredients
  -- =========================================================

  insert into public.recipes (id, household_id, title, description, instructions, prep_minutes, cook_minutes, servings, meal_types, created_by)
  values
    ('bbbbbbbb-bbbb-bbbb-bbbb-000000000001', v_household_id, 'High Protein Chicken Rice Bowl', 'Proteinreiche Bowl mit Hähnchen, Reis, Brokkoli und Joghurtsauce.', 'Reis kochen. Hähnchen würzen und anbraten. Brokkoli dämpfen. Alles mit Joghurtsauce servieren.', 15, 20, 2, array['LUNCH','DINNER']::public.meal_type[], v_admin_user_id),
    ('bbbbbbbb-bbbb-bbbb-bbbb-000000000002', v_household_id, 'Beef Potato Skillet', 'Schnelle Pfanne mit Rinderhack, Kartoffeln und Paprika.', 'Kartoffeln vorkochen. Hackfleisch anbraten. Paprika zugeben und alles zusammen abschmecken.', 10, 25, 3, array['DINNER']::public.meal_type[], v_admin_user_id),
    ('bbbbbbbb-bbbb-bbbb-bbbb-000000000003', v_household_id, 'Salmon Sweet Potato Plate', 'Lachs mit Süßkartoffeln und Spinat.', 'Süßkartoffeln im Ofen rösten. Lachs garen. Spinat kurz in der Pfanne zusammenfallen lassen.', 15, 30, 2, array['DINNER']::public.meal_type[], v_adult_user_id),
    ('bbbbbbbb-bbbb-bbbb-bbbb-000000000004', v_household_id, 'Protein Porridge', 'Haferflocken mit Skyr, Beeren und Erdnussbutter.', 'Haferflocken mit Wasser oder Milch kochen. Skyr unterrühren und mit Beeren toppen.', 5, 8, 1, array['BREAKFAST']::public.meal_type[], v_admin_user_id),
    ('bbbbbbbb-bbbb-bbbb-bbbb-000000000005', v_household_id, 'Skyr Berry Bowl', 'Schnelles Frühstück mit Skyr, Beeren und Haferflocken.', 'Skyr in eine Schüssel geben. Beeren und Haferflocken ergänzen.', 5, 0, 1, array['BREAKFAST','SNACK']::public.meal_type[], v_adult_user_id),
    ('bbbbbbbb-bbbb-bbbb-bbbb-000000000006', v_household_id, 'Chicken Wraps', 'Familienfreundliche Wraps mit Hähnchen, Gurke, Tomaten und Joghurtsauce.', 'Hähnchen anbraten. Gemüse schneiden. Wraps belegen und einrollen.', 15, 15, 4, array['LUNCH','DINNER']::public.meal_type[], v_adult_user_id),
    ('bbbbbbbb-bbbb-bbbb-bbbb-000000000007', v_household_id, 'Tuna Pasta Bowl', 'Vollkornnudeln mit Thunfisch, Tomaten und Spinat.', 'Nudeln kochen. Thunfisch, Tomaten und Spinat einrühren. Mit etwas Olivenöl servieren.', 10, 15, 2, array['LUNCH','DINNER']::public.meal_type[], v_admin_user_id),
    ('bbbbbbbb-bbbb-bbbb-bbbb-000000000008', v_household_id, 'Family Tomato Pasta', 'Einfache Tomatenpasta für die ganze Familie.', 'Nudeln kochen. Tomatensauce erwärmen. Mit Light Käse servieren.', 10, 15, 4, array['DINNER']::public.meal_type[], v_adult_user_id)
  on conflict (id) do nothing;

  insert into public.recipe_components (id, recipe_id, component_type, name, position)
  values
    ('bbbbbbbb-1111-1111-1111-000000000001', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000001', 'PROTEIN', 'Hähnchen', 1),
    ('bbbbbbbb-1111-1111-1111-000000000002', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000001', 'CARB', 'Reis', 2),
    ('bbbbbbbb-1111-1111-1111-000000000003', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000001', 'VEGETABLE', 'Brokkoli', 3),
    ('bbbbbbbb-1111-1111-1111-000000000004', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000001', 'SAUCE', 'Joghurt Knoblauch Sauce', 4),
    ('bbbbbbbb-1111-1111-1111-000000000005', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000002', 'PROTEIN', 'Rinderhack', 1),
    ('bbbbbbbb-1111-1111-1111-000000000006', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000002', 'CARB', 'Kartoffeln', 2),
    ('bbbbbbbb-1111-1111-1111-000000000007', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000003', 'PROTEIN', 'Lachs', 1),
    ('bbbbbbbb-1111-1111-1111-000000000008', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000003', 'CARB', 'Süßkartoffeln', 2),
    ('bbbbbbbb-1111-1111-1111-000000000009', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000004', 'CARB', 'Haferbasis', 1),
    ('bbbbbbbb-1111-1111-1111-000000000010', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000005', 'PROTEIN', 'Skyr', 1),
    ('bbbbbbbb-1111-1111-1111-000000000011', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000006', 'EXTRA', 'Wrap Füllung', 1),
    ('bbbbbbbb-1111-1111-1111-000000000012', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000007', 'PROTEIN', 'Thunfisch Pasta', 1),
    ('bbbbbbbb-1111-1111-1111-000000000013', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000008', 'SAUCE', 'Tomatenpasta', 1)
  on conflict (id) do nothing;

  insert into public.recipe_ingredients (id, recipe_id, component_id, ingredient_id, name, quantity, unit, notes, position)
  values
    ('bbbbbbbb-2222-2222-2222-000000000001', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000001', 'bbbbbbbb-1111-1111-1111-000000000001', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000001', 'Hähnchenbrust', 300, 'g', null, 1),
    ('bbbbbbbb-2222-2222-2222-000000000002', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000001', 'bbbbbbbb-1111-1111-1111-000000000002', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000008', 'Reis', 160, 'g', 'Trockengewicht', 2),
    ('bbbbbbbb-2222-2222-2222-000000000003', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000001', 'bbbbbbbb-1111-1111-1111-000000000003', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000014', 'Brokkoli', 300, 'g', null, 3),
    ('bbbbbbbb-2222-2222-2222-000000000004', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000001', 'bbbbbbbb-1111-1111-1111-000000000004', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000022', 'Griechischer Joghurt', 120, 'g', null, 4),
    ('bbbbbbbb-2222-2222-2222-000000000005', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000002', 'bbbbbbbb-1111-1111-1111-000000000005', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000002', 'Rinderhackfleisch', 400, 'g', null, 1),
    ('bbbbbbbb-2222-2222-2222-000000000006', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000002', 'bbbbbbbb-1111-1111-1111-000000000006', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000009', 'Kartoffeln', 600, 'g', null, 2),
    ('bbbbbbbb-2222-2222-2222-000000000007', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000003', 'bbbbbbbb-1111-1111-1111-000000000007', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000003', 'Lachsfilet', 300, 'g', null, 1),
    ('bbbbbbbb-2222-2222-2222-000000000008', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000003', 'bbbbbbbb-1111-1111-1111-000000000008', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000010', 'Süßkartoffeln', 500, 'g', null, 2),
    ('bbbbbbbb-2222-2222-2222-000000000009', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000004', 'bbbbbbbb-1111-1111-1111-000000000009', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000011', 'Haferflocken', 60, 'g', null, 1),
    ('bbbbbbbb-2222-2222-2222-000000000010', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000004', 'bbbbbbbb-1111-1111-1111-000000000009', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000006', 'Skyr', 200, 'g', null, 2),
    ('bbbbbbbb-2222-2222-2222-000000000011', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000005', 'bbbbbbbb-1111-1111-1111-000000000010', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000006', 'Skyr', 250, 'g', null, 1),
    ('bbbbbbbb-2222-2222-2222-000000000012', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000006', 'bbbbbbbb-1111-1111-1111-000000000011', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000013', 'Wraps', 4, 'Stk', null, 1),
    ('bbbbbbbb-2222-2222-2222-000000000013', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000006', 'bbbbbbbb-1111-1111-1111-000000000011', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000001', 'Hähnchenbrust', 350, 'g', null, 2),
    ('bbbbbbbb-2222-2222-2222-000000000014', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000007', 'bbbbbbbb-1111-1111-1111-000000000012', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000004', 'Thunfisch', 160, 'g', null, 1),
    ('bbbbbbbb-2222-2222-2222-000000000015', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000007', 'bbbbbbbb-1111-1111-1111-000000000012', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000012', 'Vollkornnudeln', 180, 'g', null, 2),
    ('bbbbbbbb-2222-2222-2222-000000000016', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000008', 'bbbbbbbb-1111-1111-1111-000000000013', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000012', 'Vollkornnudeln', 350, 'g', null, 1),
    ('bbbbbbbb-2222-2222-2222-000000000017', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000008', 'bbbbbbbb-1111-1111-1111-000000000013', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000023', 'Tomatensauce', 500, 'g', null, 2)
  on conflict (id) do nothing;

  -- =========================================================
  -- Food modules for modular meal planning
  -- =========================================================

  insert into public.food_modules (id, household_id, name, module_type, description, prep_minutes, created_by)
  values
    ('cccccccc-cccc-cccc-cccc-000000000001', v_household_id, 'Gegrilltes Hähnchen', 'PROTEIN', 'Einfach gewürzte Hähnchenbrust für Bowls und Wraps.', 20, v_admin_user_id),
    ('cccccccc-cccc-cccc-cccc-000000000002', v_household_id, 'Rinderhack', 'PROTEIN', 'Mageres Hackfleisch angebraten.', 18, v_admin_user_id),
    ('cccccccc-cccc-cccc-cccc-000000000003', v_household_id, 'Lachsfilet', 'PROTEIN', 'Ofenlachs mit Zitrone und Kräutern.', 25, v_adult_user_id),
    ('cccccccc-cccc-cccc-cccc-000000000004', v_household_id, 'Gekochte Eier', 'PROTEIN', 'Meal-Prep Eier für Frühstück und Snacks.', 12, v_adult_user_id),
    ('cccccccc-cccc-cccc-cccc-000000000005', v_household_id, 'Gekochter Reis', 'CARB', 'Basismenge Reis für Bowls.', 20, v_admin_user_id),
    ('cccccccc-cccc-cccc-cccc-000000000006', v_household_id, 'Geröstete Kartoffeln', 'CARB', 'Kartoffelwürfel aus dem Ofen.', 35, v_admin_user_id),
    ('cccccccc-cccc-cccc-cccc-000000000007', v_household_id, 'Haferbasis', 'BREAKFAST_BASE', 'Haferflocken als Frühstücksbasis.', 8, v_adult_user_id),
    ('cccccccc-cccc-cccc-cccc-000000000008', v_household_id, 'Vollkornpasta', 'CARB', 'Gekochte Vollkornnudeln.', 15, v_adult_user_id),
    ('cccccccc-cccc-cccc-cccc-000000000009', v_household_id, 'Gedämpfter Brokkoli', 'VEGETABLE', 'Brokkoli als Gemüsebaustein.', 10, v_admin_user_id),
    ('cccccccc-cccc-cccc-cccc-000000000010', v_household_id, 'Gemischtes Paprikagemüse', 'VEGETABLE', 'Paprika und Karotten aus der Pfanne.', 15, v_adult_user_id),
    ('cccccccc-cccc-cccc-cccc-000000000011', v_household_id, 'Zucchini-Pfanne', 'VEGETABLE', 'Milde Zucchini mit Tomaten.', 15, v_adult_user_id),
    ('cccccccc-cccc-cccc-cccc-000000000012', v_household_id, 'Joghurt Knoblauch Sauce', 'SAUCE', 'Leichte Sauce mit griechischem Joghurt.', 5, v_admin_user_id),
    ('cccccccc-cccc-cccc-cccc-000000000013', v_household_id, 'Tomate Basilikum Sauce', 'SAUCE', 'Schnelle Tomatensauce.', 10, v_adult_user_id),
    ('cccccccc-cccc-cccc-cccc-000000000014', v_household_id, 'Teriyaki Light Sauce', 'SAUCE', 'Leichte Teriyaki Sauce für Bowls.', 5, v_admin_user_id)
  on conflict (household_id, name) do nothing;

  insert into public.food_module_ingredients (id, food_module_id, ingredient_id, name, quantity, unit, notes, position)
  values
    ('cccccccc-1111-1111-1111-000000000001', 'cccccccc-cccc-cccc-cccc-000000000001', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000001', 'Hähnchenbrust', 500, 'g', null, 1),
    ('cccccccc-1111-1111-1111-000000000002', 'cccccccc-cccc-cccc-cccc-000000000002', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000002', 'Rinderhackfleisch', 500, 'g', null, 1),
    ('cccccccc-1111-1111-1111-000000000003', 'cccccccc-cccc-cccc-cccc-000000000003', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000003', 'Lachsfilet', 400, 'g', null, 1),
    ('cccccccc-1111-1111-1111-000000000004', 'cccccccc-cccc-cccc-cccc-000000000004', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000005', 'Eier', 6, 'Stk', null, 1),
    ('cccccccc-1111-1111-1111-000000000005', 'cccccccc-cccc-cccc-cccc-000000000005', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000008', 'Reis', 300, 'g', 'Trockengewicht', 1),
    ('cccccccc-1111-1111-1111-000000000006', 'cccccccc-cccc-cccc-cccc-000000000006', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000009', 'Kartoffeln', 800, 'g', null, 1),
    ('cccccccc-1111-1111-1111-000000000007', 'cccccccc-cccc-cccc-cccc-000000000007', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000011', 'Haferflocken', 80, 'g', null, 1),
    ('cccccccc-1111-1111-1111-000000000008', 'cccccccc-cccc-cccc-cccc-000000000008', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000012', 'Vollkornnudeln', 300, 'g', null, 1),
    ('cccccccc-1111-1111-1111-000000000009', 'cccccccc-cccc-cccc-cccc-000000000009', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000014', 'Brokkoli', 500, 'g', null, 1),
    ('cccccccc-1111-1111-1111-000000000010', 'cccccccc-cccc-cccc-cccc-000000000010', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000015', 'Paprika', 300, 'g', null, 1),
    ('cccccccc-1111-1111-1111-000000000011', 'cccccccc-cccc-cccc-cccc-000000000011', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000016', 'Zucchini', 300, 'g', null, 1),
    ('cccccccc-1111-1111-1111-000000000012', 'cccccccc-cccc-cccc-cccc-000000000012', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000022', 'Griechischer Joghurt', 200, 'g', null, 1),
    ('cccccccc-1111-1111-1111-000000000013', 'cccccccc-cccc-cccc-cccc-000000000013', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000023', 'Tomatensauce', 400, 'g', null, 1),
    ('cccccccc-1111-1111-1111-000000000014', 'cccccccc-cccc-cccc-cccc-000000000014', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000024', 'Teriyaki Sauce', 100, 'ml', null, 1)
  on conflict (id) do nothing;

  -- =========================================================
  -- Meal plan and modular planned meals
  -- =========================================================

  insert into public.meal_plans (id, household_id, name, starts_on, ends_on, created_by)
  values (v_meal_plan_id, v_household_id, 'Aktuelle Woche', v_week_start, v_week_start + 6, v_admin_user_id)
  on conflict (id) do nothing;

  insert into public.planned_meals (id, household_id, meal_plan_id, planned_on, meal_type, notes, created_by)
  values
    ('dddddddd-dddd-dddd-dddd-000000000001', v_household_id, v_meal_plan_id, v_week_start + 0, 'BREAKFAST', 'Protein Porridge als ruhiger Start.', v_admin_user_id),
    ('dddddddd-dddd-dddd-dddd-000000000002', v_household_id, v_meal_plan_id, v_week_start + 0, 'LUNCH', 'Chicken Bowl Reste.', v_admin_user_id),
    ('dddddddd-dddd-dddd-dddd-000000000003', v_household_id, v_meal_plan_id, v_week_start + 0, 'DINNER', 'Modulare Bowl: Hähnchen, Reis, Brokkoli, Sauce.', v_adult_user_id),
    ('dddddddd-dddd-dddd-dddd-000000000004', v_household_id, v_meal_plan_id, v_week_start + 1, 'BREAKFAST', 'Skyr Bowl.', v_adult_user_id),
    ('dddddddd-dddd-dddd-dddd-000000000005', v_household_id, v_meal_plan_id, v_week_start + 1, 'LUNCH', 'Chicken Wraps.', v_adult_user_id),
    ('dddddddd-dddd-dddd-dddd-000000000006', v_household_id, v_meal_plan_id, v_week_start + 1, 'DINNER', 'Beef Potato Skillet.', v_admin_user_id),
    ('dddddddd-dddd-dddd-dddd-000000000007', v_household_id, v_meal_plan_id, v_week_start + 2, 'BREAKFAST', 'Haferbasis mit Skyr.', v_admin_user_id),
    ('dddddddd-dddd-dddd-dddd-000000000008', v_household_id, v_meal_plan_id, v_week_start + 2, 'LUNCH', 'Tuna Pasta Bowl.', v_admin_user_id),
    ('dddddddd-dddd-dddd-dddd-000000000009', v_household_id, v_meal_plan_id, v_week_start + 2, 'DINNER', 'Lachs und Süßkartoffeln.', v_adult_user_id),
    ('dddddddd-dddd-dddd-dddd-000000000010', v_household_id, v_meal_plan_id, v_week_start + 3, 'BREAKFAST', 'Skyr Berry Bowl.', v_adult_user_id),
    ('dddddddd-dddd-dddd-dddd-000000000011', v_household_id, v_meal_plan_id, v_week_start + 3, 'LUNCH', 'Vollkornpasta mit Tomatensauce.', v_adult_user_id),
    ('dddddddd-dddd-dddd-dddd-000000000012', v_household_id, v_meal_plan_id, v_week_start + 3, 'DINNER', 'Teriyaki Chicken Bowl.', v_admin_user_id),
    ('dddddddd-dddd-dddd-dddd-000000000013', v_household_id, v_meal_plan_id, v_week_start + 4, 'BREAKFAST', 'Gekochte Eier und Haferbasis.', v_admin_user_id),
    ('dddddddd-dddd-dddd-dddd-000000000014', v_household_id, v_meal_plan_id, v_week_start + 4, 'LUNCH', 'Wraps mit Gemüse.', v_adult_user_id),
    ('dddddddd-dddd-dddd-dddd-000000000015', v_household_id, v_meal_plan_id, v_week_start + 4, 'DINNER', 'Family Tomato Pasta.', v_adult_user_id),
    ('dddddddd-dddd-dddd-dddd-000000000016', v_household_id, v_meal_plan_id, v_week_start + 5, 'BREAKFAST', 'Skyr und Beeren.', v_admin_user_id),
    ('dddddddd-dddd-dddd-dddd-000000000017', v_household_id, v_meal_plan_id, v_week_start + 5, 'LUNCH', 'Kartoffeln mit Eiern.', v_admin_user_id),
    ('dddddddd-dddd-dddd-dddd-000000000018', v_household_id, v_meal_plan_id, v_week_start + 5, 'DINNER', 'Lachs Bowl.', v_adult_user_id),
    ('dddddddd-dddd-dddd-dddd-000000000019', v_household_id, v_meal_plan_id, v_week_start + 6, 'BREAKFAST', 'Protein Porridge.', v_adult_user_id),
    ('dddddddd-dddd-dddd-dddd-000000000020', v_household_id, v_meal_plan_id, v_week_start + 6, 'LUNCH', 'Reste-Bowl modular.', v_admin_user_id),
    ('dddddddd-dddd-dddd-dddd-000000000021', v_household_id, v_meal_plan_id, v_week_start + 6, 'DINNER', 'Wochenabschluss Pasta.', v_adult_user_id)
  on conflict (id) do nothing;

  insert into public.planned_meal_items (id, household_id, planned_meal_id, item_type, recipe_id, food_module_id, custom_name, servings, position, notes)
  values
    ('dddddddd-1111-1111-1111-000000000001', v_household_id, 'dddddddd-dddd-dddd-dddd-000000000001', 'FOOD_MODULE', null, 'cccccccc-cccc-cccc-cccc-000000000007', null, 1, 1, 'Haferbasis'),
    ('dddddddd-1111-1111-1111-000000000002', v_household_id, 'dddddddd-dddd-dddd-dddd-000000000001', 'CUSTOM', null, null, 'Skyr und Beeren', 1, 2, null),
    ('dddddddd-1111-1111-1111-000000000003', v_household_id, 'dddddddd-dddd-dddd-dddd-000000000003', 'FOOD_MODULE', null, 'cccccccc-cccc-cccc-cccc-000000000001', null, 2, 1, null),
    ('dddddddd-1111-1111-1111-000000000004', v_household_id, 'dddddddd-dddd-dddd-dddd-000000000003', 'FOOD_MODULE', null, 'cccccccc-cccc-cccc-cccc-000000000005', null, 2, 2, null),
    ('dddddddd-1111-1111-1111-000000000005', v_household_id, 'dddddddd-dddd-dddd-dddd-000000000003', 'FOOD_MODULE', null, 'cccccccc-cccc-cccc-cccc-000000000009', null, 2, 3, null),
    ('dddddddd-1111-1111-1111-000000000006', v_household_id, 'dddddddd-dddd-dddd-dddd-000000000003', 'FOOD_MODULE', null, 'cccccccc-cccc-cccc-cccc-000000000012', null, 2, 4, null),
    ('dddddddd-1111-1111-1111-000000000007', v_household_id, 'dddddddd-dddd-dddd-dddd-000000000005', 'RECIPE', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000006', null, null, 2, 1, null),
    ('dddddddd-1111-1111-1111-000000000008', v_household_id, 'dddddddd-dddd-dddd-dddd-000000000006', 'RECIPE', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000002', null, null, 3, 1, null),
    ('dddddddd-1111-1111-1111-000000000009', v_household_id, 'dddddddd-dddd-dddd-dddd-000000000009', 'RECIPE', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000003', null, null, 2, 1, null),
    ('dddddddd-1111-1111-1111-000000000010', v_household_id, 'dddddddd-dddd-dddd-dddd-000000000012', 'FOOD_MODULE', null, 'cccccccc-cccc-cccc-cccc-000000000001', null, 2, 1, null),
    ('dddddddd-1111-1111-1111-000000000011', v_household_id, 'dddddddd-dddd-dddd-dddd-000000000012', 'FOOD_MODULE', null, 'cccccccc-cccc-cccc-cccc-000000000005', null, 2, 2, null),
    ('dddddddd-1111-1111-1111-000000000012', v_household_id, 'dddddddd-dddd-dddd-dddd-000000000012', 'FOOD_MODULE', null, 'cccccccc-cccc-cccc-cccc-000000000014', null, 2, 3, null),
    ('dddddddd-1111-1111-1111-000000000013', v_household_id, 'dddddddd-dddd-dddd-dddd-000000000015', 'RECIPE', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000008', null, null, 4, 1, null),
    ('dddddddd-1111-1111-1111-000000000014', v_household_id, 'dddddddd-dddd-dddd-dddd-000000000020', 'FOOD_MODULE', null, 'cccccccc-cccc-cccc-cccc-000000000002', null, 2, 1, null),
    ('dddddddd-1111-1111-1111-000000000015', v_household_id, 'dddddddd-dddd-dddd-dddd-000000000020', 'FOOD_MODULE', null, 'cccccccc-cccc-cccc-cccc-000000000006', null, 2, 2, null),
    ('dddddddd-1111-1111-1111-000000000016', v_household_id, 'dddddddd-dddd-dddd-dddd-000000000021', 'RECIPE', 'bbbbbbbb-bbbb-bbbb-bbbb-000000000008', null, null, 4, 1, null)
  on conflict (id) do nothing;

  -- =========================================================
  -- Shopping lists, categories, and items
  -- =========================================================

  insert into public.shopping_categories (id, household_id, name, position)
  values
    ('eeeeeeee-1111-1111-1111-000000000001', v_household_id, 'Obst & Gemüse', 1),
    ('eeeeeeee-1111-1111-1111-000000000002', v_household_id, 'Fleisch & Fisch', 2),
    ('eeeeeeee-1111-1111-1111-000000000003', v_household_id, 'Milchprodukte', 3),
    ('eeeeeeee-1111-1111-1111-000000000004', v_household_id, 'Trockenware', 4),
    ('eeeeeeee-1111-1111-1111-000000000005', v_household_id, 'Tiefkühl', 5),
    ('eeeeeeee-1111-1111-1111-000000000006', v_household_id, 'Haushalt', 6),
    ('eeeeeeee-1111-1111-1111-000000000007', v_household_id, 'Hygiene', 7),
    ('eeeeeeee-1111-1111-1111-000000000008', v_household_id, 'Tierbedarf', 8)
  on conflict (household_id, name) do nothing;

  insert into public.shopping_lists (id, household_id, name, shopping_date, is_archived, created_by)
  values (v_shopping_list_id, v_household_id, 'Wocheneinkauf', current_date + 2, false, v_admin_user_id)
  on conflict (id) do nothing;

  insert into public.shopping_items (id, household_id, shopping_list_id, category_id, ingredient_id, name, quantity, unit, is_checked, source_type, source_id, assigned_user_id, notes, position)
  values
    ('eeeeeeee-2222-2222-2222-000000000001', v_household_id, v_shopping_list_id, 'eeeeeeee-1111-1111-1111-000000000002', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000001', 'Hähnchenbrust', 1200, 'g', false, 'MEAL_PLAN', v_meal_plan_id, v_admin_user_id, null, 1),
    ('eeeeeeee-2222-2222-2222-000000000002', v_household_id, v_shopping_list_id, 'eeeeeeee-1111-1111-1111-000000000004', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000008', 'Reis', 1000, 'g', false, 'MEAL_PLAN', v_meal_plan_id, v_admin_user_id, null, 2),
    ('eeeeeeee-2222-2222-2222-000000000003', v_household_id, v_shopping_list_id, 'eeeeeeee-1111-1111-1111-000000000001', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000014', 'Brokkoli', 800, 'g', false, 'MEAL_PLAN', v_meal_plan_id, v_adult_user_id, null, 3),
    ('eeeeeeee-2222-2222-2222-000000000004', v_household_id, v_shopping_list_id, 'eeeeeeee-1111-1111-1111-000000000003', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000006', 'Skyr', 1000, 'g', false, 'MEAL_PLAN', v_meal_plan_id, v_adult_user_id, null, 4),
    ('eeeeeeee-2222-2222-2222-000000000005', v_household_id, v_shopping_list_id, 'eeeeeeee-1111-1111-1111-000000000003', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000005', 'Eier', 10, 'Stk', false, 'MEAL_PLAN', v_meal_plan_id, v_adult_user_id, null, 5),
    ('eeeeeeee-2222-2222-2222-000000000006', v_household_id, v_shopping_list_id, 'eeeeeeee-1111-1111-1111-000000000001', 'aaaaaaaa-aaaa-aaaa-aaaa-000000000019', 'Tomaten', 600, 'g', false, 'MEAL_PLAN', v_meal_plan_id, v_adult_user_id, null, 6),
    ('eeeeeeee-2222-2222-2222-000000000007', v_household_id, v_shopping_list_id, 'eeeeeeee-1111-1111-1111-000000000007', null, 'Toilettenpapier', 1, 'Packung', false, 'HOUSEHOLD', null, v_admin_user_id, 'Aus Vorratsliste.', 7),
    ('eeeeeeee-2222-2222-2222-000000000008', v_household_id, v_shopping_list_id, 'eeeeeeee-1111-1111-1111-000000000006', null, 'Spülmittel', 1, 'Flasche', false, 'HOUSEHOLD', null, v_adult_user_id, 'Aus Vorratsliste.', 8),
    ('eeeeeeee-2222-2222-2222-000000000009', v_household_id, v_shopping_list_id, 'eeeeeeee-1111-1111-1111-000000000008', null, 'Katzenstreu', 1, 'Sack', false, 'MANUAL', null, v_admin_user_id, null, 9)
  on conflict (id) do nothing;

  -- =========================================================
  -- Rooms, chores, schedules, completions, and supplies
  -- =========================================================

  insert into public.rooms (id, household_id, name, position)
  values
    ('ffffffff-1111-1111-1111-000000000001', v_household_id, 'Küche', 1),
    ('ffffffff-1111-1111-1111-000000000002', v_household_id, 'Bad', 2),
    ('ffffffff-1111-1111-1111-000000000003', v_household_id, 'Wohnzimmer', 3),
    ('ffffffff-1111-1111-1111-000000000004', v_household_id, 'Schlafzimmer', 4),
    ('ffffffff-1111-1111-1111-000000000005', v_household_id, 'Kinderzimmer', 5),
    ('ffffffff-1111-1111-1111-000000000006', v_household_id, 'Flur', 6)
  on conflict (household_id, name) do nothing;

  insert into public.household_chores (id, household_id, room_id, title, description, priority, default_assignee_user_id, created_by)
  values
    ('ffffffff-2222-2222-2222-000000000001', v_household_id, 'ffffffff-1111-1111-1111-000000000001', 'Küche aufräumen', 'Arbeitsflächen, Spüle und Spülmaschine.', 'MEDIUM', v_adult_user_id, v_adult_user_id),
    ('ffffffff-2222-2222-2222-000000000002', v_household_id, 'ffffffff-1111-1111-1111-000000000002', 'Bad reinigen', 'Waschbecken, Toilette, Spiegel.', 'HIGH', v_admin_user_id, v_admin_user_id),
    ('ffffffff-2222-2222-2222-000000000003', v_household_id, 'ffffffff-1111-1111-1111-000000000003', 'Staubsaugen', 'Wohnzimmer, Flur und Schlafzimmer.', 'MEDIUM', v_admin_user_id, v_adult_user_id),
    ('ffffffff-2222-2222-2222-000000000004', v_household_id, 'ffffffff-1111-1111-1111-000000000006', 'Müll rausbringen', 'Restmüll und Papier prüfen.', 'LOW', v_admin_user_id, v_admin_user_id),
    ('ffffffff-2222-2222-2222-000000000005', v_household_id, 'ffffffff-1111-1111-1111-000000000004', 'Wäsche starten', 'Eine Maschine starten und Timer setzen.', 'MEDIUM', v_adult_user_id, v_adult_user_id),
    ('ffffffff-2222-2222-2222-000000000006', v_household_id, 'ffffffff-1111-1111-1111-000000000006', 'Katzenklo reinigen', 'Streu prüfen und reinigen.', 'HIGH', v_admin_user_id, v_admin_user_id),
    ('ffffffff-2222-2222-2222-000000000007', v_household_id, 'ffffffff-1111-1111-1111-000000000004', 'Bettwäsche wechseln', 'Alle zwei Wochen wechseln.', 'LOW', v_adult_user_id, v_adult_user_id)
  on conflict (id) do nothing;

  insert into public.chore_schedules (id, chore_id, rrule, starts_on, timezone)
  values
    ('ffffffff-3333-3333-3333-000000000001', 'ffffffff-2222-2222-2222-000000000001', 'FREQ=DAILY;INTERVAL=1', current_date, 'Europe/Berlin'),
    ('ffffffff-3333-3333-3333-000000000002', 'ffffffff-2222-2222-2222-000000000002', 'FREQ=WEEKLY;BYDAY=SA', current_date, 'Europe/Berlin'),
    ('ffffffff-3333-3333-3333-000000000003', 'ffffffff-2222-2222-2222-000000000003', 'FREQ=WEEKLY;BYDAY=WE,SA', current_date, 'Europe/Berlin'),
    ('ffffffff-3333-3333-3333-000000000004', 'ffffffff-2222-2222-2222-000000000004', 'FREQ=WEEKLY;BYDAY=MO,TH', current_date, 'Europe/Berlin'),
    ('ffffffff-3333-3333-3333-000000000005', 'ffffffff-2222-2222-2222-000000000005', 'FREQ=WEEKLY;BYDAY=TU,FR', current_date, 'Europe/Berlin'),
    ('ffffffff-3333-3333-3333-000000000006', 'ffffffff-2222-2222-2222-000000000006', 'FREQ=DAILY;INTERVAL=1', current_date, 'Europe/Berlin'),
    ('ffffffff-3333-3333-3333-000000000007', 'ffffffff-2222-2222-2222-000000000007', 'FREQ=WEEKLY;INTERVAL=2;BYDAY=SU', current_date, 'Europe/Berlin')
  on conflict (id) do nothing;

  insert into public.chore_completions (id, chore_id, completed_by, completed_on, notes)
  values
    ('ffffffff-4444-4444-4444-000000000001', 'ffffffff-2222-2222-2222-000000000001', v_adult_user_id, current_date - 1, 'Nach dem Abendessen erledigt.'),
    ('ffffffff-4444-4444-4444-000000000002', 'ffffffff-2222-2222-2222-000000000004', v_admin_user_id, current_date - 1, 'Papier und Restmüll.'),
    ('ffffffff-4444-4444-4444-000000000003', 'ffffffff-2222-2222-2222-000000000006', v_admin_user_id, current_date, 'Morgens erledigt.')
  on conflict (id) do nothing;

  insert into public.household_supplies (id, household_id, name, quantity, unit, reorder_threshold, location, notes)
  values
    ('ffffffff-5555-5555-5555-000000000001', v_household_id, 'Toilettenpapier', 3, 'Rollen', 6, 'Badschrank', 'Unter Schwelle, nachkaufen.'),
    ('ffffffff-5555-5555-5555-000000000002', v_household_id, 'Küchenrolle', 2, 'Rollen', 2, 'Küche', null),
    ('ffffffff-5555-5555-5555-000000000003', v_household_id, 'Spülmittel', 0.5, 'Flasche', 1, 'Spüle', 'Fast leer.'),
    ('ffffffff-5555-5555-5555-000000000004', v_household_id, 'Waschmittel', 1, 'Packung', 1, 'Hauswirtschaft', null),
    ('ffffffff-5555-5555-5555-000000000005', v_household_id, 'Katzenstreu', 0, 'Sack', 1, 'Flur', 'Dringend kaufen.'),
    ('ffffffff-5555-5555-5555-000000000006', v_household_id, 'Hundefutter', 2, 'kg', 1, 'Flur', null),
    ('ffffffff-5555-5555-5555-000000000007', v_household_id, 'Müllbeutel', 1, 'Rolle', 1, 'Küche', null)
  on conflict (household_id, name) do nothing;

  -- =========================================================
  -- Assistant suggestions and events
  -- =========================================================

  insert into public.assistant_suggestions (id, household_id, user_id, suggestion_type, status, title, body, payload, expires_at)
  values
    ('99999999-1111-1111-1111-000000000001', null, v_admin_user_id, 'TIME_WINDOW', 'ACTIVE', 'Du hast 35 Minuten bis zum nächsten Termin.', 'Ein kurzer Fokusblock oder ein Küchen-Reset passt jetzt gut.', '{"minutes_available":35}'::jsonb, now() + interval '2 hours'),
    ('99999999-1111-1111-1111-000000000002', v_household_id, null, 'SHOPPING', 'ACTIVE', 'Die Einkaufsliste ist bereit für den Wochenplan.', 'Wocheneinkauf enthält Meal-Plan-Zutaten und Haushaltsartikel.', '{"shopping_list_id":"66666666-6666-6666-6666-000000000001"}'::jsonb, now() + interval '3 days'),
    ('99999999-1111-1111-1111-000000000003', v_household_id, null, 'HOUSEHOLD', 'ACTIVE', 'Küchen-Reset ist heute fällig.', 'Die Routine Familien Abend-Reset enthält Küche und Spülmaschine.', '{"chore_id":"ffffffff-2222-2222-2222-000000000001"}'::jsonb, now() + interval '1 day'),
    ('99999999-1111-1111-1111-000000000004', null, v_admin_user_id, 'NUTRITION', 'ACTIVE', 'Protein-Ziel ist noch nicht vollständig abgedeckt.', 'Ein Skyr Berry Bowl oder gekochte Eier würden gut passen.', '{"protein_gap_grams":42}'::jsonb, now() + interval '8 hours'),
    ('99999999-1111-1111-1111-000000000005', v_household_id, null, 'MEAL_PREP', 'ACTIVE', 'Meal Prep passt in deinen Abendblock.', 'Reis, Hähnchen und Brokkoli können für zwei Tage vorbereitet werden.', '{"suggested_duration_minutes":45}'::jsonb, now() + interval '2 days')
  on conflict (id) do nothing;

  insert into public.assistant_events (id, household_id, user_id, suggestion_id, event_type, payload)
  values
    ('99999999-2222-2222-2222-000000000001', null, v_admin_user_id, '99999999-1111-1111-1111-000000000001', 'suggestion_created', '{"source":"development_seed"}'::jsonb),
    ('99999999-2222-2222-2222-000000000002', v_household_id, null, '99999999-1111-1111-1111-000000000002', 'suggestion_created', '{"source":"development_seed"}'::jsonb)
  on conflict (id) do nothing;

  -- =========================================================
  -- Notifications
  -- =========================================================

  insert into public.notification_preferences (user_id, push_enabled, email_enabled, quiet_hours_start, quiet_hours_end, preferences)
  values
    (
      v_admin_user_id,
      true,
      false,
      '21:30',
      '07:00',
      '{"morning_summary":true,"evening_review":true,"meal_prep":true,"shopping":true,"routine":true,"household":true}'::jsonb
    ),
    (
      v_adult_user_id,
      true,
      false,
      '21:30',
      '07:00',
      '{"morning_summary":true,"evening_review":true,"meal_prep":true,"shopping":true,"routine":true,"household":true}'::jsonb
    )
  on conflict (user_id) do nothing;

  insert into public.notification_logs (id, user_id, household_id, title, body, channel, metadata, sent_at)
  values
    ('99999999-3333-3333-3333-000000000001', v_admin_user_id, v_household_id, 'Morgenübersicht', 'Dein Tag ist geplant: 3 Top-Aufgaben und ein Einkaufstermin.', 'push', '{"type":"morning_summary"}'::jsonb, now() - interval '1 day'),
    ('99999999-3333-3333-3333-000000000002', v_adult_user_id, v_household_id, 'Abend-Review', 'Familien Abend-Reset startet um 20:30.', 'push', '{"type":"evening_review"}'::jsonb, now() - interval '3 hours')
  on conflict (id) do nothing;
end $$;
