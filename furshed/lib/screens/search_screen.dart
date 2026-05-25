import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/search_result.dart';
import '../models/schedule_target.dart';
import '../services/api_service.dart';

const _kBg = Color(0xFFF2F2F7);
const _kBlue = Color(0xFF007AFF);
const _kGreen = Color(0xFF34C759);
const _kSecondary = Color(0x993C3C43);
const _kTertiary = Color(0x4D3C3C43);
const _kSeparator = Color(0xFFE5E5EA);
const _kSearchBg = Color(0x1A787880);

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _api = ApiService();
  final _controller = TextEditingController();
  Timer? _debounce;

  bool _isPerson = false;
  bool _isLoading = false;
  List<SearchResult> _results = [];
  List<ScheduleTarget> _selected = [];

  String get _searchType => _isPerson ? 'person' : 'group';

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String query) {
    _debounce?.cancel();
    if (query.trim().isEmpty) {
      setState(() {
        _results = [];
        _isLoading = false;
      });
      return;
    }
    setState(() => _isLoading = true);
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      final results = await _api.search(query.trim(), _searchType);
      if (mounted) setState(() {
        _results = results;
        _isLoading = false;
      });
    });
  }

  void _toggleSelected(SearchResult r) {
    setState(() {
      final already = _selected.indexWhere((s) => s.id == r.id);
      if (already >= 0) {
        _selected.removeAt(already);
      } else {
        _selected.add(ScheduleTarget(
          type: r.type.isNotEmpty ? r.type : _searchType,
          id: r.id,
          name: r.label,
          color: ScheduleTarget.colorForIndex(_selected.length),
        ));
      }
    });
  }

  void _openSingle(SearchResult r) {
    final type = r.type.isNotEmpty ? r.type : _searchType;
    context.push(
      '/schedule/$type/${Uri.encodeComponent(r.id)}'
      '?name=${Uri.encodeComponent(r.label)}',
    );
  }

  void _openCombined() {
    if (_selected.isEmpty) return;
    context.push('/combined', extra: List<ScheduleTarget>.from(_selected));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        shadowColor: const Color(0x22000000),
        title: const Text(
          'Расписание ФА',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Column(
            children: [
              const Divider(height: 1, color: _kSeparator),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: CupertinoSlidingSegmentedControl<bool>(
                  groupValue: _isPerson,
                  thumbColor: Colors.white,
                  backgroundColor: _kSearchBg,
                  children: const {
                    false: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text('Группы', style: TextStyle(fontSize: 13)),
                    ),
                    true: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text('Преподаватели', style: TextStyle(fontSize: 13)),
                    ),
                  },
                  onValueChanged: (val) {
                    if (val == null) return;
                    setState(() {
                      _isPerson = val;
                      _results = [];
                      _controller.clear();
                    });
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _controller,
              onChanged: _onQueryChanged,
              style: const TextStyle(fontSize: 16),
              decoration: InputDecoration(
                hintText: _isPerson
                    ? 'Фамилия преподавателя'
                    : 'Название группы (напр. ПИ22-3)',
                hintStyle: const TextStyle(color: _kSecondary, fontSize: 15),
                filled: true,
                fillColor: _kSearchBg,
                prefixIcon: const Icon(CupertinoIcons.search, color: _kSecondary, size: 18),
                suffixIcon: _controller.text.isNotEmpty
                    ? GestureDetector(
                        onTap: () {
                          _controller.clear();
                          setState(() { _results = []; _isLoading = false; });
                        },
                        child: const Icon(CupertinoIcons.clear_circled_solid, color: _kSecondary, size: 18),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                isDense: true,
              ),
            ),
          ),
          Expanded(child: _buildResults()),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            child: _selected.isEmpty
                ? const SizedBox.shrink()
                : _SelectedPanel(
                    selected: _selected,
                    onRemove: (id) =>
                        setState(() => _selected.removeWhere((s) => s.id == id)),
                    onView: _openCombined,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    if (_isLoading) {
      return const Center(child: CupertinoActivityIndicator());
    }
    if (_controller.text.trim().isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _isPerson ? CupertinoIcons.person_2_fill : CupertinoIcons.building_2_fill,
              size: 64,
              color: _kTertiary,
            ),
            const SizedBox(height: 12),
            Text(
              _isPerson ? 'Введите фамилию преподавателя' : 'Введите название группы',
              style: const TextStyle(color: _kSecondary, fontSize: 15),
            ),
          ],
        ),
      );
    }
    if (_results.isEmpty) {
      return const Center(
        child: Text('Ничего не найдено', style: TextStyle(color: _kSecondary, fontSize: 15)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: _results.length,
      itemBuilder: (context, i) {
        final r = _results[i];
        final isSelected = _selected.any((s) => s.id == r.id);
        final isFirst = i == 0;
        final isLast = i == _results.length - 1;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: isFirst ? const Radius.circular(12) : Radius.zero,
              bottom: isLast ? const Radius.circular(12) : Radius.zero,
            ),
          ),
          child: Column(
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.vertical(
                    top: isFirst ? const Radius.circular(12) : Radius.zero,
                    bottom: isLast ? const Radius.circular(12) : Radius.zero,
                  ),
                  onTap: () => _openSingle(r),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? _selected.firstWhere((s) => s.id == r.id).color.withOpacity(0.15)
                                : (_isPerson
                                    ? const Color(0xFFE3F0FF)
                                    : const Color(0xFFE8F5E9)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            isSelected
                                ? CupertinoIcons.checkmark_alt
                                : (_isPerson ? CupertinoIcons.person : CupertinoIcons.group),
                            size: 17,
                            color: isSelected
                                ? _selected.firstWhere((s) => s.id == r.id).color
                                : (_isPerson ? _kBlue : _kGreen),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r.label,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black,
                                ),
                              ),
                              if (r.description.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  r.description,
                                  style: const TextStyle(fontSize: 13, color: _kSecondary),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => _toggleSelected(r),
                          child: Icon(
                            isSelected
                                ? CupertinoIcons.minus_circle_fill
                                : CupertinoIcons.plus_circle,
                            size: 24,
                            color: isSelected ? const Color(0xFFFF3B30) : _kBlue,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(CupertinoIcons.chevron_forward, size: 13, color: _kTertiary),
                      ],
                    ),
                  ),
                ),
              ),
              if (!isLast)
                const Divider(height: 1, indent: 64, color: _kSeparator),
            ],
          ),
        );
      },
    );
  }
}

// ─── Selected Panel ──────────────────────────────────────────────────────────

class _SelectedPanel extends StatelessWidget {
  final List<ScheduleTarget> selected;
  final void Function(String id) onRemove;
  final VoidCallback onView;

  const _SelectedPanel({
    required this.selected,
    required this.onRemove,
    required this.onView,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: _kSeparator, width: 0.5)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Сравнение (${selected.length})',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _kSecondary,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: selected.map((t) => _ColorTag(
              label: t.name,
              color: t.color,
              onDelete: () => onRemove(t.id),
            )).toList(),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _kBlue,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: onView,
              child: Text(
                selected.length == 1
                    ? 'Посмотреть расписание'
                    : 'Общее расписание (${selected.length})',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorTag extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onDelete;

  const _ColorTag({required this.label, required this.color, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 6, 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onDelete,
            child: Icon(CupertinoIcons.xmark_circle_fill,
                size: 15, color: color.withOpacity(0.5)),
          ),
        ],
      ),
    );
  }
}
