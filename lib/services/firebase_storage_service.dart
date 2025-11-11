// lib/services/firebase_storage_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../models/water_intake.dart';

class FirebaseStorageService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _userId => _auth.currentUser?.uid;

  // Save intake
  Future<void> saveIntake(WaterIntake intake) async {
    if (_userId == null) return;

    final date = DateFormat('yyyy-MM-dd').format(intake.date);
    await _firestore
        .collection('users')
        .doc(_userId)
        .collection('intakes')
        .doc(date)
        .set(intake.toJson());
  }

  // Get today's intake
  Future<WaterIntake?> getIntake() async {
    if (_userId == null) return null;

    final date = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final doc = await _firestore
        .collection('users')
        .doc(_userId)
        .collection('intakes')
        .doc(date)
        .get();

    if (doc.exists) {
      return WaterIntake.fromJson(doc.data()!);
    }
    return null;
  }

  // Get weekly data
  Future<List<WaterIntake>> getWeeklyData() async {
    if (_userId == null) return [];

    final sevenDaysAgo = DateTime.now().subtract(Duration(days: 7));
    final snapshot = await _firestore
        .collection('users')
        .doc(_userId)
        .collection('intakes')
        .where('date', isGreaterThanOrEqualTo: sevenDaysAgo.toIso8601String())
        .get();

    return snapshot.docs.map((doc) => WaterIntake.fromJson(doc.data())).toList();
  }

  // Save settings
  Future<void> saveDailyGoal(int goal) async {
    if (_userId == null) return;
    await _firestore.collection('users').doc(_userId).set({
      'dailyGoal': goal,
    }, SetOptions(merge: true));
  }

  Future<int> getDailyGoal() async {
    if (_userId == null) return 2000;
    final doc = await _firestore.collection('users').doc(_userId).get();
    return doc.data()?['dailyGoal'] ?? 2000;
  }
}