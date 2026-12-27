# Browser boundary

Experimental Wasm-GC package adapted under Apache-2.0 from the [OpenLepus browser API](https://github.com/openlepus/openlepus/tree/531b06b6/libs/browser_api) and [matching host](https://github.com/openlepus/openlepus/blob/531b06b6/apps/dashboard/public/transfer.js). Changes include separating the generic operations, using the UI package path and dropping device-only bindings.

Pass `host` and `"moonbit:ffi": closureImports` to Wasm instantiation. Keep the JS host paired with the same revision of the MoonBit package. Scope owns DOM callbacks, timers and EventSource handles. Clear it on replacement or disposal. A released resource drops callbacks before cancellation.

EventSource supports simple GET streams. Topic selection, POST streaming, revision handling, upload confirmations, operation headers, connectivity policy and recovery loading stay in the product. Do not replace the Rescue asset or its size checks.

For live views, assemble `dom.js` with a product entry module and pass
`{host, listen, languageButton, direction, onLanguage}` to `createDOM`.
The optional direction and language callbacks select writing direction and
persist the preference. Use one instance per document. Dispose it at teardown.
A repeated pair template has two inputs and one removal button. Trimming
releases removed rows before detaching their nodes. Attribute names and
template IDs come from the application. Device values only populate text
and form state.

For small standalone pages, `openlepus/ui/scripts` exports `compact`,
an inline module fragment defining `view`. It updates prebuilt rows and
assigns one handler per event on a fixed page. Use the full host for
disposable subscriptions.
