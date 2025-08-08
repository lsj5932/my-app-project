import 'package:flutter/material.dart';

class Goal {
  final String id;
  final String title;
  final String icon;
  final int targetAmount;
  final int currentAmount;
  final String repeatCycle;
  final String startDate;
  final String endDate;
  final String notificationTime;
  final Color color;

  Goal({
    required this.id,
    required this.title,
    required this.icon,
    required this.targetAmount,
    this.currentAmount = 0,
    required this.repeatCycle,
    required this.startDate,
    required this.endDate,
    required this.notificationTime,
    required this.color,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'icon': icon,
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      'repeatCycle': repeatCycle,
      'startDate': startDate,
      'endDate': endDate,
      'notificationTime': notificationTime,
      'color': color.value,
    };
  }

  factory Goal.fromJson(Map<String, dynamic> json) {
    try {
      return Goal(
        id: json['id'] ?? '',
        title: json['title'] ?? '',
        icon: json['icon'] ?? '🎯',
        targetAmount: json['targetAmount'] ?? 1,
        currentAmount: json['currentAmount'] ?? 0,
        repeatCycle: json['repeatCycle'] ?? '매일',
        startDate: json['startDate'] ?? '',
        endDate: json['endDate'] ?? '',
        notificationTime: json['notificationTime'] ?? '',
        color: Color(json['color'] ?? Colors.black.value),
      );
    } catch (e) {
      print('Error parsing Goal from JSON: $e');
      // 에러 발생 시 기본값으로 Goal 생성
      return Goal(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: '오류가 발생한 목표',
        icon: '🎯',
        targetAmount: 1,
        currentAmount: 0,
        repeatCycle: '매일',
        startDate: '',
        endDate: '',
        notificationTime: '',
        color: Colors.black,
      );
    }
  }

  Goal copyWith({
    String? id,
    String? title,
    String? icon,
    int? targetAmount,
    int? currentAmount,
    String? repeatCycle,
    String? startDate,
    String? endDate,
    String? notificationTime,
    Color? color,
  }) {
    return Goal(
      id: id ?? this.id,
      title: title ?? this.title,
      icon: icon ?? this.icon,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      repeatCycle: repeatCycle ?? this.repeatCycle,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      notificationTime: notificationTime ?? this.notificationTime,
      color: color ?? this.color,
    );
  }
}
