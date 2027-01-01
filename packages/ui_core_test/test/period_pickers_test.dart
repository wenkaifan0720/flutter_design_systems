// The tests of weeks, months, quarters and years, and of a range of times, on parts drawn as plainly as they can be.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/period_pickers.dart';

import 'behaviour_harness.dart';

class _Calendar extends StatefulWidget {
  const _Calendar({
    required this.unit,
    required this.firstDate,
    required this.lastDate,
    required this.currentDate,
    required this.firstWeekday,
    this.value,
    this.onChanged,
    this.range,
    this.onRangeChanged,
  });

  final RawCalendarUnit unit;
  final DateTime firstDate, lastDate, currentDate;
  final int firstWeekday;
  final DateTime? value;
  final ValueChanged<DateTime>? onChanged;
  final RawDateRange? range;
  final ValueChanged<RawDateRange>? onRangeChanged;

  @override
  State<_Calendar> createState() => _CalendarState();
}

class _CalendarState extends State<_Calendar> {
  late final _controller = RawCalendarController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    currentDate: widget.currentDate,
    unit: widget.unit,
    mode: widget.onRangeChanged == null
        ? RawCalendarMode.single
        : RawCalendarMode.range,
    selectedDate: widget.value,
    selectedRange: widget.range,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static Widget _button(Widget child, String name, VoidCallback? go) =>
      RawButton(
        onPressed: go,
        semanticLabel: name,
        builder: (context, states, _) => ExcludeSemantics(child: child),
      );

  @override
  Widget build(BuildContext context) => RawCalendarDatePicker(
    controller: _controller,
    firstWeekday: widget.firstWeekday,
    onChanged: (day) {
      widget.onChanged?.call(day);
      if (_controller.selectedRange case final range? when range.isComplete) {
        widget.onRangeChanged?.call(range);
      }
    },
    headerBuilder: (context, header) => Row(
      children: [
        _button(const Text('<'), header.previousLabel, header.previous),
        Expanded(
          child: header.zoomOut == null
              ? Text(header.label)
              : _button(Text(header.label), header.label, header.zoomOut),
        ),
        _button(const Text('>'), header.nextLabel, header.next),
      ],
    ),
    dayBuilder: (context, day, states) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(day.label, maxLines: 1),
    ),
  );
}

void main() {
  Widget app(Widget child, TextDirection direction) => harness(
    child,
    textDirection: direction,
    textScale:
        TestWidgetsFlutterBinding.instance.platformDispatcher.textScaleFactor,
  );

  testPeriodPickers(
    app: app,
    isInPage: true,
    picker: (tested) => _Calendar(
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: tested.value,
      onChanged: tested.onChanged,
    ),
    rangePicker: (tested) => _Calendar(
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      range: tested.value,
      onRangeChanged: tested.onChanged,
    ),
  );

  testTimeRangePicker(
    app: app,
    picker: (tested) => RawTimeRangeDraft(
      value: tested.value,
      onChanged: tested.onChanged,
      builder: (context, range, onChanged) => RawTimeRangeField(
        value: range,
        onChanged: onChanged,
        alwaysUse24HourFormat: tested.alwaysUse24HourFormat,
        segmentBuilder: (context, segment) => Text(segment.text),
      ),
    ),
    opens: false,
  );
}
