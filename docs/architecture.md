# Architecture proposal

Use one repository, one MoonBit module named `openlepus/ui` and one version. Create packages only when a working example needs them. Package boundaries isolate code paths. Module dependencies are still resolved together.

## Ownership

| Package | Owns | Constraint |
| --- | --- | --- |
| css | Typed declarations, selectors, variables, cascade and safe style optimization | No design, browser or product imports |
| design | Brand tokens, themes, densities and style primitives | Depends on css only within the toolkit |
| html | Elements, escaping, accessibility references and static output | No browser calls |
| build | Page assembly, style usage, reference mapping and binding metadata | Runs on the build host |
| browser | DOM, event disposal, stream and request lifetimes | No business codecs |
| reactive | Selection, change detection, query cancellation and optional receipt tracking | Reuse existing signals and transport adapters |
| components | Accessible shared controls, panels and metrics | Accept typed inputs and callbacks |
| charts | Shared time series primitives once both consumers need them | Allow dedicated incremental renderers |

Products own page composition, protocol codecs, validity rules, permissions, drafts, topology layout and operation state machines. The toolkit never imports a product model. Keep shared visual styles in design and components, and product-specific styles with their pages.

## Build and runtime

The page builder supplies static style uses and dynamic roots. CSS owns class allocation and safe factoring. HTML and generated application references consume the same mapping. Keep externally visible IDs and all dynamic references stable. Preserve selector identity and declaration order when equivalence is uncertain. No runtime stylesheet injection.

Generate only statically known bindings. Register dynamic closures once at mount and dispose listeners, requests and observers together. Retain the existing renderers for charts and topology until measurements justify a change. A component should be usable without adopting a virtual DOM, router or general form framework.

## Data flow

- **Observe** selects from a validated product projection. The router adapter applies ordered deltas and checks revisions. Insight merges required samples before coalescing paints. A gap invalidates the selection baseline. Transport recovery alone cannot restore write permission.
- **Query** reads a range or detail by key. Cancel superseded work and check generation on completion. Keep pinned history separate from live state.
- **Command** submits an explicit user action once. An HTTP receipt acknowledges submission. Never replay on reconnect.
- **Follow** correlates evidence with a receipt and resource. Device-wide activity alone cannot establish success. The product interprets confirmation and rollback.

Use existing feed and request implementations as references. Do not impose a shared wire format. Review evidence from both products before expanding the public API.

## Static pages

Use `html.Node[I]` with the application's identifier type. Resolve identifiers
only at serialization. For a set of localized documents, share one
`html.Styles` value, lower each tree, place `styles.includes()` at the intended
cascade position, then call `styles.compile`. Pair structurally matching
locales with `to_html`. Reserve generated class names beginning with `u`
followed by digits. Use `html.document` for standalone pages with string IDs,
trusted CSS and trusted module code. It rejects HTML raw-text terminators.
Device values never supply URLs, scripts or styles.

The design package supplies the shared light and dark palette, spacing,
touch targets, borders, typography and reusable styles. Products select the
tokens and compose their own surfaces. No product model is required.
