# Architecture

The native compiler and node handles target 0.1.0 and later.

## Package boundaries

One MoonBit module shares version resolution. Only imports reachable from a target enter its output.

| Package | Responsibilities |
| --- | --- |
| css | Typed declarations, composition, cascade and local optimization |
| html | Nodes, identifier resolution, escaping, inline style lowering and serialization |
| design | Palette, spacing, typography, density and reusable rules |
| i18n | Locale negotiation, direction and typed presentation |
| components | Opaque views, static controls, field selection and draft rows |
| compiler | Native and LLVM build functions, class references, palettes, linked Wasm imports and asset delivery |
| browser | Wasm-GC handles for DOM, requests, storage, files, events and disposal |
| reactive | Watchers, query ownership and receipt correlation using signals |

## Component and syntax boundaries

Page functions compose [`View[I]`](../components/controls.mbt) values. The identifier type `I` belongs to the caller. For example, with `components` imported as `@view`, a confirmation can use localized strings and the same identifiers as its event handlers.

```mbt
fn review(prompt : String, accept : String, cancel : String) -> @view.View[String] {
  @view.confirmation(
    "review",
    Message(prompt),
    confirm=("apply", accept),
    cancel=("cancel", cancel),
  )
}
```

A view wraps one static node. Component functions build the tree once during page generation. Use `from_node` for a custom element and `to_node` at the document boundary. The application owns request state, authorization, focus policy and live subscriptions. Static field construction never needs a device sample.

| Layer | Representation | Responsibility |
| --- | --- | --- |
| Component | `View[I]` | Combine layout and controls without exposing their child structure |
| [HTML syntax](../html/node.mbt) | `Node[I]`, `Tag`, `VoidTag`, `Attribute[I]` | Represent text, sheets and ordinary or void elements with typed identifiers |
| [Style block](../css/style.mbt) | `Style` containing ordered `StyleItem` values | Preserve declarations and nested selectors or queries in source order |
| [Stylesheet](../css/sheet.mbt) | `Stylesheet` containing ordered `SheetRule` values | Place selector groups, media rules and included styles |
| Build | `StyleRegistry` | Resolve style identities across pages, lower inline styles and emit shared CSS |

The older string-returning panel helpers bypass this path. Use views for new controls. There is no runtime reconciliation tree.

## Static delivery

The [compiler](../compiler/assets.mbt) turns page declarations and linked Wasm into static assets. See the [bundle example](../examples/bundle/main.mbt) for standalone and shared adapters. For fixed routes the embedding server owns the HTTP cache policy. The [Chrome suite](../tests/browser/bundle.cjs) exercises deployment changes and browser lifetimes.

## Reactive contracts

Applications own event ordering, journal limits and recovery. The [ticket proofs](../reactive/ticket.mbt) cover pure state transitions. See the [query tests](../reactive/observe_test.mbt) and [receipt tests](../reactive/follow_test.mbt) for callback behavior and integration with mutable state.

See [field composition](fields.md), [browser lifetimes](../browser/README.md) and [live measurements](live.md).
