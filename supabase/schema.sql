-- SpendLens: one private workspace per authenticated user.
-- Run this whole file in Supabase Dashboard > SQL Editor.

create table if not exists public.spendlens_workspaces (
  user_id uuid primary key references auth.users (id) on delete cascade,
  data jsonb not null default jsonb_build_object(
    'transactions', '[]'::jsonb,
    'debts', '[]'::jsonb,
    'collections', '[]'::jsonb,
    'budgets', '[]'::jsonb,
    'settings', jsonb_build_object('name', 'My Business', 'budget', 50000, 'openingCash', 0, 'openingBank', 0),
    'schemaVersion', 1
  ),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.spendlens_workspaces enable row level security;

grant select, insert, update, delete on public.spendlens_workspaces to authenticated;

drop policy if exists "Users can read their own SpendLens workspace" on public.spendlens_workspaces;
create policy "Users can read their own SpendLens workspace"
  on public.spendlens_workspaces for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "Users can create their own SpendLens workspace" on public.spendlens_workspaces;
create policy "Users can create their own SpendLens workspace"
  on public.spendlens_workspaces for insert to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "Users can update their own SpendLens workspace" on public.spendlens_workspaces;
create policy "Users can update their own SpendLens workspace"
  on public.spendlens_workspaces for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "Users can delete their own SpendLens workspace" on public.spendlens_workspaces;
create policy "Users can delete their own SpendLens workspace"
  on public.spendlens_workspaces for delete to authenticated
  using ((select auth.uid()) = user_id);
