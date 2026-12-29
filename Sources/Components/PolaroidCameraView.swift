import SwiftUI
import AVFoundation
import UIKit
import PhotosUI

final class RearCameraController: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate {
    let session = AVCaptureSession()
    private let sessionQueue = DispatchQueue(label: "com.blindboxlife.camera.queue")
    private let photoOutput = AVCapturePhotoOutput()
    private var activePosition: AVCaptureDevice.Position = .back

    @Published var isAuthorized = false
    @Published var permissionDenied = false
    @Published var cameraUnavailable = false
    @Published var isUsingFrontCamera = false
    @Published var isFlashOn = false
    @Published var capturedImage: UIImage?
    @Published var cameraStatusText = "后置镜头"

    func checkPermissionAndStart() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            DispatchQueue.main.async { self.isAuthorized = true }
            configureAndStart(position: .back)
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    self.isAuthorized = granted
                    self.permissionDenied = !granted
                }
                if granted {
                    self.configureAndStart(position: .back)
                }
            }
        default:
            DispatchQueue.main.async {
                self.isAuthorized = false
                self.permissionDenied = true
            }
        }
    }

    private func bestCameraDevice(for position: AVCaptureDevice.Position) -> AVCaptureDevice? {
        let deviceTypes: [AVCaptureDevice.DeviceType] = position == .back
            ? [.builtInWideAngleCamera, .builtInDualWideCamera, .builtInTripleCamera, .builtInDualCamera]
            : [.builtInWideAngleCamera, .builtInTrueDepthCamera]

        let discovery = AVCaptureDevice.DiscoverySession(
            deviceTypes: deviceTypes,
            mediaType: .video,
            position: position
        )
        if let preferred = discovery.devices.first {
            return preferred
        }
        return AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position)
    }

    private func configureAndStart(position: AVCaptureDevice.Position) {
        sessionQueue.async {
            self.session.beginConfiguration()
            self.session.sessionPreset = .photo

            // 彻底移除所有旧输入，防止切换前后摄时因残留输入导致无法切换
            for existingInput in self.session.inputs {
                self.session.removeInput(existingInput)
            }

            guard let device = self.bestCameraDevice(for: position) else {
                self.session.commitConfiguration()
                DispatchQueue.main.async {
                    self.cameraUnavailable = true
                    self.cameraStatusText = position == .back ? "未检测到后置镜头" : "未检测到前置镜头"
                }
                return
            }

            do {
                let input = try AVCaptureDeviceInput(device: device)
                if self.session.canAddInput(input) {
                    self.session.addInput(input)
                    self.activePosition = position
                }
                if !self.session.outputs.contains(self.photoOutput), self.session.canAddOutput(self.photoOutput) {
                    self.session.addOutput(self.photoOutput)
                }

                if let connection = self.photoOutput.connection(with: .video) {
                    if connection.isVideoMirroringSupported {
                        connection.isVideoMirrored = (position == .front)
                    }
                }

                self.session.commitConfiguration()
                if !self.session.isRunning {
                    self.session.startRunning()
                }
                DispatchQueue.main.async {
                    self.isUsingFrontCamera = (position == .front)
                    self.cameraUnavailable = false
                    self.cameraStatusText = position == .back ? "后置广角 · 已锁定" : "前置镜头"
                }
            } catch {
                self.session.commitConfiguration()
                DispatchQueue.main.async {
                    self.cameraUnavailable = true
                    self.cameraStatusText = "镜头初始化失败"
                }
            }
        }
    }

    func flipCamera() {
        sessionQueue.async {
            let target: AVCaptureDevice.Position = (self.activePosition == .back) ? .front : .back
            self.configureAndStart(position: target)
        }
    }

    func switchToBackCamera() {
        configureAndStart(position: .back)
    }

    func capturePhoto() {
        sessionQueue.async {
            let settings = AVCapturePhotoSettings()
            if self.activePosition == .back && self.photoOutput.supportedFlashModes.contains(self.isFlashOn ? .on : .off) {
                settings.flashMode = self.isFlashOn ? .on : .off
            } else if self.photoOutput.supportedFlashModes.contains(.off) {
                settings.flashMode = .off
            }
            self.photoOutput.capturePhoto(with: settings, delegate: self)
        }
    }

    func stop() {
        sessionQueue.async {
            if self.session.isRunning {
                self.session.stopRunning()
            }
        }
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard error == nil, let data = photo.fileDataRepresentation(), let raw = UIImage(data: data) else { return }
        DispatchQueue.main.async {
            self.capturedImage = raw
        }
    }
}

