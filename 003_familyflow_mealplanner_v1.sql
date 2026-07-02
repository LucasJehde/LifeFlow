-- FamilyFlow Mealplanner V1 Supabase PostgreSQL schema extension
-- Safe additive migration for the existing LifeFlow/FamilyFlow schema.
-- This keeps existing data and extends the current food, meal plan, and shopping tables.

create extension if not exists pgcrypto;

-- =========================================================
-- Existing table extensions
-- =========================================================

alter table public.ingredients
  add column if not exists user_id uuid references auth.users(id) on delete cascade,
  add column if not exists display_name text,
  add column if not exists category text,
  add column if not exists primary_component_type text,
  add column if not exists secondary_component_tags text[] not null default '{}',
  add column if not exists state_code text,
  add column if not exists kcal_per_100g numeric,
  add column if not exists protein_per_100g numeric,
  add column if not exists carbs_per_100g numeric,
  add column if not exists fat_per_100g numeric,
  add column if not exists fiber_per_100g numeric,
  add column if not exists sugar_per_100g numeric,
  add column if not exists salt_per_100g numeric,
  add column if not exists glycemic_index_level text,
  add column if not exists satiety_level text,
  add column if not exists protein_quality_level text,
  add column if not exists micronutrient_density_level text,
  add column if not exists longevity_tags text[] not null default '{}',
  add column if not exists nutrient_tags text[] not null default '{}',
  add column if not exists package_size_g numeric,
  add column if not exists package_price numeric,
  add column if not exists price_per_100g numeric,
  add column if not exists store text,
  add column if not exists brand text,
  add column if not exists nutrition_source text,
  add column if not exists price_source text,
  add column if not exists verified_status text not null default 'estimated',
  add column if not exists is_active boolean not null default true;

alter table public.ingredients
  alter column household_id drop not null,
  alter column default_unit set default 'g';

alter table public.meal_plans
  add column if not exists user_id uuid references auth.users(id) on delete cascade,
  add column if not exists week_start_date date,
  add column if not exists status text not null default 'active';

update public.meal_plans
set user_id = created_by
where user_id is null
  and created_by is not null;

update public.meal_plans
set week_start_date = starts_on
where week_start_date is null
  and starts_on is not null;

alter table public.meal_plans
  alter column household_id drop not null,
  alter column name drop not null,
  alter column starts_on drop not null,
  alter column ends_on drop not null;

alter table public.shopping_lists
  add column if not exists user_id uuid references auth.users(id) on delete cascade,
  add column if not exists meal_plan_id uuid references public.meal_plans(id) on delete cascade,
  add column if not exists status text not null default 'active';

update public.shopping_lists
set user_id = created_by
where user_id is null
  and created_by is not null;

alter table public.shopping_lists
  alter column household_id drop not null,
  alter column name drop not null;

-- =========================================================
-- Meal templates and component-based meals
-- =========================================================

create table if not exists public.meal_templates (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  description text,
  meal_type text,
  required_component_types text[] not null default '{}',
  optional_component_types text[] not null default '{}',
  default_slot text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.meals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  household_id uuid references public.households(id) on delete cascade,
  name text not null,
  template_id uuid references public.meal_templates(id) on delete set null,
  meal_type text,
  is_favorite boolean not null default false,
  is_public_template boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.meal_components (
  id uuid primary key default gen_random_uuid(),
  meal_id uuid not null references public.meals(id) on delete cascade,
  ingredient_id uuid references public.ingredients(id) on delete restrict,
  component_role text,
  amount_g numeric not null,
  min_amount_g numeric,
  max_amount_g numeric,
  is_scalable boolean not null default true,
  is_locked boolean not null default false,
  priority integer not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (amount_g > 0),
  check (min_amount_g is null or min_amount_g >= 0),
  check (max_amount_g is null or max_amount_g >= 0),
  check (min_amount_g is null or max_amount_g is null or max_amount_g >= min_amount_g)
);

-- =========================================================
-- Nutrition targets and meal distributions
-- =========================================================

create table if not exists public.nutrition_targets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  household_id uuid references public.households(id) on delete cascade,
  daily_kcal numeric,
  daily_protein numeric,
  daily_carbs numeric,
  daily_fat numeric,
  daily_fiber numeric,
  meals_per_day integer,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (meals_per_day is null or meals_per_day between 2 and 5),
  check (daily_kcal is null or daily_kcal > 0),
  check (daily_protein is null or daily_protein >= 0),
  check (daily_carbs is null or daily_carbs >= 0),
  check (daily_fat is null or daily_fat >= 0),
  check (daily_fiber is null or daily_fiber >= 0)
);

