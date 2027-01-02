import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/window_light.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';

/// A small round button that is on or off, such as one of the filters above a
/// list. While it is on, it is blue.
///
/// With [onPressed] it is a plain button, and with neither it only shows its
/// label. With [onDeleted] it has a cross that removes it.
///
/// ```dart
/// MacOsXChip(
///   label: const Text('Needs You'),
///   selected: needsYou,
///   onSelected: (value) => setState(() => needsYou = value),
/// )
/// ```
///
/// {@category Choices}
class MacOsXChip extends StatelessWidget {
  /// A chip that says [label].
  const MacOsXChip({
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

  /// A picture before the label, 16 pixels wide and high.
  final Widget? icon;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [MacOsXThemeData.chipStyle].
  ///
  /// Uses only `foregroundColor`, `minimumSize`, `textStyle` and
  /// `mouseCursor`.
  final MacOsXStyle? style;

  @override
  Widget build(BuildContext context) {
    if (onDeleted == null) return _chip(context, null);
    final scale = _scaleOf(context);
    return IntrinsicWidth(
      child: RawListRow(
        control: _cross(context, scale),
        builder: (context, room) =>
            _chip(context, SizedBox(height: 0, child: room)),
      ),
    );
  }

  static double _scaleOf(BuildContext context) {
    final words = MacOsXTheme.of(context).textTheme.caption;
    final line = macOsXLineOf(context, words);
    return MacOsXTheme.isTouched(context)
        ? 1.43 * (line / 16).clamp(1, double.infinity)
        : (line / 13).clamp(.95, double.infinity);
  }

  Widget _chip(BuildContext context, Widget? room) {
    final theme = MacOsXTheme.of(context);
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
        mouseCursor: macOsXCursor(layers),
        builder: (context, states, _) => _face(context, layers, states, room),
      ),
    );
  }

  Widget _face(
    BuildContext context,
    List<MacOsXStyle?> layers,
    Set<WidgetState> states,
    Widget? room,
  ) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf(layers, states);
    final scale = _scaleOf(context);
    final disabled = states.contains(WidgetState.disabled);
    final pressed = states.contains(WidgetState.pressed);
    final still = onSelected == null && onPressed == null;
    final words = theme.textTheme.caption.merge(look.textStyle);
    final picture = icon;
    final row = Padding(
      padding: EdgeInsetsDirectional.only(
        start: (picture == null ? 10 : 7) * scale,
        end: room == null ? 10 * scale : 0,
        bottom: scale / 2,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (picture != null)
            Padding(
              padding: EdgeInsetsDirectional.only(end: 4 * scale),
              child: Opacity(
                opacity: disabled ? .5 : 1,
                child: SizedBox.square(
                  dimension: 12 * scale,
                  child: FittedBox(child: picture),
                ),
              ),
            ),
          Flexible(
            child: macOsXLabel(
              label,
              style: words,
              color: macOsXInk(
                look.foregroundColor ?? c.text,
                disabled: disabled,
              ),
            ),
          ),
          ?room,
        ],
      ),
    );
    final least = look.minimumSize ?? Size(30 * scale, 21 * scale);
    if (still) {
      // It can't be pressed, so it doesn't stand out.
      return MacOsXPaint(
        minSize: least,
        painter: (canvas) {
          final round = BorderRadius.circular(canvas.size.height / 2);
          final box = round.toRRect(Offset.zero & canvas.size);
          canvas.canvas
            ..drawRRect(
              box,
              Paint()
                ..color = canvas.either(
                  const Color(0xFF9A9A9A),
                  const Color(0xFF55575D),
                ),
            )
            ..drawRRect(
              box.deflate(1),
              Paint()
                ..color = selected
                    ? c.selection
                    : canvas.either(
                        const Color(0xFFF4F4F4),
                        const Color(0xFF2C2D31),
                      ),
            );
        },
        child: Center(widthFactor: 1, heightFactor: 1, child: row),
      );
    }
    final isActive = MacOsXWindowLight.of(context);
    return MacOsXButtonFace(
      minSize: least,
      scale: scale,
      light: switch ((selected, pressed)) {
        _ when !isActive => MacOsXButtonLight.clear,
        (true, _) => MacOsXButtonLight.deep,
        (false, true) => MacOsXButtonLight.bright,
        _ => MacOsXButtonLight.clear,
      },
      isDisabled: disabled,
      isFocused: states.contains(WidgetState.focused),
      child: Center(widthFactor: 1, heightFactor: 1, child: row),
    );
  }

  Widget _cross(BuildContext context, double scale) {
    final words = switch (label) {
      Text(:final data?) => data,
      Text(:final textSpan?) => textSpan.toPlainText(),
      _ => null,
    };
    final delete = RawWidgetsLocalizations.of(context).deleteButtonTooltip;
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: enabled ? onDeleted : null,
      semanticLabel: deleteLabel ?? [delete, ?words].join(' '),
      mouseCursor: macOsXCursor([style, theme.chipStyle]),
      builder: (context, states, _) => MacOsXPaint(
        minSize: Size(
          20 * scale,
          RawTapTargets.of(context).sizeOn().height.clamp(21 * scale, 400),
        ),
        painter: (canvas) {
          final Size(:width, :height) = canvas.size;
          final middle = Offset(width / 2 - scale, height / 2);
          final arm = 3 * scale;
          final ink = macOsXInk(
            c.text,
            disabled: states.contains(WidgetState.disabled),
          );
          if (states.contains(WidgetState.pressed) ||
              states.contains(WidgetState.focused)) {
            canvas.fill(
              Path()
                ..addOval(Rect.fromCircle(center: middle, radius: 7 * scale)),
              ink.withValues(alpha: .22),
            );
          }
          for (final side in const [-1, 1]) {
            canvas.fill(
              macOsXStroke([
                middle + Offset(-arm * side, -arm),
                middle + Offset(arm * side, arm),
              ], 1.5 * scale),
              ink,
            );
          }
        },
      ),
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
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}
