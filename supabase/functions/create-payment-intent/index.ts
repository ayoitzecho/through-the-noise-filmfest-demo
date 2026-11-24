// Creates (or updates) the Stripe PaymentIntent for the signed-in user's cart.
//
// The Stripe *secret* key lives only here (Supabase secret STRIPE_SECRET_KEY);
// the app only ever sees the PaymentIntent's client secret.
//
// The amount is always computed here from the cart in the database, never
// taken from the client, so a tampered request can't change the price.
//
// Request body (all optional):
//   paymentIntentId  - update this intent instead of creating a new one
//   email, name, phone, address - customer details, attached before paying
//
// Response: { clientSecret, paymentIntentId, amountCents, currency }

import Stripe from "npm:stripe@17.7.0";
import { createClient } from "npm:@supabase/supabase-js@2.49.4";

const CURRENCY = "usd";

const stripe = new Stripe(Deno.env.get("STRIPE_SECRET_KEY")!, {
  httpClient: Stripe.createFetchHttpClient(),
});

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405);

  // Act as the caller, so RLS limits every query to their own cart.
  const supabase = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_ANON_KEY")!,
    { global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } } },
  );
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return json({ error: "Sign in to check out." }, 401);

  const body = await req.json().catch(() => ({}));

  const { data: cart, error } = await supabase
    .from("cart")
    .select("id, cart_item(id, product(price_cents))")
    .eq("user_id", user.id)
    .maybeSingle();
  if (error) return json({ error: error.message }, 500);

  const items = cart?.cart_item ?? [];
  const amountCents = items.reduce(
    // deno-lint-ignore no-explicit-any
    (sum: number, item: any) => sum + (item.product?.price_cents ?? 0),
    0,
  );
  // Stripe's minimum charge for USD is 50 cents.
  if (amountCents < 50) return json({ error: "Your cart is empty." }, 400);

  const details = {
    receipt_email: body.email || undefined,
    metadata: {
      user_id: user.id,
      cart_id: cart!.id,
      name: body.name ?? "",
      phone: body.phone ?? "",
      address: body.address ?? "",
    },
  };

  try {
    let intent: Stripe.PaymentIntent;
    if (body.paymentIntentId) {
      intent = await stripe.paymentIntents.retrieve(body.paymentIntentId);
      if (intent.metadata.user_id !== user.id) {
        return json({ error: "Payment not found." }, 404);
      }
      // Re-price in case the cart changed since the page loaded.
      intent = await stripe.paymentIntents.update(intent.id, {
        amount: amountCents,
        ...details,
      });
    } else {
      intent = await stripe.paymentIntents.create({
        amount: amountCents,
        currency: CURRENCY,
        automatic_payment_methods: { enabled: true },
        ...details,
      });
    }
    return json({
      clientSecret: intent.client_secret,
      paymentIntentId: intent.id,
      amountCents,
      currency: CURRENCY,
    });
  } catch (e) {
    return json({ error: (e as Error).message }, 400);
  }
});
