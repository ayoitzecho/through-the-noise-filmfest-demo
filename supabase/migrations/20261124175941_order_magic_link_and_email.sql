-- Every completed order carries a Supabase Auth magic link, emailed to the
-- buyer, that signs them in to the account that owns the order and its
-- tickets (checkout itself runs on an anonymous session).
--
-- The link itself is a login credential and expires, so it is never
-- stored: the email worker generates a fresh one when it sends the email.
-- The order records which account it signs in to and when it was sent.

alter table public."order"
  -- Email of the account the magic link signs in to. NOT NULL: an order
  -- can't be created without one.
  add column magic_link_email text not null,
  -- Where the app was running when the order completed; the magic link
  -- returns there (must be in Auth → URL Configuration → Redirect URLs).
  add column app_origin text,
  -- Set by the email worker once the confirmation email (with the magic
  -- link) has been sent. Null = still waiting to be sent.
  add column email_sent_at timestamptz;

-- The email worker's queue: unsent orders, oldest first.
create index order_email_pending_idx
  on public."order" (order_number)
  where email_sent_at is null;
