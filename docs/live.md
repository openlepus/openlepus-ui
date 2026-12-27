# Live dashboard experiment

Run `moon run tools/live.mbtx` after installing the development dependencies. Use CHROME for a local Chromium binary. The optional PROJECTION input is a local JSON-lines dashboard fixture. Never commit captured private data. Product transport and decoding stay with the caller.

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
