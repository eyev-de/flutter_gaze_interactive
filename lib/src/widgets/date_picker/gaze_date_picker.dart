//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import '../../l10n/gaze_strings.dart';
import '../../theme/gaze_theme.dart';
import '../button/gaze_button.dart';
import '../scrollable/gaze_scrollable.dart';
import 'date_picker_control.dart';
import 'date_picker_month.dart';
import 'date_picker_submit.dart';
import 'extensions.dart';

/// A calendar panel to pick a date by gaze: months are paged left and right, the year can be chosen from a grid.
class GazeDatePicker extends StatefulWidget {
  /// Creates a picker for dates between [firstDate] and [lastDate], opening at [initialDate].
  GazeDatePicker({
    Key? key,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.route,
    this.selected,
    this.cancelled,
    this.cancelLabel,
    this.selectLabel,
    this.dwellMs,
  }) : assert(!lastDate.dateOnly.isBefore(firstDate.dateOnly), 'lastDate $lastDate must not be before firstDate $firstDate.'),
       assert(!initialDate.dateOnly.isBefore(firstDate.dateOnly), 'initialDate $initialDate must not be before firstDate $firstDate.'),
       assert(!initialDate.dateOnly.isAfter(lastDate.dateOnly), 'initialDate $initialDate must not be after lastDate $lastDate.'),
       super(key: key);

  /// The date the picker opens at; must lie within [firstDate] and [lastDate] (asserted, clamped into the range in release builds).
  final DateTime initialDate;

  /// The earliest date that can be picked; the picker cannot be paged before its month.
  final DateTime firstDate;

  /// The latest date that can be picked; the picker cannot be paged after its month.
  final DateTime lastDate;

  /// Called with the picked date and the build context when the select button is activated.
  final void Function(DateTime, BuildContext)? selected;

  /// Called with the build context when the cancel button is activated.
  final void Function(BuildContext)? cancelled;

  /// Texts of the buttons; `null` = the [GazeStrings] of the context.
  final String? cancelLabel;

  /// Text of the select button; `null` = the [GazeStrings] of the context.
  final String? selectLabel;

  /// The route the buttons of the picker belong to.
  final String route;

  /// Dwell time override in ms for every button of the picker; `null` = the default dwell time applies.
  final int? dwellMs;

  @override
  State<StatefulWidget> createState() => _GazeDatePickerState();
}

class _GazeDatePickerState extends State<GazeDatePicker> with TickerProviderStateMixin {
  _GazeDatePickerState();
  List<int> _list = [-2, -1, 0, 1, 2];
  late final int _initialIndex = (_list.length / 2).floor();

  /// The date the picker opens at: [GazeDatePicker.initialDate] limited to the range, so the picker never opens with every day disabled.
  late final DateTime _start = widget.initialDate.clampedTo(widget.firstDate, widget.lastDate);
  late DateTime _current = _start;
  late final PageController _pageController = PageController(initialPage: _initialIndex);

  late final AnimationController _animationControllerYear;

  late final Animation<Offset> _animationYear;

  late final AnimationController _animationControllerMonth;

  late final Animation<Offset> _animationMonth;

  final ScrollController _scrollController = ScrollController();
  final yearsPerRow = 7;

  @override
  void initState() {
    super.initState();
    _animationControllerYear = AnimationController(duration: const Duration(milliseconds: 150), vsync: this);
    _animationYear = Tween<Offset>(
      begin: const Offset(0, -1),
      end: const Offset(0, 0),
    ).animate(CurvedAnimation(parent: _animationControllerYear, curve: Curves.easeOut));
    _animationControllerMonth = AnimationController(duration: const Duration(milliseconds: 150), vsync: this);
    _animationMonth = Tween<Offset>(
      begin: const Offset(0, 0),
      end: const Offset(0, 1),
    ).animate(CurvedAnimation(parent: _animationControllerMonth, curve: Curves.easeOut));
    _pageController.addListener(_listener);
  }

  @override
  void dispose() {
    if (mounted) {
      _animationControllerYear.dispose();
      _animationControllerMonth.dispose();
      _pageController.dispose();
      _scrollController.dispose();
    }
    super.dispose();
  }

  void _listener() {
    // Round the index according to direction
    final index = _pageController.page! > _initialIndex ? _pageController.page!.floor() : _pageController.page!.ceil();

    final blockNext = !_current.isBeforeMonth(widget.lastDate);
    final blockPrevious = !_current.isAfterMonth(widget.firstDate);
    if (blockNext && _pageController.page! > _initialIndex || blockPrevious && _pageController.page! < _initialIndex) {
      _pageController.jumpToPage(_initialIndex);
    }
    if (index == _initialIndex) return;

    if (index == _initialIndex - 1) {
      _prevMonth();
    } else if (index == _initialIndex + 1) {
      _nextMonth();
    }
  }

