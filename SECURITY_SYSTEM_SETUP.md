# 🔒 Security System Integration Setup Guide

This guide will help you set up the complete security system with Flutter frontend and Flask backend integration.

## 📋 Prerequisites

- Python 3.8+ with virtual environment
- Flutter SDK
- Webcam/camera
- Firebase project (already configured)

## 🚀 Quick Start

### 1. Start the Flask Backend

```bash
# Navigate to the hardware directory
cd app/hardware

# Activate your virtual environment (if using one)
# source venv/bin/activate  # Linux/Mac
# venv\Scripts\activate     # Windows

# Install dependencies (if not already installed)
pip install flask opencv-python face-recognition pyrebase4 requests

# Start the Flask server
python flask_backend.py
```

**Expected Output:**
```
Loaded 3 known faces.
 * Running on all addresses (0.0.0.0)
 * Running on http://127.0.0.1:5000
 * Running on http://172.22.1.20:5000
```

### 2. Test the Backend

```bash
# Run the integration test
python test_integration.py
```

**Expected Output:**
```
🔍 Testing Flask Backend Integration...
==================================================

1. Testing Security Status...
✅ Security Status: ON
✅ Known Faces Count: 3

2. Testing Get Faces...
✅ Faces API: success
✅ Total Faces: 3
📋 Known Faces:
   - John Doe (ID: -NxYz123)
   - Jane Smith (ID: -NxYz124)
   - Bob Wilson (ID: -NxYz125)

3. Testing Security Toggle...
✅ Security OFF command sent
✅ Security ON command sent

4. Testing Video Feed...
✅ Video Feed endpoint exists (timeout expected for streaming)

==================================================
🎯 Integration Test Complete!
```

### 3. Start the Flutter App

```bash
# Navigate to the app directory
cd app

# Get dependencies
flutter pub get

# Run the app
flutter run -d chrome
```

### 4. Access the Security System

1. **Login** to your Flutter app
2. **Click** the "Security System" card on the dashboard
3. **View** the live camera feed with face recognition
4. **Toggle** the security system on/off using the button

## 🎯 Features

### ✅ What's Working

- **Live Camera Feed**: Real-time video streaming from your webcam
- **Face Recognition**: Automatic detection and identification of known faces
- **Security Controls**: Toggle security system on/off
- **Face Management**: Add/remove faces through the Flutter interface
- **User Management**: Admin controls for user management
- **Firebase Integration**: All data stored in Firebase Realtime Database

### 🎨 UI Features

- **Green Bounding Boxes**: Known faces (recognized)
- **Red Bounding Boxes**: Unknown faces (not in database)
- **Real-time Status**: Security system status indicator
- **Responsive Design**: Works on desktop and mobile
- **Modern UI**: Beautiful gradient design with animations

## 🔧 Configuration

### Camera Settings

The Flask backend is configured for optimal performance:

```python
# Camera settings in flask_backend.py
video_capture = cv2.VideoCapture(0, cv2.CAP_DSHOW)  # Windows DirectShow
video_capture.set(cv2.CAP_PROP_FRAME_WIDTH, 640)
video_capture.set(cv2.CAP_PROP_FRAME_HEIGHT, 480)
video_capture.set(cv2.CAP_PROP_FPS, 30)
```

### Face Recognition Settings

```python
# Performance settings
process_every_n_frames = 1  # Process every frame
tolerance = 0.5  # Recognition tolerance (0.5 = more lenient)
```

### Network Configuration

- **Flask Backend**: `http://localhost:5000`
- **Flutter Frontend**: `http://localhost:3000` (or whatever port Flutter uses)

## 🐛 Troubleshooting

### Camera Not Working

1. **Check camera index**: Try different indices (0, 1, 2, 3)
2. **Windows users**: Make sure DirectShow backend is used
3. **Camera permissions**: Ensure camera access is granted

### Face Recognition Issues

1. **No faces detected**: Check if faces are properly loaded from Firebase
2. **False positives/negatives**: Adjust tolerance in `flask_backend.py`
3. **Performance issues**: Increase `process_every_n_frames` to skip frames

### Connection Issues

1. **Flutter can't connect to Flask**: Ensure Flask is running on port 5000
2. **CORS issues**: Flask backend handles CORS automatically
3. **Network errors**: Check firewall settings

## 📱 API Endpoints

### Flask Backend Endpoints

- `GET /security/status` - Get security system status
- `POST /security/on` - Turn security system on
- `POST /security/off` - Turn security system off
- `GET /video_feed` - Live video stream
- `GET /faces` - Get all known faces

### Example API Usage

```bash
# Get security status
curl http://localhost:5000/security/status

# Turn security on
curl -X POST http://localhost:5000/security/on

# Get known faces
curl http://localhost:5000/faces
```

## 🔮 Next Steps

### Planned Features

1. **Arduino Integration**: Connect ultrasonic sensor, LCD, LED, buzzer
2. **Motion Detection**: Trigger camera only when motion is detected
3. **Alerts**: Email/SMS notifications for unknown faces
4. **Analytics**: Track access logs and statistics
5. **Mobile App**: Native mobile application

### IoT Components

- **Ultrasonic Sensor**: Detect presence
- **LCD Display**: Show status messages
- **RGB LED**: Visual indicators (green=known, red=unknown)
- **Buzzer**: Audio alerts for unknown faces

## 📞 Support

If you encounter any issues:

1. Check the console output for error messages
2. Verify all dependencies are installed
3. Ensure Firebase configuration is correct
4. Test individual components separately

## 🎉 Success!

Once everything is working, you'll have:

- ✅ Real-time face recognition
- ✅ Live camera monitoring
- ✅ Web-based controls
- ✅ User management system
- ✅ Firebase data persistence

Your security system is now fully integrated and ready to use! 🚀 