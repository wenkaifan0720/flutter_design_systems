import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/ground.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'calendar.dart';
import 'common.dart';
import 'field.dart';
import 'icon.dart';
import 'icon_button.dart';
import 'menu_surface.dart';
import 'select.dart';
import 'text_field.dart';

/// A field for a date, with a button that opens a calendar.
///
/// With a mouse and a keyboard the day, the month and the year can be typed or
/// changed with the arrow keys, and Alt with the down arrow opens the calendar.
/// With a finger the whole field opens it.
///
/// ```dart
/// MacOsXDateField(
///   labelText: 'Due:',
///   value: due,
///   onChanged: (date) => setState(() => due = date),
/// )
/// ```
///
/// {@category Forms}
class MacOsXDateField extends StatefulWidget {
  /// A date field with [value].
  const MacOsXDateField({
    super.key,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.currentDate,
    this.selectableDayPredicate,
    this.autofocus = false,
    this.onEditingComplete,
    this.labelText,
    this.labelWidth,
    this.semanticLabel,
    this.style,
    this.calendarStyle,
  });

  /// The date; null for none.
  final DateTime? value;

  /// Called with the new date, or with null when a part of it is cleared; null
  /// disables the field.
  final ValueChanged<DateTime?>? onChanged;

  /// The first date that can be chosen; null for the year 1900.
  final DateTime? firstDate;

  /// The last date that can be chosen; null for the year 2199.
  final DateTime? lastDate;

  /// Today, which is red in the calendar; null for the device's date.
  final DateTime? currentDate;

  /// Whether a day can be chosen in the calendar; null allows all.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Whether it gets the focus when it appears.
  final bool autofocus;

  /// Called when the user presses Enter.
  final VoidCallback? onEditingComplete;

  /// The label.
  final String? labelText;

  /// The width of the label before it, as in [MacOsXField.labelWidth]; null
  /// puts it above.
  final double? labelWidth;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Its style, over [MacOsXThemeData.selectStyle].
  ///
  /// Uses only `foregroundColor`, `minimumSize`, `textStyle` and
  /// `mouseCursor`.
  final MacOsXStyle? style;

  /// The style of its calendar, over [MacOsXThemeData.calendarStyle].
  final MacOsXStyle? calendarStyle;

