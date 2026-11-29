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