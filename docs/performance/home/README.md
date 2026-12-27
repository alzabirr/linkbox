# Home grid and memory follow-up

A142, Android 17, Flutter 3.50.4 profile mode, Impeller Vulkan, 120 Hz reported. The separate test package used a synthetic Drift database of 2,000 saved links and 32 local PNGs at 1920 × 1080. Clipboard reads and search autofocus were disabled in the harness. The standard app retains both. The Android cache directory was emptied during an APK replacement. Runs with absent files were discarded. The paired startup runs used the same binary, alternating decode paths after checking fixtures.

## Image decode and Home grid

One warm-up then five down-and-back scrolls, each 3,200 logical pixels per direction in 850 ms. Open Search and return between trials. Flutter FrameTiming samples in before.txt and after.txt are UI,raster microseconds, grouped by trial. Use trials 1–5. These are separate runs of the image change, before the later Search reuse fix. RSS includes native memory, rendering and runtime allocations.

| Metric | Full resolution | Cover-sized |
| --- | ---: | ---: |
| Median decoded cache MiB | 94.92 | 7.07 |
| Median process RSS MiB | 587.97 | 376.30 |
| Frames | 1,037 | 1,026 |
| UI p50 / p95 / p99 ms | 0.937 / 4.042 / 5.035 | 0.993 / 4.582 / 5.229 |
| Raster p50 / p95 / p99 ms | 4.736 / 6.369 / 8.156 | 4.945 / 6.068 / 8.051 |
| UI / raster over 8.33 ms | 2 / 9 | 6 / 8 |

Keep the image change for memory. UI p95 increased 0.54 ms. No steady-scroll or displayed FPS improvement established. Intrinsic sizing appeared in 115 of 3,972 CPU samples during mixed interaction. Counts overlap down the call stack. Kept intrinsic layout to preserve equal-height rows with large fonts and mixed states. Only local images were resized. Cached network previews retain their existing decode and fade behavior.

## Startup

Five alternating cold process starts per path with persistent data, without clearing filesystem caches. See cold-pairs.txt. Android launch median 819 → 771 ms. From entry into Dart, median first raster callback 174 → 160 ms and first nonempty Home post-frame callback 257 → 256 ms. The latter excludes completion of asynchronous images. Variation overlaps. No reliable startup speedup established.

Pending preview recovery now requests only ID and URL. Host test with 1,998 pending links and a recording queue, one warm-up then seven repeats. Before in µs [8864,7081,6449,6503,6631,6296,6375], after [6843,5723,5656,5321,5243,4790,4553]. Median 6503 → 5321 µs. This isolates scheduling, excluding downloads. Run flutter test --no-pub --dart-define=BENCHMARK=true -r expanded test/pending_preview_test.dart.

## Stress and retention

The image patch ran 60 full Home scroll / Search / return cycles over roughly 3 minutes. long.txt contains the tail retained by Android logcat, including cycle 59 and completion. Each final settled row records cache bytes, live images, RSS bytes and peak UI microseconds for the navigation window. Eight live images remained after returning. No sustained increase was evident in the retained RSS series. This does not rule out slower leaks.

heap.txt records nine post-GC VM allocation samples at 16-second intervals. Search state returned to zero, but an open empty Search retained 4,000 LinkItem objects for 2,000 links. The final patch reuses Home's live stream only when the trimmed query is empty and the collection filter matches. verify.txt samples across 16 post-GC checks, including five with Search open. All had 2,000 LinkItem objects. The scoped collection test prevents showing unfiltered Home data before initial selection. final-frames.txt overlaps forced GC and is excluded from the performance comparison.

## Verification and limits

The final test package ran in release mode with five hot resumes (73, 72, 93, 68, 74 ms, Android Activity Manager). The resume window included a 61.8 ms peak UI sample. It mixes lifecycle events and navigation and needs a separate trace before attributing the spike. No frame delivery guarantee. No low-end or second phone, extended multi-hour soak, production data, real network benchmark or store signing. Flutter analyze clean, flutter test --no-pub passed 72 tests, flutter build apk --release --no-pub succeeded. To revert independently, restore LinkPicture, resumePending or the Search source-selection branch and corresponding tests. Keep earlier count and lazy-list changes.

Five release warm launches with the activity recreated in the live process took 247, 250, 191, 199 and 254 ms (median 247 ms). See warm-start.txt. The separate test package was removed and the original app remained installed.
