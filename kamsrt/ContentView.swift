import SwiftUI
import AVFoundation

struct ContentView: View {
    @StateObject private var cameraManager = CameraManager()
    @StateObject private var viewModel = StreamViewModel()
    
    var body: some View {
        ZStack {
            // Kamera önizleme
            if let previewLayer = cameraManager.previewLayer {
                CameraPreviewView(previewLayer: previewLayer)
                    .edgesIgnoringSafeArea(.all)
            }
            
            // Kontrol paneli
            VStack {
                Spacer()
                
                VStack(spacing: 20) {
                    // Bağlantı bilgileri
                    VStack(alignment: .leading, spacing: 8) {
                        TextField("OBS IP Adresi", text: $viewModel.host)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .keyboardType(.numbersAndPunctuation)
                            .autocapitalization(.none)
                        
                        TextField("Port", text: $viewModel.port)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .keyboardType(.numberPad)
                    }
                    .padding(.horizontal)
                    
                    // Durum göstergesi
                    HStack {
                        Circle()
                            .fill(viewModel.isStreaming ? Color.green : Color.red)
                            .frame(width: 12, height: 12)
                        Text(viewModel.isStreaming ? "Yayında" : "Bağlı Değil")
                            .font(.caption)
                            .foregroundColor(.white)
                    }
                    
                    // Kontrol butonları
                    HStack(spacing: 20) {
                        Button(action: {
                            cameraManager.switchCamera()
                        }) {
                            Image(systemName: "camera.rotate")
                                .font(.title2)
                                .foregroundColor(.white)
                                .frame(width: 60, height: 60)
                                .background(Color.blue.opacity(0.7))
                                .clipShape(Circle())
                        }
                        
                        Button(action: {
                            if viewModel.isStreaming {
                                viewModel.stopStreaming(cameraManager: cameraManager)
                            } else {
                                viewModel.startStreaming(cameraManager: cameraManager)
                            }
                        }) {
                            Image(systemName: viewModel.isStreaming ? "stop.circle.fill" : "play.circle.fill")
                                .font(.title)
                                .foregroundColor(.white)
                                .frame(width: 70, height: 70)
                                .background(viewModel.isStreaming ? Color.red : Color.green)
                                .clipShape(Circle())
                        }
                    }
                }
                .padding()
                .background(Color.black.opacity(0.6))
                .cornerRadius(20)
                .padding()
            }
        }
        .onAppear {
            cameraManager.delegate = viewModel
            viewModel.cameraManager = cameraManager
            cameraManager.startSession()
        }
        .onDisappear {
            cameraManager.stopSession()
            viewModel.stopStreaming(cameraManager: cameraManager)
        }
    }
}

struct CameraPreviewView: UIViewRepresentable {
    let previewLayer: AVCaptureVideoPreviewLayer
    
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        previewLayer.frame = view.bounds
        view.layer.addSublayer(previewLayer)
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        previewLayer.frame = uiView.bounds
    }
}

class StreamViewModel: NSObject, ObservableObject, CameraManagerDelegate, VideoEncoderDelegate, SRTStreamerDelegate {
    @Published var host: String = "192.168.1.100"
    @Published var port: String = "6000"
    @Published var isStreaming = false
    
    private var videoEncoder: VideoEncoder?
    private var srtStreamer: SRTStreamer?
    weak var cameraManager: CameraManager?
    
    func startStreaming(cameraManager: CameraManager) {
        guard let portValue = UInt16(port), !host.isEmpty else {
            print("Geçersiz host veya port")
            return
        }
        
        // Video encoder oluştur
        let encoder = VideoEncoder()
        encoder.delegate = self
        self.videoEncoder = encoder
        
        // SRT streamer oluştur ve bağlan
        let streamer = SRTStreamer(host: host, port: portValue)
        streamer.delegate = self
        self.srtStreamer = streamer
        streamer.connect()
        
        isStreaming = true
    }
    
    func stopStreaming(cameraManager: CameraManager) {
        srtStreamer?.disconnect()
        srtStreamer = nil
        videoEncoder = nil
        isStreaming = false
    }
    
    // MARK: - CameraManagerDelegate
    func cameraManager(_ manager: CameraManager, didOutput sampleBuffer: CMSampleBuffer) {
        guard isStreaming else { return }
        videoEncoder?.encode(sampleBuffer: sampleBuffer)
    }
    
    // MARK: - VideoEncoderDelegate
    func videoEncoder(_ encoder: VideoEncoder, didEncode sampleBuffer: CMSampleBuffer) {
        srtStreamer?.sendSampleBuffer(sampleBuffer)
    }
    
    // MARK: - SRTStreamerDelegate
    func srtStreamerDidConnect(_ streamer: SRTStreamer) {
        print("SRT bağlantısı başarılı")
    }
    
    func srtStreamer(_ streamer: SRTStreamer, didFailWithError error: Error) {
        print("SRT hatası: \(error.localizedDescription)")
        DispatchQueue.main.async {
            self.isStreaming = false
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
