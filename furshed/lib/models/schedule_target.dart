import 'package:flutter/material.dart';

class ScheduleTarget {
  final String type;
  final String id;
  final String name;
  final Color color;

  const ScheduleTarget({
    required this.type,
    required this.id,
    required this.name,
    required this.color,
  });

  static const colors = [
    Color(0xFF1565C0),
    Color(0xFF2E7D32),
    Color(0xFFE65100),
    Color(0xFFC62828),
    Color(0xFF6A1B9A),
    Color(0xFF00695C),
  ];

  static Color colorForIndex(int index) => colors[index % colors.length];
}
