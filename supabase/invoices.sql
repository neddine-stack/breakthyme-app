-- BreakThyme Admin Invoices: run this once in Supabase SQL Editor.
-- Adds invoice storage without changing existing jobs, applications, attendance or payment rows.
create table if not exists public.invoices (
  id uuid primary key default gen_random_uuid(),
  invoice_no text not null unique,
  bill_to text not null,
  event_name text not null,
  outlet text not null default '',
  event_date date not null,
  remarks text not null default '',
  total_hours numeric(10,2) not null default 0,
  total_amount numeric(12,2) not null default 0,
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now()
);

create table if not exists public.invoice_items (
  id uuid primary key default gen_random_uuid(),
  invoice_id uuid not null references public.invoices(id) on delete cascade,
  job_id uuid references public.jobs(id) on delete set null,
  crew_id uuid references public.profiles(id) on delete set null,
  name text not null,
  nric text not null default '',
  time_in text not null default '',
  time_out text not null default '',
  total_hours numeric(10,2) not null default 0,
  hourly_rate numeric(10,2) not null default 0,
  amount numeric(12,2) not null default 0,
  created_at timestamptz not null default now()
);

alter table public.invoices enable row level security;
alter table public.invoice_items enable row level security;

drop policy if exists "admin manages invoices" on public.invoices;
create policy "admin manages invoices" on public.invoices
for all to authenticated
using (public.is_breakthyme_admin())
with check (public.is_breakthyme_admin());

drop policy if exists "admin manages invoice items" on public.invoice_items;
create policy "admin manages invoice items" on public.invoice_items
for all to authenticated
using (public.is_breakthyme_admin())
with check (public.is_breakthyme_admin());

grant select, insert, update, delete on public.invoices to authenticated;
grant select, insert, update, delete on public.invoice_items to authenticated;
