import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Event {
  /// [title] is title of event.
  String? title;

  /// [time] is time of event.
  String? time;

  /// [color] is color of event.
  Color? color;

  /// [columnIndex] indicates in which column index the Event is located.
  int columnIndex;

  /// [rowIndex] indicates in which row index the Event is located.
  int rowIndex;

  Event({
    this.title,
    this.time,
    this.color,
    required this.columnIndex,
    required this.rowIndex,
  });

    factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
        title: (json['discipline'] as String?) ?? '',
        time: (json['group'] as String?) ?? '',
        columnIndex: DateFormat('yyyy.MM.dd').parse(json['date']).weekday - 1,
        rowIndex: (((DateFormat('H:mm').parse(json['beginLesson']).hour) * 60 +
                    (DateFormat('H:mm').parse(json['beginLesson']).minute)) /
                96)
            .toInt() - 5,
    );
  }
}
