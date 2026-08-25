# Nerofall Mobile

AI-powered cloud detection app using **YOLOv8n + TensorFlow Lite**. Built with Flutter for real-time, on-device cloud classification.

### Features
- 📸 Camera & Gallery input
- ☁️ Cloud classification (11 classes) with Top-5 predictions
- ⚡ On-device TFLite inference — works offline
- 📊 Confidence scores & clean result UI

### Tech Stack
Flutter, Dart, `tflite_flutter`, `image_picker`, `image`

### Getting Started
```bash
flutter pub get
flutter run
Model
- assets/model/best.tflite (YOLOv8n)
- assets/labels.txt
Build
flutter build apk --release