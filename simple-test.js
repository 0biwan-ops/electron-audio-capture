#!/usr/bin/env node

console.log('Testing basic module loading...');

try {
    // Test module loading
    const DesktopAudioCapture = require('./index.js');
    console.log('✓ Module loaded successfully');
    
    // Test instantiation
    const audioCapture = new DesktopAudioCapture();
    console.log('✓ AudioCapture class instantiated');
    
    // Test basic methods exist
    console.log('✓ isCapturing method exists:', typeof audioCapture.isCapturing === 'function');
    console.log('✓ startCapture method exists:', typeof audioCapture.startCapture === 'function');
    console.log('✓ stopCapture method exists:', typeof audioCapture.stopCapture === 'function');
    
    // Check initial state
    const isCapturing = audioCapture.isCapturing();
    console.log('✓ Initial capturing state:', isCapturing);
    
    console.log('\n✅ Basic module test passed! The native module loaded successfully.');
    
} catch (error) {
    console.error('❌ Test failed:', error.message);
    console.error('Stack:', error.stack);
    process.exit(1);
}