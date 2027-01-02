import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'spin.dart';

/// A field for a time, with two small buttons to change it. Holding one keeps
/// changing it.
///
/// The buttons and the up and down arrow keys change the hour, the minute or AM
/// and PM, whichever has the focus; the left and right ones go from one to the
/// next. The user can type the time, too.
///
/// ```dart
/// Win95TimeField(
///   labelText: 'Start:',
///   value: start,
///   onChanged: (time) => setState(() => start = time),
/// )
/// ```
///
/// {@category Forms}
class Win95TimeField extends StatefulWidget {
  /// A time field with [value].
  const Win95TimeField({
    super.key,
    required this.value,
    required this.onChanged,
    this.showSeconds = false,
    this.alwaysUse24HourFormat,
    this.autofocus = false,
    this.onEditingComplete,
    this.labelText,
    this.semanticLabel,
    this.style,
  });

  /// The time; null for none.
  final RawTimeOfDay? value;

  /// Called with the new time, or with null when a part of it is cleared; null
  /// disables the field.
  final ValueChanged<RawTimeOfDay?>? onChanged;

  /// Whether it has seconds.
  final bool showSeconds;

  /// Whether it has a 24-hour clock; null is as the user's device and language
  /// have it.
  final bool? alwaysUse24HourFormat;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Called when the user presses Enter.
  final VoidCallback? onEditingComplete;

  /// The label above it. The letter after an `&` is its access key, as in a
  /// [Win95AccessText].
  final String? labelText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// The style of its two buttons, over [Win95ThemeData.numberFieldStyle]. The
  /// field itself has [Win95ThemeData.textFieldStyle].
  ///
  /// Uses only `mouseCursor`.
  final Win95Style? style;

  @override
  State<Win95TimeField> createState() => _Win95TimeFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawTimeOfDay>('value', value))
      ..add(FlagProperty('showSeconds', value: showSeconds, ifTrue: 'seconds'))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _Win95TimeFieldState extends State<Win95TimeField> {
  final FocusNode _parts = FocusNode(
    debugLabel: 'Win95TimeField',
    canRequestFocus: false,
    skipTraversal: true,
  );

  // What the buttons change: what had the focus last.
  RawDateSegmentType _at = RawDateSegmentType.hour;

  @override
  void dispose() {
    _parts.dispose();
    super.dispose();
  }

  void _step(int by) {
    final time = widget.value;
    widget.onChanged?.call(
      time == null
          ? const RawTimeOfDay(hour: 12, minute: 0)
          : switch (_at) {
              RawDateSegmentType.minute => time.replacing(
                minute: (time.minute + by) % 60,
              ),
              RawDateSegmentType.second => time.replacing(
                second: (time.second + by) % 60,
              ),
              RawDateSegmentType.dayPeriod => time.replacing(
                hour: (time.hour + 12) % 24,
              ),
              _ => time.replacing(hour: (time.hour + by) % 24),
            },
    );
  }

  void _focus() {
    if (_parts.hasFocus) return;
    _parts.traversalDescendants.firstOrNull?.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final enabled = widget.onChanged != null;
    final look = Win95StyleOf(
      [theme.textFieldStyle],
      {if (!enabled) WidgetState.disabled},
    );
    final words = look.text(theme.textTheme.body);
    final ink =
        look.foregroundColor ?? (enabled ? c.fieldText : c.disabledText);
    Widget word(String text, Color color) => ExcludeSemantics(
      child: win95Label(context, Text(text), style: words, color: color),
    );
    Widget button(int by) => Win95SpinButton(
      isIncrement: by > 0,
      onStep: enabled ? () => _step(by) : null,
      mouseCursor: win95Cursor([widget.style, theme.numberFieldStyle]),
    );
    return Win95Field(
      labelText: widget.labelText,
      enabled: enabled,
      child: Win95Spin(
        onPressed: enabled ? _focus : null,
        decrement: button(-1),
        increment: button(1),
        field: Focus(
          focusNode: _parts,
          includeSemantics: false,
          child: RawTimeField(
            value: widget.value,
            onChanged: widget.onChanged,
            showSeconds: widget.showSeconds,
            alwaysUse24HourFormat: widget.alwaysUse24HourFormat,
            autofocus: widget.autofocus,
            onEditingComplete: widget.onEditingComplete,
            semanticLabel: widget.semanticLabel,
            literalBuilder: (context, text) => word(text, ink),
            segmentBuilder: (context, part) {
              final focused = part.states.contains(WidgetState.focused);
              if (focused) _at = part.type;
              return Win95Paint(
                painter: (canvas) {
                  if (!focused) return;
                  canvas.rect(0, 0, canvas.width, canvas.height, c.selection);
                },
                child: word(
                  part.text,
                  focused
                      ? c.onSelection
                      : part.isPlaceholder
                      ? c.disabledText
                      : ink,
                ),
              );
            },
            frameBuilder: (context, states, parts) {
              final room =
                  look.pixelPadding(grid, Directionality.of(context)) ??
                  (Win95Theme.isTouched(context)
                      ? (left: 12, top: 3, right: 12, bottom: 5)
                      : (left: 3, top: 3, right: 3, bottom: 5));
              final (above, below) = win95RoomAbout(
                context,
                win95LineOf(context, words),
                room.top,
                room.bottom,
              );
              return Win95Paint(
                minSize: look.pixelMinimumSize(grid) ?? (21, 21),
                painter: (canvas) => canvas
                  ..rect(
                    0,
                    0,
                    canvas.width,
                    canvas.height,
                    look.backgroundColor ?? (enabled ? c.field : c.face),
                  )
                  ..edge(Win95Edge.field, c),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    grid.size(room.left),
                    grid.size(above),
                    grid.size(room.right),
                    grid.size(below),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.topStart,
                          heightFactor: 1,
                          child: parts,
                        ),
                      ),
                      SizedBox(width: Win95Spin.widthOf(context)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
