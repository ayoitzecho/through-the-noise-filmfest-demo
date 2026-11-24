-- Policies the cart needs. Before this, `cart_item` had no policies at all
-- (every read and write was denied) and `product` / `seat_type` couldn't be
-- read, so prices and seat types came back empty.
--
-- Anonymous (captcha) users have the `authenticated` role too.

-- Cart items: a user manages the items in their own cart.
create policy "Users can view their own cart items"
  on public.cart_item for select to authenticated
  using (exists (
    select 1 from public.cart c
    where c.id = cart_item.cart_id and c.user_id = (select auth.uid())
  ));

create policy "Users can add items to their own cart"
  on public.cart_item for insert to authenticated
  with check (exists (
    select 1 from public.cart c
    where c.id = cart_item.cart_id and c.user_id = (select auth.uid())
  ));

create policy "Users can remove items from their own cart"
  on public.cart_item for delete to authenticated
  using (exists (
    select 1 from public.cart c
    where c.id = cart_item.cart_id and c.user_id = (select auth.uid())
  ));

-- Catalog: prices and seat types are public, like `pass` and `seat`.
create policy "Enable read access for all users"
  on public.product for select using (true);

create policy "Enable read access for all users"
  on public.seat_type for select using (true);

-- Releasing a reservation (removing a movie from the cart, or cleaning up a
-- failed one) deletes its seats before the ticket.
create policy "Users can remove seats from their own tickets"
  on public.ticket_seat for delete to authenticated
  using (exists (
    select 1 from public.ticket t
    where t.id = ticket_seat.ticket_id and t.user_id = (select auth.uid())
  ));
