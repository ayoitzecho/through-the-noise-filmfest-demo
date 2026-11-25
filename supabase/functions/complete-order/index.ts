// Turns a successful Stripe payment into an order and returns its
// confirmation number.
//
// The app calls this right after Stripe confirms the payment (or after
// Stripe redirects back to /payment-success). It never trusts the app's word
// that the payment worked: it asks Stripe for the PaymentIntent's status.
//
// Every order gets a magic link: checkout runs on an anonymous session, so
// the order and its tickets are moved to the account for the buyer's email
// (created if needed), and the confirmation email carries a Supabase Auth
// magic link that signs in to that account. The email itself is sent by the
// email worker (tools/email_worker), which picks up orders whose
// `email_sent_at` is null.
//
// Safe to call more than once: `order.payment_intent_id` is unique, so a
// repeat call returns the existing order instead of creating another.
//
// Request body: { paymentIntentId }
// Response:     { orderNumber, subtotalCents, taxCents, totalCents, email,
//                 magicLinkEmail, createdAt }

import Stripe from "npm:stripe@19.3.1";
import { createClient, type User } from "npm:@supabase/supabase-js@2.119.0";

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
  "order_number, subtotal_cents, tax_cents, total_cents, email, " +
  "magic_link_email, created_at";

type OrderRow = {
  order_number: number;
  subtotal_cents: number;
  tax_cents: number;
  total_cents: number;
  email: string | null;
  magic_link_email: string;
  created_at: string;
};

function toResponse(order: OrderRow) {
  return json({
    orderNumber: order.order_number,
    subtotalCents: order.subtotal_cents,
    taxCents: order.tax_cents,
    totalCents: order.total_cents,
    email: order.email,
    magicLinkEmail: order.magic_link_email,
    createdAt: order.created_at,
  });
}

/** The app's origin (e.g. http://localhost:62628), if it looks like one. */
function appOrigin(req: Request): string | null {
  const origin = req.headers.get("Origin");
  return origin && /^https?:\/\/[^/\s]+$/.test(origin) ? origin : null;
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
  // Secret key: writes `order` (no insert policy), manages auth users, and
  // moves tickets to the buyer's account.
  const admin = createClient(
    url,
    projectKey("SUPABASE_SECRET_KEYS", "SUPABASE_SERVICE_ROLE_KEY"),
    { auth: { persistSession: false, autoRefreshToken: false } },
  );

  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return json({ error: "Sign in to see your order." }, 401);

  const { paymentIntentId } = await req.json().catch(() => ({}));
  if (typeof paymentIntentId !== "string" || !paymentIntentId.startsWith("pi_")) {
    return json({ error: "Missing payment." }, 400);
  }

  // The PaymentIntent records who paid; only they can complete it. (The
  // order itself may belong to a different account afterwards, see below.)
  let intent: Stripe.PaymentIntent;
  try {
    intent = await stripe.paymentIntents.retrieve(paymentIntentId);
  } catch {
    return json({ error: "Payment not found." }, 404);
  }
  if (intent.metadata.user_id !== user.id) {
    return json({ error: "Payment not found." }, 404);
  }

  // Already completed (a refresh of the success page, or a retry)?
  const existing = await admin
    .from("order")
    .select(ORDER_COLUMNS)
    .eq("payment_intent_id", intent.id)
    .maybeSingle();
  if (existing.data) return toResponse(existing.data as OrderRow);

  if (intent.status !== "succeeded") {
    return json({ error: "This payment hasn't completed yet." }, 409);
  }

  // --- Who owns the order, and who the magic link signs in as ----------
  let owner: User;
  try {
    owner = await orderOwner(admin, user, intent.receipt_email);
  } catch (e) {
    return json({ error: (e as Error).message }, 400);
  }

  // Snapshot what was bought before emptying the cart.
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
        user_id: owner.id,
        payment_intent_id: intent.id,
        subtotal_cents: Number(intent.metadata.subtotal_cents ?? intent.amount),
        tax_cents: Number(intent.metadata.tax_cents ?? 0),
        total_cents: intent.amount_received || intent.amount,
        currency: intent.currency,
        postal_code: intent.metadata.zip || null,
        email: intent.receipt_email ?? owner.email,
        magic_link_email: owner.email,
        app_origin: appOrigin(req),
        items,
      },
      // A concurrent call may have just inserted it; keep that one.
      { onConflict: "payment_intent_id", ignoreDuplicates: true },
    )
    .select(ORDER_COLUMNS)
    .maybeSingle();
  if (error) return json({ error: error.message }, 500);

  if (!inserted) {
    // Lost the race: return the row the other call wrote.
    const again = await admin
      .from("order")
      .select(ORDER_COLUMNS)
      .eq("payment_intent_id", intent.id)
      .single();
    return toResponse(again.data as OrderRow);
  }

  // Paid: empty the cart. Paid seats keep their tickets, and the cart page
  // already ignores tickets whose cart items are gone.
  if (cartItems.length) {
    await supabase
      .from("cart_item")
      .delete()
      .in("id", cartItems.map((i) => i.id));
  }
  // Move the anonymous session's tickets to the buyer's account, so the
  // magic link shows them. Every ticket left on that session is paid: the
  // ones still in a cart were just paid for, and removing a cart line
  // deletes its ticket.
  if (owner.id !== user.id) {
    await admin.from("ticket").update({ user_id: owner.id }).eq("user_id", user.id);
  }

  return toResponse(inserted as OrderRow);
});

/**
 * The account an order belongs to, which always has an email for the magic
 * link:
 * - a signed-in user with an email owns their own order;
 * - otherwise (the usual anonymous checkout) the account for the email
 *   entered at checkout, created if it doesn't exist yet.
 */
async function orderOwner(
  // deno-lint-ignore no-explicit-any
  admin: any,
  user: User,
  receiptEmail: string | null,
): Promise<User> {
  if (!user.is_anonymous && user.email) return user;
  if (!receiptEmail) throw new Error("An email address is required to complete the order.");

  // generateLink finds the user for this email, or creates one (email not
  // yet confirmed; clicking the magic link confirms it). The link it returns
  // is discarded: the email worker generates a fresh one when it sends the
  // email, so no live login link is ever stored.
  const { data, error } = await admin.auth.admin.generateLink({
    type: "magiclink",
    email: receiptEmail,
  });
  if (error || !data?.user) {
    throw new Error(error?.message ?? "Couldn't set up the account for this order.");
  }
  return data.user as User;
}
