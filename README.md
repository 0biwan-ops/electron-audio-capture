# Electron Desktop Audio Capture (Swift)

A high-performance Swift-based Node.js native module for capturing desktop audio in Electron apps on macOS.

## Features

✅ **Native Swift Performance** - Uses ScreenCaptureKit for optimal performance  
✅ **Real-time Audio Streaming** - Low-latency audio capture  
✅ **Electron Integration** - Direct Node.js module integration  
✅ **System Audio** - Captures all desktop audio (apps, music, etc.)  
✅ **Minimal Overhead** - Native code performance  

## Installation

```bash
npm install
npm run build
```

## Requirements

- macOS 12.3+ (for ScreenCaptureKit)
- Node.js 16+
- Xcode Command Line Tools

## Usage

### Basic Usage

```javascript
const DesktopAudioCapture = require('electron-audio-capture');

const audioCapture = new DesktopAudioCapture();

// Start capturing desktop audio
await audioCapture.startCapture((audioBuffer) => {
    console.log(`Received ${audioBuffer.length} bytes of audio`);
    // Process audio data here
});

// Stop capture
audioCapture.stopCapture();
```

### Electron Integration

**Main Process:**
```javascript
const { ipcMain } = require('electron');
const DesktopAudioCapture = require('electron-audio-capture');

const audioCapture = new DesktopAudioCapture();

ipcMain.handle('start-desktop-audio', async () => {
    return await audioCapture.startCapture((audioBuffer) => {
        // Send to renderer or process audio
        mainWindow.webContents.send('audio-data', audioBuffer);
    });
});

ipcMain.handle('stop-desktop-audio', () => {
    return audioCapture.stopCapture();
});
```

**Renderer Process:**
```javascript
const { ipcRenderer } = require('electron');

// Start desktop audio capture
const success = await ipcRenderer.invoke('start-desktop-audio');

// Listen for audio data
ipcRenderer.on('audio-data', (event, audioBuffer) => {
    // Process audio in renderer
    console.log('Received audio:', audioBuffer.length, 'bytes');
});

// Stop capture
await ipcRenderer.invoke('stop-desktop-audio');
```

## API

### `new DesktopAudioCapture()`
Creates a new audio capture instance.

### `startCapture(callback): Promise<boolean>`
- **callback**: `(audioBuffer: Buffer) => void` - Called with audio data
- **Returns**: Promise resolving to success status

### `stopCapture(): boolean`
- **Returns**: Success status

### `isCapturing(): boolean`
- **Returns**: Current capture status

## Audio Format

The captured audio is in **PCM Float32** format:
- **Sample Rate**: 48kHz (or source rate)
- **Channels**: Stereo (2 channels)
- **Bit Depth**: 32-bit float
- **Endianness**: Native (little-endian on Intel/Apple Silicon)

## Permissions

The app requires **Screen Recording** permission to capture desktop audio on macOS. The module will automatically request permission when needed.

## Architecture

```
Electron App → Node.js Addon → Swift Bridge → ScreenCaptureKit → Desktop Audio
```

## Performance

- **Low Latency**: Direct Swift → C++ → Node.js pipeline
- **High Throughput**: Optimized for real-time audio streaming
- **Memory Efficient**: Zero-copy audio data transfer where possible
- **Native Performance**: Swift + ScreenCaptureKit optimization

## Example Use Cases

1. **Audio Recording Apps** - Capture system audio for recording
2. **Audio Analysis** - Real-time audio visualization/analysis
3. **Streaming Applications** - Include desktop audio in streams
4. **Audio Processing** - Apply effects to system audio
5. **Audio Monitoring** - Monitor and route desktop audio

## Building

```bash
# Install dependencies
npm install

# Build native module
npm run build

# Test
node example.js
```

## License

MIT