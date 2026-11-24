-- One row per successful Stripe payment.
--
-- Rows are written only by the `complete-order` Edge Function (with the
-- secret key) after it has checked with Stripe that the payment succeeded,
-- so there are no insert/update/delete policies: users can't create or
-- edit orders themselves, only read their own.

create table public."order" (
  id uuid primary key default gen_random_uuid(),
  -- The confirmation number shown to the customer. An identity column
  -- counts up, so it also shows the order payments succeeded in.
  order_number bigint generated always as identity (start with 1001) unique,
  user_id uuid not null references auth.users (id),
  -- Unique: completing the same payment twice returns the same order.
  payment_intent_id text not null unique,
  subtotal_cents integer not null,
  tax_cents integer not null default 0,
  total_cents integer not null,
  currency text not null default 'usd',
  postal_code text,
  email text,
  -- What was bought, copied from the cart at payment time
  -- ([{ product_id, name, price_cents }]), for receipts and emails.
  items jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now()
);

create index order_user_id_idx on public."order" (user_id);

alter table public."order" enable row level security;

create policy "Users can view their own orders"
  on public."order" for select to authenticated
  using ((select auth.uid()) = user_id);

-- Only `authenticated` reads through the Data API; writes go through the
-- Edge Function's secret key, which bypasses RLS.
revoke all on public."order" from anon, authenticated;
grant select on public."order" to authenticated;
