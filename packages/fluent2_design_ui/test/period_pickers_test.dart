// What every design system's weeks, months, quarters, years and ranges of times have to do.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/period_pickers.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  setUpAll(() => loadFontManifest(package: 'fluent2_design_ui'));

  for (final device in Fluent2Device.values) {
    Widget app(Widget child, TextDirection direction) => Fluent2App(
      device: device,
      debugShowCheckedModeBanner: false,
      builder: (context, app) =>
          Directionality(textDirection: direction, child: app!),
      home: child,
    );

    group(device.name, () {
      testPeriodPickers(
        app: app,
        picker: (tested) => Fluent2DatePicker(
          semanticLabel: 'Period',
          unit: tested.unit,
          firstDate: tested.firstDate,
          lastDate: tested.lastDate,
          today: tested.currentDate,
          firstDayOfWeek: tested.firstWeekday,
          value: tested.value,
          onChanged: tested.onChanged,
        ),
      );
      group('in the page', () {
        testPeriodPickers(
          app: app,
          picker: (tested) => Fluent2Calendar(
            unit: tested.unit,
            firstDate: tested.firstDate,
            lastDate: tested.lastDate,
            today: tested.currentDate,
            firstDayOfWeek: tested.firstWeekday,
            value: tested.value,
            onChanged: tested.onChanged,
          ),
          rangePicker: (tested) => _Range(tested),
          isInPage: true,
        );
      });
      testTimeRangePicker(
        app: app,
        picker: (tested) => Fluent2TimeRangePicker(
          semanticLabel: 'Working hours',
          value: tested.value,
          use24Hour: tested.alwaysUse24HourFormat,
          onChanged: tested.onChanged,
        ),
      );
    });
  }
}

class _Range extends StatefulWidget {
  const _Range(this.tested);

  final PeriodRangePickerCase tested;

  @override
  State<_Range> createState() => _RangeState();
}

class _RangeState extends State<_Range> {
  late final controller = RawCalendarController(
    mode: RawCalendarMode.range,
    unit: widget.tested.unit,
    firstDate: widget.tested.firstDate,
    lastDate: widget.tested.lastDate,
    currentDate: widget.tested.currentDate,
  );

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Fluent2DateRangePicker(
    controller: controller,
    firstDayOfWeek: widget.tested.firstWeekday,
    onChanged: (range) {
      if (range?.end != null) widget.tested.onChanged(range!);
    },
  );
}