  void _prevMonth() {
    setState(() {
      _list
        ..insert(0, _list.first - 1)
        ..removeLast();
      _current = _current.addMonths(-1).clampedTo(widget.firstDate, widget.lastDate);
    });
    _pageController.jumpToPage(_initialIndex);
  }

  void _nextMonth() {
    setState(() {
      _list
        ..removeAt(0)
        ..insert(_list.length, _list.last + 1);
      _current = _current.addMonths(1).clampedTo(widget.firstDate, widget.lastDate);
    });
    _pageController.jumpToPage(_initialIndex);
  }

  /// Content color on the date picker panel.
  Color get onPanel => GazeTheme.of(context).onSurface;

  /// Accent of the selected year / day, today's border and the select button.
  Color get _accent => GazeTheme.of(context).accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.hardEdge,
      margin: const EdgeInsets.all(40),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: GazeTheme.of(context).panel),
      child: Stack(
        children: [
          SlideTransition(
            position: _animationYear,
            child: GazeScrollable(
              route: widget.route,
              controller: _scrollController,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(40, 40, 40, 40),
                child: GridView.builder(
                  padding: const EdgeInsets.all(10),
                  controller: _scrollController,
                  shrinkWrap: true,
                  itemCount: widget.lastDate.year - widget.firstDate.year + 1,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: yearsPerRow,
                    crossAxisSpacing: 30,
                    mainAxisSpacing: 30,
                    childAspectRatio: 1.5,
                  ),
                  itemBuilder: (context, index) {
                    final thisYear = widget.firstDate.year + index;
                    return GazeButton(
                      color: _current.year == thisYear ? _accent : Colors.transparent,
                      properties: GazeButtonProperties(
                        route: widget.route,
                        animationDuration: widget.dwellMs,
                        text: Text('$thisYear', style: TextStyle(color: _current.year == thisYear ? GazeTheme.of(context).contentOn(_accent) : onPanel)),
                      ),
                      onTap: () {
                        setState(() {
                          final target = _current.addMonths(12 * (thisYear - _current.year)).clampedTo(widget.firstDate, widget.lastDate);
                          final shift = (target.year - _current.year) * 12 + target.month - _current.month;
                          _list = _list.map((e) => e + shift).toList();
                          _current = target;
                        });
                        _goToMonth();
                      },
                    );
                  },
                ),
              ),
            ),
          ),
          SlideTransition(
            position: _animationMonth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Flexible(
                  flex: 3,
                  child: DatePickerControl(
                    current: _current,
                    firstDate: widget.firstDate,
                    lastDate: widget.lastDate,
                    route: widget.route,
                    dwellMs: widget.dwellMs,
                    onYears: _goToYears,
                    onPreviousMonth: _prevMonth,
                    onNextMonth: _nextMonth,
                  ),
                ),
                Flexible(
                  flex: 12,
                  child: PageView.builder(
                    controller: _pageController,
                    itemBuilder: (context, index) {
                      return DatePickerMonth(
                        month: DateTime(_start.year, _start.month + _list[index]),
                        currentDay: _current.day,
                        firstDate: widget.firstDate,
                        lastDate: widget.lastDate,
                        route: widget.route,
                        dwellMs: widget.dwellMs,
                        onDay: _selectDay,
                      );
                    },
                  ),
                ),
                Flexible(
                  flex: 2,
                  child: DatePickerSubmit(
                    route: widget.route,
                    dwellMs: widget.dwellMs,
                    cancelLabel: widget.cancelLabel,
                    selectLabel: widget.selectLabel,
                    onCancel: () => widget.cancelled?.call(context),
                    onSelect: () => widget.selected?.call(_current, context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _selectDay(int day) {
    setState(() {
      _current = DateTime(_current.year, _current.month, day);
    });
  }

  void _goToMonth() {
    _animationControllerMonth.reverse();
    _animationControllerYear.reverse();
  }

  void _goToYears() {
    final years = widget.lastDate.year - widget.firstDate.year + 1;
    final rows = years / yearsPerRow;
    final rowHeight = _scrollController.position.maxScrollExtent / rows;

    final currentIndex = _current.year - widget.firstDate.year;
    final currentRow = currentIndex / yearsPerRow;

    _scrollController.jumpTo(rowHeight * currentRow);
    _animationControllerMonth.forward();
    _animationControllerYear.forward();
  }
}
