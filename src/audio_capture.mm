//
//  audio_capture.mm
//  Node.js Native Addon for Desktop Audio Capture
//

#include <napi.h>
#include "swift-bridge.h"
#include <memory>
#include <iostream>

class AudioCaptureWrapper : public Napi::ObjectWrap<AudioCaptureWrapper> {
public:
    static Napi::Object Init(Napi::Env env, Napi::Object exports);
    AudioCaptureWrapper(const Napi::CallbackInfo& info);
    ~AudioCaptureWrapper();

private:
    static Napi::FunctionReference constructor;
    void* swiftCapture;
    Napi::ThreadSafeFunction tsfn;
    
    Napi::Value StartCapture(const Napi::CallbackInfo& info);
    Napi::Value StopCapture(const Napi::CallbackInfo& info);
    Napi::Value IsCapturing(const Napi::CallbackInfo& info);
    
    static void AudioCallback(const void* data, size_t size, void* context);
};

Napi::FunctionReference AudioCaptureWrapper::constructor;

Napi::Object AudioCaptureWrapper::Init(Napi::Env env, Napi::Object exports) {
    Napi::HandleScope scope(env);

    Napi::Function func = DefineClass(env, "AudioCapture", {
        InstanceMethod("startCapture", &AudioCaptureWrapper::StartCapture),
        InstanceMethod("stopCapture", &AudioCaptureWrapper::StopCapture),
        InstanceMethod("isCapturing", &AudioCaptureWrapper::IsCapturing),
    });

    constructor = Napi::Persistent(func);
    constructor.SuppressDestruct();

    exports.Set("AudioCapture", func);
    return exports;
}

AudioCaptureWrapper::AudioCaptureWrapper(const Napi::CallbackInfo& info) 
    : Napi::ObjectWrap<AudioCaptureWrapper>(info), swiftCapture(nullptr) {
    
    Napi::Env env = info.Env();
    Napi::HandleScope scope(env);
    
    // Create Swift audio capture instance
    swiftCapture = createAudioCapture();
    if (!swiftCapture) {
        Napi::TypeError::New(env, "Failed to create audio capture").ThrowAsJavaScriptException();
    }
}

AudioCaptureWrapper::~AudioCaptureWrapper() {
    if (swiftCapture) {
        stopAudioCapture(swiftCapture);
        destroyAudioCapture(swiftCapture);
        swiftCapture = nullptr;
    }
    
    if (tsfn) {
        tsfn.Release();
    }
}

Napi::Value AudioCaptureWrapper::StartCapture(const Napi::CallbackInfo& info) {
    Napi::Env env = info.Env();
    
    if (info.Length() < 1 || !info[0].IsFunction()) {
        Napi::TypeError::New(env, "Expected callback function").ThrowAsJavaScriptException();
        return env.Null();
    }
    
    // Create thread-safe function for audio callbacks
    tsfn = Napi::ThreadSafeFunction::New(
        env,
        info[0].As<Napi::Function>(),  // JavaScript callback
        "AudioCaptureCallback",         // Resource name
        0,                             // Max queue size (unlimited)
        1                              // Initial thread count
    );
    
    // Start Swift audio capture
    int result = startAudioCapture(swiftCapture, AudioCallback, this);
    
    return Napi::Boolean::New(env, result == 0);
}

Napi::Value AudioCaptureWrapper::StopCapture(const Napi::CallbackInfo& info) {
    Napi::Env env = info.Env();
    
    if (swiftCapture) {
        stopAudioCapture(swiftCapture);
    }
    
    if (tsfn) {
        tsfn.Release();
        tsfn = nullptr;
    }
    
    return Napi::Boolean::New(env, true);
}

Napi::Value AudioCaptureWrapper::IsCapturing(const Napi::CallbackInfo& info) {
    Napi::Env env = info.Env();
    
    bool capturing = swiftCapture && isCapturing(swiftCapture);
    return Napi::Boolean::New(env, capturing);
}

void AudioCaptureWrapper::AudioCallback(const void* data, size_t size, void* context) {
    AudioCaptureWrapper* wrapper = static_cast<AudioCaptureWrapper*>(context);
    if (!wrapper || !wrapper->tsfn) return;
    
    // Create a copy of the audio data
    auto audioData = std::make_unique<std::vector<uint8_t>>(
        static_cast<const uint8_t*>(data),
        static_cast<const uint8_t*>(data) + size
    );
    
    // Call JavaScript callback with audio data
    auto callback = [](Napi::Env env, Napi::Function jsCallback, std::vector<uint8_t>* data) {
        // Convert audio data to Node.js Buffer
        auto buffer = Napi::Buffer<uint8_t>::Copy(env, data->data(), data->size());
        jsCallback.Call({buffer});
    };
    
    wrapper->tsfn.BlockingCall(audioData.release(), callback);
}

// Initialize the addon
Napi::Object InitAll(Napi::Env env, Napi::Object exports) {
    return AudioCaptureWrapper::Init(env, exports);
}

NODE_API_MODULE(audio_capture, InitAll)