# Clipi performance audit

Base f0e9846 with existing local changes, Flutter 3.50.4, Dart 3.14.4, macOS arm64. Scope covers the Android app in lib, including the separate share entry point. Excludes generated sources, starter templates and other platform shells from performance claims.

## Findings in priority order

1. SearchPage.build created every LinkTile, callback and spacer on each result update. The regression test counted all 10,000 distinct lookups before scrolling. ListView.builder now reads 9 in the same initial test viewport. The header, stable link keys and gaps remain. This only changes widget creation. The query still materializes all matching records.
2. Home and Collections watched a sorted list solely for its length. LinkRepository.watchLinkCount now streams one SQL aggregate over live records. Duplicate totals are suppressed. Save, soft delete and undo are covered. No schema changes.
3. Remaining hypotheses include image decoding at full resolution in LinkPicture, intrinsic row layout in Home, full result mapping on metadata writes and startup preview backlog. Profile these with large pictures and pending previews before changing caching, layout, pagination or concurrency. No evidence yet of a leak or GPU fault.

## Host measurements

Run flutter test --no-pub --dart-define=BENCHMARK=true -r expanded test/link_count_test.dart test/search_list_test.dart --concurrency=1. Apply the same tests to the base for comparison. The search guard intentionally fails on the old implementation. In-memory Drift, synthetic links with descriptions, no network, one warm-up and seven fresh subscriptions per dataset. Times cover subscription to first count, excluding import. These are repeated observations within one process.

| Links | Before µs | After µs | Median before → after |
| --- | --- | --- | --- |
| 2,000 | 10818,8601,7549,7292,7176,7168,7335 | 652,478,366,405,353,338,391 | 7335 → 391 |
| 10,000 | 40167,36118,35773,38451,41422,42996,38574 | 681,634,621,548,619,539,585 | 38451 → 619 |

Static analysis clean before and after. Tests 65 → 69 passed. Android release APK built using the existing debug signing configuration. Revert the watchLinkCount method and linkCount provider together, or revert the SearchPage list independently. Remove only their corresponding new tests when reverting.

## A142 physical device, Android 17, Impeller Vulkan, profile mode

Separate test package. Identical 10,000 synthetic records in memory, no keyboard, no remote images. Both SearchPage versions in one APK. One warm-up each, then five alternating paired runs per version. Open a fresh page, allow 550 ms for results, scroll 2,400 logical pixels in 600 ms and reverse in 600 ms. Flutter reported 120 Hz, so 8.33 ms is the nominal stage budget. FrameTiming callback batches separate the opening and scrolling windows. This does not measure presentation timestamps, database latency or total time to usable results.

| Metric | Original | Updated |
| --- | --- | --- |
| Median of peak opening UI times, ms (range) | 21.246 (16.779–21.469) | 10.991 (10.531–11.342) |
| Scroll frames | 725 | 729 |
| Scroll UI p50 / p95 / p99 ms | 0.963 / 2.231 / 2.427 | 1.004 / 2.268 / 2.563 |
| Scroll raster p50 / p95 / p99 ms | 4.584 / 5.945 / 9.159 | 4.711 / 5.880 / 8.360 |
| UI / raster over budget | 2 / 11 | 1 / 8 |

Opening work declined in every pair but remains above budget. Steady scrolling results are mixed and too close for a speed claim. Raw search-profile.txt contains trial number, original flag, Hz and opening UI samples in microseconds, then UI,raster pairs for scrolling. Trials 0 and 1 are warm-ups.

Not measured: presented FPS, memory retention, CPU attribution, startup, share overlay, adverse networks, low-end hardware, long sessions and full release user journeys. Next experiment: correlate the remaining opening spike with widget layout and painting in DevTools, then repeat with the real database and image-heavy synthetic fixtures.

The isolated release harness also completed all 12 cycles. Release timing callbacks did not consistently arrive inside the opening window, so release samples are excluded. The temporary package was uninstalled. The main app package was never replaced.