struct CameraPreviewLayerView: UIViewRepresentable {
    let session: AVCaptureSession

    final class PreviewUIView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var previewLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
    }

    func makeUIView(context: Context) -> PreviewUIView {
        let view = PreviewUIView()
        view.previewLayer.session = session
        view.previewLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: PreviewUIView, context: Context) {
        if uiView.previewLayer.session !== session {
            uiView.previewLayer.session = session
        }
    }
}

struct PolaroidCameraView: View {
    let taskTitle: String
    let onConfirmPhoto: (UIImage) -> Void

    @Environment(\.dismiss) private var dismiss
    @StateObject private var camera = RearCameraController()
    @State private var fallbackPhotoItem: PhotosPickerItem?

    @State private var developedImage: UIImage?
    @State private var ejectOffset: CGFloat = -220
    @State private var developClarity: Double = 0.0

    private let lunar = LunarAlmanacInfo.today()

    var body: some View {
        ZStack {
            Color(red: 0.07, green: 0.07, blue: 0.08).ignoresSafeArea()

            if let photo = developedImage {
                polaroidDevelopingStage(photo)
            } else {
                viewfinderStage
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { camera.checkPermissionAndStart() }
        .onDisappear { camera.stop() }
        .onChange(of: camera.capturedImage) { newImg in
            if let img = newImg {
                triggerPolaroidEject(with: img)
            }
        }
        .onChange(of: fallbackPhotoItem) { newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self),
                   let img = UIImage(data: data) {
                    triggerPolaroidEject(with: img)
                }
            }
        }
    }

