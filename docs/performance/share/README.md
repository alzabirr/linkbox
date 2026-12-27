# Android share latency

A142, Android 17, isolated arm64 release package, default theme. Launch the exported ShareActivity directly with ACTION_SEND, text/plain and a different synthetic URL each time. Force-stop the test package between launches. Exclude run 0 per version. No user links or clipboard content were used.

| From ShareActivity.onCreate, ms | Before median (min–max) | After median (min–max) |
| --- | ---: | ---: |
| Start processing the share | 163 (81–192) | 77 (68–86) |
| Database insert returned | 250 (226–294) | 215 (186–251) |
| Saved model available | 254 (234–303) | 218 (190–258) |
| First nonzero-opacity card post-frame callback | 311 (284–404) | 264 (236–297) |

Seven cold process launches per version. Timestamps use the device wall clock in milliseconds. Subtract native from each marker in share-baseline.txt and share-after.txt. The matched comparison suppresses background metadata requests in both test builds. The shipped app still queues them. This excludes Android chooser dispatch, process creation before onCreate, final screen presentation and the rest of the slide animation. Installation and first database creation can take longer.

Share processing now starts independently of theme and widget initialization. The repository handles the single duplicate check and selects the newest live copy. The card only observes its own collection. The close timer also handles saves completed before the widget mounts. The success state still requires an actual insert and successful read-back.

Run flutter test --no-pub test/share_and_clipboard_test.dart to check sharing, duplicate handling after saving a copy, missing links and early completion. The real app contains no benchmark instrumentation.

## Launch-inclusive check

A separate A142 release check with the real preview queue enabled measured device wall time immediately before Android's am start command to the first nonzero-opacity Flutter card post-frame callback. Each launch used a new synthetic .invalid URL and a stopped test process. The first run after install took 905 ms. Subsequent cold launches took 411, 413, 438, 394 and 424 ms (median 413 ms). This includes command dispatch and process initialization, excludes the human chooser interaction and final display scanout, and is not directly comparable to the onCreate timings above. Raw data in dispatch.txt.
