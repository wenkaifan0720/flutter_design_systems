import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'icon.dart';

/// A small button that is on or off, such as one of the filters above a list.
/// While it is on, it stays pressed and has a tick.
///
/// With [onPressed] it is a plain button, and with neither it only shows its
/// label. With [onDeleted] it has a cross that removes it.
///
/// ```dart
/// Win95Chip(
///   label: const Text('Needs you'),
///   selected: needsYou,
///   onSelected: (value) => setState(() => needsYou = value),
/// )
/// ```
///
/// {@category Choices}
class Win95Chip extends StatelessWidget {
  /// A chip that says [label].
  const Win95Chip({
    super.key,
    required this.label,
    this.selected = false,
    this.onSelected,
    this.onPressed,
    this.onDeleted,
    this.deleteLabel,
    this.icon,
    this.enabled = true,
    this.focusNode,
    this.statesController,
    this.style,
  }) : assert(
         onSelected == null || onPressed == null,
         'a press turns the chip on or acts, not both',
       );

  /// The label.
  final Widget label;

  /// Whether it is on.
  final bool selected;

  /// Called with the new value.
  final ValueChanged<bool>? onSelected;

  /// Called when it is pressed, for a chip that is a button.
  final VoidCallback? onPressed;

  /// Called by its cross; null shows none.
  final VoidCallback? onDeleted;

  /// The name of the cross for a screen reader; null is "Delete" with the
  /// label, in the app's language.
  final String? deleteLabel;

  /// An icon before the label, 16 pixels wide and high. The tick takes its
  /// place.
  final Widget? icon;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [Win95ThemeData.chipStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `minimumSize`,
  /// `textStyle` and `mouseCursor`.
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    if (onDeleted == null) return _chip(context, null);
    final width = Win95Theme.isTouched(context) ? 28 : 15;
    return IntrinsicWidth(
      child: RawListRow(
        control: _cross(context),
        builder: (context, room) => _chip(
          context,
          SizedBox(
            width: Win95Grid.of(context).size(width),
            height: 0,
            child: room,
          ),
        ),
      ),
    );
  }

  Widget _chip(BuildContext context, Widget? room) {
    final theme = Win95Theme.of(context);
    final change = onSelected;
    final press =
        onPressed ?? (change == null ? null : () => change(!selected));
    final layers = [style, theme.chipStyle];
    if (press == null) {
      return RawTapTargetPadding(
        child: _face(context, layers, {
          if (selected) WidgetState.selected,
          if (!enabled) WidgetState.disabled,
        }, room),
      );
    }
    return RawTapTargetPadding(
      child: RawButton(
        onPressed: enabled ? press : null,
        selected: selected,
        semanticSelected: change == null ? null : selected,
        focusNode: focusNode,
        statesController: statesController,
        mouseCursor: win95Cursor(layers),
        builder: (context, states, _) => _face(context, layers, states, room),
      ),
    );
  }

  Widget _face(
    BuildContext context,
    List<Win95Style?> layers,
    Set<WidgetState> states,
    Widget? room,
  ) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final look = Win95StyleOf(layers, states);
    final touched = Win95Theme.isTouched(context);
    final disabled = states.contains(WidgetState.disabled);
    final pressed = states.contains(WidgetState.pressed);
    final still = onSelected == null && onPressed == null;
    final words = look.text(
      selected
          ? theme.textTheme.caption.copyWith(fontWeight: FontWeight.w700)
          : theme.textTheme.caption,
    );
    final ink = disabled ? c.disabledText : look.foregroundColor ?? c.text;
    final times = win95TimesOf(context, words);
    final glyph = icon;
    final tick = win95HasLargeMarks(context)
        ? (Win95Icons.check.bitmap, 18)
        : (win95Tick, 9);
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (selected)
          Win95Paint(
            size: (tick.$2 * times, tick.$1.height * times),
            painter: (canvas) => canvas.bitmap(
              tick.$1,
              (canvas.width - tick.$1.width * times) ~/ 2,
              0,
              ink,
              times: times,
            ),
          )
        else if (glyph != null)
          win95Icon(context, glyph, times: times, disabled: disabled),
        Flexible(
          child: win95Padding(
            context,
            win95Label(context, label, style: words, color: ink),
            start: selected
                ? 2
                : glyph != null
                ? 5
                : 0,
          ),
        ),
        ?room,
      ],
    );
    final marked = selected || glyph != null;
    final side = touched ? 11 : 8;
    return Win95Paint(
      minSize: look.pixelMinimumSize(grid) ?? (0, touched ? 30 : 21),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas.rect(0, 0, w, h, look.backgroundColor ?? c.face);
        if (still) {
          canvas.edge(Win95Edge.status, c);
        } else if (selected) {
          win95StaysPressed(canvas, c);
        } else {
          canvas.edge(pressed ? Win95Edge.pressed : Win95Edge.button, c);
        }
        if (states.contains(WidgetState.focused)) {
          canvas.dots(3, 3, w - 6, h - 6, c.text);
        }
      },
      child: win95Padding(
        context,
        Win95Align(
          child: !still && (pressed || selected)
              ? win95Shift(context, pressed ? 1 : 0, 1, row)
              : row,
        ),
        start: marked ? 5 : side,
        top: 3,
        end: room != null
            ? 0
            : touched && selected
            ? 9
            : side,
        bottom: 4,
      ),
    );
  }

  Widget _cross(BuildContext context) {
    final words = switch (label) {
      Text(:final data?) => data,
      Text(:final textSpan?) => textSpan.toPlainText(),
      _ => null,
    };
    final delete = RawWidgetsLocalizations.of(context).deleteButtonTooltip;
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final touched = Win95Theme.isTouched(context);
    return RawButton(
      onPressed: enabled ? onDeleted : null,
      semanticLabel: deleteLabel ?? [delete, ?words].join(' '),
      mouseCursor: win95Cursor([style, theme.chipStyle]),
      builder: (context, states, _) {
        final by = states.contains(WidgetState.pressed) ? 1 : 0;
        return Win95Paint(
          size: touched ? (28, grid.ceil(40)) : (15, 19),
          painter: (canvas) {
            final mark = touched ? _largeCross : _cross7;
            canvas.bitmap(
              mark,
              (canvas.width - mark.width) ~/ 2 - 1 + by,
              (canvas.height - mark.height) ~/ 2 + by,
              states.contains(WidgetState.disabled) ? c.disabledText : c.text,
            );
            if (states.contains(WidgetState.focused)) {
              canvas.dots(
                1,
                touched ? 8 : 2,
                canvas.width - 4,
                canvas.height - (touched ? 16 : 4),
                c.text,
              );
            }
          },
        );
      },
    );
  }

  static final Win95Bitmap _cross7 = Win95Bitmap(const [
    '##...##',
    '.##.##.',
    '..###..',
    '.##.##.',
    '##...##',
  ]);

  static final Win95Bitmap _largeCross = Win95Icons.close.bitmap;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has('onSelected', onSelected),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(ObjectFlagProperty<VoidCallback>.has('onDeleted', onDeleted))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
