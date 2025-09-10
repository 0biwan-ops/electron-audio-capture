const audioCaptureNative = require('./build/Release/audio_capture.node');

class DesktopAudioCapture {
    constructor() {
        this.audioCapture = new audioCaptureNative.AudioCapture();
        this.onAudioData = null;
    }
    
    /**
     * Start capturing desktop audio
     * @param {Function} callback - Called with audio data: (audioBuffer) => {}
     * @returns {Promise<boolean>} - Success status
     */
    async startCapture(callback) {
        if (typeof callback !== 'function') {
            throw new Error('Callback must be a function');
        }
        
        this.onAudioData = callback;
        
        return new Promise((resolve) => {
            const success = this.audioCapture.startCapture((audioBuffer) => {
                if (this.onAudioData) {
                    this.onAudioData(audioBuffer);
                }
            });
            resolve(success);
        });
    }
    
    /**
     * Stop capturing desktop audio
     * @returns {boolean} - Success status
     */
    stopCapture() {
        const result = this.audioCapture.stopCapture();
        this.onAudioData = null;
        return result;
    }
    
    /**
     * Check if currently capturing
     * @returns {boolean} - Capturing status
     */
    isCapturing() {
        return this.audioCapture.isCapturing();
    }
}

module.exports = DesktopAudioCapture;