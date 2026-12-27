# Delivery plan

## Current work

The [0.1.0 milestone](https://github.com/openlepus/openlepus-ui/milestone/1) tracks static delivery, browser adapters, archive checks and consumer validation. See the [architecture](architecture.md) for the current boundaries. Release approval and product adoption are separate decisions.

## Original M0–M6 plan


OpenLepus is the primary integration fixture. Insight is evolving and supplies ideas for synthetic history workloads only. M3 has two independent tracks. M4 gates adoption. No release or downstream change is implied.

## M0 · Establish the typed CSS baseline

Establish the typed CSS package under `openlepus/ui/css` with the Apache-2.0 license, fixtures and reproducible generation inputs. Verify generated interfaces, run generation twice, test the compiler and confirm that a standalone consumer needs no browser runtime.

## M1 · Build a shared visual system

Use semantic tokens over base scales, native theme structs and composable rules. Show light and dark themes at comfortable and compact densities. Check keyboard focus, contrast and reduced motion. Keep product layouts outside the library. Check en, zh-CN and ar. Use logical layout, offline fallback and mirrored navigation.

## M2 · Render a static component showcase

Generate HTML and CSS for Panel, Metric, Status, Button and Input from one declaration per component. Test escaping, label association, stable references and a no-JavaScript first render. Keep dynamic references reachable. Set lang and dir at first render. Isolate addresses and numbers. Check long labels and RTL focus order.

## M3 · Observe live projections

Reuse signals and browser lifetimes. Compare an ordered snapshot and delta feed with a complete summary feed. Share selection, equality and disposal. Verify gap recovery with equal values, stale generations, bounded history and zero callbacks after disposal. Never drop deltas to coalesce paint. Switch language without reconnect or duplicate observers. Reformat the last sample.

## M3 · Cancel superseded queries

Exercise a time range and paginated details. Cancel obsolete requests and reject late completions, even after returning to an earlier selection. Preserve a pinned view while live summaries advance. Keep cache policy and pagination semantics in the caller. A language switch must preserve query identity and pinned selection.

## M4 · Benchmark the OpenLepus dashboard

Use OpenLepus as the primary fixture. Compare real-time metrics and status, p50/p95, retained heap and mount disposal. Use synthetic history inspired by Insight. No dedicated Insight integration or product changes. Test RTL keyboard interaction, mixed labels and chronological plots.

## M5 · Validate command and receipt tracking

Use configuration trials and firmware progress to test missing, duplicate and late receipts, progress before acknowledgement and reconnect without resubmission. Keep authorization, confirmation and rollback in the product. Extract only demonstrated shared lifetimes. Changing locale never resends a command. Localize evidence using typed arguments.

## M6 · Optimize generated assets together

Collect static usage and declared dynamic references. Preserve class identity, cascade, accessibility links and runtime lookups. Compare optimized and unoptimized pages with browser tests. Record compressed HTML, CSS and Wasm together. Set no CSS byte target. Preserve lang, dir, bdi and accessibility references after optimization.

Every milestone includes offline localization, direction checks and regressions for changed behavior.
