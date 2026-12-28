# Browser boundary

Experimental JS and Wasm-GC package adapted under Apache-2.0 from the [OpenLepus browser API](https://github.com/openlepus/openlepus/tree/531b06b6/libs/browser_api) and [matching host](https://github.com/openlepus/openlepus/blob/531b06b6/apps/dashboard/public/transfer.js). Changes include separating the generic operations, using the UI package path and dropping device-only bindings.

## MoonBit-only entries

Use the native package `"openlepus/ui/compiler" @build` and the browser
package `"openlepus/ui/browser"`. They share a module version. Import `mizchi/luna/x/css` for inline styles. Use
`use-js-builtin-string: true` and `imported-string-constants: "_"` in the
Wasm-GC executable link options. Build the executable in release mode.
A native build function can then call

```moonbit
@build.emit(
  "dist",
  wasm=@fs.read_binary(entry),
  head=[Element(Title, [], [Text("Overview")])],
  body=[Element(Span, [Id("state"), Inline(@css.create([@css.rule(@css.Property::Display, "block")]))], [])],
)
```

In the Wasm entry, use `@browser.by_id("state").set_text(message)`.
Check `.exists()` before using optional lookup results. A template needs
one root element. Clone before insertion. Retain event resources in a
scope and clear it when replacing a view. An optional child supplied in
`children=[("details", bytes)]` starts on `@browser.load("details", 5000, done)`.
The child shares browser adapters and has its own Wasm instance. Dispose
its listeners in the child. Releasing the load resource cancels pending
startup only.

The native build reads adapters from `.mooncakes/openlepus/ui/browser/internal`.
Set `root` to the module directory in a local workspace. It optimizes each
Wasm binary, keeps the smaller result and selects adapters from the final
import pairs across the entry group. The compiler retains shared helpers
and startup code. Unresolved imports fail the build. Authoring code never
supplies JS. There is no runtime stylesheet compiler.

By default CSS and JS are external. Set `inline_limit=4096` only for a
single-use page whose content policy permits inline modules and styles.
The compiler embeds the pair only if their combined final UTF-8 byte count
fits the limit. Wasm stays external. Unsafe end tags fail the build.

Stage in a clean output directory. Serve Wasm as `application/wasm` and JS
as a module. The generated `_headers` file sets Cache-Control no-store for
`/` and `/index.html` and private, immutable caching for
content-named JS, CSS and Wasm. The rules assume a root deployment.
For a nested base path, prefix the routes. Embedded servers and hosts
that ignore `_headers` must set the response headers themselves. Apply
no-store to every alias that serves the entry document. Publish the index last and retain old assets for
open tabs. Cache keys do not verify integrity. For images, call
`@build.resource("dist", bytes, extension="webp")` and pass the returned
name to `Src`. Templates, selectors, attributes and URLs are trusted
application declarations. Use text nodes for untrusted data.

`Request::send` bounds UTF-8 responses in bytes. Check transport success
and HTTP status separately. A zero timeout disables the timer.
`Request::stream` accepts headers before delivering decoded chunks.
Chunks may split records. Bound the application parser and handle retries
there. `Request::upload` reports sent and total bytes and cumulative XHR
response text, with a final flag. Use it for small server receipts.
Releasing any request suppresses subsequent callbacks. Use the existing
EventSource API for simple GET subscriptions.

## Migration from 0.0.2

The JS entry points for manual assembly have been removed. Migrate a
consumer and its build together. Replace direct imports with the MoonBit
browser package and the native compiler. Keep selectors, translations,
command policy and page-specific row layout in MoonBit. To avoid retaining
detached rows, delegate events to a stable ancestor or clear a row scope
before removal. The files under internal are private compiler inputs.

Resolve an element once with `@browser.by_id(id)` or `@browser.select(selector)`.
Use `node.value()`, `node.checked()`, `node.file()` and
`node.toggle_attr("disabled", true)` on that handle. Replace the old
ID-based form helper with `node.closest("form").listen("submit", ...)`
for a nested control. If the form is external, select it directly.
Call `event.prevent()` where the application owns submission.
