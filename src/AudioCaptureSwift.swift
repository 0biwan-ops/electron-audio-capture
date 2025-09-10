//
//  AudioCaptureSwift.swift
//  Desktop Audio Capture using ScreenCaptureKit
//

import Foundation
import AVFoundation
import ScreenCaptureKit

@available(macOS 12.3, *)
class AudioCaptureManager: NSObject {
    private var stream: SCStream?
    private var audioOutput: AudioStreamOutput?
    private var callback: ((Data) -> Void)?
    private var isActive = false
    
    func startCapture(callback: @escaping (Data) -> Void) async throws -> Bool {
        self.callback = callback
        
        // Request permission
        guard await requestPermission() else {
            print("Permission denied for audio capture")
            return false
        }
        
        // Get shareable content
        let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: false)
        guard let display = content.displays.first else {
            throw NSError(domain: "AudioCapture", code: -1, userInfo: [NSLocalizedDescriptionKey: "No display found"])
        }
        
        // Create stream configuration
        let config = SCStreamConfiguration()
        config.capturesAudio = true
        config.excludesCurrentProcessAudio = false  // Include all audio
        config.width = 1  // Minimal video to enable audio
        config.height = 1
        
        // Create content filter
        let filter = SCContentFilter(display: display, excludingWindows: [])
        
        // Create audio output handler
        audioOutput = AudioStreamOutput { [weak self] sampleBuffer in
            self?.processAudioBuffer(sampleBuffer)
        }
        
        // Create and start stream
        stream = SCStream(filter: filter, configuration: config, delegate: nil)
        
        guard let stream = stream, let audioOutput = audioOutput else {
            return false
        }
        
        try stream.addStreamOutput(audioOutput, type: .audio, sampleHandlerQueue: .global(qos: .userInitiated))
        try await stream.startCapture()
        
        isActive = true
        print("Desktop audio capture started successfully")
        return true
    }
    
    func stopCapture() async {
        guard let stream = stream else { return }
        
        do {
            try await stream.stopCapture()
            isActive = false
            print("Desktop audio capture stopped")
        } catch {
            print("Error stopping capture: \(error)")
        }
        
        self.stream = nil
        self.audioOutput = nil
        self.callback = nil
    }
    
    private func processAudioBuffer(_ sampleBuffer: CMSampleBuffer) {
        guard let callback = callback else { return }
        
        // Convert CMSampleBuffer to Data
        guard let blockBuffer = CMSampleBufferGetDataBuffer(sampleBuffer) else { return }
        
        let length = CMBlockBufferGetDataLength(blockBuffer)
        let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: length)
        defer { buffer.deallocate() }
        
        guard CMBlockBufferCopyDataBytes(blockBuffer, atOffset: 0, dataLength: length, destination: buffer) == kCMBlockBufferNoErr else {
            return
        }
        
        let audioData = Data(bytes: buffer, count: length)
        callback(audioData)
    }
    
    private func requestPermission() async -> Bool {
        // Check if we already have permission
        if CGPreflightScreenCaptureAccess() {
            return true
        }
        
        // Request permission
        return CGRequestScreenCaptureAccess()
    }
    
    var capturing: Bool {
        return isActive
    }
}

// Audio stream output class
@available(macOS 12.3, *)
class AudioStreamOutput: NSObject, SCStreamOutput {
    private let handler: (CMSampleBuffer) -> Void
    
    init(handler: @escaping (CMSampleBuffer) -> Void) {
        self.handler = handler
    }
    
    func stream(_ stream: SCStream, didOutputSampleBuffer sampleBuffer: CMSampleBuffer, of type: SCStreamOutputType) {
        if type == .audio {
            handler(sampleBuffer)
        }
    }
}

// C-compatible wrapper functions
@_cdecl("swift_createAudioCapture")
func swift_createAudioCapture() -> UnsafeMutableRawPointer? {
    if #available(macOS 12.3, *) {
        let capture = AudioCaptureManager()
        return Unmanaged.passRetained(capture).toOpaque()
    } else {
        return nil
    }
}

@_cdecl("swift_destroyAudioCapture")
func swift_destroyAudioCapture(_ capturePtr: UnsafeMutableRawPointer) {
    if #available(macOS 12.3, *) {
        let capture: AudioCaptureManager = Unmanaged.fromOpaque(capturePtr).takeRetainedValue()
        Task {
            await capture.stopCapture()
        }
    }
}

@_cdecl("swift_startAudioCapture")
func swift_startAudioCapture(_ capturePtr: UnsafeMutableRawPointer, 
                            _ callback: @escaping @convention(c) (UnsafeRawPointer, Int, UnsafeMutableRawPointer?) -> Void,
                            _ context: UnsafeMutableRawPointer?) -> Int32 {
    if #available(macOS 12.3, *) {
        let capture: AudioCaptureManager = Unmanaged.fromOpaque(capturePtr).takeUnretainedValue()
        
        Task {
            do {
                let success = try await capture.startCapture { audioData in
                    audioData.withUnsafeBytes { bytes in
                        callback(bytes.baseAddress!, audioData.count, context)
                    }
                }
                return success ? 0 : -1
            } catch {
                print("Error starting audio capture: \(error)")
                return -1
            }
        }
        return 0
    } else {
        return -1
    }
}

@_cdecl("swift_stopAudioCapture")
func swift_stopAudioCapture(_ capturePtr: UnsafeMutableRawPointer) -> Int32 {
    if #available(macOS 12.3, *) {
        let capture: AudioCaptureManager = Unmanaged.fromOpaque(capturePtr).takeUnretainedValue()
        Task {
            await capture.stopCapture()
        }
        return 0
    } else {
        return -1
    }
}

@_cdecl("swift_isCapturing")
func swift_isCapturing(_ capturePtr: UnsafeMutableRawPointer) -> Int32 {
    if #available(macOS 12.3, *) {
        let capture: AudioCaptureManager = Unmanaged.fromOpaque(capturePtr).takeUnretainedValue()
        return capture.capturing ? 1 : 0
    } else {
        return 0
    }
}