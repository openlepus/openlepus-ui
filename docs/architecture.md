# Architecture

The development branch targets 0.1.0. The published 0.0.2 package predates the native compiler and node handles. See the [browser migration guide](../browser/README.md) before changing an application. The two products remain independently versioned consumers.

## Package boundaries

One MoonBit module shares version resolution. Only imports reachable from a target enter its output.

| Package | Responsibilities |
| --- | --- |
| css | Typed declarations, composition, cascade and local optimization |
| html | Nodes, identifier resolution, escaping, inline style lowering and serialization |
| design | Palette, spacing, typography, density and reusable rules |
| i18n | Locale negotiation, direction and typed presentation |
| components | Field selection, draft rows and static panel helpers |
| compiler | Native and LLVM build functions, class references, palettes, linked Wasm imports and asset delivery |
| browser | Wasm-GC handles for DOM, requests, storage, files, events and disposal |
| reactive | Watchers, query ownership and receipt correlation using signals |

The components package still includes string-returning static panel helpers. They bypass the page AST and cannot participate in whole-tree optimization. Use typed nodes for new pages. There is no charts package or general virtual DOM. Product code owns protocol validation, retries, authorization, operation state, page layout and chart semantics.

## Static delivery

The [compiler](../compiler/assets.mbt) turns page declarations and linked Wasm into static assets. See the [bundle example](../examples/bundle/main.mbt) for standalone and shared adapters. For fixed routes the embedding server owns the HTTP cache policy. The [Chrome suite](../tests/browser/bundle.cjs) exercises deployment changes and browser lifetimes.

## Reactive contracts

Applications own event ordering, journal limits and recovery. The [ticket proofs](../reactive/ticket.mbt) cover pure state transitions. See the [query tests](../reactive/observe_test.mbt) and [receipt tests](../reactive/follow_test.mbt) for callback behavior and integration with mutable state.

See [field composition](fields.md), [browser lifetimes](../browser/README.md) and [live measurements](live.md).