create table if not exists public.meal_distributions (
  id uuid primary key default gen_random_uuid(),
  nutrition_target_id uuid not null references public.nutrition_targets(id) on delete cascade,
  slot_number integer,
  slot_name text,
  kcal_percentage numeric,
  protein_percentage numeric,
  carbs_percentage numeric,
  fat_percentage numeric,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (slot_number is null or slot_number > 0),
  check (kcal_percentage is null or kcal_percentage >= 0),
  check (protein_percentage is null or protein_percentage >= 0),
  check (carbs_percentage is null or carbs_percentage >= 0),
  check (fat_percentage is null or fat_percentage >= 0)
);

-- =========================================================
-- Meal plan days and slots
-- =========================================================

create table if not exists public.meal_plan_days (
  id uuid primary key default gen_random_uuid(),
  meal_plan_id uuid not null references public.meal_plans(id) on delete cascade,
  date date not null,
  daily_kcal_target numeric,
  daily_protein_target numeric,
  daily_carbs_target numeric,
  daily_fat_target numeric,
  daily_fiber_target numeric,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (meal_plan_id, date)
);

create table if not exists public.meal_slots (
  id uuid primary key default gen_random_uuid(),
  meal_plan_day_id uuid not null references public.meal_plan_days(id) on delete cascade,
  slot_number integer not null,
  slot_name text,
  target_kcal numeric,
  target_protein numeric,
  target_carbs numeric,
  target_fat numeric,
  target_fiber numeric,
  meal_id uuid references public.meals(id) on delete set null,
  status text not null default 'planned',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (meal_plan_day_id, slot_number),
  check (slot_number > 0)
);

-- =========================================================
-- Pack-based shopping list items
-- =========================================================

create table if not exists public.shopping_list_items (
  id uuid primary key default gen_random_uuid(),
  shopping_list_id uuid not null references public.shopping_lists(id) on delete cascade,
  ingredient_id uuid references public.ingredients(id) on delete set null,
  name text,
  category text,
  needed_amount_g numeric,
  package_size_g numeric,
  package_unit text not null default 'g',
  packages_needed integer,
  purchased_amount_g numeric,
  surplus_amount_g numeric,
  estimated_price numeric,
  is_checked boolean not null default false,
  already_have boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (needed_amount_g is null or needed_amount_g >= 0),
  check (package_size_g is null or package_size_g > 0),
  check (packages_needed is null or packages_needed >= 0),
  check (purchased_amount_g is null or purchased_amount_g >= 0),
  check (surplus_amount_g is null or surplus_amount_g >= 0),
  check (estimated_price is null or estimated_price >= 0)
);

-- =========================================================
-- Supplements
-- =========================================================

