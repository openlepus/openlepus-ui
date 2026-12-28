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
using @view {confirmation}

fn review(prompt : String, accept : String, cancel : String) -> @view.View[String] {
  confirmation({
    id: "review",
    prompt: Message(prompt),
    confirm: { id: "apply", label: accept },
    cancel: { id: "cancel", label: cancel },
  })
}
```

Create one context with `let controls = scope.mount(identify~, text~)`. The context shares the scope's lifetime and supplies localization and node lookup for multiple components. Use `controls.labels.refresh()` after the locale changes.

Declare a button with `@components.action(label, on_click=event, key=code)`. Render it with `.view(text)` and bind it with `controls.action(action, dispatch, disabled=...)`. Use unique stable message keys. The payload stays in MoonBit.

A readings group keeps one root ID. `controls.readings(group, source=..., present=...)` observes independent data and visibility sources. The editor uses a single list ID and an adjacent row template. `controls.editor(editor, label=...)` returns local references indexed by row position and unique column key. Reacquire inputs after removing a row. Clear the scope before replacing a page.

For localized actions, share a `ButtonProps[I, M]` or `ConfirmationProps[I, M]` value between the page and its event handlers. Call `.view(text)` to resolve message keys at page generation and use the same value’s `.id`, `.confirm.id` or `.cancel.id` when binding. Each independent instance needs distinct keys.

`View[I]` is an alias for a static HTML node. Use component functions and array spread to compose siblings without wrapper elements. Custom elements can take the same children directly. The application owns request state, authorization, focus policy and live subscriptions. Static field construction never needs a device sample.

For consumers of the previous component API, remove `from_node` and `to_node` calls and use `field.view()` in place of `field.node()`. Apply typography with `field.view(style=@design.metric)`. Keep `ltr=true` for identifiers whose reading direction is fixed. Feedback uses one status span and takes its layout from CSS. Pass `style` and `ltr` to editor rows instead of raw attribute arrays. Share a `FilePicker[I]` between rendering and event handlers, then pass localized strings to its `view` method. For other markup, build a custom node with the field's ID. The old `Item`, `panel` and `page` demo API has moved out of the library. See the [showcase](../examples/showcase/main.mbt) for document assembly. A browser mount can use `scope.observe(fields, read, write)` to dispose the subscription with its event handlers.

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

## JavaScript entry and field hydration

The browser package has two targets. Build a MoonBit JS executable with ESM
linking and pass its path to `@build.javascript(entry, scratch=absolute_path)`
with esbuild on PATH. Use one dedicated temporary JS file per build.
The bundle includes the browser host. Lazy Wasm children still use the page
manifest. Keep the existing Wasm adapter for standalone Wasm entries.

`Field.view` renders a Luna dynamic text node inside its own container.
Use a locale-independent placeholder. Attach the same field list once with
`labels.fields(fields, identify)` before observing values. Both literal and
localized writes use that mount until its scope clears. JS hydrates each
field independently. Wasm uses the existing text writer. Handwritten
exhaustive matches on HTML nodes must handle `LiveText`.

The editor length and focus decisions and picker transitions live in
[components/behavior](../components/behavior). The browser owns file handles,
native drag events and release. The application decides when to submit.
