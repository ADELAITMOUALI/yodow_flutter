# Android Scoped Storage Migration Test Plan

## Overview
This document outlines the comprehensive testing plan for the Android scoped storage migration implementation.

## Test Environment Setup

### Required Devices/Emulators
1. **Android 10 (API 29)** - Primary target for scoped storage
2. **Android 11 (API 30)** - Additional scoped storage testing
3. **Android 12 (API 31)** - Latest scoped storage behavior
4. **Android 9 (API 28)** - Legacy storage testing
5. **Android 8.1 (API 27)** - Older legacy testing

### Test Scenarios

#### Phase 1: Basic Download Functionality
- [ ] **Test 1.1**: Download single video on Android 10+
  - Verify no storage permission prompt appears
  - Verify file appears in Downloads folder
  - Verify file is accessible via Downloads app

- [ ] **Test 1.2**: Download single video on Android 9 and below
  - Verify storage permission prompt appears
  - Verify user can grant/deny permission
  - Verify file appears in legacy Downloads directory

#### Phase 2: File Management
- [ ] **Test 2.1**: Duplicate file handling
  - Download same video twice
  - Verify second download gets suffix (e.g., `_1`)
  - Verify both files are accessible

- [ ] **Test 2.2**: Large file downloads
  - Download video >100MB
  - Verify no OutOfMemory errors
  - Verify download completes successfully

- [ ] **Test 2.3**: Playlist downloads
  - Download YouTube playlist
  - Verify all videos download to channel subfolder
  - Verify files appear in Downloads folder

#### Phase 3: Error Handling
- [ ] **Test 3.1**: Permission denied (Android 9)
  - Deny storage permission
  - Verify appropriate error message
  - Verify download fails gracefully

- [ ] **Test 3.2**: Insufficient storage
  - Simulate full storage
  - Verify error handling
  - Verify user-friendly error message

- [ ] **Test 3.3**: Network interruption
  - Interrupt download mid-process
  - Verify error handling
  - Verify partial files are cleaned up

#### Phase 4: UI and User Experience
- [ ] **Test 4.1**: Download notifications
  - Verify completion notifications appear
  - Verify notification text is generic (no file paths)
  - Verify notification actions work

- [ ] **Test 4.2**: Progress indicators
  - Verify download progress shows correctly
  - Verify progress updates in real-time
  - Verify progress resets after completion

- [ ] **Test 4.3**: Queue management
  - Add multiple downloads to queue
  - Verify queue displays correctly
  - Verify completed downloads show success state

#### Phase 5: Edge Cases
- [ ] **Test 5.1**: Special characters in filenames
  - Download video with special characters
  - Verify filename sanitization
  - Verify file saves successfully

- [ ] **Test 5.2**: Screen rotation during download
  - Rotate device during active download
  - Verify download continues
  - Verify UI state persists

- [ ] **Test 5.3**: App lifecycle during download
  - Minimize app during download
  - Verify download continues in background
  - Verify progress updates when app is restored

#### Phase 6: Migration Testing
- [ ] **Test 6.1**: Existing path migration
  - Install app with old storage path
  - Verify migration to new Downloads directory
  - Verify existing downloads remain accessible

- [ ] **Test 6.2**: Custom download path
  - Set custom download path in settings
  - Verify downloads go to custom location
  - Verify scoped storage still applies

## Expected Results

### Android 10+ (API 29+)
- ✅ No storage permission prompts
- ✅ Files saved to Downloads folder via MediaStore
- ✅ Files accessible via Downloads app
- ✅ Proper MIME type detection
- ✅ Duplicate file handling with suffixes

### Android 9 and below (API 28-)
- ✅ Storage permission prompts appear
- ✅ Files saved to legacy external storage
- ✅ Permission can be granted/denied
- ✅ Fallback to File API works

### All Versions
- ✅ Error handling is graceful
- ✅ UI provides clear feedback
- ✅ Notifications are informative
- ✅ No file path exposure in UI

## Testing Commands

