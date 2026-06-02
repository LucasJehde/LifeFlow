-- LifeFlow initial Supabase PostgreSQL schema
-- Safe to run as an initial migration in the Supabase SQL Editor.

create extension if not exists pgcrypto;

-- =========================================================
-- Enums
-- =========================================================

create type public.household_role as enum ('ADMIN', 'ADULT');
create type public.task_priority as enum ('LOW', 'MEDIUM', 'HIGH', 'CRITICAL');
create type public.task_status as enum ('OPEN', 'IN_PROGRESS', 'DONE', 'SKIPPED');
create type public.task_source_type as enum ('MANUAL', 'ROUTINE', 'MEAL_PLAN', 'HOUSEHOLD', 'CALENDAR', 'SYSTEM');
create type public.routine_type as enum ('MORNING', 'EVENING', 'WORK', 'FITNESS', 'SLEEP', 'CUSTOM');
create type public.nutrition_goal as enum ('LOSE_WEIGHT', 'MAINTAIN', 'BUILD_MUSCLE', 'HEALTHY_EATING');
create type public.meal_type as enum ('BREAKFAST', 'LUNCH', 'DINNER', 'SNACK');
create type public.food_component_type as enum ('PROTEIN', 'CARB', 'VEGETABLE', 'SAUCE', 'FAT', 'EXTRA');
create type public.food_module_type as enum ('PROTEIN', 'CARB', 'VEGETABLE', 'SAUCE', 'SNACK', 'BREAKFAST_BASE');
create type public.planned_meal_item_type as enum ('RECIPE', 'FOOD_MODULE', 'CUSTOM');
create type public.shopping_source_type as enum ('MEAL_PLAN', 'HOUSEHOLD', 'MANUAL', 'ROUTINE', 'SYSTEM');
create type public.assistant_suggestion_type as enum ('TIME_WINDOW', 'MEAL_PREP', 'SHOPPING', 'ROUTINE', 'HOUSEHOLD', 'NUTRITION', 'OVERLOAD');
create type public.assistant_suggestion_status as enum ('ACTIVE', 'DISMISSED', 'ACCEPTED', 'EXPIRED');

