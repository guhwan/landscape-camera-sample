# Landscape Camera Sample

An AVFoundation + SwiftUI example for a portrait iPhone interface that saves landscape video. The preview is portrait and center-cropped; the recording uses the rear camera’s landscape orientation and retains its wider frame. Video and preview rotation are configured separately.

## Try it

1. Open `LandscapeCameraSample.xcodeproj` in Xcode (iOS 18 or later).
2. Select your signing team and, if needed, set a unique bundle ID.
3. Install on a physical iPhone. Allow camera access, tap **Record**, then **Stop**.
4. Share the clip and inspect its dimensions: the movie’s displayed width should exceed its height.

The sample records **silent video** to the app’s temporary directory and shares it through the system share sheet. It has no server, account, third-party dependency, Photos-library access, or network feature. No rear camera is expected in the simulator.

**Scope:** one rear camera, portrait UI, landscape output. Audio, dual camera, motion metadata and backup are outside this sample.

The checked-in Xcode project can optionally be regenerated with `xcodegen generate`. See [LICENSE](LICENSE).
