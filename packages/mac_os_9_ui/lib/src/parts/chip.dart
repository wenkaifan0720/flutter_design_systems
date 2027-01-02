import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'bevel_button.dart';
import 'common.dart';
import 'icon.dart';

/// A small button that is on or off, such as one of the filters above a list.
/// While it is on, it stays pressed and has a tick.
///
/// With [onPressed] it is a plain button, and with neither it only shows its
/// label. With [onDeleted] it has a cross that removes it.
///
/// ```dart
/// MacOs9Chip(
///   label: const Text('Needs you'),
///   selected: needsYou,
///   onSelected: (value) => setState(() => needsYou = value),
/// )
/// ```
///
/// {@category Choices}
class MacOs9Chip extends StatelessWidget {
  /// A chip that says [label].
  const MacOs9Chip({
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

  /// Its style, over [MacOs9ThemeData.chipStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `minimumSize`,
  /// `textStyle` and `mouseCursor`.
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    if (onDeleted == null) return _chip(context, null);
    final width = MacOs9Theme.isTouched(context) ? 28 : 15;
    return IntrinsicWidth(
      child: RawListRow(
        control: _cross(context),
        builder: (context, room) => _chip(
          context,
          SizedBox(
            width: MacOs9Grid.of(context).size(width),
            height: 0,
            child: room,
          ),
        ),
      ),
    );
  }

  Widget _chip(BuildContext context, Widget? room) {
    final theme = MacOs9Theme.of(context);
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
        mouseCursor: macOs9Cursor(layers),
        builder: (context, states, _) => _face(context, layers, states, room),
      ),
    );
  }

  Widget _face(
    BuildContext context,
    List<MacOs9Style?> layers,
    Set<WidgetState> states,
    Widget? room,
  ) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf(layers, states);
    final touched = MacOs9Theme.isTouched(context);
    final disabled = states.contains(WidgetState.disabled);
    final pressed = states.contains(WidgetState.pressed);
    final still = onSelected == null && onPressed == null;
    final words = look.text(macOs9SmallTitle(context));
    final ink = disabled
        ? c.disabledText
        : look.foregroundColor ?? (pressed ? c.onPressed : c.text);
    final times = macOs9TimesOf(context, words);
    final glyph = icon;
    final row = MacOs9Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (selected)
          macOs9Icon(
            context,
            MacOs9Icon(MacOs9Icons.check, color: ink),
            times: times,
          )
        else if (glyph != null)
          macOs9Icon(context, glyph, times: times, disabled: disabled),
        Flexible(
          child: macOs9Padding(
            context,
            macOs9Label(label, style: words, color: ink),
            start: selected
                ? 3
                : glyph != null
                ? 5
                : 0,
          ),
        ),
        ?room,
      ],
    );
    final side = touched ? 11 : 8;
    return MacOs9Paint(
      minSize: look.pixelMinimumSize(grid) ?? (0, touched ? 30 : 20),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        if (states.contains(WidgetState.focused)) {
          macOs9FocusLines(canvas, 0, 0, w, h, c.focus);
        }
        if (still) {
          canvas
            ..rect(1, 1, w - 2, h - 2, look.backgroundColor ?? c.face)
            ..rect(1, 0, w - 2, 1, c.shades[8])
            ..rect(1, h - 1, w - 2, 1, c.shades[8])
            ..rect(0, 1, 1, h - 2, c.shades[8])
            ..rect(w - 1, 1, 1, h - 2, c.shades[8]);
          return;
        }
        macOs9BevelFace(
          canvas,
          c,
          disabled: disabled,
          pressed: pressed,
          selected: selected,
        );
        if (look.backgroundColor case final color?) {
          canvas.rect(3, 3, w - 6, h - 6, color);
        }
      },
      child: macOs9Padding(
        context,
        MacOs9Align(child: row),
        start: selected || glyph != null ? 6 : side,
        top: 2,
        end: room != null
            ? 0
            : selected
            ? 9
            : side,
        bottom: 2,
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
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final touched = MacOs9Theme.isTouched(context);
    return RawButton(
      onPressed: enabled ? onDeleted : null,
      semanticLabel: deleteLabel ?? [delete, ?words].join(' '),
      mouseCursor: macOs9Cursor([style, theme.chipStyle]),
      builder: (context, states, _) => MacOs9Paint(
        size: touched ? (28, grid.ceil(40)) : (15, 19),
        painter: (canvas) {
          final mark = touched ? _largeCross : _smallCross;
          final w = canvas.width, h = canvas.height;
          canvas.picture(
            mark,
            (w - mark.width) ~/ 2 - 1,
            (h - mark.height) ~/ 2,
            c,
            color: states.contains(WidgetState.disabled)
                ? c.disabledText
                : states.contains(WidgetState.pressed)
                ? c.highlight
                : c.text,
          );
          if (states.contains(WidgetState.focused)) {
            final inset = touched ? 11 : 4;
            macOs9FocusLines(
              canvas,
              touched ? 5 : 2,
              inset,
              w - (touched ? 12 : 6),
              h - 2 * inset,
              c.focus,
            );
          }
        },
      ),
    );
  }

  static final MacOs9Picture _smallCross = MacOs9Picture(const [
    'II...II',
    '.II.II.',
    '..III..',
    '.II.II.',
    'II...II',
  ]);

  static final MacOs9Picture _largeCross = MacOs9Icons.close.picture;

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
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