### Build and Install
```bash
# Build for testing
flutter build apk --debug

# Install on device
adb install build/app/outputs/apk/debug/app-debug.apk
```

### Log Monitoring
```bash
# Monitor Android logs for storage operations
adb logcat | grep -E "(YoDowStorage|MediaStore|Download)"

# Monitor Flutter logs
flutter logs
```

### Storage Verification
```bash
# Check Downloads directory contents
adb shell ls -la /storage/emulated/0/Download/

# Check app-specific directories
adb shell ls -la /storage/emulated/0/Android/data/com.yodow.yodow/
```

## Success Criteria

1. **Functional Requirements**
   - [ ] Downloads work on all Android versions
   - [ ] Files are accessible in Downloads folder
   - [ ] No permission prompts on Android 10+
   - [ ] Proper error handling for all scenarios

2. **User Experience**
   - [ ] Clear progress indicators
   - [ ] Informative notifications
   - [ ] No technical file paths shown to users
   - [ ] Smooth app lifecycle handling

3. **Technical Requirements**
   - [ ] Proper MediaStore usage on Android 10+
   - [ ] Fallback to legacy storage on older versions
   - [ ] No crashes or data loss
   - [ ] Efficient memory usage

## Post-Testing Actions

1. **Bug Tracking**: Document any issues found during testing
2. **Performance Analysis**: Monitor memory usage and download speeds
3. **User Feedback**: Collect feedback on the new download experience
4. **Documentation**: Update user documentation if needed

## Notes

- Test on both physical devices and emulators
- Verify behavior with different file types (mp4, webm, m4a)
- Test with various video lengths and qualities
- Ensure notifications work with Do Not Disturb mode
- Verify behavior when Downloads folder is full or read-only
4. **Android 9 (API 28)** - Legacy storage testing
5. **Android 8.1 (API 27)** - Older legacy testing

### Test Scenarios

#### Phase 1: Basic Download Functionality
- [ ] **Test 1.1**: Download single video on Android 10+
  - Verify no storage permission prompt appears
  - Verify file appears in Downloads folder
  - Verify file is accessible via Downloads app

- [ ] **Test 1.2**: Download single video on Android 9 and below
  - Verify storage permission prompt appears
  - Verify user can grant/deny permission
  - Verify file appears in legacy Downloads directory

#### Phase 2: File Management
- [ ] **Test 2.1**: Duplicate file handling
  - Download same video twice
  - Verify second download gets suffix (e.g., `_1`)
  - Verify both files are accessible

- [ ] **Test 2.2**: Large file downloads
  - Download video >100MB
  - Verify no OutOfMemory errors
  - Verify download completes successfully

- [ ] **Test 2.3**: Playlist downloads
  - Download YouTube playlist
  - Verify all videos download to channel subfolder
  - Verify files appear in Downloads folder

#### Phase 3: Error Handling
- [ ] **Test 3.1**: Permission denied (Android 9)
  - Deny storage permission
  - Verify appropriate error message
  - Verify download fails gracefully

- [ ] **Test 3.2**: Insufficient storage
  - Simulate full storage
  - Verify error handling
  - Verify user-friendly error message

- [ ] **Test 3.3**: Network interruption
  - Interrupt download mid-process
  - Verify error handling
  - Verify partial files are cleaned up

#### Phase 4: UI and User Experience
- [ ] **Test 4.1**: Download notifications
  - Verify completion notifications appear
  - Verify notification text is generic (no file paths)
  - Verify notification actions work

- [ ] **Test 4.2**: Progress indicators
  - Verify download progress shows correctly
  - Verify progress updates in real-time
  - Verify progress resets after completion

- [ ] **Test 4.3**: Queue management
  - Add multiple downloads to queue
  - Verify queue displays correctly
  - Verify completed downloads show success state

#### Phase 5: Edge Cases
- [ ] **Test 5.1**: Special characters in filenames
  - Download video with special characters
  - Verify filename sanitization
  - Verify file saves successfully

- [ ] **Test 5.2**: Screen rotation during download
  - Rotate device during active download
  - Verify download continues
  - Verify UI state persists

