# Live dashboard experiment

The live benchmark uses a test-only adapter in `tests/fixtures/live`. New consumers should follow the [compiled entry guide](../browser/README.md). The measurements below describe specific runs and do not characterize the new compiler.

Run `tools/test-browser.sh live` after installing the development dependencies. Use CHROME for a local Chromium binary. The optional PROJECTION input is a local JSON-lines dashboard fixture. Never commit captured private data. Product transport and decoding stay with the caller.

The release Wasm-GC sample receives ordered changes, invalidates stale values, and updates two density variants. The JavaScript adapter owns AbortController. Query tickets protect the active view even if cancellation is ignored. A pinned reading survives a gap and language changes. Returning to live shows the latest reading. Tests cover focus, selection, scroll, offline localization, stale callbacks and recovery.

## Measurement

A local run replayed 41 synthetic OpenLepus dashboard frames including partial updates, stale controller evidence and snapshots. Missing throughput stays unavailable. A separate stress loop supplies changing rates with constant status to both render paths. Each pass warms up with 200 samples, then measures 100 batches of 100 decoded samples. Times are milliseconds per batch. Heap is forced-GC usedJSHeapSize in KiB before and after 500 mount cycles.

| Path | Text writes | p50 | p95 | Heap |
| --- | ---: | ---: | ---: | ---: |
| Refresh both values | 40000 | 0.4 | 1.0 | 1402–1405 |
| Select changes | 20000 | 0.3 | 1.8 | 1406–1408 |
| Select changes | 20000 | 0.2 | 0.3 | 1408–1408 |
| Refresh both values | 40000 | 0.4 | 0.4 | 1409–1408 |

The example used 19,650 bytes of Wasm and 2,330 bytes of English HTML with embedded CSS. It halves writes to the two panels. Timings vary. This isolated comparison excludes network, decoding, forced painting and process memory. The full OpenLepus dashboard already uses selective updates. Its earlier 400-frame chart baseline of 271.2 ms covers more work and cannot be compared directly. Retain its existing feed and chart renderer. There is no evidence here for replacing them or claiming a production speedup.

Only the synthetic history selection is in scope. No Insight integration. The adapters are experiments, not a release contract.

## Evidence and build output

Follow matches a validated receipt against the resource and its bounded journal. A missing receipt cannot claim a later success. Applications retain authorization, trial rules and rollback. The firmware test formats the same evidence in three languages with a single send.

Build each page with one Usage table. Register dynamic roots before rendering. Only export roles that the page requests. The browser adapter discovers data-bind targets independently of the generated names. IDs and label links remain stable. The optimizer is restricted to this explicit catalog and the CSS compiler's existing safe rewrites.

A local gzip comparison includes embedded styles, release Wasm and the live adapter. English changed from 11,284 to 11,258 bytes, Chinese from 11,350 to 11,315 and Arabic from 11,368 to 11,334. Treat sizes as observations only. Run the live probe to recalculate as the adapter evolves.

The subsequent browser integration adds real refresh listeners in a disposable Scope. Including the shared host, a local release build used 12,629 / 12,686 / 12,705 gzip bytes for optimized English / Chinese / Arabic, respectively, compared with 12,655 / 12,721 / 12,739 for readable output. The host was 1,116 bytes gzipped. The first batch of 500 cycles grew by 26 KiB and subsequent batches ended within 1 KiB of their starting heap. This short run does not establish long-term memory stability.
