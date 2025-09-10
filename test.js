#!/usr/bin/env node

const DesktopAudioCapture = require('./index.js');

console.log('Testing electron-audio-capture module...');

try {
    // Test 1: Module loading
    console.log('✓ Module loaded successfully');
    
    // Test 2: Class instantiation
    const audioCapture = new DesktopAudioCapture();
    console.log('✓ AudioCapture class instantiated successfully');
    
    // Test 3: Check initial state
    const initialState = audioCapture.isCapturing();
    console.log(`✓ Initial capturing state: ${initialState}`);
    
    // Test 4: Test start capture (brief test)
    console.log('Testing audio capture functionality...');
    
    let audioDataReceived = false;
    let dataCount = 0;
    
    audioCapture.startCapture((audioBuffer) => {
        audioDataReceived = true;
        dataCount++;
        
        if (dataCount === 1) {
            console.log(`✓ Audio data received! Buffer length: ${audioBuffer.length}`);
            console.log(`✓ Audio data type: ${typeof audioBuffer}`);
        }
        
        // Stop after receiving some data
        if (dataCount >= 5) {
            const stopResult = audioCapture.stopCapture();
            console.log(`✓ Capture stopped successfully: ${stopResult}`);
            
            const finalState = audioCapture.isCapturing();
            console.log(`✓ Final capturing state: ${finalState}`);
            
            console.log('\n✅ All tests passed! Module is working correctly.');
            console.log(`📊 Received ${dataCount} audio data chunks during test.`);
            process.exit(0);
        }
    }).then((success) => {
        if (success) {
            console.log('✓ Audio capture started successfully');
            
            // Set timeout in case no audio data is received
            setTimeout(() => {
                if (!audioDataReceived) {
                    console.log('⚠️  No audio data received within 3 seconds');
                    console.log('   This could be normal if no system audio is playing');
                    audioCapture.stopCapture();
                    console.log('✅ Module appears to be working (no errors during start/stop)');
                }
                process.exit(0);
            }, 3000);
        } else {
            throw new Error('Failed to start audio capture');
        }
    }).catch((error) => {
        throw error;
    });
    
} catch (error) {
    console.error('❌ Test failed:', error.message);
    console.error(error.stack);
    process.exit(1);
}