create table if not exists public.supplements (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  category text,
  form text,
  default_unit text,
  description text,
  primary_goal text,
  evidence_level text,
  requires_lab_check boolean not null default false,
  requires_medical_note boolean not null default false,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.supplement_products (
  id uuid primary key default gen_random_uuid(),
  supplement_id uuid not null references public.supplements(id) on delete cascade,
  brand text,
  product_name text,
  package_amount numeric,
  package_unit text,
  serving_size numeric,
  serving_unit text,
  servings_per_package numeric,
  package_price numeric,
  price_per_serving numeric,
  store text,
  purchase_date date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (package_amount is null or package_amount > 0),
  check (serving_size is null or serving_size > 0),
  check (servings_per_package is null or servings_per_package > 0),
  check (package_price is null or package_price >= 0),
  check (price_per_serving is null or price_per_serving >= 0)
);

create table if not exists public.user_supplement_plans (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  supplement_id uuid not null references public.supplements(id) on delete restrict,
  product_id uuid references public.supplement_products(id) on delete set null,
  dose_amount numeric,
  dose_unit text,
  frequency text,
  timing text,
  with_food boolean,
  status text not null default 'active',
  reason text,
  start_date date,
  end_date date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (dose_amount is null or dose_amount > 0),
  check (end_date is null or start_date is null or end_date >= start_date)
);

create table if not exists public.supplement_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  supplement_plan_id uuid not null references public.user_supplement_plans(id) on delete cascade,
  date date not null,
  taken boolean not null default false,
  taken_at timestamptz,
  dose_amount numeric,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (supplement_plan_id, date),
  check (dose_amount is null or dose_amount > 0)
);

-- =========================================================
-- Calculation helpers
-- =========================================================

create or replace function public.set_ingredient_price_per_100g()
returns trigger
language plpgsql
as $$
declare
  v_should_recalculate boolean;
begin
  if tg_op = 'INSERT' then
    v_should_recalculate := true;
  else
    v_should_recalculate :=
      new.package_size_g is distinct from old.package_size_g
      or new.package_price is distinct from old.package_price;
  end if;

  if (new.price_per_100g is null or v_should_recalculate)
     and new.package_size_g is not null
     and new.package_size_g > 0
     and new.package_price is not null then
    new.price_per_100g := round((new.package_price / new.package_size_g) * 100, 4);
  end if;

  return new;
end;
$$;

create or replace function public.set_shopping_list_item_pack_totals()
returns trigger
language plpgsql
as $$
declare
  v_ingredient_name text;
  v_ingredient_category text;
  v_package_size_g numeric;
  v_package_price numeric;
begin
  if new.ingredient_id is not null then
    select i.name, i.category, i.package_size_g, i.package_price
    into v_ingredient_name, v_ingredient_category, v_package_size_g, v_package_price
    from public.ingredients i
    where i.id = new.ingredient_id;

    new.name := coalesce(new.name, v_ingredient_name);
    new.category := coalesce(new.category, v_ingredient_category);
    new.package_size_g := coalesce(new.package_size_g, v_package_size_g);
  end if;

  if new.already_have then
    new.packages_needed := coalesce(new.packages_needed, 0);
  elsif new.needed_amount_g is not null
        and new.package_size_g is not null
        and new.package_size_g > 0 then
    new.packages_needed := ceiling(new.needed_amount_g / new.package_size_g)::integer;
  end if;

  if new.packages_needed is not null
     and new.package_size_g is not null then
    new.purchased_amount_g := coalesce(new.purchased_amount_g, new.packages_needed * new.package_size_g);

    if new.needed_amount_g is not null then
      new.surplus_amount_g := greatest(new.purchased_amount_g - new.needed_amount_g, 0);
    end if;
  end if;

  if new.estimated_price is null
     and new.packages_needed is not null
     and v_package_price is not null then
    new.estimated_price := new.packages_needed * v_package_price;
  end if;

  return new;
end;
$$;

-- =========================================================
-- Helpful indexes
-- =========================================================

create index if not exists ingredients_user_name_idx on public.ingredients(user_id, lower(name));
create index if not exists ingredients_global_name_idx on public.ingredients(lower(name)) where user_id is null and household_id is null;
create index if not exists ingredients_category_idx on public.ingredients(category);
create index if not exists ingredients_primary_component_type_idx on public.ingredients(primary_component_type);
create index if not exists ingredients_active_idx on public.ingredients(is_active);

create index if not exists meal_templates_meal_type_idx on public.meal_templates(meal_type);
create index if not exists meals_user_type_idx on public.meals(user_id, meal_type);
create index if not exists meals_household_type_idx on public.meals(household_id, meal_type);
create index if not exists meal_components_meal_id_idx on public.meal_components(meal_id);
create index if not exists meal_components_ingredient_id_idx on public.meal_components(ingredient_id);

