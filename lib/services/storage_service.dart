import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/victory_day.dart';
import 'package:flutter/foundation.dart';

class StorageService {
  static const String _key = 'victory_data';
  static const String _lastResetKey = 'last_reset_date';

  Future<void> saveVictoryDay(VictoryDay victoryDay) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = await _loadAllData();

      final dateKey = _formatDate(victoryDay.date);
      data[dateKey] = victoryDay.toJson();

      await prefs.setString(_key, jsonEncode(data));
    } catch (e) {
      debugPrint('Error saving victory day: $e');
      rethrow;
    }
  }

  Future<VictoryDay?> loadVictoryDay(DateTime date) async {
    try {
      await _checkAndResetIfNeeded();
      final data = await _loadAllData();
      final dateKey = _formatDate(date);

      if (data.containsKey(dateKey)) {
        return VictoryDay.fromJson(data[dateKey], date);
      }

      return VictoryDay.empty(date: date);
    } catch (e) {
      debugPrint('Error loading victory day: $e');
      return VictoryDay.empty(date: date);
    }
  }

  Future<Map<String, VictoryDay>> loadAllVictoryDays() async {
    try {
      await _checkAndResetIfNeeded();
      final data = await _loadAllData();
      final result = <String, VictoryDay>{};

      for (final entry in data.entries) {
        try {
          final date = DateTime.parse(entry.key);
          result[entry.key] = VictoryDay.fromJson(entry.value, date);
        } catch (e) {
          debugPrint('Error parsing entry ${entry.key}: $e');
          // 잘못된 데이터는 건너뛰기
          continue;
        }
      }

      return result;
    } catch (e) {
      debugPrint('Error loading all victory days: $e');
      return {};
    }
  }

  Future<void> deleteVictoryDay(DateTime date) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = await _loadAllData();

      final dateKey = _formatDate(date);
      data.remove(dateKey);

      await prefs.setString(_key, jsonEncode(data));
    } catch (e) {
      debugPrint('Error deleting victory day: $e');
      rethrow;
    }
  }

  Future<void> _checkAndResetIfNeeded() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastResetDate = prefs.getString(_lastResetKey);
      final today = DateTime.now();
      final todayKey = _formatDate(today);

      if (lastResetDate != todayKey) {
        // 새로운 날짜이므로 리셋
        await prefs.setString(_lastResetKey, todayKey);

        // 오늘 데이터가 있지만 오늘이 아닌 경우 리셋
        final data = await _loadAllData();
        if (data.containsKey(todayKey)) {
          final todayDateTime = DateTime.parse(todayKey);

          // 오늘 데이터의 날짜가 오늘이 아닌 경우 삭제
          if (todayDateTime.day != today.day ||
              todayDateTime.month != today.month ||
              todayDateTime.year != today.year) {
            data.remove(todayKey);
            await prefs.setString(_key, jsonEncode(data));
          }
        }
      }
    } catch (e) {
      debugPrint('Error in reset check: $e');
    }
  }

  Future<Map<String, dynamic>> _loadAllData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_key);

      if (jsonString != null) {
        return Map<String, dynamic>.from(jsonDecode(jsonString));
      }

      return {};
    } catch (e) {
      debugPrint('Error loading all data: $e');
      return {};
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> clearAllData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
      await prefs.remove(_lastResetKey);
    } catch (e) {
      debugPrint('Error clearing data: $e');
      rethrow;
    }
  }
}
