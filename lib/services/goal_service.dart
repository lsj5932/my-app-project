import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/goal.dart';
import 'package:flutter/material.dart';

class GoalService {
  static const String _key = 'goals_data';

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
        return goalsJson.map((json) => Goal.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      debugPrint('Error loading goals: $e');
      return [];
    }
  }

  Future<void> deleteGoal(String goalId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final goals = await loadGoals();

      goals.removeWhere((goal) => goal.id == goalId);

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
        goals[goalIndex] = updatedGoal;
        await saveGoals(goals);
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
}