- [ ] **Test 5.3**: App lifecycle during download
  - Minimize app during download
  - Verify download continues in background
  - Verify progress updates when app is restored

#### Phase 6: Migration Testing
- [ ] **Test 6.1**: Existing path migration
  - Install app with old storage path
  - Verify migration to new Downloads directory
  - Verify existing downloads remain accessible

- [ ] **Test 6.2**: Custom download path
  - Set custom download path in settings
  - Verify downloads go to custom location
  - Verify scoped storage still applies

## Expected Results

### Android 10+ (API 29+)
- ✅ No storage permission prompts
- ✅ Files saved to Downloads folder via MediaStore
- ✅ Files accessible via Downloads app
- ✅ Proper MIME type detection
- ✅ Duplicate file handling with suffixes

### Android 9 and below (API 28-)
- ✅ Storage permission prompts appear
- ✅ Files saved to legacy external storage
- ✅ Permission can be granted/denied
- ✅ Fallback to File API works

### All Versions
- ✅ Error handling is graceful
- ✅ UI provides clear feedback
- ✅ Notifications are informative
- ✅ No file path exposure in UI

## Testing Commands

### Build and Install
```bash
# Build for testing
flutter build apk --debug

# Install on device
adb install build/app/outputs/apk/debug/app-debug.apk
```

### Log Monitoring
```bash
# Monitor Android logs for storage operations
adb logcat | grep -E "(YoDowStorage|MediaStore|Download)"

# Monitor Flutter logs
flutter logs
```

### Storage Verification
```bash
# Check Downloads directory contents
adb shell ls -la /storage/emulated/0/Download/

# Check app-specific directories
adb shell ls -la /storage/emulated/0/Android/data/com.yodow.yodow/
```

## Success Criteria

1. **Functional Requirements**
   - [ ] Downloads work on all Android versions
   - [ ] Files are accessible in Downloads folder
   - [ ] No permission prompts on Android 10+
   - [ ] Proper error handling for all scenarios

2. **User Experience**
   - [ ] Clear progress indicators
   - [ ] Informative notifications
   - [ ] No technical file paths shown to users
   - [ ] Smooth app lifecycle handling

3. **Technical Requirements**
   - [ ] Proper MediaStore usage on Android 10+
   - [ ] Fallback to legacy storage on older versions
   - [ ] No crashes or data loss
   - [ ] Efficient memory usage

## Post-Testing Actions

1. **Bug Tracking**: Document any issues found during testing
2. **Performance Analysis**: Monitor memory usage and download speeds
3. **User Feedback**: Collect feedback on the new download experience
4. **Documentation**: Update user documentation if needed

## Notes

- Test on both physical devices and emulators
- Verify behavior with different file types (mp4, webm, m4a)
- Test with various video lengths and qualities
- Ensure notifications work with Do Not Disturb mode
- Verify behavior when Downloads folder is full or read-only4. **Android 9 (API 28)** - Legacy storage testing
5. **Android 8.1 (API 27)** - Older legacy testing

### Test Scenarios

#### Phase 1: Basic Download Functionality
- [ ] **Test 1.1**: Download single video on Android 10+
  - Verify no storage permission prompt appears
  - Verify file appears in Downloads folder
  - Verify file is accessible via Downloads app

- [ ] **Test 1.2**: Download single video on Android 9 and below
  - Verify storage permission prompt appears
  - Verify user can grant/deny permission
  - Verify file appears in legacy Downloads directory

#### Phase 2: File Management
- [ ] **Test 2.1**: Duplicate file handling
  - Download same video twice
  - Verify second download gets suffix (e.g., `_1`)
  - Verify both files are accessible

- [ ] **Test 2.2**: Large file downloads
  - Download video >100MB
  - Verify no OutOfMemory errors
  - Verify download completes successfully

- [ ] **Test 2.3**: Playlist downloads
  - Download YouTube playlist
  - Verify all videos download to channel subfolder
  - Verify files appear in Downloads folder

