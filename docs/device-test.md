# Verify portrait preview and landscape recording on iPhone

This test distinguishes a genuinely wider recording from a portrait image padded into a landscape file. It is a test to run, not a completed device test.

## 3-marker test

1. Put three pieces of colored paper on a wall in a horizontal line. Draw a big upright arrow on the middle one.
2. Hold the phone upright. Keep the arrow in the middle of the portrait preview and position both outer markers just outside its left and right edges. Do not move the phone between preview and recording.
3. Tap **Record**, wait about five seconds, then tap **Stop**. Share the clip and open it in Photos or QuickTime Player. On Mac, **Window → Show Movie Inspector** can help check dimensions.
4. **Expected:** the clip plays upright, its displayed width exceeds its height, and both outer markers are visible without black side bars added to a portrait crop. If the paper markers are too far apart for the scene, move them slightly inward and repeat.

The video track can carry a rotation transform; raw encoded dimensions alone do not establish that playback is landscape. Use actual playback to judge the arrow, visible edges, and side bars.

## Report a result

- Commit or branch:
- iPhone model, iOS version, and Xcode version:
- Both outer markers visible in saved clip: Yes / No
- Arrow upright; no side bars: Yes / No
- Displayed video dimensions:
- Any error or unexpected behavior:

Include a screenshot or short clip only if it contains no faces, notifications, or other private information. A text report is enough.
