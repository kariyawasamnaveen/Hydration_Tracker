import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../models/water_intake.dart';

class FirebaseStorageService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _userId => _auth.currentUser?.uid;

  // Save intake to Firestore
  Future<void> saveIntake(WaterIntake intake) async {
    if (_userId == null) {
      print('❌ User not authenticated');
      return;
    }

    try {
      final date = DateFormat('yyyy-MM-dd').format(intake.date);
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('intakes')
          .doc(date)
          .set(intake.toJson(), SetOptions(merge: true));

      print('✅ Firestore saved: $date - ${intake.amount}ml');
    } catch (e) {
      print('❌ Firestore error: $e');
    }
  }

  // Get today's intake
  Future<WaterIntake?> getIntake() async {
    if (_userId == null) return null;

    try {
      final date = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final doc = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('intakes')
          .doc(date)
          .get();

      if (doc.exists && doc.data() != null) {
        return WaterIntake.fromJson(doc.data()!);
      }
      return null;
    } catch (e) {
      print('❌ Load error: $e');
      return null;
    }
  }

  // Get weekly data
  Future<List<WaterIntake>> getWeeklyData() async {
    if (_userId == null) return [];

    try {
      final sevenDaysAgo = DateTime.now().subtract(Duration(days: 6));
      final snapshot = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('intakes')
          .where('date', isGreaterThanOrEqualTo: sevenDaysAgo.toIso8601String())
          .orderBy('date', descending: false)
          .get();

      final intakes = snapshot.docs
          .map((doc) => WaterIntake.fromJson(doc.data()))
          .toList();

      // Fill missing days
      final result = <WaterIntake>[];
      for (int i = 6; i >= 0; i--) {
        final date = DateTime.now().subtract(Duration(days: i));
        final dateStr = DateFormat('yyyy-MM-dd').format(date);

        final existing = intakes.firstWhere(
              (item) => DateFormat('yyyy-MM-dd').format(item.date) == dateStr,
          orElse: () => WaterIntake(date: date, amount: 0, dailyGoal: 2000),
        );
        result.add(existing);
      }

      return result;
    } catch (e) {
      print('❌ Weekly load error: $e');
      return [];
    }
  }

  // Save daily goal
  Future<void> saveDailyGoal(int goal) async {
    if (_userId == null) return;
    try {
      await _firestore.collection('users').doc(_userId).set({
        'dailyGoal': goal,
      }, SetOptions(merge: true));
      print('✅ Goal saved: $goal ml');
    } catch (e) {
      print('❌ Goal error: $e');
    }
  }

  Future<int> getDailyGoal() async {
    if (_userId == null) return 2000;
    try {
      final doc = await _firestore.collection('users').doc(_userId).get();
      return doc.data()?['dailyGoal'] ?? 2000;
    } catch (e) {
      return 2000;
    }
  }

  // Save weight
  Future<void> saveWeight(double weight) async {
    if (_userId == null) return;
    try {
      await _firestore.collection('users').doc(_userId).set({
        'weight': weight,
      }, SetOptions(merge: true));
    } catch (e) {
      print('❌ Weight error: $e');
    }
  }

  Future<double> getWeight() async {
    if (_userId == null) return 70.0;
    try {
      final doc = await _firestore.collection('users').doc(_userId).get();
      return (doc.data()?['weight'] as num?)?.toDouble() ?? 70.0;
    } catch (e) {
      return 70.0;
    }
  }

  // Save activity level
  Future<void> saveActivityLevel(String level) async {
    if (_userId == null) return;
    try {
      await _firestore.collection('users').doc(_userId).set({
        'activityLevel': level,
      }, SetOptions(merge: true));
    } catch (e) {
      print('❌ Activity error: $e');
    }
  }

  Future<String> getActivityLevel() async {
    if (_userId == null) return 'Moderate';
    try {
      final doc = await _firestore.collection('users').doc(_userId).get();
      return doc.data()?['activityLevel'] ?? 'Moderate';
    } catch (e) {
      return 'Moderate';
    }
  }

  // Save gender
  Future<void> saveGender(String gender) async {
    if (_userId == null) return;
    try {
      await _firestore.collection('users').doc(_userId).set({
        'gender': gender,
      }, SetOptions(merge: true));
    } catch (e) {
      print('❌ Gender error: $e');
    }
  }

  Future<String> getGender() async {
    if (_userId == null) return 'Male';
    try {
      final doc = await _firestore.collection('users').doc(_userId).get();
      return doc.data()?['gender'] ?? 'Male';
    } catch (e) {
      return 'Male';
    }
  }

  // Save reminders enabled
  Future<void> saveRemindersEnabled(bool enabled) async {
    if (_userId == null) return;
    try {
      await _firestore.collection('users').doc(_userId).set({
        'remindersEnabled': enabled,
      }, SetOptions(merge: true));
    } catch (e) {
      print('❌ Reminders error: $e');
    }
  }

  Future<bool> getRemindersEnabled() async {
    if (_userId == null) return false;
    try {
      final doc = await _firestore.collection('users').doc(_userId).get();
      return doc.data()?['remindersEnabled'] ?? false;
    } catch (e) {
      return false;
    }
  }

  // Save reminder hours - NEW
  Future<void> saveReminderHours(List<int> hours) async {
    if (_userId == null) return;
    try {
      await _firestore.collection('users').doc(_userId).set({
        'reminderHours': hours,
      }, SetOptions(merge: true));
      print('✅ Reminder hours saved to Firebase');
    } catch (e) {
      print('❌ Error: $e');
    }
  }

  Future<List<int>> getReminderHours() async {
    if (_userId == null) return [8, 12, 18];
    try {
      final doc = await _firestore.collection('users').doc(_userId).get();
      final hours = doc.data()?['reminderHours'] as List?;
      return hours?.cast<int>() ?? [8, 12, 18];
    } catch (e) {
      return [8, 12, 18];
    }
  }
}