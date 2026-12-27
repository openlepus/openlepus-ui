# Experimental field and row bindings

Use `openlepus/ui/components` for small typed views that already have a page renderer and a state feed. Keep authorization, localization and draft validation with the application.

## One declaration for two targets

```moonbit
let fields : Array[@components.Field[String, (Int, Int), Int]] = [
  @components.field("received", pair => pair.0),
  @components.field("sent", pair => pair.1),
]
let paint = @components.bindings(fields, write)
```

Prefer a product's typed element IDs over strings where available. Render the initial structure by mapping the field IDs into the host HTML builder. Mount a fresh paint function once per instance and pass it the validated source on change. A missing source invalidates the comparison baseline. The same value will render on recovery. For a visible unavailable state, model it in the projected value separately. Use pure selectors and immutable equality-comparable values. Recreate the binding when changing the field list. Format expensive values in the writer and keep locale changes independent from the network subscription.

## Bounded drafts

```moonbit
let rows = @components.rows(limit, read~, write~, trim~)
rows.load(plan, create~)
let draft = rows.draft()
```

The adapter owns the DOM and focus. Call load only when replacing the plan is intended. Create appends a blank row at the supplied index. Trim removes trailing rows and their listeners. Add returns the new index or None at capacity. Remove returns false for a stale index and shifts only the affected suffix. Read and write must preserve raw values without normalization. Keep callbacks synchronous and avoid re-entering the editor. The adapter chooses focus after removal. Use stable-key reconciliation for reorderable lists.

## Pilot results

An isolated full-dashboard trial used the existing typed HTML builder, product models and application SSE client. The static English document was byte-identical. Moving field identity into shared page declarations added 18 product source lines overall, including the 52-line declaration package. The combined status and editor runtime file shrank from 217 to 159 lines. Shared library code added 112 lines, excluding tests. The release module increased by 5,718 bytes.

In four alternating Chromium runs per variant, 400 counter changes eliminated 800 address writes. Pool updates eliminated 2,000 redundant text or attribute calls. Removing the last item from 32 rows avoided reading and rewriting retained input values. Whole-page timings showed no consistent improvement. The benefit is localized behavior and reuse. Keep this opt-in pending a second consumer.