create index if not exists nutrition_targets_user_active_idx on public.nutrition_targets(user_id, is_active);
create index if not exists nutrition_targets_household_active_idx on public.nutrition_targets(household_id, is_active);
create index if not exists meal_distributions_target_idx on public.meal_distributions(nutrition_target_id);

create index if not exists meal_plans_user_week_idx on public.meal_plans(user_id, week_start_date);
create index if not exists meal_plans_household_week_idx on public.meal_plans(household_id, week_start_date);
create index if not exists meal_plan_days_plan_date_idx on public.meal_plan_days(meal_plan_id, date);
create index if not exists meal_slots_day_slot_idx on public.meal_slots(meal_plan_day_id, slot_number);
create index if not exists meal_slots_meal_id_idx on public.meal_slots(meal_id);

create index if not exists shopping_lists_user_status_idx on public.shopping_lists(user_id, status);
create index if not exists shopping_lists_meal_plan_idx on public.shopping_lists(meal_plan_id);
create index if not exists shopping_list_items_list_idx on public.shopping_list_items(shopping_list_id);
create index if not exists shopping_list_items_ingredient_idx on public.shopping_list_items(ingredient_id);
create index if not exists shopping_list_items_checked_idx on public.shopping_list_items(shopping_list_id, is_checked);

create index if not exists supplements_active_idx on public.supplements(is_active);
create index if not exists supplements_name_idx on public.supplements(lower(name));
create index if not exists supplement_products_supplement_idx on public.supplement_products(supplement_id);
create index if not exists user_supplement_plans_user_status_idx on public.user_supplement_plans(user_id, status);
create index if not exists supplement_logs_user_date_idx on public.supplement_logs(user_id, date desc);
create index if not exists supplement_logs_plan_date_idx on public.supplement_logs(supplement_plan_id, date desc);

-- =========================================================
-- Updated-at triggers
-- =========================================================

do $$
begin
  if not exists (select 1 from pg_trigger where tgname = 'set_ingredients_price_per_100g') then
    create trigger set_ingredients_price_per_100g before insert or update on public.ingredients for each row execute function public.set_ingredient_price_per_100g();
  end if;

  if not exists (select 1 from pg_trigger where tgname = 'set_shopping_list_item_pack_totals') then
    create trigger set_shopping_list_item_pack_totals before insert or update on public.shopping_list_items for each row execute function public.set_shopping_list_item_pack_totals();
  end if;

  if not exists (select 1 from pg_trigger where tgname = 'set_meal_templates_updated_at') then
    create trigger set_meal_templates_updated_at before update on public.meal_templates for each row execute function public.set_updated_at();
  end if;

  if not exists (select 1 from pg_trigger where tgname = 'set_meals_updated_at') then
    create trigger set_meals_updated_at before update on public.meals for each row execute function public.set_updated_at();
  end if;

  if not exists (select 1 from pg_trigger where tgname = 'set_meal_components_updated_at') then
    create trigger set_meal_components_updated_at before update on public.meal_components for each row execute function public.set_updated_at();
  end if;

  if not exists (select 1 from pg_trigger where tgname = 'set_nutrition_targets_updated_at') then
    create trigger set_nutrition_targets_updated_at before update on public.nutrition_targets for each row execute function public.set_updated_at();
  end if;

  if not exists (select 1 from pg_trigger where tgname = 'set_meal_distributions_updated_at') then
    create trigger set_meal_distributions_updated_at before update on public.meal_distributions for each row execute function public.set_updated_at();
  end if;

  if not exists (select 1 from pg_trigger where tgname = 'set_meal_plan_days_updated_at') then
    create trigger set_meal_plan_days_updated_at before update on public.meal_plan_days for each row execute function public.set_updated_at();
  end if;

  if not exists (select 1 from pg_trigger where tgname = 'set_meal_slots_updated_at') then
    create trigger set_meal_slots_updated_at before update on public.meal_slots for each row execute function public.set_updated_at();
  end if;

  if not exists (select 1 from pg_trigger where tgname = 'set_shopping_list_items_updated_at') then
    create trigger set_shopping_list_items_updated_at before update on public.shopping_list_items for each row execute function public.set_updated_at();
  end if;

  if not exists (select 1 from pg_trigger where tgname = 'set_supplements_updated_at') then
    create trigger set_supplements_updated_at before update on public.supplements for each row execute function public.set_updated_at();
  end if;

  if not exists (select 1 from pg_trigger where tgname = 'set_supplement_products_updated_at') then
    create trigger set_supplement_products_updated_at before update on public.supplement_products for each row execute function public.set_updated_at();
  end if;

  if not exists (select 1 from pg_trigger where tgname = 'set_user_supplement_plans_updated_at') then
    create trigger set_user_supplement_plans_updated_at before update on public.user_supplement_plans for each row execute function public.set_updated_at();
  end if;

  if not exists (select 1 from pg_trigger where tgname = 'set_supplement_logs_updated_at') then
    create trigger set_supplement_logs_updated_at before update on public.supplement_logs for each row execute function public.set_updated_at();
  end if;
