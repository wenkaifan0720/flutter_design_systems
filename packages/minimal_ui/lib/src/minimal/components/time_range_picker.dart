/// A picker for a range of times in a day.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../format.dart';
import '../helpers/field.dart';
import '../helpers/month_grid.dart';
import '../helpers/range_box.dart';
import '../helpers/time_columns.dart';
import '../localizations.dart';
import '../theme.dart';
import 'form_field.dart';
import 'menu.dart';
import 'sheet.dart';

export 'package:ui_core/ui_core.dart' show RawTimeOfDay, RawTimeRange;

/// A field for a range of times in a day, such as working hours. It opens columns
/// with the hours and the minutes of the start and of the end.
///
/// An end before the start is on the next day, such as for a night shift. The field
/// says so, with the length. A start that passes the end takes it along.
///
/// On a phone the columns stand in a sheet and the choice counts after Done.
/// Elsewhere they are in a popover and it counts at once. For two dates with their
/// times, use two `MinimalDateTimePicker`s.
///
/// ```dart
/// MinimalTimeRangePicker(
///   labelText: 'Working hours',
///   value: hours,
///   onChanged: (range) => setState(() => hours = range),
/// )
/// ```
class MinimalTimeRangePicker extends StatefulWidget {
  /// A field labelled [labelText], at [value].
  const MinimalTimeRangePicker({
    super.key,
    this.labelText,
    required this.value,
    required this.onChanged,
    this.hintText,
    this.use24HourFormat = true,
    this.focusNode,
    this.style,
    this.errorText,
    this.invalid = false,
  });

  /// The label above it, also the name for a screen reader.
  final String? labelText;

  /// The chosen range. While it is null it shows [hintText], and the columns start
  /// at 9:00 and 17:00 without choosing them.
  final RawTimeRange? value;

  /// Called with the new range; null disables it. The same time twice is no range:
  /// the columns say so, and your app doesn't get it.
  final ValueChanged<RawTimeRange>? onChanged;

  /// Shown while [value] is null; [MinimalLocalizations.choose] when null.
  final String? hintText;

  /// Whether it shows 24 hours instead of AM and PM.
  final bool use24HourFormat;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [MinimalComponentThemes.dateRangePicker]. The columns don't
  /// use it.
  ///
  /// Also uses `iconColor`.
  final MinimalStyle? style;

  /// The error text under it. In a [MinimalFormField], give it to the field
  /// instead.
  final String? errorText;

  /// Whether the range is wrong: the border is red, without an error text.
  final bool invalid;

