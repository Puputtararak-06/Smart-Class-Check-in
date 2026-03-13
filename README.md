# Smart Class Check-in & Learning Reflection App

แอปเช็คชื่อเข้าเรียนด้วย GPS + QR และบันทึก Reflection ก่อน/หลังเรียน

## Tech Stack

- Flutter (Dart)
- Firebase Firestore
- geolocator (Location)
- mobile_scanner (QR Scanner)
- shared_preferences / uuid

## Dependencies ที่ตั้งค่าไว้แล้ว

ใน `pubspec.yaml` มีแพ็กเกจตาม PRD ครบแล้ว:

- `firebase_core`
- `cloud_firestore`
- `geolocator`
- `mobile_scanner`
- `shared_preferences`
- `uuid`

และได้ตั้งค่า permission พื้นฐานแล้ว:

- Android: internet, camera, coarse/fine location
- iOS: camera usage description, location usage description

## Setup เพื่อให้ Firebase ใช้งานได้จริง

> โค้ดโครงสร้างเดิมยังคงไว้ ไม่ได้เปลี่ยน flow ของหน้าจอ

1) ติดตั้ง dependency

```bash
flutter pub get
```

2) เชื่อม Firebase project (แนะนำใช้ FlutterFire CLI)

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

คำสั่งนี้จะสร้าง/ตั้งค่าไฟล์ที่จำเป็น เช่น `lib/firebase_options.dart`, `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`

3) ตรวจสอบโค้ด

```bash
flutter analyze
```

4) รันแอป

```bash
flutter run
```

## หมายเหตุ

- หากยังไม่ได้เชื่อม Firebase จริง การเรียก Firestore จะใช้งานไม่ได้ที่ runtime
- โปรเจกต์นี้เป็น MVP: ไม่มีระบบ Login/Auth ตาม PRD
