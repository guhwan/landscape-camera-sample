import AVFoundation
import SwiftUI
import UIKit

@main
struct LandscapeCameraSampleApp: App {
    var body: some Scene { WindowGroup { CameraScreen() } }
}

struct CameraScreen: View {
    @StateObject private var camera = CameraController()

    var body: some View {
        VStack(spacing: 18) {
            Text("Landscape Camera").font(.title2.bold())
            CameraPreview(session: camera.session)
                .aspectRatio(3.0 / 4.0, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .accessibilityHidden(true)
            Text(camera.status).multilineTextAlignment(.center)
            Button(camera.recording ? "Stop" : "Record") { camera.toggleRecording() }
                .buttonStyle(.borderedProminent)
                .tint(camera.recording ? .red : .blue)
                .disabled(!camera.ready || camera.busy)
            if let clip = camera.clip {
                ShareLink(item: clip) { Label("Share last clip", systemImage: "square.and.arrow.up") }
            }
        }
        .padding()
        .task { camera.prepare() }
    }
}

private final class PreviewSurface: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
    var preview: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }

    override func layoutSubviews() {
        super.layoutSubviews()
        if let connection = preview.connection, connection.isVideoRotationAngleSupported(90) {
            connection.videoRotationAngle = 90
        }
    }
}

private struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> PreviewSurface {
        let view = PreviewSurface()
        view.backgroundColor = .black
        view.preview.session = session
        view.preview.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ view: PreviewSurface, context: Context) { view.setNeedsLayout() }
}

final class CameraController: NSObject, ObservableObject, AVCaptureFileOutputRecordingDelegate, @unchecked Sendable {
    let session = AVCaptureSession()
    private let movie = AVCaptureMovieFileOutput()
    private let queue = DispatchQueue(label: "sample.camera.session")
    @Published private(set) var ready = false
    @Published private(set) var busy = false
    @Published private(set) var recording = false
    @Published private(set) var clip: URL?
    @Published private(set) var status = "Preparing the rear camera…"
    private var preparing = false

    func prepare() {
        guard !preparing else { return }
        preparing = true
        Task { @MainActor in
            guard await AVCaptureDevice.requestAccess(for: .video) else {
                status = "Camera access is off. You can enable it in Settings."
                return
            }
            queue.async { [self] in
                guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
                      let input = try? AVCaptureDeviceInput(device: device) else {
                    report("No rear camera available. Run this sample on an iPhone.")
                    return
                }
                session.beginConfiguration()
                if session.canSetSessionPreset(.high) { session.sessionPreset = .high }
                guard session.canAddInput(input), session.canAddOutput(movie) else {
                    session.commitConfiguration()
                    report("Could not configure the camera.")
                    return
                }
                session.addInput(input)
                session.addOutput(movie)
                session.commitConfiguration()
                session.startRunning()
                DispatchQueue.main.async {
                    self.ready = self.session.isRunning
                    self.status = self.ready ? "Hold upright. The clip will be landscape." : "Camera could not start."
                }
            }
        }
    }

    func toggleRecording() {
        guard ready, !busy else { return }
        busy = true
        queue.async { [self] in
            if movie.isRecording {
                movie.stopRecording()
                return
            }
            // Video rotation is independent of preview rotation.
            guard session.isRunning, let connection = movie.connection(with: .video),
                  connection.isVideoRotationAngleSupported(0) else {
                report("The landscape recording connection is not available.")
                return
            }
            connection.videoRotationAngle = 0
            let url = FileManager.default.temporaryDirectory
                .appendingPathComponent("landscape-\(UUID().uuidString).mov")
            movie.startRecording(to: url, recordingDelegate: self)
        }
    }

    func fileOutput(_ output: AVCaptureFileOutput, didStartRecordingTo fileURL: URL,
                    from connections: [AVCaptureConnection]) {
        DispatchQueue.main.async {
            self.recording = true
            self.busy = false
            self.status = "Recording…"
        }
    }

    func fileOutput(_ output: AVCaptureFileOutput, didFinishRecordingTo outputFileURL: URL,
                    from connections: [AVCaptureConnection], error: Error?) {
        let succeeded = error == nil
            || (error as NSError?)?.userInfo[AVErrorRecordingSuccessfullyFinishedKey] as? Bool == true
        DispatchQueue.main.async {
            self.recording = false
            self.busy = false
            if succeeded { self.clip = outputFileURL }
            self.status = succeeded ? "Clip ready to share." : "Recording failed."
        }
    }

    private func report(_ message: String) {
        DispatchQueue.main.async {
            self.busy = false
            self.status = message
        }
    }
}
