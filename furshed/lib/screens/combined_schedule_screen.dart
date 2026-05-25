import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:time_scheduler_table/time_scheduler_table.dart';
import '../models/lesson.dart';
import '../models/schedule_target.dart';
import '../services/api_service.dart';

const _kBg = Color(0xFFF2F2F7);
const _kBlue = Color(0xFF007AFF);
const _kSecondary = Color(0x993C3C43);
const _kTertiary = Color(0x4D3C3C43);
const _kSeparator = Color(0xFFE5E5EA);

class CombinedScheduleScreen extends StatefulWidget {
  final List<ScheduleTarget> targets;

  const CombinedScheduleScreen({super.key, required this.targets});

  @override
  State<CombinedScheduleScreen> createState() =>
      _CombinedScheduleScreenState();
}

class _CombinedScheduleScreenState extends State<CombinedScheduleScreen>
    with SingleTickerProviderStateMixin {
  final _api = ApiService();
  late TabController _tabController;
  late DateTime _weekStart;
  late DateTime _weekEnd;
  late Future<Map<ScheduleTarget, List<Lesson>>> _future;

  static final _weekFmt = DateFormat('d MMMM', 'ru');
  static final _dateFmt = DateFormat('y.MM.dd');
  static final _dayFmt = DateFormat('EEEE, d MMMM', 'ru');

  static const _rowLabels = [
    '08:30 - 10:00',
    '10:10 - 11:40',
    '11:50 - 13:20',
    '14:00 - 15:30',
    '15:40 - 17:10',
    '17:20 - 18:50',
    '18:55 - 20:25',
    '20:30 - 22:00',
  ];

  static const _colLabels = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _goToWeek(DateTime.now());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _goToWeek(DateTime date) {
    final monday = date.subtract(Duration(days: date.weekday - 1));
    _weekStart = DateTime(monday.year, monday.month, monday.day);
    _weekEnd = _weekStart.add(const Duration(days: 6));
    _future = _loadAll();
  }

  Future<Map<ScheduleTarget, List<Lesson>>> _loadAll() async {
    final entries = await Future.wait(
      widget.targets.map((t) async {
        final lessons = await _api.getSchedule(
          type: t.type,
          id: t.id,
          start: _weekStart,
          end: _weekEnd,
        );
        return MapEntry(t, lessons);
      }),
    );
    return Map.fromEntries(entries);
  }

  void _prevWeek() =>
      setState(() => _goToWeek(_weekStart.subtract(const Duration(days: 7))));

  void _nextWeek() =>
      setState(() => _goToWeek(_weekStart.add(const Duration(days: 7))));

  int _rowIndex(String time) {
    try {
      final t = DateFormat('H:mm').parse(time);
      return ((t.hour * 60 + t.minute) / 96).toInt() - 5;
    } catch (_) {
      return 0;
    }
  }

  DateTime? _parseDate(String raw) {
    final normalized = raw.replaceAll('-', '.');
    try {
      return DateFormat('y.MM.dd').parse(normalized);
    } catch (_) {}
    final parts = normalized.split('.');
    if (parts.length == 3) {
      try {
        return DateTime(
            int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
      } catch (_) {}
    }
    return null;
  }

  List<Event> _toEvents(Map<ScheduleTarget, List<Lesson>> data) {
    final events = <Event>[];
    for (final entry in data.entries) {
      final target = entry.key;
      for (final lesson in entry.value) {
        final date = _parseDate(lesson.date);
        if (date == null) continue;
        final col = date.weekday - 1;
        final row = _rowIndex(lesson.beginLesson);
        if (row < 0 || row > 7) continue;
        events.add(Event(
          title: lesson.discipline,
          time: '${lesson.beginLesson}–${lesson.endLesson}',
          color: target.color,
          columnIndex: col,
          rowIndex: row,
        ));
      }
    }
    return events;
  }

  @override
  Widget build(BuildContext context) {
    final weekLabel =
        '${_weekFmt.format(_weekStart)} – ${_weekFmt.format(_weekEnd)}';

    return Scaffold(
      backgroundColor: _kBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        shadowColor: const Color(0x22000000),
        leading: IconButton(
          icon: const Icon(CupertinoIcons.back, color: _kBlue),
          onPressed: () => context.pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Общее расписание',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black),
            ),
            Text(
              '${widget.targets.length} участника(-ов)',
              style: const TextStyle(fontSize: 12, color: _kSecondary),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(widget.targets.length > 3 ? 128 : 112),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Divider(height: 1, color: _kSeparator),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Row(
                  children: widget.targets.map((t) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: _LegendTag(target: t),
                  )).toList(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(CupertinoIcons.chevron_left, size: 18),
                      color: _kBlue,
                      onPressed: _prevWeek,
                    ),
                    Text(
                      weekLabel,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black),
                    ),
                    IconButton(
                      icon: const Icon(CupertinoIcons.chevron_right, size: 18),
                      color: _kBlue,
                      onPressed: _nextWeek,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: _IosTabBar(controller: _tabController),
              ),
            ],
          ),
        ),
      ),
      body: FutureBuilder<Map<ScheduleTarget, List<Lesson>>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CupertinoActivityIndicator());
          }
          if (snapshot.hasError || snapshot.data == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(CupertinoIcons.wifi_slash, size: 52, color: _kTertiary),
                  SizedBox(height: 14),
                  Text(
                    'Ошибка загрузки.\nПроверьте подключение.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _kSecondary, fontSize: 15, height: 1.4),
                  ),
                ],
              ),
            );
          }
          final data = snapshot.data!;
          return TabBarView(
            controller: _tabController,
            children: [
              _CombinedListView(data: data, dateFmt: _dateFmt, dayFmt: _dayFmt),
              _CombinedCalendarView(
                events: _toEvents(data),
                rowLabels: _rowLabels,
                colLabels: _colLabels,
                currentDayIndex: DateTime.now().weekday - 1,
              ),
            ],
          );
        },
      ),
    );
  }
}