end;
$$;

-- =========================================================
-- Row Level Security
-- =========================================================

alter table public.ingredients enable row level security;
alter table public.meal_plans enable row level security;
alter table public.shopping_lists enable row level security;
alter table public.meal_templates enable row level security;
alter table public.meals enable row level security;
alter table public.meal_components enable row level security;
alter table public.nutrition_targets enable row level security;
alter table public.meal_distributions enable row level security;
alter table public.meal_plan_days enable row level security;
alter table public.meal_slots enable row level security;
alter table public.shopping_list_items enable row level security;
alter table public.supplements enable row level security;
alter table public.supplement_products enable row level security;
alter table public.user_supplement_plans enable row level security;
alter table public.supplement_logs enable row level security;

-- Replace old household-only policies for tables that now support private user rows too.
drop policy if exists "ingredients_select_member" on public.ingredients;
drop policy if exists "ingredients_insert_adult" on public.ingredients;
drop policy if exists "ingredients_update_adult" on public.ingredients;
drop policy if exists "ingredients_delete_adult" on public.ingredients;

drop policy if exists "meal_plans_select_member" on public.meal_plans;
drop policy if exists "meal_plans_insert_adult" on public.meal_plans;
drop policy if exists "meal_plans_update_adult" on public.meal_plans;
drop policy if exists "meal_plans_delete_adult" on public.meal_plans;

drop policy if exists "shopping_lists_select_member" on public.shopping_lists;
drop policy if exists "shopping_lists_insert_adult" on public.shopping_lists;
drop policy if exists "shopping_lists_update_adult" on public.shopping_lists;
drop policy if exists "shopping_lists_delete_adult" on public.shopping_lists;

