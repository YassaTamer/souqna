# Known Issues & Trade-offs

## Orphaned images in Supabase Storage
**Status:** open

**What happens:** Image files stay in the `product-images` bucket when:
- a product is deleted,
- an image is removed while editing a product,
- images were uploaded but the final save failed.

**Why:** Storage files and database rows are separate. We only update the row.

**Impact:** Wasted storage quota. No effect on users, since no row points to
these files.

**Planned fix:** Add `deleteImages(urls)` to `ProductRepository`, called only
after the DB operation succeeds (failures ignored, since cleanup is best-effort).
The existing Storage DELETE policy already allows it.

**Alternative considered:** A scheduled Edge Function or DB trigger that removes
unreferenced files. More robust, but more complex than this project needs.


## Checkout trusts client-side prices
**Status:** open (Orders only; Cart/Checkout not built yet)

`orders.total` and `order_items.price` are inserted by the client, so a
modified client could send a lower price than the product's real price.

**Planned fix:** create the order inside a Postgres function (RPC) that reads
prices from `products` on the server and computes the total there.

## Profiles are readable by everyone
**Status:** open

The `profiles` SELECT policy is `using (true)`, so any signed-in user can read
any other user's phone number and address. Needed for showing names in orders,
but phone/address should only be visible to the other party of an order.

**Planned fix:** a view exposing public fields only (name, avatar), and phone
visible only through the order query.

## Order timeline has no per-step history
**Status:** accepted trade-off

Only `created_at` and `updated_at` exist, so the timeline shows the request time
and the last status change, not a time for every step.

**Alternative:** an `order_events` table written by the same trigger that
validates status changes.

## Realtime refetches the whole list
**Status:** accepted trade-off

Any change to a visible order triggers `getMyOrders()` again, because the
Realtime payload has no joined data (names, items). Fine at this scale; at a
larger scale I would update the single order locally.