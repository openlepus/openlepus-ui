# Architecture

The development branch targets 0.1.0. The published 0.0.2 package predates the native compiler and node handles. See the [browser migration guide](../browser/README.md) before changing an application. The two products remain independently versioned consumers.

## Package boundaries

One MoonBit module shares version resolution. Only imports reachable from a target enter its output.

| Package | Responsibilities | Direct toolkit dependencies |
| --- | --- | --- |
| css | Typed declarations, composition, cascade and local optimization | None |
| html | Nodes, identifier resolution, escaping, inline style lowering and serialization | css |
| design | Palette, spacing, typography, density and reusable rules | css, html |
| i18n | Locale negotiation, direction and typed presentation | None |
| components | Field selection, draft rows and static panel helpers | html, i18n |
| compiler | Native and LLVM build functions, class references, palettes, linked Wasm imports and asset delivery | html, css |
| browser | Wasm-GC handles for DOM, requests, storage, files, events and disposal | None |
| reactive | Watchers, query ownership and receipt correlation using signals | None |

The components package still includes string-returning static panel helpers. They bypass the page AST and cannot participate in whole-tree optimization. Use typed nodes for new pages. There is no charts package or general virtual DOM. Product code owns protocol validation, retries, authorization, operation state, page layout and chart semantics.

## Static delivery

1. Declare HTML nodes and CSS rules in MoonBit. The native compiler lowers inline styles and serializes static documents. The lower-level HTML API can share a style registry across localized trees and emit alternate text with matching structure.
2. Build Wasm-GC with JS string builtins and imported constants. The compiler selects the smaller of optimized and original bytes and resolves final module and field imports for an entry and its lazy children. Shared bootstrap helpers remain. No source annotations or component closure generation are involved.
3. Serve the generated HTML with no-store on every entry URL. The default output uses separate content-named assets. Small single-use pages may opt into combined inline JS and CSS. The generated _headers file requires a supporting host. Embedded servers must apply their own HTTP policy.
4. The client attaches listeners, updates affected fields and clones templates. It owns cancellation scopes. A page refresh starts from a fresh projection and never automatically resends a command.

For fixed HTTP routes, serve `@build.runtime()` once and pass its local URL as `shared` to `@build.adapter` with the final main and child Wasm bytes. Omit `shared` for a self-contained module. Supply `ui-wasm-main` and `ui-wasm-<name>` meta elements with the corresponding URLs. The caller owns cache headers for these routes. Use `@build.optimize_wasm` before resolving imports.

The source archive contains consumer libraries and private adapter inputs. Repository examples, fixtures, tests, tools and npm dependencies stay outside the package. Shell orchestrates maintainer tasks. Webref and browser tests use Node. Deployed pages do not run Node or the compiler.

## Reactive contracts

Observe watches a caller-owned optional value. Query invalidates the previous generation before invoking its cancellation callback. A callback may synchronously start another query. The newest generation owns the cancellation handle. Follow issues a local ticket before invoking the supplied send function. A single matching acknowledgement may link it to a nonempty server identifier. Related rows must match the resource and identifier. Ordering, journal bounds and gap handling belong to the caller.

Run `moon prove reactive --deny-warn` with Z3 4.13.3 on PATH. The [production ticket transitions](../reactive/ticket.mbt) prove idle initialization, monotonic issuance within the nonnegative Int32 range, cancellation, completion and acceptance exactly once for the current pending generation. Issuance stops at the maximum instead of wrapping. The runtime guard checks the precondition. Proofs cover the pure decision functions. Tests cover mutation order, reentry, journal filtering, callback disposal, DOM behavior and browser networking. The solver does not verify external events or server truth.

See [field composition](fields.md), [browser lifetimes](../browser/README.md) and [live measurements](live.md).
