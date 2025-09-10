// Example usage in Electron app
const DesktopAudioCapture = require('./index');
const fs = require('fs');

// Create audio capture instance
const audioCapture = new DesktopAudioCapture();

// Example: Capture desktop audio for 10 seconds
async function captureDesktopAudio() {
    console.log('Starting desktop audio capture...');
    
    // Array to collect audio chunks
    const audioChunks = [];
    
    const success = await audioCapture.startCapture((audioBuffer) => {
        console.log(`Received audio chunk: ${audioBuffer.length} bytes`);
        audioChunks.push(audioBuffer);
        
        // You can process the audio data here:
        // - Stream to WebRTC
        // - Save to file
        // - Send to audio processing pipeline
        // - Real-time analysis
    });
    
    if (success) {
        console.log('✅ Desktop audio capture started successfully');
        
        // Capture for 10 seconds
        setTimeout(() => {
            audioCapture.stopCapture();
            console.log('🛑 Audio capture stopped');
            console.log(`Total chunks collected: ${audioChunks.length}`);
            
            // Optional: Save to file
            const allAudioData = Buffer.concat(audioChunks);
            fs.writeFileSync('desktop_audio.raw', allAudioData);
            console.log('💾 Audio saved to desktop_audio.raw');
        }, 10000);
        
    } else {
        console.error('❌ Failed to start desktop audio capture');
    }
}

// Example Electron main process integration
function integrateWithElectron() {
    const { ipcMain } = require('electron');
    
    // Handle IPC from renderer process
    ipcMain.handle('start-audio-capture', async () => {
        const success = await audioCapture.startCapture((audioBuffer) => {
            // Send audio data to renderer process
            // You can use IPC or WebSocket for real-time streaming
            console.log(`Audio chunk: ${audioBuffer.length} bytes`);
        });
        return success;
    });
    
    ipcMain.handle('stop-audio-capture', () => {
        return audioCapture.stopCapture();
    });
    
    ipcMain.handle('is-capturing-audio', () => {
        return audioCapture.isCapturing();
    });
}

// Run example
if (require.main === module) {
    captureDesktopAudio();
}

module.exports = {
    captureDesktopAudio,
    integrateWithElectron
};