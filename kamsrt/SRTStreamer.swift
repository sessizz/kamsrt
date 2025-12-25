import Foundation
import Network
import CoreMedia

/// SRT streaming için temel yapı
/// Not: Gerçek SRT streaming için libSRT kütüphanesi entegre edilmelidir
class SRTStreamer {
    private var connection: NWConnection?
    private var isConnected = false
    private let host: String
    private let port: UInt16
    
    weak var delegate: SRTStreamerDelegate?
    
    init(host: String, port: UInt16) {
        self.host = host
        self.port = port
    }
    
    func connect() {
        let endpoint = NWEndpoint.hostPort(host: NWEndpoint.Host(host), port: NWEndpoint.Port(integerLiteral: port))
        let parameters = NWParameters.tcp
        
        connection = NWConnection(host: endpoint.host, port: endpoint.port!, using: parameters)
        
        connection?.stateUpdateHandler = { [weak self] state in
            switch state {
            case .ready:
                print("SRT bağlantısı kuruldu")
                self?.isConnected = true
                self?.delegate?.srtStreamerDidConnect(self!)
            case .failed(let error):
                print("SRT bağlantı hatası: \(error)")
                self?.isConnected = false
                self?.delegate?.srtStreamer(self!, didFailWithError: error)
            case .cancelled:
                print("SRT bağlantısı iptal edildi")
                self?.isConnected = false
            default:
                break
            }
        }
        
        connection?.start(queue: DispatchQueue(label: "srt.connection.queue"))
    }
    
    func disconnect() {
        connection?.cancel()
        isConnected = false
    }
    
    func sendData(_ data: Data) {
        guard isConnected, let connection = connection else {
            print("SRT bağlantısı yok")
            return
        }
        
        connection.send(content: data, completion: .contentProcessed { error in
            if let error = error {
                print("SRT veri gönderme hatası: \(error)")
                self.delegate?.srtStreamer(self, didFailWithError: error)
            }
        })
    }
    
    func sendSampleBuffer(_ sampleBuffer: CMSampleBuffer) {
        guard let dataBuffer = CMSampleBufferGetDataBuffer(sampleBuffer) else {
            return
        }
        
        var length: Int = 0
        var dataPointer: UnsafeMutablePointer<Int8>?
        
        let status = CMBlockBufferGetDataPointer(
            dataBuffer,
            atOffset: 0,
            lengthAtOffsetOut: nil,
            totalLengthOut: &length,
            dataPointerOut: &dataPointer
        )
        
        guard status == noErr, let pointer = dataPointer else {
            return
        }
        
        let data = Data(bytes: pointer, count: length)
        sendData(data)
    }
}

protocol SRTStreamerDelegate: AnyObject {
    func srtStreamerDidConnect(_ streamer: SRTStreamer)
    func srtStreamer(_ streamer: SRTStreamer, didFailWithError error: Error)
}
