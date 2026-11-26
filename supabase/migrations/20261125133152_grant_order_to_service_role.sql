-- Server-side writers (complete-order Edge Function, email worker) use the
-- secret key = service_role. It bypasses RLS but still needs table
-- privileges, which this project doesn't grant to new tables automatically.
-- Users (authenticated) keep SELECT only: they can't write orders themselves.
grant select, insert, update on public."order" to service_role;
