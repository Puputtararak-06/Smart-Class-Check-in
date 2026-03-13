class CheckinModel {
  final String id;
  final String studentId;

  // GPS
  final double lat;
  final double lng;

  // เวลา
  final DateTime checkinTime;

  // QR
  final String qrValue;

  // Pre-class Form
  final String prevTopic;
  final String expectedTopic;
  final int moodBefore;

  // Post-class Form (optional ตอน check-in)
  final DateTime? finishTime;
  final double? finishLat;
  final double? finishLng;
  final String? learnedToday;
  final String? feedback;

  CheckinModel({
    required this.id,
    required this.studentId,
    required this.lat,
    required this.lng,
    required this.checkinTime,
    required this.qrValue,
    required this.prevTopic,
    required this.expectedTopic,
    required this.moodBefore,
    this.finishTime,
    this.finishLat,
    this.finishLng,
    this.learnedToday,
    this.feedback,
  });

  // แปลงเป็น Map เพื่อส่งไป Firebase
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'studentId': studentId,
      'lat': lat,
      'lng': lng,
      'checkinTime': checkinTime.toIso8601String(),
      'qrValue': qrValue,
      'prevTopic': prevTopic,
      'expectedTopic': expectedTopic,
      'moodBefore': moodBefore,
      'finishTime': finishTime?.toIso8601String(),
      'finishLat': finishLat,
      'finishLng': finishLng,
      'learnedToday': learnedToday,
      'feedback': feedback,
    };
  }
}