    private var viewfinderStage: some View {
        VStack(spacing: 16) {
            HStack {
                Button("取消") { dismiss() }
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.85))
                Spacer()
                Text("新中式拍立得 · \(camera.cameraStatusText)")
                    .font(.caption.bold().monospaced())
                    .foregroundStyle(Color(red: 0.84, green: 0.68, blue: 0.36))
                Spacer()
                Button {
                    camera.isFlashOn.toggle()
                    Haptics.light()
                } label: {
                    Image(systemName: camera.isFlashOn ? "bolt.fill" : "bolt.slash.fill")
                        .foregroundStyle(camera.isFlashOn ? .yellow : .white.opacity(0.75))
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)

            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color(red: 0.14, green: 0.13, blue: 0.14))
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(Color(red: 0.78, green: 0.64, blue: 0.32).opacity(0.4), lineWidth: 1.5)
                    )

                if camera.permissionDenied {
                    VStack(spacing: 12) {
                        Image(systemName: "camera.fill").font(.largeTitle).foregroundStyle(.yellow)
                        Text("需要开启相机权限才能后置实拍").font(.subheadline.bold())
                        Button("前往系统设置开启") {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                UIApplication.shared.open(url)
                            }
                        }
                        .font(.caption.bold())
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.white)
                        .foregroundStyle(.black)
                        .clipShape(Capsule())
                    }
                    .padding()
                } else if camera.cameraUnavailable {
                    VStack(spacing: 12) {
                        Image(systemName: "iphone.slash").font(.largeTitle).foregroundStyle(.secondary)
                        Text("未检测到可用镜头").font(.subheadline)
                        Button("重试后置镜头") {
                            camera.switchToBackCamera()
                        }
                        .font(.caption.bold())
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color(red: 0.722, green: 0.196, blue: 0.153))
                        .foregroundStyle(.white)
                        .clipShape(Capsule())

                        PhotosPicker(selection: $fallbackPhotoItem, matching: .images) {
                            Text("从相册选择照片显影")
                                .font(.caption.bold())
                                .padding(.horizontal, 16)
                                .padding(.vertical, 9)
                                .background(Color.white)
                                .foregroundStyle(.black)
                                .clipShape(Capsule())
                        }
                    }
                } else {
                    CameraPreviewLayerView(session: camera.session)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .padding(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.white.opacity(0.25), style: StrokeStyle(lineWidth: 1, dash: [8, 8]))
                                .padding(20)
                        )
                }
            }
            .aspectRatio(3.0 / 4.0, contentMode: .fit)
            .padding(.horizontal, 20)

            Text("「\(taskTitle)」· \(lunar.lunarMonthDay)")
                .font(.caption.bold())
                .foregroundStyle(.white.opacity(0.75))

            HStack(spacing: 36) {
                PhotosPicker(selection: $fallbackPhotoItem, matching: .images) {
                    Image(systemName: "photo.on.rectangle")
                        .font(.title3)
                        .foregroundStyle(.white.opacity(0.85))
                        .frame(width: 48, height: 48)
                        .background(Color.white.opacity(0.1))
                        .clipShape(Circle())
                }

                Button {
                    SoundEngine.shared.playPolaroidShutter()
                    camera.capturePhoto()
                } label: {
                    ZStack {
                        Circle()
                            .stroke(Color(red: 0.84, green: 0.68, blue: 0.36), lineWidth: 3)
                            .frame(width: 78, height: 78)
                        Circle()
                            .fill(Color(red: 0.722, green: 0.196, blue: 0.153))
                            .frame(width: 64, height: 64)
                    }
                }
                .disabled(camera.cameraUnavailable || camera.permissionDenied)

                Button {
                    camera.flipCamera()
                    Haptics.selection()
                } label: {
                    VStack(spacing: 2) {
                        Image(systemName: "camera.rotate.fill")
                            .font(.subheadline)
                        Text(camera.isUsingFrontCamera ? "切后置" : "切前置")
                            .font(.system(size: 8, weight: .bold))
                    }
                    .foregroundStyle(.white.opacity(0.9))
                    .frame(width: 52, height: 52)
                    .background(Color.white.opacity(0.12))
                    .clipShape(Circle())
                }
            }
            .padding(.bottom, 20)
        }
    }

    private func polaroidDevelopingStage(_ photo: UIImage) -> some View {
        VStack(spacing: 22) {
            Capsule()
                .fill(Color.white.opacity(0.18))
                .frame(width: 240, height: 8)
                .padding(.top, 16)

            VStack(spacing: 14) {
                ZStack {
                    Color(red: 0.12, green: 0.12, blue: 0.13)
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                        .opacity(developClarity)
                        .saturation(0.2 + 0.8 * developClarity)
                        .blur(radius: CGFloat((1.0 - developClarity) * 8.0))
                }
                .frame(width: 266, height: 290)
                .clipped()

                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(taskTitle)
                            .font(.subheadline.bold())
                            .foregroundStyle(Color(red: 0.12, green: 0.11, blue: 0.10))
                            .lineLimit(1)
                        Text("\(lunar.lunarYearGanZhi) · \(lunar.lunarMonthDay)")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundStyle(.black.opacity(0.55))
                    }
                    Spacer()
                    Text("已显影")
                        .font(.system(size: 10, weight: .black))
                        .foregroundStyle(Color(red: 0.722, green: 0.196, blue: 0.153))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .overlay(RoundedRectangle(cornerRadius: 3).stroke(Color(red: 0.722, green: 0.196, blue: 0.153), lineWidth: 1.5))
                }
                .padding(.horizontal, 6)
                .padding(.bottom, 6)
            }
            .padding(14)
            .background(Color(red: 0.968, green: 0.948, blue: 0.912))
            .clipShape(RoundedRectangle(cornerRadius: 4))
            .shadow(color: .black.opacity(0.45), radius: 22, y: 12)
            .offset(y: ejectOffset)

            Text(developClarity < 0.95 ? "拍立得相纸正在显影中..." : "显影完成！绝不反悔")
                .font(.caption.bold())
                .foregroundStyle(Color(red: 0.84, green: 0.68, blue: 0.36))

            HStack(spacing: 14) {
                Button("重拍一张") {
                    developedImage = nil
                    camera.capturedImage = nil
                    ejectOffset = -220
                    developClarity = 0
                }
                .font(.subheadline.bold())
                .padding(.horizontal, 22)
                .padding(.vertical, 13)
                .background(Color.white.opacity(0.12))
                .foregroundStyle(.white)
                .clipShape(Capsule())

                Button("使用这张拍立得核销") {
                    Haptics.success()
                    onConfirmPhoto(photo)
                    dismiss()
                }
                .font(.subheadline.bold())
                .padding(.horizontal, 24)
                .padding(.vertical, 13)
                .background(Color(red: 0.722, green: 0.196, blue: 0.153))
                .foregroundStyle(.white)
                .clipShape(Capsule())
            }
            .opacity(developClarity > 0.6 ? 1 : 0.3)
        }
    }

    private func triggerPolaroidEject(with img: UIImage) {
        developedImage = img
        ejectOffset = -220
        developClarity = 0.05
        withAnimation(.easeOut(duration: 0.75)) {
            ejectOffset = 0
        }
        withAnimation(.easeInOut(duration: 2.3).delay(0.25)) {
            developClarity = 1.0
        }
    }
}