drop policy if exists "ingredients_select_global_owner_or_member" on public.ingredients;
drop policy if exists "ingredients_insert_owner_or_adult" on public.ingredients;
drop policy if exists "ingredients_update_owner_or_adult" on public.ingredients;
drop policy if exists "ingredients_delete_owner_or_adult" on public.ingredients;
drop policy if exists "meal_templates_select_authenticated" on public.meal_templates;
drop policy if exists "supplements_select_authenticated" on public.supplements;
drop policy if exists "supplement_products_select_authenticated" on public.supplement_products;
drop policy if exists "meals_select_owner_or_member" on public.meals;
drop policy if exists "meals_insert_owner_or_adult" on public.meals;
drop policy if exists "meals_update_owner_or_adult" on public.meals;
drop policy if exists "meals_delete_owner_or_adult" on public.meals;
drop policy if exists "nutrition_targets_select_owner_or_member" on public.nutrition_targets;
drop policy if exists "nutrition_targets_insert_owner_or_adult" on public.nutrition_targets;
drop policy if exists "nutrition_targets_update_owner_or_adult" on public.nutrition_targets;
drop policy if exists "nutrition_targets_delete_owner_or_adult" on public.nutrition_targets;
drop policy if exists "meal_plans_select_owner_or_member" on public.meal_plans;
drop policy if exists "meal_plans_insert_owner_or_adult" on public.meal_plans;
drop policy if exists "meal_plans_update_owner_or_adult" on public.meal_plans;
drop policy if exists "meal_plans_delete_owner_or_adult" on public.meal_plans;
drop policy if exists "shopping_lists_select_owner_or_member" on public.shopping_lists;
drop policy if exists "shopping_lists_insert_owner_or_adult" on public.shopping_lists;
drop policy if exists "shopping_lists_update_owner_or_adult" on public.shopping_lists;
drop policy if exists "shopping_lists_delete_owner_or_adult" on public.shopping_lists;
drop policy if exists "user_supplement_plans_all_own" on public.user_supplement_plans;
drop policy if exists "supplement_logs_select_own" on public.supplement_logs;
drop policy if exists "supplement_logs_insert_own_plan" on public.supplement_logs;
drop policy if exists "supplement_logs_update_own" on public.supplement_logs;
drop policy if exists "supplement_logs_delete_own" on public.supplement_logs;
drop policy if exists "meal_components_select_parent" on public.meal_components;
drop policy if exists "meal_components_insert_parent" on public.meal_components;
drop policy if exists "meal_components_update_parent" on public.meal_components;
drop policy if exists "meal_components_delete_parent" on public.meal_components;
drop policy if exists "meal_distributions_all_parent" on public.meal_distributions;
drop policy if exists "meal_distributions_select_parent" on public.meal_distributions;
drop policy if exists "meal_plan_days_all_parent" on public.meal_plan_days;
drop policy if exists "meal_plan_days_select_parent" on public.meal_plan_days;
drop policy if exists "meal_slots_all_parent" on public.meal_slots;
drop policy if exists "meal_slots_select_parent" on public.meal_slots;
drop policy if exists "shopping_list_items_all_parent" on public.shopping_list_items;
drop policy if exists "shopping_list_items_select_parent" on public.shopping_list_items;

-- Ingredients: global system ingredients are readable, user ingredients are private, household ingredients are shared.
create policy "ingredients_select_global_owner_or_member" on public.ingredients
  for select to authenticated
  using (
    (user_id is null and household_id is null)
    or user_id = auth.uid()
    or (household_id is not null and public.is_household_member(household_id))
  );

create policy "ingredients_insert_owner_or_adult" on public.ingredients
  for insert to authenticated
  with check (
    user_id = auth.uid()
    or (household_id is not null and public.is_household_adult(household_id))
  );

create policy "ingredients_update_owner_or_adult" on public.ingredients
  for update to authenticated
  using (
    user_id = auth.uid()
    or (household_id is not null and public.is_household_adult(household_id))
  )
  with check (
    user_id = auth.uid()
    or (household_id is not null and public.is_household_adult(household_id))
  );

create policy "ingredients_delete_owner_or_adult" on public.ingredients
  for delete to authenticated
  using (
    user_id = auth.uid()
    or (household_id is not null and public.is_household_adult(household_id))
  );

-- System templates and supplements are read-only to app users.
create policy "meal_templates_select_authenticated" on public.meal_templates
  for select to authenticated
  using (true);

create policy "supplements_select_authenticated" on public.supplements
  for select to authenticated
  using (is_active = true);

create policy "supplement_products_select_authenticated" on public.supplement_products
  for select to authenticated
  using (
    exists (
      select 1
      from public.supplements s
      where s.id = supplement_id
        and s.is_active = true
    )
  );

-- User-or-household owned top-level records.
create policy "meals_select_owner_or_member" on public.meals
  for select to authenticated
  using (public.can_read_owner_or_household(user_id, household_id));

