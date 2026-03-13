Smart Class Check-in & Learning Reflection App

Course: 1305216 Mobile Application Development
Student: [ใส่ชื่อ-รหัสนักศึกษา]
Firebase URL: https://smart-class-check-in.web.app
GitHub: https://github.com/Puputtararak-06/Smart-Class-Check-in


📋 Problem Statement
ระบบเช็คชื่อนักศึกษาแบบเดิมไม่สามารถยืนยันได้ว่านักศึกษาอยู่ในห้องเรียนจริง และไม่มีระบบที่ช่วยให้นักศึกษาสะท้อนการเรียนรู้ของตนเองได้อย่างเป็นระบบ
ระบบนี้แก้ปัญหาด้วย:

✅ ยืนยันการมาเรียนด้วย GPS Location + QR Code
✅ เก็บข้อมูล Pre/Post-class Reflection ของนักศึกษาในแต่ละคาบ


🚀 Features
Feature 1: Check-in (ก่อนเรียน)

บันทึก GPS Location อัตโนมัติ
สแกน QR Code เพื่อยืนยันห้องเรียน (validate ว่าเป็น QR check-in เท่านั้น)
กรอก Pre-class Reflection:

หัวข้อที่เรียนครั้งที่แล้ว
หัวข้อที่คาดว่าจะเรียนวันนี้
อารมณ์ก่อนเรียน (1–5)



Feature 2: Finish Class (หลังเรียน)

สแกน QR Code อีกครั้ง (validate ว่าเป็น QR finish เท่านั้น)
บันทึก GPS Location
กรอก Post-class Reflection:

สิ่งที่ได้เรียนรู้วันนี้
Feedback ต่อวิชา/อาจารย์



Feature 3: Data Storage

บันทึกข้อมูลทั้งหมดลง Firebase Firestore


🗂️ User Flow
[Launch App]
     │
     ▼
[Splash Screen] → เช็ค student_id ใน SharedPreferences
     │
     ├── ไม่มี → [Setup Screen] กรอกชื่อ + รหัสนักศึกษา
     │
     └── มี → [Home Screen]
                    │
                    ├──► [Check-in]
                    │         ├── รับ GPS อัตโนมัติ
                    │         ├── สแกน QR Code (validate CLASS-IT301-CHECKIN-2025)
                    │         ├── กรอก Pre-class Form
                    │         └── บันทึกลง Firestore ✅
                    │
                    └──► [Finish Class]
                              ├── รับ GPS อัตโนมัติ
                              ├── สแกน QR Code (validate CLASS-IT301-FINISH-2025)
                              ├── กรอก Post-class Form
                              └── Update ข้อมูลใน Firestore ✅

🗄️ Data Fields
Check-in Record
FieldTypeDescriptionidStringUUID ของ documentstudentIdStringรหัส - ชื่อนักศึกษาlat / lngDoubleGPS CoordinatescheckinTimeTimestampเวลาเช็คชื่อqrValueStringค่าจาก QR CodeprevTopicStringหัวข้อที่เรียนครั้งที่แล้วexpectedTopicStringหัวข้อที่คาดว่าจะเรียนmoodBeforeInt (1–5)อารมณ์ก่อนเรียน
Finish Class Record (update เพิ่มใน document เดิม)
FieldTypeDescriptionfinishTimeTimestampเวลาปิดคาบfinishLat / finishLngDoubleGPS ตอนจบคาบlearnedTodayStringสิ่งที่ได้เรียนรู้feedbackStringFeedback ต่ออาจารย์/วิชา

🛠️ Tech Stack
LayerTechnologyFrontend / MobileFlutter (Dart)DatabaseFirebase FirestoreAuthenticationSharedPreferences (device-based, MVP)Locationgeolocator packageQR Scannermobile_scanner packageDeploymentFirebase Hosting

⚙️ Setup & Run
Prerequisites

Flutter SDK
Firebase CLI (npm install -g firebase-tools)
Android Studio / VS Code

1. Clone repo
bashgit clone https://github.com/Puputtararak-06/Smart-Class-Check-in.git
cd Smart-Class-Check-in
2. Install dependencies
bashflutter pub get
3. Setup Firebase
ไฟล์ที่จำเป็นต้องสร้าง/ตั้งค่าเอง:

lib/firebase_options.dart
android/app/google-services.json
ios/Runner/GoogleService-Info.plist

4. Run app
bashflutter run
5. Build & Deploy
bashflutter build web --release
firebase deploy --only hosting

📁 Project Structure
lib/
├── main.dart                  # Entry point + routing
├── firebase_options.dart      # Firebase config
├── models/
│   └── checkin_model.dart     # Data model
├── screens/
│   ├── student_info_screen.dart  # Setup screen
│   ├── home_screen.dart          # Home
│   ├── checkin_screen.dart       # Check-in
│   └── finish_screen.dart        # Finish class
├── services/
│   └── firestore_service.dart    # Firebase + GPS service
└── widgets/
    └── mood_selector.dart        # Mood emoji widget
