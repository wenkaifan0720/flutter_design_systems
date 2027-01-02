// The check of a schedule passes one drawn by hand on ui_core's RawSchedule.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/schedule.dart';

import 'behaviour_harness.dart';

const _text = TextStyle(fontSize: 11, height: 16 / 11);

Widget _button(String label, VoidCallback? onPressed) => RawButton(
  onPressed: onPressed,
  builder: (context, states, _) => Padding(
    padding: const EdgeInsets.all(4),
    child: Text(label, style: _text),
  ),
);

Widget _header(RawScheduleController controller, RawScheduleHeaderDetails it) =>
    Wrap(
      children: [
        _button('Today', controller.showToday),
        _button('<', it.previous),
        _button('>', it.next),
        Semantics(header: true, child: Text(it.title, style: _text)),
        if (it.isLoading) const Text('...'),
        if (it.retry case final retry?) ...[
          Semantics(
            liveRegion: true,
            child: const Text("Couldn't load results", style: _text),
          ),
          _button('Try again', retry),
        ],
      ],
    );

Widget _event(RawScheduleEventDetails<Object> event) {
  final isSelected = event.states.contains(WidgetState.selected);
  return ColoredBox(
    color: isSelected ? const Color(0xFF335599) : const Color(0xFFCFE0FF),
    child: event.form == RawScheduleEventForm.mark
        ? const SizedBox.square(dimension: 4)
        : event.form == RawScheduleEventForm.row
        ? Text(event.label, style: _text)
        : RawScheduleEventText(event, style: _text, timeStyle: _text),
  );
}

void _list(
  BuildContext context,
  List<RawScheduleEventDetails<ScheduleBooking>> events,
  ValueChanged<ScheduleBooking>? onPressed,
) {
  final overlay = Overlay.of(context);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => ListView(
      children: [
        for (final event in events)
          _button(event.label, () {
            entry.remove();
            onPressed?.call(event.data);
          }),
      ],
    ),
  );
  addTearDown(entry.dispose);
  overlay.insert(entry);
}

void main() => testSchedule(
  app: harness,
  schedule: (it) => LayoutBuilder(
    builder: (context, box) {
      final isLarge = MediaQuery.textScalerOf(context).scale(1) > 1.3;
      return RawSchedule<ScheduleBooking>(
        controller: it.controller,
        view:
            it.view ??
            (box.maxWidth > 600
                ? const RawScheduleView.week()
                : RawScheduleView.days(isLarge ? 2 : 3)),
        events: it.events,
        slotOf: it.slotOf,
        labelOf: it.labelOf,
        selected: it.selected,
        onEventPressed: it.onEventPressed,
        onCreate: it.onCreate,
        onMove: it.onMove,
        onDaysChanged: it.onDaysChanged,
        workingHours: it.workingHours,
        onDayPressed: (day) {
          it.controller.date = day;
          it.onViewChanged?.call(const RawScheduleView.day());
        },
        onMonthPressed: (day) {
          it.controller.date = day;
          it.onViewChanged?.call(const RawScheduleView.month());
        },
        onMorePressed: (context, events) =>
            _list(context, events, it.onEventPressed),
        hourStyle: _text,
        headerBuilder: (context, header) => _header(it.controller, header),
        eventBuilder: (context, event) => _event(event),
        freeBuilder: (context, free) =>
            Text(free.isDrawn ? free.timeLabel : '', style: _text),
      );
    },
  ),
);
