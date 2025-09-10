//
//  swift-bridge.h
//  Swift-Node.js Bridge Header
//

#ifndef swift_bridge_h
#define swift_bridge_h

#include <Foundation/Foundation.h>

// C interface for Swift audio capture
#ifdef __cplusplus
extern "C" {
#endif

// Audio capture functions
void* createAudioCapture(void);
void destroyAudioCapture(void* capture);
int startAudioCapture(void* capture, void(*callback)(const void* data, size_t size, void* context), void* context);
int stopAudioCapture(void* capture);
int isCapturing(void* capture);

#ifdef __cplusplus
}
#endif

#endif /* swift_bridge_h */