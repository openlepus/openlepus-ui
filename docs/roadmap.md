# Delivery plan

The first integration target is one read-only view per product. M0 to M2 establish static output. The two M3 tracks can proceed independently. M4 gates wider adoption. M5 and M6 require evidence from M4 and can be deferred independently.

## M0 · Recover the typed CSS baseline

Import the reviewed Apache-2.0 source from b29dc50aa6e49b3f15b761f4ab43e3711859ae38 under openlepus/ui/css. Preserve attribution, fixtures and generation inputs. Update imports, tooling and CI paths. Compare generated interfaces after normalizing names, regenerate twice, run CSS tests and prove a standalone consumer needs no browser runtime.

## M1 · Build a shared visual system

Use semantic tokens over base scales, native theme structs and composable rules. Show light and dark themes at comfortable and compact densities. Check keyboard focus, contrast and reduced motion. Keep product layouts outside the library.

## M2 · Render a static component showcase

Generate HTML and CSS for Panel, Metric, Status, Button and Input from one declaration per component. Test escaping, label association, stable references and a no-JavaScript first render. Keep dynamic references reachable.

## M3 · Observe live projections

Reuse signals and browser lifetimes. Compare an ordered snapshot and delta feed with a complete summary feed. Share selection, equality and disposal. Verify gap recovery with equal values, stale generations, bounded history and zero callbacks after disposal. Never drop deltas to coalesce paint.

## M3 · Cancel superseded queries

Exercise a time range and paginated details. Cancel obsolete requests and reject late completions, even after returning to an earlier selection. Preserve a pinned view while live summaries advance. Keep cache policy and pagination semantics in the caller.

## M4 · Compare both product workloads

Replay telemetry and a status card alongside summary, timeline and ranking fixtures. Test stable row identity, focus, selection and scroll after partial updates. Compare release Wasm-GC p50/p95, DOM calls, retained heap after mount cycles, asset bytes and maintained code against both baselines. No production changes.

## M5 · Validate command and receipt tracking

Use configuration trials and firmware progress to test missing, duplicate and late receipts, progress before acknowledgement and reconnect without resubmission. Keep authorization, confirmation and rollback in the product. Extract only demonstrated shared lifetimes.

## M6 · Optimize generated assets together

Collect static usage and declared dynamic references. Preserve class identity, cascade, accessibility links and runtime lookups. Compare optimized and unoptimized pages with browser tests. Record compressed HTML, CSS and Wasm together. Set no CSS byte target.

Each item describes planned work. A release requires a separate maintainer decision.
