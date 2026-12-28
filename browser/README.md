# Browser boundary

Experimental MoonBit JS package adapted under Apache-2.0 from the [OpenLepus browser API](https://github.com/openlepus/openlepus/tree/531b06b6/libs/browser_api) and [matching host](https://github.com/openlepus/openlepus/blob/531b06b6/apps/dashboard/public/transfer.js). Changes include separating the generic operations, using the UI package path and dropping device-only bindings.

## Migration to 0.3.0

Native is the build and proof default. Build a JS executable with `--target js` and ESM linking and put esbuild on PATH. Install
the pinned development tools with `npm ci --ignore-scripts` in this repo.
The native compiler reads the package from `.mooncakes/openlepus/ui`.
Set `root` to the UI checkout when using a workspace.

Pass the compiled entry path to `@build.emit(directory, entry~, head~, body~)`.
For a server with fixed routes use `@build.javascript(entry)`. Remove
separate adapter and runtime routes. Serve JavaScript as text/javascript.
The [example](../examples/bundle/main.mbt) shows both inline and external assets.

Declare optional modules with `children=[("extra", path)]`. A child starts
when `@browser.load("extra", timeout, done)` completes. Release cancels
pending work. The child owns its listeners after startup. Lazy loading
requires same-origin fetch and permission to import blob modules.
Pages that only use the main entry need neither a blob URL nor the loader.

By default CSS and JS are external. Set `inline_limit=4096` only for a
single-use page whose content policy permits inline modules and styles.
The compiler embeds the pair only if their combined final UTF-8 byte count
fits the limit. Lazy entries stay external. Unsafe end tags fail the build.

Stage in a clean output directory. Serve JS
as a module. The generated `_headers` file sets Cache-Control no-store for
`/` and `/index.html` and private, immutable caching for
content-named JS and CSS. The rules assume a root deployment.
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
