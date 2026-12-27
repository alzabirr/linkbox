# Linkly library comparison

Open preview.html offline. Choose Play tour or select a screen. On a narrow screen, use Show original and Show redesign. Dark shows the new design only.

The Stageshow phone-touch example supplied the phone frame and touch choreography. Its fitness content was replaced with Flutter widget-test renders from the same six sample bookmarks. The demo uses illustrative transitions. It does not execute the Flutter app.

The tour changes from grid to list, opens Collections and Settings, then returns to the list and grid. The comparison keeps the same content and ordering in each pair. The previous list lacked search. The new grid distinguishes videos and articles and aligns collection colors with the filter dots. The original and new folders and settings are also available as stills in the viewer.

The 390 and 1000 pixel rehearsal gates passed after correcting frame margins. Both contact sheets were inspected. The motion sampler missed six intervals above 27 ms per stage, so frame-by-frame smoothness remains unverified. Chrome loaded all screens offline with reduced motion and switched between versions. The Flutter widget test also checked a 320 pixel layout. No physical device or visual regression comparison across all OS versions was run for this redesign.

To regenerate the current app captures, run flutter test --dart-define=PREVIEW=/tmp/linkly-after test/library_preview_test.dart. The HTML contains embedded captures and is a snapshot.

The visual draft is archived in visual-draft.patch with library_preview_test.dart.txt. Restore the patch in a separate worktree at 101b01e.