// ─── Shared ───────────────────────────────────────────────────────────────────

class _IosTabBar extends StatelessWidget {
  final TabController controller;
  const _IosTabBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      decoration: BoxDecoration(
        color: const Color(0x1A787880),
        borderRadius: BorderRadius.circular(9),
      ),
      padding: const EdgeInsets.all(2),
      child: TabBar(
        controller: controller,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(7),
          boxShadow: const [
            BoxShadow(color: Color(0x1F000000), blurRadius: 4, offset: Offset(0, 1)),
          ],
        ),
        dividerColor: Colors.transparent,
        labelColor: Colors.black,
        unselectedLabelColor: _kSecondary,
        labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        unselectedLabelStyle: const TextStyle(fontSize: 13),
        padding: EdgeInsets.zero,
        tabs: const [Tab(text: 'Список'), Tab(text: 'Календарь')],
      ),
    );
  }
}

class _LegendTag extends StatelessWidget {
  final ScheduleTarget target;
  const _LegendTag({required this.target});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 10, 4),
      decoration: BoxDecoration(
        color: target.color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: target.color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            target.name,
            style: TextStyle(
              fontSize: 12,
              color: target.color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── List Tab ─────────────────────────────────────────────────────────────────

class _CombinedListView extends StatelessWidget {
  final Map<ScheduleTarget, List<Lesson>> data;
  final DateFormat dateFmt;
  final DateFormat dayFmt;

  const _CombinedListView({
    required this.data,
    required this.dateFmt,
    required this.dayFmt,
  });

  @override
  Widget build(BuildContext context) {
    final allItems = <({Lesson lesson, ScheduleTarget target})>[];
    for (final entry in data.entries) {
      for (final lesson in entry.value) {
        allItems.add((lesson: lesson, target: entry.key));
      }
    }

    if (allItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(CupertinoIcons.calendar_badge_minus, size: 56, color: _kTertiary),
            SizedBox(height: 14),
            Text('На этой неделе занятий нет',
                style: TextStyle(color: _kSecondary, fontSize: 16)),
          ],
        ),
      );
    }

    final grouped = <String, List<({Lesson lesson, ScheduleTarget target})>>{};
    for (final item in allItems) {
      grouped.putIfAbsent(item.lesson.date, () => []).add(item);
    }
    final dates = grouped.keys.toList()..sort();

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 32),
      itemCount: dates.length,
      itemBuilder: (context, i) {
        final date = dates[i];
        final items = grouped[date]!
          ..sort((a, b) =>
              a.lesson.beginLesson.compareTo(b.lesson.beginLesson));

        DateTime? parsed;
        try {
          parsed = dateFmt.parse(date);
        } catch (_) {}
        final dateLabel = parsed != null ? dayFmt.format(parsed) : date;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
              child: Text(
                dateLabel,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _kSecondary,
                  letterSpacing: 0.2,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Column(
                  children: items.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final item = entry.value;
                    return Column(
                      children: [
                        _CombinedLessonCard(
                          lesson: item.lesson,
                          target: item.target,
                          isFirst: idx == 0,
                          isLast: idx == items.length - 1,
                        ),
                        if (idx < items.length - 1)
                          const Divider(height: 1, indent: 60, color: _kSeparator),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CombinedLessonCard extends StatelessWidget {
  final Lesson lesson;
  final ScheduleTarget target;
  final bool isFirst;
  final bool isLast;

  const _CombinedLessonCard({
    required this.lesson,
    required this.target,
    required this.isFirst,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final color = target.color;

    return Container(
      color: Colors.white,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 4,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.only(
                  topLeft: isFirst ? const Radius.circular(14) : Radius.zero,
                  bottomLeft: isLast ? const Radius.circular(14) : Radius.zero,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${lesson.beginLesson} – ${lesson.endLesson}',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: color),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: color.withOpacity(0.25)),
                          ),
                          child: Text(
                            target.name,
                            style: TextStyle(
                                fontSize: 11,
                                color: color,
                                fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(lesson.discipline,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w600)),
                    if (lesson.kindOfWork.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(lesson.kindOfWork,
                          style: const TextStyle(
                              fontSize: 12, color: _kSecondary)),
                    ],
                    if (lesson.lecturer.isNotEmpty)
                      _IconText(CupertinoIcons.person, lesson.lecturer),
                    if (lesson.group.isNotEmpty)
                      _IconText(CupertinoIcons.group, lesson.group),
                    if (lesson.auditorium.isNotEmpty)
                      _IconText(
                        CupertinoIcons.location,
                        lesson.building.isNotEmpty
                            ? '${lesson.auditorium}, ${lesson.building}'
                            : lesson.auditorium,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconText extends StatelessWidget {
  final IconData icon;
  final String text;

  const _IconText(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        children: [
          Icon(icon, size: 12, color: _kTertiary),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12, color: _kSecondary),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Calendar Tab ─────────────────────────────────────────────────────────────

class _CombinedCalendarView extends StatelessWidget {
  final List<Event> events;
  final List<String> rowLabels;
  final List<String> colLabels;
  final int currentDayIndex;

  const _CombinedCalendarView({
    required this.events,
    required this.rowLabels,
    required this.colLabels,
    required this.currentDayIndex,
  });

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(CupertinoIcons.calendar, size: 56, color: _kTertiary),
            SizedBox(height: 14),
            Text('На этой неделе занятий нет',
                style: TextStyle(color: _kSecondary, fontSize: 16)),
          ],
        ),
      );
    }

    return Column(
      children: [
        TimeSchedulerTable(
          eventList: events,
          cellHeight: 52,
          cellWidth: 68,
          currentColumnTitleIndex: currentDayIndex,
          columnLabels: colLabels,
          rowLabels: rowLabels,
          scrollColor: _kBlue,
          eventAlert: EventAlert(
            addOnPressed: (_) {},
            deleteOnPressed: (_) {},
            updateOnPressed: (_) {},
          ),
        ),
      ],
    );
  }
}
