import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter/foundation.dart';
import '../models/checkin_model.dart';

class FirestoreService {
  final CollectionReference _col =
      FirebaseFirestore.instance.collection('checkins');

  Future<void> saveCheckin(CheckinModel data) async {
    await _col.doc(data.id).set(data.toMap());
  }

  Future<void> updateFinish({
    required String docId,
    required double finishLat,
    required double finishLng,
    required String learnedToday,
    required String feedback,
  }) async {
    await _col.doc(docId).update({
      'finishTime': DateTime.now().toIso8601String(),
      'finishLat': finishLat,
      'finishLng': finishLng,
      'learnedToday': learnedToday,
      'feedback': feedback,
    });
  }

  Future<Position> getLocation() async {
    // Web → Mock GPS
    if (kIsWeb) {
      return Position(
        latitude: 18.7883,
        longitude: 98.9853,
        timestamp: DateTime.now(),
        accuracy: 1.0,
        altitude: 0.0,
        altitudeAccuracy: 0.0,
        heading: 0.0,
        headingAccuracy: 0.0,
        speed: 0.0,
        speedAccuracy: 0.0,
      );
    }
    // Android → GPS จริง
    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    return await Geolocator.getCurrentPosition();
  }
}