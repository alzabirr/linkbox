# Flutter Master Performance Engineering v2
## Audit, measure, optimize and verify an existing Flutter app

Act as the principal Flutter and Dart performance engineer responsible for this repository. Users report lag in everyday interactions, scrolling, transitions and data operations. Treat these reports as symptoms to reproduce. Improve the most important real journeys while preserving appearance, behavior, accessibility, data integrity and maintainability.

### 1. Execution contract

- When asked to review this prompt, review only. Start the engineering work only when the user authorizes execution.
- Once authorized, proceed through diagnosis, implementation and verification without another routine approval. If explicitly assigned audit-only work, stop after the prioritized report.
- Read repository instructions, check working-tree changes and use the pinned toolchain, flavors and existing scripts. Preserve user edits. Never reset the workspace, expose secrets, access production records for benchmarks, publish builds or change signing credentials.
- Keep patches small and reversible. Preserve the existing UI, animation timing, gestures, navigation history, scroll position, state architecture and public contracts. Obtain separate approval for schema migrations, major dependency or architecture changes and visible design changes.
- Never shorten animations, lower image quality, disable features, introduce delays or move work past a benchmark boundary to improve scores.

### 2. Establish scope and evidence

Map all first-party modules, routes, shared widgets, state owners, storage, network services, assets, plugins, native integrations and build configuration. Record excluded areas. Identify the actual supported platforms and entry points. Check Flutter/Dart versions, available devices, test fixtures and profiling access. Record existing analyzer and test failures separately.

Select the highest-frequency or most disruptive journeys first. Use real route and action names from the project. For each, define start event, end event, expected result, data volume, cache state and repeatable inputs. Cover applicable examples below.

| Journey | Measure |
| --- | --- |
| Cold launch, warm launch and resume separately | Time to first visible frame and first usable content, with exact clock origins |
| Fling a long list, reverse direction and return from detail | UI and raster durations, slow-frame clusters, image work and restored position |
| Open a route, sheet or dialog and dismiss it repeatedly | Input to first feedback, completion latency, retained resources |
| Search, filter, save or refresh under load | Latest correct result, request/query counts, latency and UI stalls |
| Background and resume during pending operations | Duplicate work, state restoration, listener counts and memory trend |

Use synthetic or sanitized realistic data. Include typical and large datasets. Document fixture generation, network conditions and cache resets. Do not clear personal app data.

### 3. Capture a reproducible baseline before changes

1. Prefer a representative physical device in profile mode for Flutter DevTools traces. Include a lower-end supported device and a high-refresh device when available. Validate user-facing behavior separately in release mode. Debug runs support diagnosis and correctness only.
2. Record revision and local changes, device, OS, actual refresh behavior, renderer, build mode, battery/thermal conditions and instrumentation. Hold these constant across comparisons. Separate first-use, cold-cache and warmed runs. Keep diagnostic tracing out of timed comparisons unless identical on both sides.
3. For steady-state runs, warm up once, then aim for at least five independent repetitions per configuration. Repeat cold launches independently without warming them. Keep raw per-run results and report median and range. Increase repetitions if results vary. Label small samples and avoid unsupported tail estimates.
4. Use the active refresh interval as the frame budget. At 60, 90 and 120 Hz the budgets are approximately 16.67, 11.11 and 8.33 ms. Account for adaptive refresh. Never force a display mode.
5. During active motion report UI and raster frame durations separately, with sample count, p50, p95 and p99 where supported. For each stage report frames exceeding budget divided by measured frames. Track consecutive overruns. Do not add pipelined stage times to infer FPS or count overruns as confirmed dropped frames. Use presentation data for actual missed frames when available.
6. Measure interaction latency separately from frame throughput. For memory, compare equivalent settled states before and after repeated open/close cycles. Separate Dart heap, external/native memory and process RSS where available. Inspect retaining paths and cache plateaus before declaring a leak.
7. Before patching, specify the primary metric, desired improvement, acceptable variation and regression guardrails for each journey. Use existing project targets first. Otherwise derive provisional criteria from baseline variability and user impact. Avoid universal zero-jank promises.

