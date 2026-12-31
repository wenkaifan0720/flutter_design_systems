// testMonthSwipe on a calendar drawn here.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/month_swipe.dart';

void main() {
  testMonthSwipe(
    app: (home) => WidgetsApp(
      color: const Color(0xFFFFFFFF),
      textStyle: const TextStyle(color: Color(0xFF101010), fontSize: 14),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: home,
    ),
    calendar: () => const _Calendar(),
  );
}

class _Calendar extends StatefulWidget {
  const _Calendar();

  @override
  State<_Calendar> createState() => _CalendarState();
}

class _CalendarState extends State<_Calendar> {
  final _controller = RawCalendarController(
    firstDate: DateTime(2026),
    lastDate: DateTime(2026, 12, 31),
    selectedDate: DateTime(2026, 5, 6),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 280,
    child: RawCalendarDatePicker(
      controller: _controller,
      headerBuilder: (context, header) => Text(header.label),
      dayBuilder: (context, day, _) =>
          SizedBox(height: 40, child: Center(child: Text(day.label))),
    ),
  );
}
