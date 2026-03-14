import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:intl/intl.dart';
import '../models/water_intake.dart';

class LocalStorageService {
  static const String _keyIntake = 'water_intake';
  static const String _keyWeekly = 'weekly_data';
  static const String _keyGoal = 'daily_goal';
  static const String _keyWeight = 'weight';
  static const String _keyActivity = 'activity_level';
  static const String _keyGender = 'gender';
  static const String _keyReminders = 'reminders_enabled';
  static const String _keyReminderHours = 'reminder_hours';

  // Save today's intake
  Future<void> saveIntake(WaterIntake intake) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyIntake, json.encode(intake.toJson()));
      print('✅ Data saved: ${intake.amount}ml');

      // Also save to weekly data
      await _saveToWeeklyData(intake);
    } catch (e) {
      print('❌ Save error: $e');
    }
  }

  // Get today's intake
  Future<WaterIntake?> getIntake() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString(_keyIntake);
      if (data == null) {
        print('ℹ️ No saved data found');
        return null;
      }
      print('✅ Data loaded: $data');
      return WaterIntake.fromJson(json.decode(data));
    } catch (e) {
      print('❌ Load error: $e');
      return null;
    }
  }

  // Clear today's intake
  Future<void> clearIntake() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyIntake);
      print('✅ Data cleared');
    } catch (e) {
      print('❌ Clear error: $e');
    }
  }

  // Save to weekly data
  Future<void> _saveToWeeklyData(WaterIntake intake) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final weeklyJson = prefs.getString(_keyWeekly);

      List<WaterIntake> weeklyData = [];
      if (weeklyJson != null) {
        final List<dynamic> decoded = json.decode(weeklyJson);
        weeklyData = decoded.map((e) => WaterIntake.fromJson(e)).toList();
      }

      // Remove data older than 7 days
      final sevenDaysAgo = DateTime.now().subtract(Duration(days: 7));
      weeklyData.removeWhere((item) => item.date.isBefore(sevenDaysAgo));

      // Update or add today's data
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final todayDate = DateFormat('yyyy-MM-dd').format(intake.date);

      final existingIndex = weeklyData.indexWhere(
            (item) => DateFormat('yyyy-MM-dd').format(item.date) == todayDate,
      );

      if (existingIndex != -1) {
        weeklyData[existingIndex] = intake;
      } else {
        weeklyData.add(intake);
      }

      // Sort by date
      weeklyData.sort((a, b) => a.date.compareTo(b.date));

      // Save back
      final encoded = json.encode(weeklyData.map((e) => e.toJson()).toList());
      await prefs.setString(_keyWeekly, encoded);
      print('✅ Weekly data updated: ${weeklyData.length} days');
    } catch (e) {
      print('❌ Weekly save error: $e');
    }
  }

  // Get weekly data (last 7 days)
  Future<List<WaterIntake>> getWeeklyData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final weeklyJson = prefs.getString(_keyWeekly);

      if (weeklyJson == null) {
        print('ℹ️ No weekly data found');
        return [];
      }

      final List<dynamic> decoded = json.decode(weeklyJson);
      final weeklyData = decoded.map((e) => WaterIntake.fromJson(e)).toList();

      // Ensure we have last 7 days (fill missing days with 0)
      final result = <WaterIntake>[];
      for (int i = 6; i >= 0; i--) {
        final date = DateTime.now().subtract(Duration(days: i));
        final dateStr = DateFormat('yyyy-MM-dd').format(date);

        final existing = weeklyData.firstWhere(
              (item) => DateFormat('yyyy-MM-dd').format(item.date) == dateStr,
          orElse: () => WaterIntake(
            date: date,
            amount: 0,
            dailyGoal: 2000,
          ),
        );

        result.add(existing);
      }

      print('✅ Weekly data loaded: ${result.length} days');
      return result;
    } catch (e) {
      print('❌ Weekly load error: $e');
      return [];
    }
  }

  // Daily goal
  Future<void> saveDailyGoal(int goal) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_keyGoal, goal);
      print('✅ Goal saved: $goal ml');
    } catch (e) {
      print('❌ Goal save error: $e');
    }
  }

  Future<int> getDailyGoal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_keyGoal) ?? 2000;
    } catch (e) {
      print('❌ Goal load error: $e');
      return 2000;
    }
  }

  // Weight
  Future<void> saveWeight(double weight) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_keyWeight, weight);
      print('✅ Weight saved: $weight kg');
    } catch (e) {
      print('❌ Weight save error: $e');
    }
  }

  Future<double> getWeight() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getDouble(_keyWeight) ?? 70.0;
    } catch (e) {
      print('❌ Weight load error: $e');
      return 70.0;
    }
  }

  // Activity level
  Future<void> saveActivityLevel(String level) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyActivity, level);
      print('✅ Activity level saved: $level');
    } catch (e) {
      print('❌ Activity save error: $e');
    }
  }

  Future<String> getActivityLevel() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_keyActivity) ?? 'Moderate';
    } catch (e) {
      print('❌ Activity load error: $e');
      return 'Moderate';
    }
  }

  // Gender
  Future<void> saveGender(String gender) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyGender, gender);
      print('✅ Gender saved: $gender');
    } catch (e) {
      print('❌ Gender save error: $e');
    }
  }

  Future<String> getGender() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_keyGender) ?? 'Male';
    } catch (e) {
      print('❌ Gender load error: $e');
      return 'Male';
    }
  }

  // Reminders enabled
  Future<void> saveRemindersEnabled(bool enabled) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyReminders, enabled);
      print('✅ Reminders saved: $enabled');
    } catch (e) {
      print('❌ Reminders save error: $e');
    }
  }

  Future<bool> getRemindersEnabled() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_keyReminders) ?? false;
    } catch (e) {
      print('❌ Reminders load error: $e');
      return false;
    }
  }

  // Reminder hours - NEW
  Future<void> saveReminderHours(List<int> hours) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _keyReminderHours,
        hours.map((h) => h.toString()).toList(),
      );
      print('✅ Reminder hours saved: $hours');
    } catch (e) {
      print('❌ Save error: $e');
    }
  }

  Future<List<int>> getReminderHours() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final hours = prefs.getStringList(_keyReminderHours) ?? ['8', '12', '18'];
      return hours.map((h) => int.parse(h)).toList();
    } catch (e) {
      print('❌ Load error: $e');
      return [8, 12, 18];
    }
  }
}