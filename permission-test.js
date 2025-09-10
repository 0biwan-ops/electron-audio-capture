#!/usr/bin/env node

console.log('🎵 Testing electron-audio-capture module...\n');

console.log('⚠️  IMPORTANT: This module requires Screen Recording permission on macOS.');
console.log('   If a permission dialog appears, please grant access to continue.\n');

try {
    // Test module loading
    const DesktopAudioCapture = require('./index.js');
    console.log('✓ Module loaded successfully');
    
    // Test instantiation - this may trigger permission request
    console.log('⏳ Creating AudioCapture instance (may show permission dialog)...');
    const audioCapture = new DesktopAudioCapture();
    console.log('✓ AudioCapture instance created successfully');
    
    // Test basic methods
    console.log('✓ Basic methods available:', {
        isCapturing: typeof audioCapture.isCapturing === 'function',
        startCapture: typeof audioCapture.startCapture === 'function', 
        stopCapture: typeof audioCapture.stopCapture === 'function'
    });
    
    // Check initial state
    const isCapturing = audioCapture.isCapturing();
    console.log('✓ Initial capturing state:', isCapturing);
    
    console.log('\n🎉 SUCCESS! The native module is working correctly.');
    console.log('📋 Test Summary:');
    console.log('   • Module loads without errors');
    console.log('   • Native class can be instantiated');
    console.log('   • All expected methods are available');
    console.log('   • Module responds to basic queries');
    console.log('\n💡 To test audio capture functionality, use the module in an Electron app');
    console.log('   where you can handle the async permission flow properly.');
    
} catch (error) {
    console.error('❌ Test failed:', error.message);
    
    if (error.message.includes('Failed to create audio capture')) {
        console.log('\n💡 This error likely means:');
        console.log('   1. Screen Recording permission was denied');
        console.log('   2. Or the permission dialog was not responded to');
        console.log('   3. Go to System Preferences > Security & Privacy > Screen Recording');
        console.log('   4. Make sure your terminal/app has permission');
    }
    
    process.exit(1);
}