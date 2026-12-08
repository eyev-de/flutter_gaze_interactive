//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';

import '../../l10n/gaze_strings.dart';
import '../../theme/gaze_theme.dart';
import '../button/button.dart';
import '../scrollable/scrollable.dart';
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
  }) : super(key: key);

  /// The date the picker opens at.
  final DateTime initialDate;

  /// The earliest month the picker can be paged to.
  final DateTime firstDate;

  /// The latest month the picker can be paged to.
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
  late DateTime _current = widget.initialDate;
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

    final blockNext = widget.lastDate.isSameMonth(_current);
    final blockPrevious = widget.firstDate.isSameMonth(_current);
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
      _current = DateTime(_current.year, _current.month - 1, _current.day);
    });
    _pageController.jumpToPage(_initialIndex);
  }

  void _nextMonth() {
    setState(() {
      _list
        ..removeAt(0)
        ..insert(_list.length, _list.last + 1);
      _current = DateTime(_current.year, _current.month + 1, _current.day);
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
                          _list = _list.map((e) {
                            return e + 12 * (thisYear - _current.year);
                          }).toList();
                          _current = DateTime(thisYear, _current.month, _current.day);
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
                      final years = (_list[index] / 12).floor();
                      final months = _list[index] % 12;
                      return DatePickerMonth(
                        month: DateTime(widget.initialDate.year + years, widget.initialDate.month + months, widget.initialDate.day),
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