create policy "meals_insert_owner_or_adult" on public.meals
  for insert to authenticated
  with check (public.can_edit_owner_or_household(user_id, household_id));

create policy "meals_update_owner_or_adult" on public.meals
  for update to authenticated
  using (public.can_edit_owner_or_household(user_id, household_id))
  with check (public.can_edit_owner_or_household(user_id, household_id));

create policy "meals_delete_owner_or_adult" on public.meals
  for delete to authenticated
  using (public.can_edit_owner_or_household(user_id, household_id));

create policy "nutrition_targets_select_owner_or_member" on public.nutrition_targets
  for select to authenticated
  using (public.can_read_owner_or_household(user_id, household_id));

create policy "nutrition_targets_insert_owner_or_adult" on public.nutrition_targets
  for insert to authenticated
  with check (public.can_edit_owner_or_household(user_id, household_id));

create policy "nutrition_targets_update_owner_or_adult" on public.nutrition_targets
  for update to authenticated
  using (public.can_edit_owner_or_household(user_id, household_id))
  with check (public.can_edit_owner_or_household(user_id, household_id));

create policy "nutrition_targets_delete_owner_or_adult" on public.nutrition_targets
  for delete to authenticated
  using (public.can_edit_owner_or_household(user_id, household_id));

create policy "meal_plans_select_owner_or_member" on public.meal_plans
  for select to authenticated
  using (public.can_read_owner_or_household(user_id, household_id));

create policy "meal_plans_insert_owner_or_adult" on public.meal_plans
  for insert to authenticated
  with check (public.can_edit_owner_or_household(user_id, household_id));

create policy "meal_plans_update_owner_or_adult" on public.meal_plans
  for update to authenticated
  using (public.can_edit_owner_or_household(user_id, household_id))
  with check (public.can_edit_owner_or_household(user_id, household_id));

create policy "meal_plans_delete_owner_or_adult" on public.meal_plans
  for delete to authenticated
  using (public.can_edit_owner_or_household(user_id, household_id));

create policy "shopping_lists_select_owner_or_member" on public.shopping_lists
  for select to authenticated
  using (public.can_read_owner_or_household(user_id, household_id));

create policy "shopping_lists_insert_owner_or_adult" on public.shopping_lists
  for insert to authenticated
  with check (public.can_edit_owner_or_household(user_id, household_id));

create policy "shopping_lists_update_owner_or_adult" on public.shopping_lists
  for update to authenticated
  using (public.can_edit_owner_or_household(user_id, household_id))
  with check (public.can_edit_owner_or_household(user_id, household_id));

create policy "shopping_lists_delete_owner_or_adult" on public.shopping_lists
  for delete to authenticated
  using (public.can_edit_owner_or_household(user_id, household_id));

create policy "user_supplement_plans_all_own" on public.user_supplement_plans
  for all to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

create policy "supplement_logs_select_own" on public.supplement_logs
  for select to authenticated
  using (user_id = auth.uid());

create policy "supplement_logs_insert_own_plan" on public.supplement_logs
  for insert to authenticated
  with check (
    user_id = auth.uid()
    and exists (
      select 1
      from public.user_supplement_plans usp
      where usp.id = supplement_plan_id
        and usp.user_id = auth.uid()
    )
  );

create policy "supplement_logs_update_own" on public.supplement_logs
  for update to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

create policy "supplement_logs_delete_own" on public.supplement_logs
  for delete to authenticated
  using (user_id = auth.uid());

-- Child tables inherit access from their parent records.
create policy "meal_components_select_parent" on public.meal_components
  for select to authenticated
  using (
    exists (
      select 1
      from public.meals m
      where m.id = meal_id
        and public.can_read_owner_or_household(m.user_id, m.household_id)
    )
  );

create policy "meal_components_insert_parent" on public.meal_components
  for insert to authenticated
  with check (
    exists (
      select 1
      from public.meals m
      where m.id = meal_id
        and public.can_edit_owner_or_household(m.user_id, m.household_id)
    )
  );

