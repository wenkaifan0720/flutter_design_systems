/// Columns in which a time is chosen: the hours and the minutes.
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../localizations.dart';
import '../shapes.dart';
import '../theme.dart';
import 'field.dart';
import 'kit_paint.dart';
import 'styled.dart';

const double _item = 32;
const int _visible = 5;
const int _minuteStep = 5;

/// The hours and the minutes side by side. Every fifth minute is there, and that of
/// [value].
class MinimalTimeColumns extends StatelessWidget {
  /// Columns at [value].
  const MinimalTimeColumns({
    super.key,
    required this.value,
    this.isChosen = true,
    required this.use24HourFormat,
    required this.onChanged,
  });

  /// The widest they are where they don't fill their box.
  static const double maxWidth = 208;

  /// The time.
  final RawTimeOfDay value;

  /// Whether [value] is marked. Else it is only where the columns start.
  final bool isChosen;

  /// Whether it shows 24 hours instead of AM and PM.
  final bool use24HourFormat;

  /// Called with the time that is pressed; null disables them.
  final ValueChanged<RawTimeOfDay>? onChanged;

  @override
  Widget build(BuildContext context) {
    final words = MinimalLocalizations.of(context);
    final minutes = <int>{
      for (var m = 0; m < 60; m += _minuteStep) m,
      value.minute,
    }.toList()..sort();
    // The figures in the reader's digits (Arabic-Indic in Arabic), as
    // Material's time picker sets its hours.
    String hourText(int h) => use24HourFormat
        ? words.digits(h, width: 2)
        : '${words.digits(h % 12 == 0 ? 12 : h % 12)} '
              '${h < 12 ? words.anteMeridiem : words.postMeridiem}';
    void Function(int)? to(RawTimeOfDay Function(int n) time) =>
        switch (onChanged) {
          final onChanged? => (n) => onChanged(time(n)),
          null => null,
        };
    // Hour then minute in every language, as the time itself prints.
    return Row(
      textDirection: TextDirection.ltr,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _TimeColumn(
            label: words.hour,
            values: List<int>.generate(24, (h) => h),
            selected: value.hour,
            isChosen: isChosen,
            text: hourText,
            onChanged: to((h) => RawTimeOfDay(hour: h, minute: value.minute)),
          ),
        ),
        const SizedBox.square(dimension: MinimalSpacing.s8),
        Expanded(
          child: _TimeColumn(
            label: words.minute,
            values: minutes,
            selected: value.minute,
            isChosen: isChosen,
            text: (m) => words.digits(m, width: 2),
            onChanged: to((m) => RawTimeOfDay(hour: value.hour, minute: m)),
          ),
        ),
      ],
    );
  }
}

/// A column with the hours or the minutes, which starts again after the last
/// one.
class _TimeColumn extends StatefulWidget {
  const _TimeColumn({
    required this.label,
    required this.values,
    required this.selected,
    required this.isChosen,
    required this.text,
    required this.onChanged,
  });

  final String label;
  final List<int> values;
  final int selected;
  final bool isChosen;
  final String Function(int) text;
  final ValueChanged<int>? onChanged;

  @override
  State<_TimeColumn> createState() => _TimeColumnState();
}

class _TimeColumnState extends State<_TimeColumn> {
  // Focus shows as ui_core's parts show it: after a key, not after a
  // click (on the web, a click that focuses through semantics too).
  late final RawFocusShown _shown = RawFocusShown((shown) {
    if (mounted) setState(() => _focus = shown);
  });

  /// How often the values repeat, so that no scroll reaches an end.
  static const int _laps = 200;

  /// The rows above the middle one.
  static const int _above = _visible ~/ 2;

  /// The index of the selected value, or of the nearest one.
  int get _selectedIndex {
    final values = widget.values;
    final index = values.indexOf(widget.selected);
    if (index >= 0) return index;
    var best = 0;
    for (var i = 1; i < values.length; i++) {
      if ((values[i] - widget.selected).abs() <
          (values[best] - widget.selected).abs()) {
        best = i;
      }
    }
    return best;
  }

  /// The scroll offset that puts the selected value in the middle, near [near]
  /// when it is given.
  double _centred({double? near}) {
    final n = widget.values.length;
    const item = _item;
    final middle = near == null
        ? _laps ~/ 2 * n
        : (near / item).round() + _above;
    final row = middle - (middle - _selectedIndex + n ~/ 2) % n + n ~/ 2;
    return (row - _above) * item;
  }

