# Browser boundary

Experimental Wasm-GC package adapted under Apache-2.0 from the [OpenLepus browser API](https://github.com/openlepus/openlepus/tree/531b06b6/libs/browser_api) and [matching host](https://github.com/openlepus/openlepus/blob/531b06b6/apps/dashboard/public/transfer.js). Changes include separating the generic operations, using the UI package path and dropping device-only bindings.

## MoonBit-only entries

Use the native package `"openlepus/ui/compiler" @build` and the Wasm-GC
package `"openlepus/ui/browser"`. They share a module version. Use
`use-js-builtin-string: true` and `imported-string-constants: "_"` in the
Wasm-GC executable link options. Build the executable in release mode.
A native build function can then call

```moonbit
@build.emit(
  "dist",
  wasm=@fs.read_binary(entry),
  head=[Element(Title, [], [Text("Overview")])],
  body=[Element(Span, [Id("state"), Inline([Display(Block)])], [])],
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

The native build reads adapters from `.mooncakes/openlepus/ui/browser`.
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
as a module. Use revalidation for index.html and immutable caching for
content-named assets. Publish the index last and retain old assets for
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

## Legacy 0.0.2 integration

Pass `host` and `"moonbit:ffi": closureImports` to Wasm instantiation. Keep the JS host paired with the same revision of the MoonBit package. Scope owns DOM callbacks, timers and EventSource handles. Clear it on replacement or disposal. A released resource drops callbacks before cancellation.

EventSource supports simple GET streams. Topic selection, POST streaming, revision handling, upload confirmations, operation headers, connectivity policy and recovery loading stay in the product. Do not replace the Rescue asset or its size checks.

For live views, assemble `dom.js` and optionally `bindings.js` with an entry module. Pass
`{listen}` to `createDOM`. Pass its result and `{host, languageButton, direction, onLanguage}` to `createBindings` only for pages using the typed renderer’s locale, table or pointer conventions.
The optional direction and language callbacks select writing direction and
persist the preference. Use one instance per document. Dispose it at teardown.

`appendTemplate` accepts slots with a selector, optional position, ID and
optional event and action. The caller chooses the controls and translates
their values. Trimming releases removed rows before detaching nodes.
`bindPointer` reports normalized positions and separate leave events.
The product selects keyboard commands, range controls and empty states.

For small standalone pages, `view.js` exports a set of DOM operations on
prebuilt nodes. The caller supplies selectors, template IDs and event types.
Use one handler per event on a fixed page. Use the full host for disposable
subscriptions. Keep browser modules and test programs in JavaScript files.
