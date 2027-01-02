import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'looks.dart';
import 'panel_looks.dart';

/// A small button that is on or off, such as one of the filters above a list.
/// While it is on, it stays pressed and has a green tick.
///
/// With [onPressed] it is a plain button, and with neither it only shows its
/// label. With [onDeleted] it has a cross that removes it.
///
/// ```dart
/// WinXpChip(
///   label: const Text('Needs you'),
///   selected: needsYou,
///   onSelected: (value) => setState(() => needsYou = value),
/// )
/// ```
///
/// {@category Choices}
class WinXpChip extends StatelessWidget {
  /// A chip that says [label].
  const WinXpChip({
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

  /// Its style, over [WinXpThemeData.chipStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `minimumSize`,
  /// `textStyle` and `mouseCursor`.
  final WinXpStyle? style;

  @override
  Widget build(BuildContext context) {
    if (onDeleted == null) return _chip(context, null);
    final width = WinXpTheme.isTouched(context) ? 28 : 18;
    return IntrinsicWidth(
      child: RawListRow(
        control: _cross(context),
        builder: (context, room) => _chip(
          context,
          SizedBox(
            width: WinXpGrid.of(context).size(width),
            height: 0,
            child: room,
          ),
        ),
      ),
    );
  }

  Widget _chip(BuildContext context, Widget? room) {
    final theme = WinXpTheme.of(context);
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
        mouseCursor: winXpCursor(layers),
        builder: (context, states, _) => _face(context, layers, states, room),
      ),
    );
  }

  Widget _face(
    BuildContext context,
    List<WinXpStyle?> layers,
    Set<WidgetState> states,
    Widget? room,
  ) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final look = WinXpStyleOf(layers, states);
    final touched = WinXpTheme.isTouched(context);
    final disabled = states.contains(WidgetState.disabled);
    final pressed = states.contains(WidgetState.pressed);
    final still = onSelected == null && onPressed == null;
    final words = look.text(
      selected
          ? theme.textTheme.caption.copyWith(fontWeight: FontWeight.w700)
          : theme.textTheme.caption,
    );
    final ink = disabled ? c.disabledText : look.foregroundColor ?? c.text;
    final times = winXpTimesOf(context, words);
    final glyph = icon;
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (selected)
          WinXpPaint(
            size: (13 * times, 13 * times),
            painter: (canvas) => canvas.surface(
              winXpTickSign(disabled ? ink : winXpTickOnFace(c)),
              area: const (x: 0, y: 0, w: 13, h: 13),
              times: times,
              directional: false,
            ),
          )
        else if (glyph != null)
          winXpIcon(context, glyph, times: times, disabled: disabled),
        Flexible(
          child: winXpPadding(
            context,
            winXpLabel(context, label, style: words, color: ink),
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
    final marked = selected || glyph != null;
    final side = touched ? 14 : 9;
    return WinXpFocusDots(
      focused: states.contains(WidgetState.focused),
      builder: (context, dots) => WinXpPaint(
        minSize: look.pixelMinimumSize(grid) ?? (0, touched ? 36 : 23),
        painter: (canvas) {
          final w = canvas.width, h = canvas.height;
          final focused = states.contains(WidgetState.focused);
          final face = still && !disabled
              ? winXpToolLook(c, chosen: true, surface: look.backgroundColor)
              : winXpButtonLook(
                  c,
                  disabled: disabled,
                  pressed: pressed,
                  chosen: selected,
                  ring: states.contains(WidgetState.hovered)
                      ? WinXpRing.hover
                      : focused
                      ? WinXpRing.accent
                      : WinXpRing.none,
                  surface: look.backgroundColor,
                );
          // The light round a button stays free round one that can't be pressed.
          final edge = still && !disabled ? 1 : 0;
          canvas.surface(
            face,
            area: (x: edge, y: edge, w: w - 2 * edge, h: h - 2 * edge),
          );
          if (focused && dots) {
            canvas.dots(
              3,
              3,
              w - 6,
              h - 6,
              (x, y) => winXpDotOn(face.colorAt(x, y, w, h, c.face)),
            );
          }
        },
        child: winXpPadding(
          context,
          WinXpAlign(child: row),
          start: !marked
              ? side
              : touched
              ? 10
              : 6,
          top: 4,
          end: room != null ? 0 : side,
          bottom: 4,
        ),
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
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final touched = WinXpTheme.isTouched(context);
    return RawButton(
      onPressed: enabled ? onDeleted : null,
      semanticLabel: deleteLabel ?? [delete, ?words].join(' '),
      mouseCursor: winXpCursor([style, theme.chipStyle]),
      builder: (context, states, _) {
        final disabled = states.contains(WidgetState.disabled);
        final lit =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed);
        final times = winXpTimesOf(context, theme.textTheme.caption);
        final size = 9 * times;
        final cross = winXpCrossSign(
          disabled
              ? c.disabledText
              : lit
              ? c.error
              : c.secondaryText,
        );
        return WinXpPaint(
          size: touched ? (28, grid.ceil(36)) : (18, 21),
          painter: (canvas) {
            final x = (canvas.width - size) ~/ 2 - 1;
            final y = (canvas.height - size) ~/ 2;
            canvas.surface(
              cross,
              area: (x: x, y: y, w: 9, h: 9),
              times: times,
              directional: false,
            );
            if (states.contains(WidgetState.focused)) {
              canvas.dots(x - 2, y - 2, size + 4, size + 4, (_, _) => c.text);
            }
          },
        );
      },
    );
  }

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
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}
