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
    return Goal(
      id: json['id'],
      title: json['title'],
      icon: json['icon'],
      targetAmount: json['targetAmount'],
      currentAmount: json['currentAmount'] ?? 0,
      repeatCycle: json['repeatCycle'],
      startDate: json['startDate'],
      endDate: json['endDate'],
      notificationTime: json['notificationTime'],
      color: Color(json['color']),
    );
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
