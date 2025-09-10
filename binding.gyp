{
  "targets": [
    {
      "target_name": "audio_capture",
      "sources": [
        "src/audio_capture.mm",
        "src/swift_bridge.mm"
      ],
      "include_dirs": [
        "<!(node -e \"require('node-addon-api').include\")",
        "src"
      ],
      "dependencies": [
        "node_modules/node-addon-api/node_addon_api.gyp:node_addon_api"
      ],
      "defines": ["NAPI_DISABLE_CPP_EXCEPTIONS"],
      "cflags!": ["-fno-exceptions"],
      "cflags_cc!": ["-fno-exceptions"],
      "xcode_settings": {
        "GCC_ENABLE_CPP_EXCEPTIONS": "YES",
        "CLANG_CXX_LIBRARY": "libc++",
        "MACOSX_DEPLOYMENT_TARGET": "11.0",
        "OTHER_CPLUSPLUSFLAGS": [
          "-std=c++17",
          "-stdlib=libc++"
        ],
        "OTHER_LDFLAGS": [
          "-framework", "AVFoundation",
          "-framework", "ScreenCaptureKit",
          "-framework", "CoreAudio",
          "-framework", "AudioToolbox",
          "-framework", "Foundation"
        ]
      },
      "conditions": [
        ["OS==\"mac\"", {
          "sources": ["src/AudioCaptureSwift.swift"],
          "xcode_settings": {
            "SWIFT_VERSION": "5.0",
            "CLANG_ENABLE_MODULES": "YES",
            "SWIFT_OBJC_BRIDGING_HEADER": "src/swift-bridge.h"
          }
        }]
      ]
    }
  ]
}