  @override
  State<MinimalTimeRangePicker> createState() => _MinimalTimeRangePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        DiagnosticsProperty<RawTimeRange>('value', value, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawTimeRange>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(
        FlagProperty(
          'use24HourFormat',
          value: use24HourFormat,
          ifFalse: 'use24HourFormat: false',
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'));
  }
}

/// The length of [range], and that it ends on the next day.
List<String> _lengthOf(BuildContext context, RawTimeRange range) {
  final words = RawPeriodWords.of(context);
  return [
    words.durationLabel(range.duration),
    if (range.endsNextDay) words.nextDayLabel,
  ];
}

class _MinimalTimeRangePickerState extends State<MinimalTimeRangePicker> {
  final GlobalKey _box = GlobalKey();
  bool _isOpen = false;

  Future<void> _open() async {
    setState(() => _isOpen = true);
    await _choose();
    if (mounted) setState(() => _isOpen = false);
  }

  Future<void> _choose() async {
    final words = MinimalLocalizations.of(context);
    final name = widget.labelText ?? widget.hintText ?? words.choose;
    final opener = _box.currentContext!;
    _TimeRangeColumns columns(ValueChanged<RawTimeRange> onChanged) =>
        _TimeRangeColumns(
          value: widget.value,
          use24HourFormat: widget.use24HourFormat,
          onChanged: onChanged,
        );
    if (!MinimalLayout.isCompact(context)) {
      final box = opener.findRenderObject()! as RenderBox;
      await minimalPopover<void>(
        context,
        opener: opener,
        isWhole: true,
        anchor: box.localToGlobal(Offset.zero) & box.size,
        semanticLabel: name,
        width: _TimeRangeColumns.width + 2 * MinimalSpacing.s16,
        builder: (context) => Padding(
          padding: const EdgeInsets.all(MinimalSpacing.s16),
          child: columns((range) {
            if (!range.isEmpty) widget.onChanged?.call(range);
          }),
        ),
      );
      return;
    }
    RawTimeRange? draft;
    final result = await minimalFocusBack(
      opener,
      () => showMinimalBottomSheet<RawTimeRange>(
        context,
        title: Text(name),
        leading: MinimalSheetAction.cancel(Text(words.cancel)),
        trailing: MinimalSheetAction(
          Text(words.done),
          isDefaultAction: true,
          // The same time twice stays open, with the line that says so.
          onPressed: () {
            if (draft?.isEmpty ?? false) return;
            Navigator.of(context, rootNavigator: true).pop(draft);
          },
        ),
        builder: (context) =>
            MinimalWideMonth(child: columns((range) => draft = range)),
      ),
    );
    if (result != null && mounted) widget.onChanged?.call(result);
  }

  String _timeText(RawTimeOfDay time) {
    final at = DateTime(2000, 1, 1, time.hour, time.minute);
    return widget.use24HourFormat
        ? MinimalFormat.clock(context, at)
        : MinimalFormat.time12(context, at);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final value = widget.value;
    final label = widget.labelText;
    final text = value == null
        ? (widget.hintText ?? MinimalLocalizations.of(context).choose)
        : rangeWords(context, _timeText(value.start), _timeText(value.end));
    final length = value == null ? null : _lengthOf(context, value);
    return minimalLabelledBox(
      context,
      labelText: label,
      errorText: widget.errorText,
      enabled: widget.onChanged != null,
      box: MinimalRangeBox(
        key: _box,
        icon: LucideIcons.clock,
        text: text,
        note: length?.join(' · '),
        isUnset: value == null,
        semanticLabel: [?label, text, ...?length].join(', '),
        isOpen: _isOpen,
        isWrong:
            widget.invalid ||
            widget.errorText != null ||
            MinimalFieldErrorScope.of(context),
        styles: [widget.style, t.components.dateRangePicker],
        focusNode: widget.focusNode,
        onPressed: widget.onChanged == null ? null : _open,
      ),
    );
  }
}

/// The hours and minutes of both times, and the length between them.
class _TimeRangeColumns extends StatefulWidget {
  const _TimeRangeColumns({
    required this.value,
    required this.use24HourFormat,
    required this.onChanged,
  });

  /// The width with both times side by side.
  static const double width =
      2 * MinimalTimeColumns.maxWidth + MinimalSpacing.s24;

  final RawTimeRange? value;
  final bool use24HourFormat;

  /// Called with each range that is pressed, also with the same time twice.
  final ValueChanged<RawTimeRange> onChanged;

  @override
  State<_TimeRangeColumns> createState() => _TimeRangeColumnsState();
}

class _TimeRangeColumnsState extends State<_TimeRangeColumns> {
  late bool _isChosen = widget.value != null;
  late RawTimeRange _range =
      widget.value ??
      const RawTimeRange(
        RawTimeOfDay(hour: 9, minute: 0),
        RawTimeOfDay(hour: 17, minute: 0),
      );

  void _choose(RawTimeRange range) {
    setState(() {
      _range = range;
      _isChosen = true;
    });
    widget.onChanged(range);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final words = RawPeriodWords.of(context);
    Widget time(
      String name,
      RawTimeOfDay value,
      ValueChanged<RawTimeOfDay> to,
    ) => Semantics(
      container: true,
      explicitChildNodes: true,
      label: name,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: MinimalSpacing.s8,
        children: [
          ExcludeSemantics(
            child: Text(
              name,
              style: t.body.semibold,
              textAlign: TextAlign.center,
            ),
          ),
          MinimalTimeColumns(
            value: value,
            isChosen: _isChosen,
            use24HourFormat: widget.use24HourFormat,
            onChanged: to,
          ),
        ],
      ),
    );
    final start = time(
      words.startTimeLabel,
      _range.start,
      (time) => _choose(_range.withStart(time)),
    );
    final end = time(
      words.endTimeLabel,
      _range.end,
      (time) => _choose(RawTimeRange(_range.start, time)),
    );
    final isWrong = _isChosen && _range.isEmpty;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: MinimalSpacing.s16,
      children: [
        // In a sheet on a phone one stands below the other.
        if (MinimalWideMonth.isAround(context)) ...[
          start,
          end,
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: MinimalSpacing.s24,
            children: [
              Expanded(child: start),
              Expanded(child: end),
            ],
          ),
        // Its place is there from the start, so that nothing moves.
        Semantics(
          liveRegion: true,
          child: Text(
            !_isChosen
                ? ''
                : isWrong
                ? words.sameTimesLabel
                : _lengthOf(context, _range).join(' · '),
            textAlign: TextAlign.center,
            style: t.caption.c(isWrong ? t.destructive : t.mutedForeground),
          ),
        ),
      ],
    );
  }
}
