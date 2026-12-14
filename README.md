# Landscape Camera Sample

**Hold the iPhone upright. Record a landscape movie.**

A small SwiftUI + AVFoundation example for camera apps that keep a portrait interface while saving a landscape video. The portrait preview is center-cropped by design; the movie uses a separate video connection so it can retain the wider frame.

## Run on an iPhone

1. Clone the repo and open `LandscapeCameraSample.xcodeproj` in Xcode.
2. In **Signing & Capabilities**, select your team. Use a bundle ID unique to your team if Xcode asks.
3. Select a physical iPhone running **iOS 18 or later**, then build and run. Allow camera access.
4. Keep the phone upright. Tap **Record**, wait a few seconds, then tap **Stop → Share last clip**. Save or AirDrop the `.mov` and open it in a video player.

The simulator can build the sample but cannot verify the rear camera. A device build passed with signing disabled; **physical iPhone capture is not yet verified**. Follow the [3-marker test](docs/device-test.md) to check the visible frame, not just the file dimensions.

## Where to look in the code

| Part | What it shows |
| --- | --- |
| `PreviewSurface` | The portrait preview uses `.resizeAspectFill` and sets its own rotation. |
| `CameraController.toggleRecording()` | The rear movie output uses its own rotation, separate from the preview. |
| `CameraScreen` | Record, stop, and share a temporary movie without requesting Photos access. |

All three are in [LandscapeCameraSample.swift](Sources/LandscapeCameraSample.swift). The sample uses one rear camera, records **silent video**, and stores clips temporarily. It has no server, account, analytics, or third-party dependency. Audio, MultiCam, motion data, and backup are outside its scope.

The Xcode project is included. XcodeGen is only needed if you change `project.yml` and want to regenerate the project.

## Help verify it

Try it on your iPhone and [open an issue](https://github.com/guhwan/landscape-camera-sample/issues/new) with your model, iOS version, and what you saw. A report that the test passed is useful, too. See [contributing](CONTRIBUTING.md) for what to include.

[MIT license](LICENSE)