create policy "meal_components_update_parent" on public.meal_components
  for update to authenticated
  using (
    exists (
      select 1
      from public.meals m
      where m.id = meal_id
        and public.can_edit_owner_or_household(m.user_id, m.household_id)
    )
  )
  with check (
    exists (
      select 1
      from public.meals m
      where m.id = meal_id
        and public.can_edit_owner_or_household(m.user_id, m.household_id)
    )
  );

create policy "meal_components_delete_parent" on public.meal_components
  for delete to authenticated
  using (
    exists (
      select 1
      from public.meals m
      where m.id = meal_id
        and public.can_edit_owner_or_household(m.user_id, m.household_id)
    )
  );

create policy "meal_distributions_all_parent" on public.meal_distributions
  for all to authenticated
  using (
    exists (
      select 1
      from public.nutrition_targets nt
      where nt.id = nutrition_target_id
        and public.can_edit_owner_or_household(nt.user_id, nt.household_id)
    )
  )
  with check (
    exists (
      select 1
      from public.nutrition_targets nt
      where nt.id = nutrition_target_id
        and public.can_edit_owner_or_household(nt.user_id, nt.household_id)
    )
  );

create policy "meal_distributions_select_parent" on public.meal_distributions
  for select to authenticated
  using (
    exists (
      select 1
      from public.nutrition_targets nt
      where nt.id = nutrition_target_id
        and public.can_read_owner_or_household(nt.user_id, nt.household_id)
    )
  );

create policy "meal_plan_days_all_parent" on public.meal_plan_days
  for all to authenticated
  using (
    exists (
      select 1
      from public.meal_plans mp
      where mp.id = meal_plan_id
        and public.can_edit_owner_or_household(mp.user_id, mp.household_id)
    )
  )
  with check (
    exists (
      select 1
      from public.meal_plans mp
      where mp.id = meal_plan_id
        and public.can_edit_owner_or_household(mp.user_id, mp.household_id)
    )
  );

create policy "meal_plan_days_select_parent" on public.meal_plan_days
  for select to authenticated
  using (
    exists (
      select 1
      from public.meal_plans mp
      where mp.id = meal_plan_id
        and public.can_read_owner_or_household(mp.user_id, mp.household_id)
    )
  );

create policy "meal_slots_all_parent" on public.meal_slots
  for all to authenticated
  using (
    exists (
      select 1
      from public.meal_plan_days mpd
      join public.meal_plans mp on mp.id = mpd.meal_plan_id
      where mpd.id = meal_plan_day_id
        and public.can_edit_owner_or_household(mp.user_id, mp.household_id)
    )
  )
  with check (
    exists (
      select 1
      from public.meal_plan_days mpd
      join public.meal_plans mp on mp.id = mpd.meal_plan_id
      where mpd.id = meal_plan_day_id
        and public.can_edit_owner_or_household(mp.user_id, mp.household_id)
    )
  );

create policy "meal_slots_select_parent" on public.meal_slots
  for select to authenticated
  using (
    exists (
      select 1
      from public.meal_plan_days mpd
      join public.meal_plans mp on mp.id = mpd.meal_plan_id
      where mpd.id = meal_plan_day_id
        and public.can_read_owner_or_household(mp.user_id, mp.household_id)
    )
  );

create policy "shopping_list_items_all_parent" on public.shopping_list_items
  for all to authenticated
  using (
    exists (
      select 1
      from public.shopping_lists sl
      where sl.id = shopping_list_id
        and public.can_edit_owner_or_household(sl.user_id, sl.household_id)
    )
  )
  with check (
    exists (
      select 1
      from public.shopping_lists sl
      where sl.id = shopping_list_id
        and public.can_edit_owner_or_household(sl.user_id, sl.household_id)
    )
  );

create policy "shopping_list_items_select_parent" on public.shopping_list_items
  for select to authenticated
  using (
    exists (
      select 1
      from public.shopping_lists sl
      where sl.id = shopping_list_id
        and public.can_read_owner_or_household(sl.user_id, sl.household_id)
    )
  );