#### Phase 3: Error Handling
- [ ] **Test 3.1**: Permission denied (Android 9)
  - Deny storage permission
  - Verify appropriate error message
  - Verify download fails gracefully

- [ ] **Test 3.2**: Insufficient storage
  - Simulate full storage
  - Verify error handling
  - Verify user-friendly error message

- [ ] **Test 3.3**: Network interruption
  - Interrupt download mid-process
  - Verify error handling
  - Verify partial files are cleaned up

#### Phase 4: UI and User Experience
- [ ] **Test 4.1**: Download notifications
  - Verify completion notifications appear
  - Verify notification text is generic (no file paths)
  - Verify notification actions work

- [ ] **Test 4.2**: Progress indicators
  - Verify download progress shows correctly
  - Verify progress updates in real-time
  - Verify progress resets after completion

- [ ] **Test 4.3**: Queue management
  - Add multiple downloads to queue
  - Verify queue displays correctly
  - Verify completed downloads show success state

#### Phase 5: Edge Cases
- [ ] **Test 5.1**: Special characters in filenames
  - Download video with special characters
  - Verify filename sanitization
  - Verify file saves successfully

- [ ] **Test 5.2**: Screen rotation during download
  - Rotate device during active download
  - Verify download continues
  - Verify UI state persists

- [ ] **Test 5.3**: App lifecycle during download
  - Minimize app during download
  - Verify download continues in background
  - Verify progress updates when app is restored

#### Phase 6: Migration Testing
- [ ] **Test 6.1**: Existing path migration
  - Install app with old storage path
  - Verify migration to new Downloads directory
  - Verify existing downloads remain accessible

- [ ] **Test 6.2**: Custom download path
  - Set custom download path in settings
  - Verify downloads go to custom location
  - Verify scoped storage still applies

## Expected Results

### Android 10+ (API 29+)
- ✅ No storage permission prompts
- ✅ Files saved to Downloads folder via MediaStore
- ✅ Files accessible via Downloads app
- ✅ Proper MIME type detection
- ✅ Duplicate file handling with suffixes

### Android 9 and below (API 28-)
- ✅ Storage permission prompts appear
- ✅ Files saved to legacy external storage
- ✅ Permission can be granted/denied
- ✅ Fallback to File API works

### All Versions
- ✅ Error handling is graceful
- ✅ UI provides clear feedback
- ✅ Notifications are informative
- ✅ No file path exposure in UI

## Testing Commands

### Build and Install
```bash
# Build for testing
flutter build apk --debug

# Install on device
adb install build/app/outputs/apk/debug/app-debug.apk
```

### Log Monitoring
```bash
# Monitor Android logs for storage operations
adb logcat | grep -E "(YoDowStorage|MediaStore|Download)"

# Monitor Flutter logs
flutter logs
```

### Storage Verification
```bash
# Check Downloads directory contents
adb shell ls -la /storage/emulated/0/Download/

# Check app-specific directories
adb shell ls -la /storage/emulated/0/Android/data/com.yodow.yodow/
```

## Success Criteria

1. **Functional Requirements**
   - [ ] Downloads work on all Android versions
   - [ ] Files are accessible in Downloads folder
   - [ ] No permission prompts on Android 10+
   - [ ] Proper error handling for all scenarios

2. **User Experience**
   - [ ] Clear progress indicators
   - [ ] Informative notifications
   - [ ] No technical file paths shown to users
   - [ ] Smooth app lifecycle handling

3. **Technical Requirements**
   - [ ] Proper MediaStore usage on Android 10+
   - [ ] Fallback to legacy storage on older versions
   - [ ] No crashes or data loss
   - [ ] Efficient memory usage

## Post-Testing Actions

1. **Bug Tracking**: Document any issues found during testing
2. **Performance Analysis**: Monitor memory usage and download speeds
3. **User Feedback**: Collect feedback on the new download experience
4. **Documentation**: Update user documentation if needed

## Notes

- Test on both physical devices and emulators
- Verify behavior with different file types (mp4, webm, m4a)
- Test with various video lengths and qualities
- Ensure notifications work with Do Not Disturb mode
