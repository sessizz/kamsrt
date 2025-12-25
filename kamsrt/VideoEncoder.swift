import AVFoundation
import VideoToolbox
import CoreMedia

class VideoEncoder {
    private var compressionSession: VTCompressionSession?
    private let width: Int32 = 1920
    private let height: Int32 = 1080
    private let bitrate: Int = 5000000 // 5 Mbps
    private let fps: Int32 = 30
    
    weak var delegate: VideoEncoderDelegate?
    
    init() {
        setupEncoder()
    }
    
    private func setupEncoder() {
        let status = VTCompressionSessionCreate(
            allocator: nil,
            width: width,
            height: height,
            codecType: kCMVideoCodecType_H264,
            encoderSpecification: nil,
            imageBufferAttributes: nil,
            compressedDataAllocator: nil,
            outputCallback: { (outputCallbackRefCon, sourceFrameRefCon, status, infoFlags, sampleBuffer) in
                guard let sampleBuffer = sampleBuffer else { return }
                let encoder = Unmanaged<VideoEncoder>.fromOpaque(outputCallbackRefCon!).takeUnretainedValue()
                encoder.handleEncodedFrame(sampleBuffer)
            },
            refcon: Unmanaged.passUnretained(self).toOpaque(),
            compressionSessionOut: &compressionSession
        )
        
        guard status == noErr, let session = compressionSession else {
            print("Video encoder oluşturulamadı: \(status)")
            return
        }
        
        // Encoder ayarları
        VTSessionSetProperty(session, kVTCompressionPropertyKey_RealTime, kCFBooleanTrue)
        VTSessionSetProperty(session, kVTCompressionPropertyKey_ProfileLevel, kVTProfileLevel_H264_Baseline_AutoLevel)
        VTSessionSetProperty(session, kVTCompressionPropertyKey_AllowFrameReordering, kCFBooleanFalse)
        VTSessionSetProperty(session, kVTCompressionPropertyKey_MaxKeyFrameInterval, fps as CFNumber)
        VTSessionSetProperty(session, kVTCompressionPropertyKey_ExpectedFrameRate, fps as CFNumber)
        VTSessionSetProperty(session, kVTCompressionPropertyKey_AverageBitRate, bitrate as CFNumber)
        VTSessionSetProperty(session, kVTCompressionPropertyKey_DataRateLimits, [bitrate / 8, 1] as CFArray)
        
        VTCompressionSessionPrepareToEncodeFrames(session)
    }
    
    func encode(sampleBuffer: CMSampleBuffer) {
        guard let session = compressionSession,
              let imageBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            return
        }
        
        let presentationTimeStamp = CMSampleBufferGetPresentationTimeStamp(sampleBuffer)
        
        let status = VTCompressionSessionEncodeFrame(
            session,
            imageBuffer: imageBuffer,
            presentationTimeStamp: presentationTimeStamp,
            duration: CMTime.invalid,
            frameProperties: nil,
            sourceFrameRefcon: nil,
            infoFlagsOut: nil
        )
        
        if status != noErr {
            print("Frame encode edilemedi: \(status)")
        }
    }
    
    private func handleEncodedFrame(_ sampleBuffer: CMSampleBuffer) {
        delegate?.videoEncoder(self, didEncode: sampleBuffer)
    }
    
    deinit {
        if let session = compressionSession {
            VTCompressionSessionCompleteFrames(session, untilPresentationTimeStamp: CMTime.invalid)
            VTCompressionSessionInvalidate(session)
        }
    }
}

protocol VideoEncoderDelegate: AnyObject {
    func videoEncoder(_ encoder: VideoEncoder, didEncode sampleBuffer: CMSampleBuffer)
}