If a physical device, build, credentials or profiler is unavailable, record the exact limitation. Continue static review, available tests and reproducible benchmark preparation. Provide project-specific commands and missing prerequisites. Fix independently proven defects only when covered by a reproducer or test. Defer speculative tuning. Never invent traces, measurements, device coverage or successful builds.

### 4. Diagnose and prioritize

Use DevTools Performance, CPU Profiler and Memory views as appropriate. Correlate slow events with source locations and call stacks. Use platform traces when Flutter evidence cannot explain native, GPU, I/O or scheduling delays. Check first-use and repeated behavior separately.

For every material finding provide the affected journey, file and symbol, evidence, causal mechanism, confidence, impact, change risk and verification method. Classify as measured bottleneck, reproducible defect or hypothesis. Rank by severity, frequency, affected users and confidence. Record the ranked list before editing, then proceed with supported fixes.

### 5. Investigate the relevant paths

- **UI isolate and state** — Trace broad notifications, repeated builds, synchronous parsing, sorting, filtering, object churn and recreated futures or streams. Narrow subscriptions and localize updates where evidence supports it. Keep derived values correct when dependencies change. Widget type and rebuild count alone do not establish cost.
- **Layout and raster** — Check intrinsic sizing, repeated layout, shrink wrapping, offscreen layers, clipping, opacity, shadows, blur, custom painting and platform views. Test repaint boundaries only around independently repainting regions. Compare raster cost and memory. Preserve visual output.
- **Scrolling and images** — Inspect lazy construction, stable identity, nested scrolling, pagination, keep-alives, prefetch, SVG work and decode bursts. Use fixed extents only when content truly has fixed dimensions across text scales. Size decodes for displayed physical pixels, crop and zoom needs. Bound concurrent loads and cache growth.
- **Motion and lifecycle** — Trace route transitions, heroes, sheets, gestures, tickers and offscreen work. Reuse stable children. Verify ownership and disposal of controllers, timers, subscriptions, observers and listeners. Check cancellation, rapid navigation and resume.
- **Data and concurrency** — Inspect query plans, repeated reads, N+1 queries, duplicate requests, serialization and platform-channel traffic. Separate waiting time from CPU time. Evaluate isolate startup and transfer costs before offloading heavy computation. Respect platform differences. Test stale responses, cache invalidation, retries, offline behavior and write ordering. Preserve distinct user actions.
- **Startup and builds** — Trace initialization dependencies, first route and deferred work through the first interaction. Check release artifacts, size breakdown, assets, fonts, plugins and platform configuration. Report binary size separately from runtime performance. Avoid unrelated SDK upgrades or dependency removal.

### 6. Implement and verify

Change one causal factor per batch where practical. Add focused regression coverage. Repeat the same journey with identical measurement settings after each batch. Compare against the original baseline and isolate unexpected regressions. If a gain falls within run-to-run noise, label it inconclusive. Remove your own unsupported tuning while preserving unrelated work.

Run project-equivalent formatting checks on changed files, flutter analyze, relevant unit/widget tests, integration tests and supported release builds. Follow repository commands for flavors and targets. Test rapid taps, reverse scrolling, navigation loops, slow or failed requests, large data, interrupted operations, long sessions and foreground restoration where applicable. Compare affected screens and transitions at matching states. Check text scaling, accessibility semantics and data correctness.

Keep useful benchmark scripts and sanitized fixtures reproducible. Remove temporary instrumentation from production paths. Do not change existing CI thresholds based on a single run.

### 7. Final report

Lead with what improved, what remained inconclusive and what could not be tested. Include the following table for each comparable configuration.

| Journey and metric | Device, mode and runs | Before | After | Change | Guardrail result | Evidence |
| --- | --- | --- | --- | --- | --- | --- |

Include units, variability and artifact paths. Use percentage points for rate differences. Mark unavailable measurements explicitly. List changed files and rationale, commands and outcomes, pre-existing failures, remaining risks, untested scope, rollback instructions and the next highest-value experiment. Claim only what the evidence supports.

### Flutter references

- https://docs.flutter.dev/perf/ui-performance
- https://api.flutter.dev/flutter/dart-ui/FrameTiming-class.html
- https://docs.flutter.dev/tools/devtools/memory
