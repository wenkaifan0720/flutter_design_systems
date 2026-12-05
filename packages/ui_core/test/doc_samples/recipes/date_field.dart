// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// A date field: the day typed into segments, or picked from a month in a
/// popover beside them.
class NotesDateField extends StatelessWidget {
  const NotesDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.helper,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?>? onChanged;
  final DateTime firstDate;
  final DateTime lastDate;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return RawInputDecorator(
      labelText: label,
      helperText: helper,
      enabled: onChanged != null,
      builder: (context, parts) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [?parts.label, parts.control, ?(parts.error ?? parts.helper)],
      ),
      // The field's own height, which a pointer's 24 px minimum would not give.
      child: RawControlBox(
        minHeight: 40,
        alignment: AlignmentDirectional.centerStart,
        child: Row(
          children: [
            Expanded(
              child: RawDateField(
                value: value,
                onChanged: onChanged,
                firstDate: firstDate,
                lastDate: lastDate,
                semanticLabel: label,
                literalBuilder: (context, text) =>
                    ExcludeSemantics(child: Text(text)),
                segmentBuilder: (context, segment) => DecoratedBox(
                  decoration: BoxDecoration(
                    color: segment.states.contains(WidgetState.focused)
                        ? const Color(0xFFDBEAFE)
                        : null,
                  ),
                  child: Text(
                    segment.text,
                    style: TextStyle(
                      color: segment.isPlaceholder
                          ? const Color(0xFF64748B)
                          : const Color(0xFF0F172A),
                    ),
                  ),
                ),
              ),
            ),
            RawPopover(
              semanticLabel: words.datePickerHelpText,
              role: SemanticsRole.dialog,
              anchorBuilder: (context, anchor) => RawTapTargetPadding(
                child: RawButton(
                  semanticLabel: words.datePickerHelpText,
                  onPressed: onChanged == null ? null : anchor.toggle,
                  builder: (context, states, child) =>
                      const SizedBox.square(dimension: 24, child: Text('▾')),
                ),
              ),
              overlayBuilder: (context, info) => NotesMonth(
                initial: value,
                firstDate: firstDate,
                lastDate: lastDate,
                onPicked: (day) {
                  onChanged?.call(day);
                  info.close();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The month the popover shows: the calendar's controller holds the days,
/// the dayBuilder paints each.
class NotesMonth extends StatefulWidget {
  const NotesMonth({
    super.key,
    required this.initial,
    required this.firstDate,
    required this.lastDate,
    required this.onPicked,
  });

  final DateTime? initial;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onPicked;

  @override
  State<NotesMonth> createState() => _NotesMonthState();
}

class _NotesMonthState extends State<NotesMonth> {
  late final RawCalendarController _controller = RawCalendarController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    // Null opens on no day struck: today is drawn as today, not as chosen.
    selectedDate: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        border: Border.all(color: const Color(0xFF94A3B8)),
      ),
      child: SizedBox(
        width: 300,
        child: RawCalendarDatePicker(
          controller: _controller,
          onChanged: widget.onPicked,
          dayBuilder: (context, day, states) => Center(
            child: Text(
              day.label,
              style: TextStyle(
                color: states.contains(WidgetState.selected)
                    ? const Color(0xFF2563EB)
                    : const Color(0xFF0F172A),
                fontWeight: day.isToday ? FontWeight.w700 : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
