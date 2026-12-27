# Browser boundary

Experimental Wasm-GC package adapted under Apache-2.0 from the [OpenLepus browser API](https://github.com/openlepus/openlepus/tree/531b06b6/libs/browser_api) and [matching host](https://github.com/openlepus/openlepus/blob/531b06b6/apps/dashboard/public/transfer.js). Changes include separating the generic operations, using the UI package path and dropping device-only bindings.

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
