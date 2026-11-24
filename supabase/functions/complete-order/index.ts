// Turns a successful Stripe payment into an order and returns its
// confirmation number.
//
// The app calls this after Stripe confirms the payment (or after Stripe
// redirects back to /payment-success). It never trusts the app's word that
// the payment worked: it asks Stripe for the PaymentIntent's status itself.
//
// Safe to call more than once: `order.payment_intent_id` is unique, so a
// repeat call returns the existing order instead of creating another.
//
// Request body: { paymentIntentId }
// Response:     { orderNumber, subtotalCents, taxCents, totalCents, email,
//                 createdAt }

import Stripe from "npm:stripe@19.3.1";
import { createClient } from "npm:@supabase/supabase-js@2.119.0";

const stripe = new Stripe(Deno.env.get("STRIPE_SECRET_KEY")!, {
  apiVersion: "2025-11-17.clover" as Stripe.LatestApiVersion,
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

/** Reads a key from the new JSON key env vars, falling back to a legacy one. */
function projectKey(newVar: string, legacyVar: string): string {
  const keys = Deno.env.get(newVar);
  if (keys) {
    const parsed = JSON.parse(keys) as Record<string, string>;
    const key = parsed["default"] ?? Object.values(parsed)[0];
    if (key) return key;
  }
  return Deno.env.get(legacyVar)!;
}

const ORDER_COLUMNS =
  "order_number, subtotal_cents, tax_cents, total_cents, email, created_at";

type OrderRow = {
  order_number: number;
  subtotal_cents: number;
  tax_cents: number;
  total_cents: number;
  email: string | null;
  created_at: string;
};

function toResponse(order: OrderRow) {
  return json({
    orderNumber: order.order_number,
    subtotalCents: order.subtotal_cents,
    taxCents: order.tax_cents,
    totalCents: order.total_cents,
    email: order.email,
    createdAt: order.created_at,
  });
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405);

  const url = Deno.env.get("SUPABASE_URL")!;
  // As the caller: identifies them, and RLS limits cart reads to their own.
  const supabase = createClient(
    url,
    projectKey("SUPABASE_PUBLISHABLE_KEYS", "SUPABASE_ANON_KEY"),
    { global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } } },
  );
  // Secret key: the only way to write `order` (it has no insert policy).
  const admin = createClient(
    url,
    projectKey("SUPABASE_SECRET_KEYS", "SUPABASE_SERVICE_ROLE_KEY"),
    { auth: { persistSession: false } },
  );

  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return json({ error: "Sign in to see your order." }, 401);

  const { paymentIntentId } = await req.json().catch(() => ({}));
  if (typeof paymentIntentId !== "string" || !paymentIntentId.startsWith("pi_")) {
    return json({ error: "Missing payment." }, 400);
  }

  // Already completed (a refresh of the success page, or a retry)?
  const existing = await admin
    .from("order")
    .select(ORDER_COLUMNS)
    .eq("payment_intent_id", paymentIntentId)
    .eq("user_id", user.id)
    .maybeSingle();
  if (existing.data) return toResponse(existing.data as OrderRow);

  let intent: Stripe.PaymentIntent;
  try {
    intent = await stripe.paymentIntents.retrieve(paymentIntentId);
  } catch {
    return json({ error: "Payment not found." }, 404);
  }
  if (intent.metadata.user_id !== user.id) {
    return json({ error: "Payment not found." }, 404);
  }
  if (intent.status !== "succeeded") {
    return json({ error: "This payment hasn't completed yet." }, 409);
  }

  // Snapshot what was bought, then empty the cart.
  const { data: cart } = await supabase
    .from("cart")
    .select("id, cart_item(id, product(id, name, price_cents))")
    .eq("user_id", user.id)
    .maybeSingle();
  // deno-lint-ignore no-explicit-any
  const cartItems: any[] = cart?.cart_item ?? [];
  const items = cartItems
    .filter((i) => i.product)
    .map((i) => ({
      product_id: i.product.id,
      name: i.product.name,
      price_cents: i.product.price_cents,
    }));

  const { data: inserted, error } = await admin
    .from("order")
    .upsert(
      {
        user_id: user.id,
        payment_intent_id: intent.id,
        subtotal_cents: Number(intent.metadata.subtotal_cents ?? intent.amount),
        tax_cents: Number(intent.metadata.tax_cents ?? 0),
        total_cents: intent.amount_received || intent.amount,
        currency: intent.currency,
        postal_code: intent.metadata.zip || null,
        email: intent.receipt_email,
        items,
      },
      // A concurrent call may have just inserted it; keep that one.
      { onConflict: "payment_intent_id", ignoreDuplicates: true },
    )
    .select(ORDER_COLUMNS)
    .maybeSingle();
  if (error) return json({ error: error.message }, 500);

  let order = inserted as OrderRow | null;
  if (!order) {
    // Lost the race: read the row the other call wrote.
    const again = await admin
      .from("order")
      .select(ORDER_COLUMNS)
      .eq("payment_intent_id", intent.id)
      .single();
    order = again.data as OrderRow;
  } else if (cartItems.length) {
    // Paid seats keep their tickets; the cart already ignores tickets whose
    // cart items are gone.
    await supabase
      .from("cart_item")
      .delete()
      .in("id", cartItems.map((i) => i.id));
  }

  return toResponse(order);
});