  late final ScrollController _scroll = ScrollController(
    initialScrollOffset: _centred(),
  );

  @override
  void didUpdateWidget(_TimeColumn oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected == widget.selected || !_scroll.hasClients) return;
    // A picked value glides to the middle row, so the pair stays one band.
    final target = _centred(near: _scroll.offset);
    if (context.minimalStill) {
      _scroll.jumpTo(target);
    } else {
      _scroll.animateTo(
        target,
        duration: MinimalMotion.of(context).fast,
        curve: MinimalMotion.of(context).curve,
      );
    }
  }

  @override
  void dispose() {
    _shown.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool _focus = false;

  /// The value [by] rows after the selected one.
  int _stepped(int by) {
    final values = widget.values;
    final n = values.length;
    return values[((_selectedIndex + by) % n + n) % n];
  }

  void _step(int by) => widget.onChanged?.call(_stepped(by));

  // The wheel takes the tap and picks the row under it.
  void _tapAt(Offset at) {
    final values = widget.values;
    final row = ((_scroll.offset + at.dy) / _item).floor();
    widget.onChanged?.call(values[row % values.length]);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final onChanged = widget.onChanged;
    final cell = MinimalShapes.inset(t.shapes.small, 1);
    final text = widget.text;
    final list = SizedBox(
      height: _item * _visible,
      child: ListView.builder(
        controller: _scroll,
        itemExtent: _item,
        itemCount: widget.values.length * _laps,
        itemBuilder: (context, i) {
          final v = widget.values[i % widget.values.length];
          final selected = widget.isChosen && v == widget.selected;
          return Container(
            alignment: Alignment.center,
            // The picked value says so in ink, as a chosen chip does: its
            // hairline and figure in the ink, the figure at medium weight,
            // the rest muted. No wash, and no second accent slab beside the
            // calendar's. The keyboard's ring stands round it.
            decoration: minimalFrame(
              cell,
              side: selected
                  ? minimalLineSide(t.foreground, t.borderWidth)
                  : BorderSide.none,
            ),
            foregroundDecoration: selected && _focus
                ? minimalRingFrame(
                    cell,
                    ring: t.ring,
                    gapColor: minimalBackgroundColor(context),
                    width: t.focusWidth,
                  )
                : null,
            child: Text(
              text(v),
              style: selected
                  ? t.monoValue.medium.c(t.foreground)
                  : t.monoValue.c(t.mutedForeground),
              // A time reads left to right in every language, its period
              // after the hour (5 AM, never AM 5).
              textDirection: TextDirection.ltr,
            ),
          );
        },
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: MinimalSpacing.s4),
          child: ExcludeSemantics(
            child: Text(
              upperCaseFor(widget.label, Localizations.maybeLocaleOf(context)),
              style: t.label,
              textAlign: TextAlign.center,
            ),
          ),
        ),
        // The column is one control: a tap picks the row under it, the
        // arrow keys step it, and a screen reader adjusts it.
        RawValueSemantics(
          label: widget.label,
          container: true,
          enabled: onChanged != null,
          value: text(widget.selected),
          increasedValue: onChanged == null ? null : text(_stepped(1)),
          decreasedValue: onChanged == null ? null : text(_stepped(-1)),
          onIncrease: onChanged == null ? null : () => _step(1),
          onDecrease: onChanged == null ? null : () => _step(-1),
          child: ExcludeSemantics(
            child: FocusableActionDetector(
              enabled: onChanged != null,
              mouseCursor: onChanged == null
                  ? SystemMouseCursors.basic
                  : SystemMouseCursors.click,
              onFocusChange: _shown.onFocusChange,
              shortcuts: const <ShortcutActivator, Intent>{
                SingleActivator(LogicalKeyboardKey.arrowDown): _WheelStep(1),
                SingleActivator(LogicalKeyboardKey.arrowUp): _WheelStep(-1),
              },
              actions: <Type, Action<Intent>>{
                _WheelStep: CallbackAction<_WheelStep>(
                  onInvoke: (intent) {
                    _step(intent.by);
                    return null;
                  },
                ),
              },
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: onChanged == null
                    ? null
                    : (d) => _tapAt(d.localPosition),
                child: list,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A step of [by] rows in a time column.
class _WheelStep extends Intent {
  const _WheelStep(this.by);

  final int by;
}
