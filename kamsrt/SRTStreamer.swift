import Foundation
import HaishinKit
import AVFoundation

/// HaishinKit kullanarak SRT streaming yapan sınıf
class SRTStreamer {
    private var stream: HKStream?
    private var connection: SRTStreamConnection?
    private var videoCapture: HKVideoCapture?
    private var isConnected = false
    
    private let host: String
    private let port: UInt16
    
    weak var delegate: SRTStreamerDelegate?
    
    init(host: String, port: UInt16) {
        self.host = host
        self.port = port
    }
    
    func setupStream(with camera: AVCaptureDevice) {
        // Stream oluştur
        stream = HKStream()
        
        // SRT connection oluştur
        let url = URL(string: "srt://\(host):\(port)")!
        connection = SRTStreamConnection(url: url)
        
        // Stream'e connection'ı ekle
        stream?.attachNetStream(connection)
        
        // Stream ayarları
        stream?.videoSettings.videoSize = .init(width: 1920, height: 1080)
        stream?.videoSettings.bitrate = 5_000_000 // 5 Mbps
        stream?.videoSettings.profileLevel = kVTProfileLevel_H264_Baseline_AutoLevel
        stream?.videoSettings.maxKeyFrameIntervalDuration = 2.0
        
        // Audio ayarları (opsiyonel)
        stream?.audioSettings.bitrate = 128_000
        
        // Connection durumunu dinle
        connection?.on("status") { [weak self] notification in
            guard let self = self else { return }
            if let status = notification.userInfo?["status"] as? SRTStreamConnection.Status {
                switch status {
                case .connected:
                    print("SRT bağlantısı kuruldu")
                    self.isConnected = true
                    DispatchQueue.main.async {
                        self.delegate?.srtStreamerDidConnect(self)
                    }
                case .disconnected:
                    print("SRT bağlantısı kesildi")
                    self.isConnected = false
                case .error(let error):
                    print("SRT bağlantı hatası: \(error?.localizedDescription ?? "Bilinmeyen hata")")
                    self.isConnected = false
                    DispatchQueue.main.async {
                        if let error = error {
                            self.delegate?.srtStreamer(self, didFailWithError: error)
                        }
                    }
                default:
                    break
                }
            }
        }
    }
    
    func attachCamera(_ camera: AVCaptureDevice) {
        guard let stream = stream else { return }
        
        // Video capture oluştur ve kamera ekle
        let capture = HKVideoCapture()
        capture.attachCamera(camera) { [weak self] error in
            if let error = error {
                print("Kamera ekleme hatası: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    self?.delegate?.srtStreamer(self!, didFailWithError: error)
                }
            } else {
                print("Kamera başarıyla eklendi")
            }
        }
        
        self.videoCapture = capture
        stream.attachVideo(capture)
    }
    
    func start() {
        guard let stream = stream else {
            print("Stream henüz hazır değil")
            return
        }
        
        stream.start()
    }
    
    func stop() {
        stream?.stop()
        connection?.close()
        videoCapture?.dispose()
        videoCapture = nil
        isConnected = false
    }
    
    func sendSampleBuffer(_ sampleBuffer: CMSampleBuffer) {
        // HaishinKit kendi encoding'ini yaptığı için bu metod artık gerekli değil
        // Ancak manuel gönderim için kullanılabilir
    }
}

protocol SRTStreamerDelegate: AnyObject {
    func srtStreamerDidConnect(_ streamer: SRTStreamer)
    func srtStreamer(_ streamer: SRTStreamer, didFailWithError error: Error)
}
