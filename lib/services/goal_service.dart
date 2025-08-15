import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/goal.dart';
import '../models/victory_day.dart';
import '../services/storage_service.dart';
import 'package:flutter/material.dart';

class GoalService {
  static const String _key = 'goals_data';
  final StorageService _storageService = StorageService();

  Future<void> saveGoal(Goal goal) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final goals = await loadGoals();

      // 기존 목표가 있으면 업데이트, 없으면 추가
      final existingIndex = goals.indexWhere((g) => g.id == goal.id);
      if (existingIndex != -1) {
        goals[existingIndex] = goal;
      } else {
        goals.add(goal);
      }

      final goalsJson = goals.map((g) => g.toJson()).toList();
      await prefs.setString(_key, jsonEncode(goalsJson));
    } catch (e) {
      debugPrint('Error saving goal: $e');
      rethrow;
    }
  }

  Future<List<Goal>> loadGoals() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_key);

      if (jsonString != null) {
        final List<dynamic> goalsJson = jsonDecode(jsonString);
        _goals = goalsJson.map((json) => Goal.fromJson(json)).toList();
        return _goals;
      }

      _goals = [];
      return [];
    } catch (e) {
      debugPrint('Error loading goals: $e');
      _goals = [];
      return [];
    }
  }

  Future<void> deleteGoal(String goalId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final goals = await loadGoals();

      // 삭제할 goal 찾기
      final goalToDelete = goals.firstWhere((goal) => goal.id == goalId);

      // 매일/매주 반복 goal인지 확인
      if (goalToDelete.repeatCycle.contains('일마다') ||
          goalToDelete.repeatCycle.contains('매주')) {
        // 매일/매주 반복 goal의 경우, 같은 title을 가진 모든 goal 삭제
        final goalsToDelete = goals
            .where((goal) => goal.title == goalToDelete.title)
            .toList();
        goals.removeWhere((goal) => goal.title == goalToDelete.title);

        // VictoryDay에서도 해당 할일들 제거
        await _removeTodosFromVictoryDays(goalsToDelete);
      } else {
        // 단일 goal 삭제
        goals.removeWhere((goal) => goal.id == goalId);

        // VictoryDay에서도 해당 할일 제거
        await _removeTodosFromVictoryDays([goalToDelete]);
      }

      final goalsJson = goals.map((g) => g.toJson()).toList();
      await prefs.setString(_key, jsonEncode(goalsJson));
    } catch (e) {
      debugPrint('Error deleting goal: $e');
      rethrow;
    }
  }

  Future<void> updateGoal(Goal updatedGoal) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final goals = await loadGoals();

      final goalIndex = goals.indexWhere((g) => g.id == updatedGoal.id);
      if (goalIndex != -1) {
        goals[goalIndex] = updatedGoal;
        final goalsJson = goals.map((g) => g.toJson()).toList();
        await prefs.setString(_key, jsonEncode(goalsJson));
      }
    } catch (e) {
      debugPrint('Error updating goal: $e');
      rethrow;
    }
  }

  Future<void> updateGoalProgress(String goalId, int newProgress) async {
    try {
      final goals = await loadGoals();
      final goalIndex = goals.indexWhere((g) => g.id == goalId);

      if (goalIndex != -1) {
        final updatedGoal = goals[goalIndex].copyWith(
          currentAmount: newProgress,
        );
        await saveGoal(updatedGoal);
      }
    } catch (e) {
      debugPrint('Error updating goal progress: $e');
      rethrow;
    }
  }

  Future<void> saveGoals(List<Goal> goals) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final goalsJson = goals.map((g) => g.toJson()).toList();
      await prefs.setString(_key, jsonEncode(goalsJson));
    } catch (e) {
      debugPrint('Error saving goals: $e');
      rethrow;
    }
  }

  Future<void> saveGoalWithRepeat(Goal goal) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final goals = await loadGoals();

      // 반복 주기에 따라 여러 날짜에 목표 생성
      final repeatGoals = _generateRepeatGoals(goal);

      // 기존 목표가 있으면 업데이트, 없으면 추가
      for (final repeatGoal in repeatGoals) {
        final existingIndex = goals.indexWhere((g) => g.id == repeatGoal.id);
        if (existingIndex != -1) {
          goals[existingIndex] = repeatGoal;
        } else {
          goals.add(repeatGoal);
        }
      }

      final goalsJson = goals.map((g) => g.toJson()).toList();
      await prefs.setString(_key, jsonEncode(goalsJson));
    } catch (e) {
      debugPrint('Error saving goal with repeat: $e');
      rethrow;
    }
  }

  List<Goal> _generateRepeatGoals(Goal originalGoal) {
    final List<Goal> goals = [];
    final startDate = DateTime.parse(originalGoal.startDate);
    final endDate = originalGoal.endDate != '미설정'
        ? DateTime.parse(originalGoal.endDate)
        : DateTime.now().add(const Duration(days: 365)); // 1년 후까지

    DateTime currentDate = startDate;
    int goalIndex = 0;

    while (currentDate.isBefore(endDate) ||
        currentDate.isAtSameMomentAs(endDate)) {
      final goalId = '${originalGoal.id}_$goalIndex';
      final dateString =
          '${currentDate.year}-${currentDate.month.toString().padLeft(2, '0')}-${currentDate.day.toString().padLeft(2, '0')}';

      goals.add(originalGoal.copyWith(id: goalId, startDate: dateString));

      // 다음 날짜 계산
      currentDate = _getNextRepeatDate(currentDate, originalGoal.repeatCycle);
      goalIndex++;
    }

    return goals;
  }

  DateTime _getNextRepeatDate(DateTime currentDate, String repeatCycle) {
    if (repeatCycle.contains('일마다')) {
      // 매일 반복
      final interval = int.tryParse(repeatCycle.split('일마다')[0]) ?? 1;
      return currentDate.add(Duration(days: interval));
    } else if (repeatCycle.contains('매주')) {
      // 매주 반복
      final selectedDays = repeatCycle.replaceAll('매주 ', '').split(',');
      final weekdays = ['일', '월', '화', '수', '목', '금', '토'];

      // 다음 주의 선택된 요일들 중 가장 빠른 날짜 찾기
      DateTime nextDate = currentDate.add(const Duration(days: 1));
      while (nextDate.isBefore(currentDate.add(const Duration(days: 8)))) {
        final weekday = weekdays[nextDate.weekday % 7];
        if (selectedDays.contains(weekday)) {
          return nextDate;
        }
        nextDate = nextDate.add(const Duration(days: 1));
      }
      return currentDate.add(const Duration(days: 7)); // 다음 주로 이동
    } else if (repeatCycle.contains('개월마다')) {
      // 매월 반복
      final parts = repeatCycle.split(' ');
      final interval = int.tryParse(parts[0]) ?? 1;
      final day = int.tryParse(parts[2].replaceAll('일', '')) ?? 1;

      // 다음 달의 해당 날짜 계산
      int nextMonth = currentDate.month + interval;
      int nextYear = currentDate.year;
      if (nextMonth > 12) {
        nextMonth = nextMonth - 12;
        nextYear++;
      }

      // 해당 월의 마지막 날짜 확인
      final lastDayOfMonth = DateTime(nextYear, nextMonth + 1, 0).day;
      final actualDay = day > lastDayOfMonth ? lastDayOfMonth : day;

      return DateTime(nextYear, nextMonth, actualDay);
    }

    // 반복 없음
    return currentDate.add(const Duration(days: 365)); // 1년 후로 설정하여 반복 중단
  }

  // 모든 목표 목록을 저장하는 변수
  List<Goal> _goals = [];

  // 특정 날짜의 목표들을 가져오는 메서드
  List<Goal> getGoalsForDate(String dateKey) {
    final List<Goal> goalsForDate = [];

    for (final goal in _goals) {
      // 정확히 해당 날짜에 있는 목표
      if (goal.startDate == dateKey) {
        goalsForDate.add(goal);
      }
    }

    return goalsForDate;
  }

  // VictoryDay에서 삭제된 할일들을 제거하는 메서드
  Future<void> _removeTodosFromVictoryDays(List<Goal> goalsToDelete) async {
    try {
      final allVictoryDays = await _storageService.loadAllVictoryDays();

      for (final goal in goalsToDelete) {
        final dateKey = goal.startDate;
        if (allVictoryDays.containsKey(dateKey)) {
          final victoryDay = allVictoryDays[dateKey]!;

          // 해당 할일 제목과 일치하는 TodoItem 제거
          final updatedTodos = victoryDay.todos
              .where((todo) => todo.text != goal.title)
              .toList();

          // 업데이트된 VictoryDay 저장
          final updatedVictoryDay = VictoryDay(
            todos: updatedTodos,
            note: victoryDay.note,
            date: victoryDay.date,
          );

          await _storageService.saveVictoryDay(updatedVictoryDay);
        }
      }
    } catch (e) {
      debugPrint('Error removing todos from victory days: $e');
    }
  }

  // 모든 목표 데이터를 정리하는 메서드 (디버깅용)
  Future<void> cleanupGoals() async {
    try {
      final goals = await loadGoals();
      debugPrint('=== Goal Cleanup ===');
      debugPrint('Total goals: ${goals.length}');

      for (final goal in goals) {
        debugPrint(
          'Goal: ${goal.title} (${goal.startDate}) - Current: ${goal.currentAmount}, Target: ${goal.targetAmount}',
        );
      }

      // 8월 28일 특별 확인
      final august28Goals = goals
          .where((g) => g.startDate == '2024-08-28')
          .toList();
      debugPrint('August 28 goals: ${august28Goals.length}');
      for (final goal in august28Goals) {
        debugPrint(
          '  - ${goal.title} (current: ${goal.currentAmount}, target: ${goal.targetAmount})',
        );
      }
    } catch (e) {
      debugPrint('Error in cleanup: $e');
    }
  }
}
