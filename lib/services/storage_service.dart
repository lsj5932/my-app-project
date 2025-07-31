import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/victory_day.dart';

class StorageService {
  static const String _key = 'victory_data';
  static const String _lastResetKey = 'last_reset_date';

  Future<void> saveVictoryDay(VictoryDay victoryDay) async {
    final prefs = await SharedPreferences.getInstance();
    final data = await _loadAllData();

    final dateKey = _formatDate(victoryDay.date);
    data[dateKey] = victoryDay.toJson();

    await prefs.setString(_key, jsonEncode(data));
  }

  Future<VictoryDay?> loadVictoryDay(DateTime date) async {
    await _checkAndResetIfNeeded();
    final data = await _loadAllData();
    final dateKey = _formatDate(date);

    if (data.containsKey(dateKey)) {
      return VictoryDay.fromJson(data[dateKey], date);
    }

    return VictoryDay.empty(date: date);
  }

  Future<Map<String, VictoryDay>> loadAllVictoryDays() async {
    await _checkAndResetIfNeeded();
    final data = await _loadAllData();
    final result = <String, VictoryDay>{};

    for (final entry in data.entries) {
      final date = DateTime.parse(entry.key);
      result[entry.key] = VictoryDay.fromJson(entry.value, date);
    }

    return result;
  }

  Future<void> _checkAndResetIfNeeded() async {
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
        final todayData = data[todayKey];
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
  }

  Future<Map<String, dynamic>> _loadAllData() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_key);

    if (jsonString != null) {
      return Map<String, dynamic>.from(jsonDecode(jsonString));
    }

    return {};
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    await prefs.remove(_lastResetKey);
  }
}