  @override
  State<MacOsXDateField> createState() => _MacOsXDateFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _MacOsXDateFieldState extends State<MacOsXDateField> {
  final MenuController _calendar = MenuController();

  bool get _enabled => widget.onChanged != null;

  List<MacOsXStyle?> get _layers => [
    widget.style,
    MacOsXTheme.of(context).selectStyle,
  ];

  KeyEventResult _key(KeyEvent event, VoidCallback toggle) {
    if (!_enabled ||
        event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.arrowDown ||
        !HardwareKeyboard.instance.isAltPressed) {
      return KeyEventResult.ignored;
    }
    toggle();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final touched = MacOsXTheme.isTouched(context);
    return MacOsXField(
      labelText: widget.labelText,
      labelWidth: widget.labelWidth,
      enabled: _enabled,
      child: RawPopover(
        controller: _calendar,
        motion: RawMotion.none,
        closeMotion: RawMotionPolicy.of(context).reduceMotion
            ? RawMotion.none
            : const RawMotion.timed(duration: Duration(milliseconds: 180)),
        placement: const RawPopoverPlacement(
          gap: 4,
          margin: 8,
          fit: RawPopoverFit.whole,
          matchAnchorWidth: false,
          maxWidth: double.infinity,
        ),
        anchorBuilder: (context, anchor) => touched
            ? _button(context, anchor)
            : Focus(
                canRequestFocus: false,
                skipTraversal: true,
                includeSemantics: false,
                onKeyEvent: (_, event) => _key(event, anchor.toggle),
                child: _typed(context, anchor),
              ),
        overlayBuilder: (context, info) => FadeTransition(
          opacity: info.animation,
          child: _Surface(
            isTouched: touched,
            child: MacOsXCalendar(
              selectedDate: widget.value,
              autofocus: true,
              onDateChanged: (day) {
                info.close();
                widget.onChanged?.call(day);
              },
              firstDate: widget.firstDate,
              lastDate: widget.lastDate,
              currentDate: widget.currentDate,
              selectableDayPredicate: widget.selectableDayPredicate,
              style: widget.calendarStyle,
            ),
          ),
        ),
      ),
    );
  }

  // With a finger.
  Widget _button(BuildContext context, RawOverlayAnchor anchor) {
    final value = widget.value;
    final date = value == null
        ? null
        : RawWidgetsLocalizations.of(context).formatMediumDate(value);
    return RawTapTargetPadding(
      child: RawButton(
        onPressed: _enabled ? anchor.toggle : null,
        autofocus: widget.autofocus,
        expanded: anchor.isOpen,
        semanticLabel: widget.labelText == null ? widget.semanticLabel : null,
        semanticValue: date,
        mouseCursor: macOsXCursor(_layers),
        builder: (context, states, _) => MacOsXPopUpFace(
          label: date,
          isOpen: anchor.isOpen,
          states: states,
          layers: _layers,
        ),
      ),
    );
  }

  // With a mouse and a keyboard.
  Widget _typed(BuildContext context, RawOverlayAnchor anchor) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final states = {if (!_enabled) WidgetState.disabled};
    final look = RawStyleOf(_layers, states);
    final words = theme.textTheme.body.merge(look.textStyle);
    final scale = macOsXScaleOf(context, words);
    final ink = macOsXInk(look.foregroundColor ?? c.text, disabled: !_enabled);
    final digit = macOsXWidthOf(context, '0', words);
    Widget word(String text, Color color) => ExcludeSemantics(
      child: macOsXLabel(Text(text), style: words, color: color),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6 * scale,
      children: [
        Flexible(
          child: RawDateField(
            value: widget.value,
            onChanged: widget.onChanged,
            firstDate: widget.firstDate,
            lastDate: widget.lastDate,
            currentDate: widget.currentDate,
            autofocus: widget.autofocus,
            onEditingComplete: widget.onEditingComplete,
            semanticLabel: widget.semanticLabel ?? widget.labelText,
            literalBuilder: (context, text) => word(text, ink),
            segmentBuilder: (context, part) {
              final focused = part.states.contains(WidgetState.focused);
              // As wide as its longest number, and the number at the end.
              return ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth:
                      digit * (part.type == RawDateSegmentType.year ? 4 : 2),
                ),
                child: MacOsXPaint(
                  painter: (canvas) {
                    if (!focused) return;
                    final Size(:width, :height) = canvas.size;
                    canvas.rect(-1, 0, width + 2, height, c.selection);
                  },
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    widthFactor: 1,
                    heightFactor: 1,
                    child: word(
                      part.text,
                      part.isPlaceholder ? c.secondaryText : ink,
                    ),
                  ),
                ),
              );
            },
            frameBuilder: (context, states, parts) => MacOsXPaint(
              minSize: look.minimumSize ?? Size(0, 21 * scale),
              painter: (canvas) => macOsXFieldFace(
                canvas,
                c,
                color: c.field,
                scale: scale,
                isFocused: states.contains(WidgetState.focused),
                isDisabled: !_enabled,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 5 * scale,
                  vertical: 2,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: 1,
                  heightFactor: 1,
                  child: parts,
                ),
              ),
            ),
          ),
        ),
        MacOsXIconButton(
          semanticLabel: RawWidgetsLocalizations.of(context).datePickerHelpText,
          onPressed: _enabled ? anchor.toggle : null,
          child: const MacOsXIcon(MacOsXIcons.calendar),
        ),
      ],
    );
  }
}

// What the calendar stands on: stripes with a mouse, and nothing with a finger,
// where it is a card.
class _Surface extends StatelessWidget {
  const _Surface({required this.isTouched, required this.child});

  final bool isTouched;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = MacOsXTheme.of(context).colors;
    return MacOsXPaint(
      painter: (canvas) => canvas.shadow(
        0,
        0,
        canvas.size.width,
        canvas.size.height,
        MacOsXMenuSurface.shadow,
      ),
      foregroundPainter: c.isDark ? macOsXEdge : null,
      child: isTouched
          ? child
          : MacOsXStripes(
              colors: c.menu,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
                child: child,
              ),
            ),
    );
  }
}
