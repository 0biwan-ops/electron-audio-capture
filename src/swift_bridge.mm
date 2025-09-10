//
//  swift_bridge.mm
//  C++ Bridge for Swift Audio Capture
//

#include "swift-bridge.h"
#include <iostream>

// Swift function declarations (from AudioCaptureSwift.swift)
extern "C" {
    void* swift_createAudioCapture(void);
    void swift_destroyAudioCapture(void* capture);
    int swift_startAudioCapture(void* capture, void(*callback)(const void* data, int size, void* context), void* context);
    int swift_stopAudioCapture(void* capture);
    int swift_isCapturing(void* capture);
}

// C++ implementation
void* createAudioCapture() {
    return swift_createAudioCapture();
}

void destroyAudioCapture(void* capture) {
    if (capture) {
        swift_destroyAudioCapture(capture);
    }
}

int startAudioCapture(void* capture, void(*callback)(const void* data, size_t size, void* context), void* context) {
    if (!capture || !callback) return -1;
    
    // Cast callback to match Swift signature
    auto swiftCallback = reinterpret_cast<void(*)(const void*, int, void*)>(callback);
    return swift_startAudioCapture(capture, swiftCallback, context);
}

int stopAudioCapture(void* capture) {
    if (!capture) return -1;
    return swift_stopAudioCapture(capture);
}

int isCapturing(void* capture) {
    if (!capture) return 0;
    return swift_isCapturing(capture);
}