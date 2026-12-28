# Live dashboard experiment

The live benchmark uses a test-only adapter in `tests/fixtures/live`. New consumers should follow the [compiled entry guide](../browser/README.md). The measurements below describe specific runs and do not characterize the new compiler.

Run `tools/test-browser.sh live` after installing the development dependencies. Use CHROME for a local Chromium binary. The optional PROJECTION input is a local JSON-lines dashboard fixture. Never commit captured private data. Product transport and decoding stay with the caller.

The release MoonBit JS sample receives ordered changes, invalidates stale values, and updates two density variants. The JavaScript adapter owns AbortController. Query tickets protect the active view even if cancellation is ignored. A pinned reading survives a gap and language changes. Returning to live shows the latest reading. Tests cover focus, selection, scroll, offline localization, stale callbacks and recovery.

## Measurement

Run `tools/test-browser.sh live` with Chrome. The probe warms up each path,
then reports batches of decoded samples, text writes and heap observations
after repeated mounts. Supply a local projection through `PROJECTION` for
a separate replay. Compare runs on the same device and browser.

The live probe compares writes, elapsed time and retained heap in one browser.
Run it locally to measure the current executable. It excludes network delay,
forced painting and process memory.

Only the synthetic history selection is in scope. No Insight integration. The adapters are experiments, not a release contract.

## Evidence and build output

Follow matches a validated receipt against the resource and its bounded journal. A missing receipt cannot claim a later success. Applications retain authorization, trial rules and rollback. The firmware test formats the same evidence in three languages with a single send.

Build each page with one Usage table. Register dynamic roots before rendering. Only export roles that the page requests. The browser adapter discovers data-bind targets independently of the generated names. IDs and label links remain stable. The optimizer is restricted to this explicit catalog and the CSS compiler's existing safe rewrites.