-- =========================================================
-- Shared helpers
-- =========================================================

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- =========================================================
-- Core account tables
-- =========================================================

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  avatar_url text,
  timezone text not null default 'UTC',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.households (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.household_members (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role public.household_role not null default 'ADULT',
  joined_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (household_id, user_id)
);

create table public.household_invites (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  email text not null,
  role public.household_role not null default 'ADULT',
  token uuid not null default gen_random_uuid(),
  invited_by uuid not null references auth.users(id) on delete restrict,
  accepted_by uuid references auth.users(id) on delete set null,
  expires_at timestamptz,
  accepted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (household_id, email),
  unique (token)
);

create index household_members_user_id_idx on public.household_members(user_id);
create index household_members_household_id_idx on public.household_members(household_id);
create index household_invites_household_id_idx on public.household_invites(household_id);
create index household_invites_email_idx on public.household_invites(lower(email));

-- RLS helpers depend on household_members.
create or replace function public.is_household_member(target_household_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.household_members hm
    where hm.household_id = target_household_id
      and hm.user_id = auth.uid()
  );
$$;

create or replace function public.is_household_admin(target_household_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.household_members hm
    where hm.household_id = target_household_id
      and hm.user_id = auth.uid()
      and hm.role = 'ADMIN'
  );
$$;

create or replace function public.is_household_adult(target_household_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.household_members hm
    where hm.household_id = target_household_id
      and hm.user_id = auth.uid()
      and hm.role in ('ADMIN', 'ADULT')
  );
$$;

create or replace function public.can_read_owner_or_household(row_user_id uuid, row_household_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select (row_user_id is not null and row_user_id = auth.uid())
      or (row_household_id is not null and public.is_household_member(row_household_id));
$$;

create or replace function public.can_edit_owner_or_household(row_user_id uuid, row_household_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select (row_user_id is not null and row_user_id = auth.uid())
      or (row_household_id is not null and public.is_household_adult(row_household_id));
$$;

-- =========================================================
-- UI and user settings
-- =========================================================

create table public.user_settings (
  user_id uuid primary key references auth.users(id) on delete cascade,
  locale text not null default 'en-US',
  timezone text not null default 'UTC',
  measurement_system text not null default 'metric',
  theme text not null default 'system',
  settings jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.dashboard_widgets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  widget_key text not null,
  title text,
  position integer not null default 0,
  is_enabled boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, widget_key)
);

create table public.widget_preferences (
  id uuid primary key default gen_random_uuid(),
  widget_id uuid not null references public.dashboard_widgets(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  preferences jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (widget_id, user_id)
);

create index dashboard_widgets_user_id_idx on public.dashboard_widgets(user_id);
create index widget_preferences_user_id_idx on public.widget_preferences(user_id);

-- =========================================================
-- Planning
-- =========================================================

create table public.calendar_events (
  id uuid primary key default gen_random_uuid(),
  household_id uuid references public.households(id) on delete cascade,
  user_id uuid references auth.users(id) on delete cascade,
  title text not null,
  starts_at timestamptz not null,
  ends_at timestamptz,
  all_day boolean not null default false,
  location text,
  notes text,
  source_type public.task_source_type not null default 'MANUAL',
  source_id uuid,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (household_id is not null or user_id is not null),
  check (ends_at is null or ends_at >= starts_at)
);

create table public.time_blocks (
  id uuid primary key default gen_random_uuid(),
  household_id uuid references public.households(id) on delete cascade,
  user_id uuid references auth.users(id) on delete cascade,
  title text not null,
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  color text,
  notes text,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (household_id is not null or user_id is not null),
  check (ends_at > starts_at)
);

create table public.day_plans (
  id uuid primary key default gen_random_uuid(),
  household_id uuid references public.households(id) on delete cascade,
  user_id uuid references auth.users(id) on delete cascade,
  plan_date date not null,
  notes text,
  summary jsonb not null default '{}'::jsonb,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (household_id is not null or user_id is not null)
);

create index calendar_events_household_time_idx on public.calendar_events(household_id, starts_at);
create index calendar_events_user_time_idx on public.calendar_events(user_id, starts_at);
create index time_blocks_household_time_idx on public.time_blocks(household_id, starts_at);
create index time_blocks_user_time_idx on public.time_blocks(user_id, starts_at);
create index day_plans_household_date_idx on public.day_plans(household_id, plan_date);
create index day_plans_user_date_idx on public.day_plans(user_id, plan_date);

-- =========================================================
-- Task engine
-- =========================================================

create table public.tasks (
  id uuid primary key default gen_random_uuid(),
  household_id uuid references public.households(id) on delete cascade,
  user_id uuid references auth.users(id) on delete cascade,
  assignee_user_id uuid references auth.users(id) on delete set null,
  title text not null,
  description text,
  priority public.task_priority not null default 'MEDIUM',
  status public.task_status not null default 'OPEN',
  source_type public.task_source_type not null default 'MANUAL',
  source_id uuid,
  due_at timestamptz,
  completed_at timestamptz,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (household_id is not null or user_id is not null)
);

create table public.task_subtasks (
  id uuid primary key default gen_random_uuid(),
  task_id uuid not null references public.tasks(id) on delete cascade,
  title text not null,
  is_done boolean not null default false,
  position integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.task_recurrence_rules (
  id uuid primary key default gen_random_uuid(),
  task_id uuid not null references public.tasks(id) on delete cascade,
  rrule text not null,
  starts_on date,
  ends_on date,
  timezone text not null default 'UTC',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.task_activity_log (
  id uuid primary key default gen_random_uuid(),
  task_id uuid not null references public.tasks(id) on delete cascade,
  actor_user_id uuid references auth.users(id) on delete set null,
  action text not null,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index tasks_household_status_idx on public.tasks(household_id, status);
create index tasks_user_status_idx on public.tasks(user_id, status);
create index tasks_assignee_due_idx on public.tasks(assignee_user_id, due_at);
create index task_subtasks_task_id_idx on public.task_subtasks(task_id);
create index task_recurrence_rules_task_id_idx on public.task_recurrence_rules(task_id);
create index task_activity_log_task_id_idx on public.task_activity_log(task_id);

-- =========================================================
-- Routine system
-- =========================================================

create table public.routines (
  id uuid primary key default gen_random_uuid(),
  household_id uuid references public.households(id) on delete cascade,
  user_id uuid references auth.users(id) on delete cascade,
  name text not null,
  routine_type public.routine_type not null default 'CUSTOM',
  is_active boolean not null default true,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (household_id is not null or user_id is not null)
);

create table public.routine_steps (
  id uuid primary key default gen_random_uuid(),
  routine_id uuid not null references public.routines(id) on delete cascade,
  title text not null,
  notes text,
  duration_minutes integer,
  position integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (duration_minutes is null or duration_minutes > 0)
);

create table public.routine_schedules (
  id uuid primary key default gen_random_uuid(),
  routine_id uuid not null references public.routines(id) on delete cascade,
  days_of_week smallint[] not null default '{}',
  starts_at time,
  timezone text not null default 'UTC',
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.routine_completions (
  id uuid primary key default gen_random_uuid(),
  routine_id uuid not null references public.routines(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  completed_on date not null default current_date,
  completed_at timestamptz not null default now(),
  notes text,
  created_at timestamptz not null default now(),
  unique (routine_id, user_id, completed_on)
);

create table public.routine_notes (
  id uuid primary key default gen_random_uuid(),
  routine_id uuid not null references public.routines(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  note text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index routines_household_type_idx on public.routines(household_id, routine_type);
create index routines_user_type_idx on public.routines(user_id, routine_type);
create index routine_steps_routine_id_idx on public.routine_steps(routine_id);
create index routine_schedules_routine_id_idx on public.routine_schedules(routine_id);
create index routine_completions_user_date_idx on public.routine_completions(user_id, completed_on);
create index routine_notes_routine_id_idx on public.routine_notes(routine_id);

-- =========================================================
-- Nutrition and user profile system
-- =========================================================

create table public.nutrition_profiles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  goal public.nutrition_goal not null default 'HEALTHY_EATING',
  daily_calorie_target integer,
  protein_grams_target integer,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id),
  check (daily_calorie_target is null or daily_calorie_target > 0),
  check (protein_grams_target is null or protein_grams_target > 0)
);

create table public.dietary_preferences (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, name)
);

create table public.allergies (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  severity text,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, name)
);

create table public.food_dislikes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, name)
);

create index nutrition_profiles_user_id_idx on public.nutrition_profiles(user_id);
create index dietary_preferences_user_id_idx on public.dietary_preferences(user_id);
create index allergies_user_id_idx on public.allergies(user_id);
create index food_dislikes_user_id_idx on public.food_dislikes(user_id);

-- =========================================================
-- Food engine
-- =========================================================

create table public.ingredients (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  name text not null,
  default_unit text,
  aisle text,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (household_id, name)
);

create table public.recipes (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  title text not null,
  description text,
  instructions text,
  prep_minutes integer,
  cook_minutes integer,
  servings numeric(8,2) not null default 1,
  meal_types public.meal_type[] not null default '{}',
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (servings > 0),
  check (prep_minutes is null or prep_minutes >= 0),
  check (cook_minutes is null or cook_minutes >= 0)
);

create table public.recipe_components (
  id uuid primary key default gen_random_uuid(),
  recipe_id uuid not null references public.recipes(id) on delete cascade,
  component_type public.food_component_type not null,
  name text not null,
  position integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.recipe_ingredients (
  id uuid primary key default gen_random_uuid(),
  recipe_id uuid not null references public.recipes(id) on delete cascade,
  component_id uuid references public.recipe_components(id) on delete set null,
  ingredient_id uuid references public.ingredients(id) on delete set null,
  name text not null,
  quantity numeric(10,2),
  unit text,
  notes text,
  position integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.food_modules (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  name text not null,
  module_type public.food_module_type not null,
  description text,
  prep_minutes integer,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (household_id, name),
  check (prep_minutes is null or prep_minutes >= 0)
);

create table public.food_module_ingredients (
  id uuid primary key default gen_random_uuid(),
  food_module_id uuid not null references public.food_modules(id) on delete cascade,
  ingredient_id uuid references public.ingredients(id) on delete set null,
  name text not null,
  quantity numeric(10,2),
  unit text,
  notes text,
  position integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index ingredients_household_id_idx on public.ingredients(household_id);
create index recipes_household_id_idx on public.recipes(household_id);
create index recipe_components_recipe_id_idx on public.recipe_components(recipe_id);
create index recipe_ingredients_recipe_id_idx on public.recipe_ingredients(recipe_id);
create index recipe_ingredients_ingredient_id_idx on public.recipe_ingredients(ingredient_id);
create index food_modules_household_type_idx on public.food_modules(household_id, module_type);
create index food_module_ingredients_module_id_idx on public.food_module_ingredients(food_module_id);

-- =========================================================
-- Meal planning
-- =========================================================

create table public.meal_plans (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  name text not null,
  starts_on date not null,
  ends_on date not null,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (ends_on >= starts_on)
);

create table public.planned_meals (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  meal_plan_id uuid references public.meal_plans(id) on delete cascade,
  planned_on date not null,
  meal_type public.meal_type not null,
  notes text,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.planned_meal_items (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  planned_meal_id uuid not null references public.planned_meals(id) on delete cascade,
  item_type public.planned_meal_item_type not null,
  recipe_id uuid references public.recipes(id) on delete set null,
  food_module_id uuid references public.food_modules(id) on delete set null,
  custom_name text,
  servings numeric(8,2) not null default 1,
  position integer not null default 0,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (servings > 0),
  check (
    (item_type = 'RECIPE' and recipe_id is not null and food_module_id is null)
    or (item_type = 'FOOD_MODULE' and food_module_id is not null and recipe_id is null)
    or (item_type = 'CUSTOM' and custom_name is not null and recipe_id is null and food_module_id is null)
  )
);

create index meal_plans_household_dates_idx on public.meal_plans(household_id, starts_on, ends_on);
create index planned_meals_household_date_idx on public.planned_meals(household_id, planned_on);
create index planned_meals_plan_id_idx on public.planned_meals(meal_plan_id);
create index planned_meal_items_meal_id_idx on public.planned_meal_items(planned_meal_id);
create index planned_meal_items_household_id_idx on public.planned_meal_items(household_id);

-- =========================================================
-- Shopping
-- =========================================================

create table public.shopping_lists (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  name text not null,
  shopping_date date,
  is_archived boolean not null default false,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.shopping_categories (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  name text not null,
  position integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (household_id, name)
);

create table public.shopping_items (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  shopping_list_id uuid not null references public.shopping_lists(id) on delete cascade,
  category_id uuid references public.shopping_categories(id) on delete set null,
  ingredient_id uuid references public.ingredients(id) on delete set null,
  name text not null,
  quantity numeric(10,2),
  unit text,
  is_checked boolean not null default false,
  source_type public.shopping_source_type not null default 'MANUAL',
  source_id uuid,
  assigned_user_id uuid references auth.users(id) on delete set null,
  notes text,
  position integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index shopping_lists_household_id_idx on public.shopping_lists(household_id);
create index shopping_categories_household_id_idx on public.shopping_categories(household_id);
create index shopping_items_list_id_idx on public.shopping_items(shopping_list_id);
create index shopping_items_household_checked_idx on public.shopping_items(household_id, is_checked);

-- =========================================================
-- Household
-- =========================================================

create table public.rooms (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  name text not null,
  position integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (household_id, name)
);

create table public.household_chores (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  room_id uuid references public.rooms(id) on delete set null,
  title text not null,
  description text,
  priority public.task_priority not null default 'MEDIUM',
  default_assignee_user_id uuid references auth.users(id) on delete set null,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.chore_schedules (
  id uuid primary key default gen_random_uuid(),
  chore_id uuid not null references public.household_chores(id) on delete cascade,
  rrule text not null,
  starts_on date,
  ends_on date,
  timezone text not null default 'UTC',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.chore_completions (
  id uuid primary key default gen_random_uuid(),
  chore_id uuid not null references public.household_chores(id) on delete cascade,
  completed_by uuid references auth.users(id) on delete set null,
  completed_on date not null default current_date,
  completed_at timestamptz not null default now(),
  notes text,
  created_at timestamptz not null default now()
);

create table public.household_supplies (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  name text not null,
  quantity numeric(10,2),
  unit text,
  reorder_threshold numeric(10,2),
  location text,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (household_id, name)
);

create index rooms_household_id_idx on public.rooms(household_id);
create index household_chores_household_id_idx on public.household_chores(household_id);
create index household_chores_room_id_idx on public.household_chores(room_id);
create index chore_schedules_chore_id_idx on public.chore_schedules(chore_id);
create index chore_completions_chore_id_idx on public.chore_completions(chore_id);
create index household_supplies_household_id_idx on public.household_supplies(household_id);

-- =========================================================
-- Assistant
-- =========================================================

create table public.assistant_suggestions (
  id uuid primary key default gen_random_uuid(),
  household_id uuid references public.households(id) on delete cascade,
  user_id uuid references auth.users(id) on delete cascade,
  suggestion_type public.assistant_suggestion_type not null,
  status public.assistant_suggestion_status not null default 'ACTIVE',
  title text not null,
  body text,
  payload jsonb not null default '{}'::jsonb,
  expires_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (household_id is not null or user_id is not null)
);

create table public.assistant_events (
  id uuid primary key default gen_random_uuid(),
  household_id uuid references public.households(id) on delete cascade,
  user_id uuid references auth.users(id) on delete cascade,
  suggestion_id uuid references public.assistant_suggestions(id) on delete set null,
  event_type text not null,
  payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  check (household_id is not null or user_id is not null)
);

create index assistant_suggestions_household_status_idx on public.assistant_suggestions(household_id, status);
create index assistant_suggestions_user_status_idx on public.assistant_suggestions(user_id, status);
create index assistant_events_household_created_idx on public.assistant_events(household_id, created_at);
create index assistant_events_user_created_idx on public.assistant_events(user_id, created_at);

-- =========================================================
-- Notifications
-- =========================================================

create table public.notification_preferences (
  user_id uuid primary key references auth.users(id) on delete cascade,
  push_enabled boolean not null default true,
  email_enabled boolean not null default false,
  quiet_hours_start time,
  quiet_hours_end time,
  preferences jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.notification_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  household_id uuid references public.households(id) on delete cascade,
  title text not null,
  body text,
  channel text not null,
  metadata jsonb not null default '{}'::jsonb,
  sent_at timestamptz not null default now(),
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create index notification_logs_user_sent_idx on public.notification_logs(user_id, sent_at desc);
create index notification_logs_household_id_idx on public.notification_logs(household_id);

-- =========================================================
-- Trigger registration
-- =========================================================

create trigger set_profiles_updated_at before update on public.profiles for each row execute function public.set_updated_at();
create trigger set_households_updated_at before update on public.households for each row execute function public.set_updated_at();
create trigger set_household_members_updated_at before update on public.household_members for each row execute function public.set_updated_at();
create trigger set_household_invites_updated_at before update on public.household_invites for each row execute function public.set_updated_at();
create trigger set_user_settings_updated_at before update on public.user_settings for each row execute function public.set_updated_at();
create trigger set_dashboard_widgets_updated_at before update on public.dashboard_widgets for each row execute function public.set_updated_at();
create trigger set_widget_preferences_updated_at before update on public.widget_preferences for each row execute function public.set_updated_at();
create trigger set_calendar_events_updated_at before update on public.calendar_events for each row execute function public.set_updated_at();
create trigger set_time_blocks_updated_at before update on public.time_blocks for each row execute function public.set_updated_at();
create trigger set_day_plans_updated_at before update on public.day_plans for each row execute function public.set_updated_at();
create trigger set_tasks_updated_at before update on public.tasks for each row execute function public.set_updated_at();
create trigger set_task_subtasks_updated_at before update on public.task_subtasks for each row execute function public.set_updated_at();
create trigger set_task_recurrence_rules_updated_at before update on public.task_recurrence_rules for each row execute function public.set_updated_at();
create trigger set_routines_updated_at before update on public.routines for each row execute function public.set_updated_at();
create trigger set_routine_steps_updated_at before update on public.routine_steps for each row execute function public.set_updated_at();
create trigger set_routine_schedules_updated_at before update on public.routine_schedules for each row execute function public.set_updated_at();
create trigger set_routine_notes_updated_at before update on public.routine_notes for each row execute function public.set_updated_at();
create trigger set_nutrition_profiles_updated_at before update on public.nutrition_profiles for each row execute function public.set_updated_at();
create trigger set_dietary_preferences_updated_at before update on public.dietary_preferences for each row execute function public.set_updated_at();
create trigger set_allergies_updated_at before update on public.allergies for each row execute function public.set_updated_at();
create trigger set_food_dislikes_updated_at before update on public.food_dislikes for each row execute function public.set_updated_at();
create trigger set_ingredients_updated_at before update on public.ingredients for each row execute function public.set_updated_at();
create trigger set_recipes_updated_at before update on public.recipes for each row execute function public.set_updated_at();
create trigger set_recipe_components_updated_at before update on public.recipe_components for each row execute function public.set_updated_at();
create trigger set_recipe_ingredients_updated_at before update on public.recipe_ingredients for each row execute function public.set_updated_at();
create trigger set_food_modules_updated_at before update on public.food_modules for each row execute function public.set_updated_at();
create trigger set_food_module_ingredients_updated_at before update on public.food_module_ingredients for each row execute function public.set_updated_at();
create trigger set_meal_plans_updated_at before update on public.meal_plans for each row execute function public.set_updated_at();
create trigger set_planned_meals_updated_at before update on public.planned_meals for each row execute function public.set_updated_at();
create trigger set_planned_meal_items_updated_at before update on public.planned_meal_items for each row execute function public.set_updated_at();
create trigger set_shopping_lists_updated_at before update on public.shopping_lists for each row execute function public.set_updated_at();
create trigger set_shopping_categories_updated_at before update on public.shopping_categories for each row execute function public.set_updated_at();
create trigger set_shopping_items_updated_at before update on public.shopping_items for each row execute function public.set_updated_at();
create trigger set_rooms_updated_at before update on public.rooms for each row execute function public.set_updated_at();
create trigger set_household_chores_updated_at before update on public.household_chores for each row execute function public.set_updated_at();
create trigger set_chore_schedules_updated_at before update on public.chore_schedules for each row execute function public.set_updated_at();
create trigger set_household_supplies_updated_at before update on public.household_supplies for each row execute function public.set_updated_at();
create trigger set_assistant_suggestions_updated_at before update on public.assistant_suggestions for each row execute function public.set_updated_at();
create trigger set_notification_preferences_updated_at before update on public.notification_preferences for each row execute function public.set_updated_at();

-- =========================================================
-- Row Level Security
-- =========================================================

alter table public.profiles enable row level security;
alter table public.households enable row level security;
alter table public.household_members enable row level security;
alter table public.household_invites enable row level security;
alter table public.user_settings enable row level security;
alter table public.dashboard_widgets enable row level security;
alter table public.widget_preferences enable row level security;
alter table public.calendar_events enable row level security;
alter table public.time_blocks enable row level security;
alter table public.day_plans enable row level security;
alter table public.tasks enable row level security;
alter table public.task_subtasks enable row level security;
alter table public.task_recurrence_rules enable row level security;
alter table public.task_activity_log enable row level security;
alter table public.routines enable row level security;
alter table public.routine_steps enable row level security;
alter table public.routine_schedules enable row level security;
alter table public.routine_completions enable row level security;
alter table public.routine_notes enable row level security;
alter table public.nutrition_profiles enable row level security;
alter table public.dietary_preferences enable row level security;
alter table public.allergies enable row level security;
alter table public.food_dislikes enable row level security;
alter table public.ingredients enable row level security;
alter table public.recipes enable row level security;
alter table public.recipe_components enable row level security;
alter table public.recipe_ingredients enable row level security;
alter table public.food_modules enable row level security;
alter table public.food_module_ingredients enable row level security;
alter table public.meal_plans enable row level security;
alter table public.planned_meals enable row level security;
alter table public.planned_meal_items enable row level security;
alter table public.shopping_lists enable row level security;
alter table public.shopping_categories enable row level security;
alter table public.shopping_items enable row level security;
alter table public.rooms enable row level security;
alter table public.household_chores enable row level security;
alter table public.chore_schedules enable row level security;
alter table public.chore_completions enable row level security;
alter table public.household_supplies enable row level security;
alter table public.assistant_suggestions enable row level security;
alter table public.assistant_events enable row level security;
alter table public.notification_preferences enable row level security;
alter table public.notification_logs enable row level security;

-- Profiles and private user-owned tables.
create policy "profiles_select_own" on public.profiles for select to authenticated using (id = auth.uid());
create policy "profiles_insert_own" on public.profiles for insert to authenticated with check (id = auth.uid());
create policy "profiles_update_own" on public.profiles for update to authenticated using (id = auth.uid()) with check (id = auth.uid());

create policy "user_settings_all_own" on public.user_settings for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "dashboard_widgets_all_own" on public.dashboard_widgets for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "widget_preferences_all_own" on public.widget_preferences for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "nutrition_profiles_all_own" on public.nutrition_profiles for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "dietary_preferences_all_own" on public.dietary_preferences for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "allergies_all_own" on public.allergies for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "food_dislikes_all_own" on public.food_dislikes for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "notification_preferences_all_own" on public.notification_preferences for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "notification_logs_select_own" on public.notification_logs for select to authenticated using (user_id = auth.uid());
create policy "notification_logs_update_own" on public.notification_logs for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Household account policies.
create policy "households_select_member_or_creator" on public.households
  for select to authenticated
  using (created_by = auth.uid() or public.is_household_member(id));

create policy "households_insert_creator" on public.households
  for insert to authenticated
  with check (created_by = auth.uid());

create policy "households_update_admin" on public.households
  for update to authenticated
  using (public.is_household_admin(id))
  with check (public.is_household_admin(id));

create policy "households_delete_admin" on public.households
  for delete to authenticated
  using (public.is_household_admin(id));

create policy "household_members_select_member" on public.household_members
  for select to authenticated
  using (public.is_household_member(household_id));

create policy "household_members_insert_admin_or_bootstrap" on public.household_members
  for insert to authenticated
  with check (
    public.is_household_admin(household_id)
    or (
      user_id = auth.uid()
      and role = 'ADMIN'
      and exists (
        select 1
        from public.households h
        where h.id = household_id
          and h.created_by = auth.uid()
      )
    )
  );

create policy "household_members_update_admin" on public.household_members
  for update to authenticated
  using (public.is_household_admin(household_id))
  with check (public.is_household_admin(household_id));

create policy "household_members_delete_admin" on public.household_members
  for delete to authenticated
  using (public.is_household_admin(household_id));

create policy "household_invites_select_admin" on public.household_invites
  for select to authenticated
  using (public.is_household_admin(household_id));

create policy "household_invites_insert_admin" on public.household_invites
  for insert to authenticated
  with check (public.is_household_admin(household_id) and invited_by = auth.uid());

create policy "household_invites_update_admin" on public.household_invites
  for update to authenticated
  using (public.is_household_admin(household_id))
  with check (public.is_household_admin(household_id));

create policy "household_invites_delete_admin" on public.household_invites
  for delete to authenticated
  using (public.is_household_admin(household_id));

-- Mixed private-or-household planning, tasks, routines, assistant, and notification rows.
create policy "calendar_events_select_owner_or_member" on public.calendar_events for select to authenticated using (public.can_read_owner_or_household(user_id, household_id));
create policy "calendar_events_insert_owner_or_adult" on public.calendar_events for insert to authenticated with check (public.can_edit_owner_or_household(user_id, household_id));
create policy "calendar_events_update_owner_or_adult" on public.calendar_events for update to authenticated using (public.can_edit_owner_or_household(user_id, household_id)) with check (public.can_edit_owner_or_household(user_id, household_id));
create policy "calendar_events_delete_owner_or_adult" on public.calendar_events for delete to authenticated using (public.can_edit_owner_or_household(user_id, household_id));

create policy "time_blocks_select_owner_or_member" on public.time_blocks for select to authenticated using (public.can_read_owner_or_household(user_id, household_id));
create policy "time_blocks_insert_owner_or_adult" on public.time_blocks for insert to authenticated with check (public.can_edit_owner_or_household(user_id, household_id));
create policy "time_blocks_update_owner_or_adult" on public.time_blocks for update to authenticated using (public.can_edit_owner_or_household(user_id, household_id)) with check (public.can_edit_owner_or_household(user_id, household_id));
create policy "time_blocks_delete_owner_or_adult" on public.time_blocks for delete to authenticated using (public.can_edit_owner_or_household(user_id, household_id));

create policy "day_plans_select_owner_or_member" on public.day_plans for select to authenticated using (public.can_read_owner_or_household(user_id, household_id));
create policy "day_plans_insert_owner_or_adult" on public.day_plans for insert to authenticated with check (public.can_edit_owner_or_household(user_id, household_id));
create policy "day_plans_update_owner_or_adult" on public.day_plans for update to authenticated using (public.can_edit_owner_or_household(user_id, household_id)) with check (public.can_edit_owner_or_household(user_id, household_id));
create policy "day_plans_delete_owner_or_adult" on public.day_plans for delete to authenticated using (public.can_edit_owner_or_household(user_id, household_id));

create policy "tasks_select_owner_or_member" on public.tasks for select to authenticated using (public.can_read_owner_or_household(user_id, household_id));
create policy "tasks_insert_owner_or_adult" on public.tasks for insert to authenticated with check (public.can_edit_owner_or_household(user_id, household_id));
create policy "tasks_update_owner_or_adult" on public.tasks for update to authenticated using (public.can_edit_owner_or_household(user_id, household_id)) with check (public.can_edit_owner_or_household(user_id, household_id));
create policy "tasks_delete_owner_or_adult" on public.tasks for delete to authenticated using (public.can_edit_owner_or_household(user_id, household_id));

create policy "routines_select_owner_or_member" on public.routines for select to authenticated using (public.can_read_owner_or_household(user_id, household_id));
create policy "routines_insert_owner_or_adult" on public.routines for insert to authenticated with check (public.can_edit_owner_or_household(user_id, household_id));
create policy "routines_update_owner_or_adult" on public.routines for update to authenticated using (public.can_edit_owner_or_household(user_id, household_id)) with check (public.can_edit_owner_or_household(user_id, household_id));
create policy "routines_delete_owner_or_adult" on public.routines for delete to authenticated using (public.can_edit_owner_or_household(user_id, household_id));

create policy "assistant_suggestions_select_owner_or_member" on public.assistant_suggestions for select to authenticated using (public.can_read_owner_or_household(user_id, household_id));
create policy "assistant_suggestions_insert_owner_or_adult" on public.assistant_suggestions for insert to authenticated with check (public.can_edit_owner_or_household(user_id, household_id));
create policy "assistant_suggestions_update_owner_or_adult" on public.assistant_suggestions for update to authenticated using (public.can_edit_owner_or_household(user_id, household_id)) with check (public.can_edit_owner_or_household(user_id, household_id));
create policy "assistant_suggestions_delete_owner_or_adult" on public.assistant_suggestions for delete to authenticated using (public.can_edit_owner_or_household(user_id, household_id));

create policy "assistant_events_select_owner_or_member" on public.assistant_events for select to authenticated using (public.can_read_owner_or_household(user_id, household_id));
create policy "assistant_events_insert_owner_or_adult" on public.assistant_events for insert to authenticated with check (public.can_edit_owner_or_household(user_id, household_id));

-- Shared household-owned content policies.
create policy "ingredients_select_member" on public.ingredients for select to authenticated using (public.is_household_member(household_id));
create policy "ingredients_insert_adult" on public.ingredients for insert to authenticated with check (public.is_household_adult(household_id));
create policy "ingredients_update_adult" on public.ingredients for update to authenticated using (public.is_household_adult(household_id)) with check (public.is_household_adult(household_id));
create policy "ingredients_delete_adult" on public.ingredients for delete to authenticated using (public.is_household_adult(household_id));

create policy "recipes_select_member" on public.recipes for select to authenticated using (public.is_household_member(household_id));
create policy "recipes_insert_adult" on public.recipes for insert to authenticated with check (public.is_household_adult(household_id));
create policy "recipes_update_adult" on public.recipes for update to authenticated using (public.is_household_adult(household_id)) with check (public.is_household_adult(household_id));
create policy "recipes_delete_adult" on public.recipes for delete to authenticated using (public.is_household_adult(household_id));

create policy "food_modules_select_member" on public.food_modules for select to authenticated using (public.is_household_member(household_id));
create policy "food_modules_insert_adult" on public.food_modules for insert to authenticated with check (public.is_household_adult(household_id));
create policy "food_modules_update_adult" on public.food_modules for update to authenticated using (public.is_household_adult(household_id)) with check (public.is_household_adult(household_id));
create policy "food_modules_delete_adult" on public.food_modules for delete to authenticated using (public.is_household_adult(household_id));

create policy "meal_plans_select_member" on public.meal_plans for select to authenticated using (public.is_household_member(household_id));
create policy "meal_plans_insert_adult" on public.meal_plans for insert to authenticated with check (public.is_household_adult(household_id));
create policy "meal_plans_update_adult" on public.meal_plans for update to authenticated using (public.is_household_adult(household_id)) with check (public.is_household_adult(household_id));
create policy "meal_plans_delete_adult" on public.meal_plans for delete to authenticated using (public.is_household_adult(household_id));

create policy "planned_meals_select_member" on public.planned_meals for select to authenticated using (public.is_household_member(household_id));
create policy "planned_meals_insert_adult" on public.planned_meals for insert to authenticated with check (public.is_household_adult(household_id));
create policy "planned_meals_update_adult" on public.planned_meals for update to authenticated using (public.is_household_adult(household_id)) with check (public.is_household_adult(household_id));
create policy "planned_meals_delete_adult" on public.planned_meals for delete to authenticated using (public.is_household_adult(household_id));

create policy "planned_meal_items_select_member" on public.planned_meal_items for select to authenticated using (public.is_household_member(household_id));
create policy "planned_meal_items_insert_adult" on public.planned_meal_items for insert to authenticated with check (public.is_household_adult(household_id));
create policy "planned_meal_items_update_adult" on public.planned_meal_items for update to authenticated using (public.is_household_adult(household_id)) with check (public.is_household_adult(household_id));
create policy "planned_meal_items_delete_adult" on public.planned_meal_items for delete to authenticated using (public.is_household_adult(household_id));

create policy "shopping_lists_select_member" on public.shopping_lists for select to authenticated using (public.is_household_member(household_id));
create policy "shopping_lists_insert_adult" on public.shopping_lists for insert to authenticated with check (public.is_household_adult(household_id));
create policy "shopping_lists_update_adult" on public.shopping_lists for update to authenticated using (public.is_household_adult(household_id)) with check (public.is_household_adult(household_id));
create policy "shopping_lists_delete_adult" on public.shopping_lists for delete to authenticated using (public.is_household_adult(household_id));

create policy "shopping_categories_select_member" on public.shopping_categories for select to authenticated using (public.is_household_member(household_id));
create policy "shopping_categories_insert_adult" on public.shopping_categories for insert to authenticated with check (public.is_household_adult(household_id));
create policy "shopping_categories_update_adult" on public.shopping_categories for update to authenticated using (public.is_household_adult(household_id)) with check (public.is_household_adult(household_id));
create policy "shopping_categories_delete_adult" on public.shopping_categories for delete to authenticated using (public.is_household_adult(household_id));

create policy "shopping_items_select_member" on public.shopping_items for select to authenticated using (public.is_household_member(household_id));
create policy "shopping_items_insert_adult" on public.shopping_items for insert to authenticated with check (public.is_household_adult(household_id));
create policy "shopping_items_update_adult" on public.shopping_items for update to authenticated using (public.is_household_adult(household_id)) with check (public.is_household_adult(household_id));
create policy "shopping_items_delete_adult" on public.shopping_items for delete to authenticated using (public.is_household_adult(household_id));

create policy "rooms_select_member" on public.rooms for select to authenticated using (public.is_household_member(household_id));
create policy "rooms_insert_adult" on public.rooms for insert to authenticated with check (public.is_household_adult(household_id));
create policy "rooms_update_adult" on public.rooms for update to authenticated using (public.is_household_adult(household_id)) with check (public.is_household_adult(household_id));
create policy "rooms_delete_adult" on public.rooms for delete to authenticated using (public.is_household_adult(household_id));

create policy "household_chores_select_member" on public.household_chores for select to authenticated using (public.is_household_member(household_id));
create policy "household_chores_insert_adult" on public.household_chores for insert to authenticated with check (public.is_household_adult(household_id));
create policy "household_chores_update_adult" on public.household_chores for update to authenticated using (public.is_household_adult(household_id)) with check (public.is_household_adult(household_id));
create policy "household_chores_delete_adult" on public.household_chores for delete to authenticated using (public.is_household_adult(household_id));

create policy "household_supplies_select_member" on public.household_supplies for select to authenticated using (public.is_household_member(household_id));
create policy "household_supplies_insert_adult" on public.household_supplies for insert to authenticated with check (public.is_household_adult(household_id));
create policy "household_supplies_update_adult" on public.household_supplies for update to authenticated using (public.is_household_adult(household_id)) with check (public.is_household_adult(household_id));
create policy "household_supplies_delete_adult" on public.household_supplies for delete to authenticated using (public.is_household_adult(household_id));

-- Child table policies inherit access from their parent records.
create policy "task_subtasks_select_parent" on public.task_subtasks for select to authenticated using (
  exists (select 1 from public.tasks t where t.id = task_id and public.can_read_owner_or_household(t.user_id, t.household_id))
);
create policy "task_subtasks_insert_parent" on public.task_subtasks for insert to authenticated with check (
  exists (select 1 from public.tasks t where t.id = task_id and public.can_edit_owner_or_household(t.user_id, t.household_id))
);
create policy "task_subtasks_update_parent" on public.task_subtasks for update to authenticated using (
  exists (select 1 from public.tasks t where t.id = task_id and public.can_edit_owner_or_household(t.user_id, t.household_id))
) with check (
  exists (select 1 from public.tasks t where t.id = task_id and public.can_edit_owner_or_household(t.user_id, t.household_id))
);
create policy "task_subtasks_delete_parent" on public.task_subtasks for delete to authenticated using (
  exists (select 1 from public.tasks t where t.id = task_id and public.can_edit_owner_or_household(t.user_id, t.household_id))
);

create policy "task_recurrence_rules_all_parent" on public.task_recurrence_rules for all to authenticated using (
  exists (select 1 from public.tasks t where t.id = task_id and public.can_edit_owner_or_household(t.user_id, t.household_id))
) with check (
  exists (select 1 from public.tasks t where t.id = task_id and public.can_edit_owner_or_household(t.user_id, t.household_id))
);

create policy "task_activity_log_select_parent" on public.task_activity_log for select to authenticated using (
  exists (select 1 from public.tasks t where t.id = task_id and public.can_read_owner_or_household(t.user_id, t.household_id))
);
create policy "task_activity_log_insert_parent" on public.task_activity_log for insert to authenticated with check (
  actor_user_id = auth.uid()
  and exists (select 1 from public.tasks t where t.id = task_id and public.can_edit_owner_or_household(t.user_id, t.household_id))
);

create policy "routine_steps_all_parent" on public.routine_steps for all to authenticated using (
  exists (select 1 from public.routines r where r.id = routine_id and public.can_edit_owner_or_household(r.user_id, r.household_id))
) with check (
  exists (select 1 from public.routines r where r.id = routine_id and public.can_edit_owner_or_household(r.user_id, r.household_id))
);

create policy "routine_schedules_all_parent" on public.routine_schedules for all to authenticated using (
  exists (select 1 from public.routines r where r.id = routine_id and public.can_edit_owner_or_household(r.user_id, r.household_id))
) with check (
  exists (select 1 from public.routines r where r.id = routine_id and public.can_edit_owner_or_household(r.user_id, r.household_id))
);

create policy "routine_completions_select_parent_or_own" on public.routine_completions for select to authenticated using (
  user_id = auth.uid()
  or exists (select 1 from public.routines r where r.id = routine_id and public.can_read_owner_or_household(r.user_id, r.household_id))
);
create policy "routine_completions_insert_own_parent" on public.routine_completions for insert to authenticated with check (
  user_id = auth.uid()
  and exists (select 1 from public.routines r where r.id = routine_id and public.can_read_owner_or_household(r.user_id, r.household_id))
);
create policy "routine_completions_update_own" on public.routine_completions for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "routine_completions_delete_own" on public.routine_completions for delete to authenticated using (user_id = auth.uid());

create policy "routine_notes_select_parent_or_own" on public.routine_notes for select to authenticated using (
  user_id = auth.uid()
  or exists (select 1 from public.routines r where r.id = routine_id and public.can_read_owner_or_household(r.user_id, r.household_id))
);
create policy "routine_notes_all_own" on public.routine_notes for all to authenticated using (user_id = auth.uid()) with check (
  user_id = auth.uid()
  and exists (select 1 from public.routines r where r.id = routine_id and public.can_read_owner_or_household(r.user_id, r.household_id))
);

create policy "recipe_components_all_parent" on public.recipe_components for all to authenticated using (
  exists (select 1 from public.recipes r where r.id = recipe_id and public.is_household_adult(r.household_id))
) with check (
  exists (select 1 from public.recipes r where r.id = recipe_id and public.is_household_adult(r.household_id))
);
create policy "recipe_components_select_parent" on public.recipe_components for select to authenticated using (
  exists (select 1 from public.recipes r where r.id = recipe_id and public.is_household_member(r.household_id))
);

create policy "recipe_ingredients_all_parent" on public.recipe_ingredients for all to authenticated using (
  exists (select 1 from public.recipes r where r.id = recipe_id and public.is_household_adult(r.household_id))
) with check (
  exists (select 1 from public.recipes r where r.id = recipe_id and public.is_household_adult(r.household_id))
);
create policy "recipe_ingredients_select_parent" on public.recipe_ingredients for select to authenticated using (
  exists (select 1 from public.recipes r where r.id = recipe_id and public.is_household_member(r.household_id))
);

create policy "food_module_ingredients_all_parent" on public.food_module_ingredients for all to authenticated using (
  exists (select 1 from public.food_modules fm where fm.id = food_module_id and public.is_household_adult(fm.household_id))
) with check (
  exists (select 1 from public.food_modules fm where fm.id = food_module_id and public.is_household_adult(fm.household_id))
);
create policy "food_module_ingredients_select_parent" on public.food_module_ingredients for select to authenticated using (
  exists (select 1 from public.food_modules fm where fm.id = food_module_id and public.is_household_member(fm.household_id))
);

create policy "chore_schedules_all_parent" on public.chore_schedules for all to authenticated using (
  exists (select 1 from public.household_chores c where c.id = chore_id and public.is_household_adult(c.household_id))
) with check (
  exists (select 1 from public.household_chores c where c.id = chore_id and public.is_household_adult(c.household_id))
);
create policy "chore_schedules_select_parent" on public.chore_schedules for select to authenticated using (
  exists (select 1 from public.household_chores c where c.id = chore_id and public.is_household_member(c.household_id))
);

create policy "chore_completions_select_parent" on public.chore_completions for select to authenticated using (
  exists (select 1 from public.household_chores c where c.id = chore_id and public.is_household_member(c.household_id))
);
create policy "chore_completions_insert_parent" on public.chore_completions for insert to authenticated with check (
  (completed_by is null or completed_by = auth.uid())
  and exists (select 1 from public.household_chores c where c.id = chore_id and public.is_household_adult(c.household_id))
);
create policy "chore_completions_update_own" on public.chore_completions for update to authenticated using (completed_by = auth.uid()) with check (completed_by = auth.uid());
create policy "chore_completions_delete_own" on public.chore_completions for delete to authenticated using (completed_by = auth.uid());

-- No seed data is included in this initial migration.
