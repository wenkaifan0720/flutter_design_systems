import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'menu.dart';
import 'plate.dart';
import 'unroll.dart';

/// Something else that a [Win95SplitButton] does, chosen in its menu.
///
/// {@category Buttons}
typedef Win95SplitAction = RawSplitAction;

/// A button for the usual command, and beside it a menu with others.
///
/// ```dart
/// Win95SplitButton(
///   label: 'Save',
///   onPressed: save,
///   menuLabel: 'Save options',
///   actions: [Win95SplitAction(label: 'Save as...', onPressed: saveAs)],
/// )
/// ```
///
/// {@category Buttons}
class Win95SplitButton extends StatelessWidget {
  /// A button that does [onPressed], with [actions] in its menu.
  const Win95SplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.icon,
    this.menuLabel,
    this.style,
    this.menuStyle,
  });

  /// The name of the usual command.
  final String label;

  /// Called when the label is pressed; null disables it, but not the menu.
  final VoidCallback? onPressed;

  /// The other commands.
  final List<Win95SplitAction> actions;

  /// An icon before the label, 16 pixels wide and high.
  final Widget? icon;

  /// The name of the arrow for a screen reader.
  final String? menuLabel;

  /// Its style, over [Win95ThemeData.buttonStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle` and
  /// `mouseCursor`.
  final Win95Style? style;

  /// The style of its menu, over [Win95ThemeData.menuStyle].
  final Win95Style? menuStyle;

  @override
  Widget build(BuildContext context) {
    final layers = [style, Win95Theme.of(context).buttonStyle];
    return RawSplitButton(
      label: label,
      onPressed: onPressed,
      actions: actions,
      menuLabel: menuLabel,
      minimumSize: Size.zero,
      mouseCursor: win95Cursor(layers),
      motion: win95MotionOf(context),
      closeMotion: RawMotion.none,
      placement: const RawPopoverPlacement(
        align: RawPopoverAlign.start,
        gap: 0,
        margin: 0,
        matchAnchorWidth: false,
        maxWidth: double.infinity,
      ),
      layoutBuilder: (context, main, arrow) => RawTapTargetPadding(
        mergeSemantics: false,
        child: IntrinsicHeight(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(child: main),
              arrow,
            ],
          ),
        ),
      ),
      buttonBuilder: (context, details) => _half(context, layers, details),
      itemBuilder: (context, action, states) => Win95MenuRow(
        entry: Win95MenuEntry(
          label: action.label,
          icon: action.leading,
          checked: action.checked,
          onPressed: action.onPressed,
        ),
        states: states,
        style: menuStyle,
      ),
      surfaceBuilder: (context, info, items) =>
          Win95MenuSurface(info: info, style: menuStyle, rows: items),
    );
  }

  Widget _half(
    BuildContext context,
    List<Win95Style?> layers,
    RawSplitButtonDetails details,
  ) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final states = details.states;
    final look = Win95StyleOf(layers, states);
    final main = details.part == RawSplitPart.main;
    final touched = Win95Theme.isTouched(context);
    final disabled = states.contains(WidgetState.disabled);
    final text = look.text(theme.textTheme.body);
    final times = win95TimesOf(context, text);
    final ink = look.foregroundColor ?? (disabled ? c.disabledText : c.text);
    final arrow = win95ArrowFor(context);
    final words = win95Label(
      context,
      Text(label),
      style: text,
      color: ink,
      alignment: Alignment.center,
    );
    return Win95Plate(
      states: states,
      isOn: !main && details.isOpen,
      color: look.backgroundColor,
      minSize: (main ? 0 : (touched ? 36 : 16) * times, touched ? 40 : 23),
      child: main
          ? win95Padding(
              context,
              icon == null
                  ? words
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        win95Icon(
                          context,
                          icon!,
                          times: times,
                          disabled: disabled,
                          color: look.foregroundColor,
                        ),
                        SizedBox(width: Win95Grid.of(context).size(6)),
                        Flexible(child: words),
                      ],
                    ),
              start: 11,
              top: 4,
              end: 11,
              bottom: 4,
            )
          : Win95Paint(
              size: (arrow.width * times, arrow.height * times),
              painter: (canvas) =>
                  canvas.bitmap(arrow, 0, 0, ink, times: times),
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(
        IterableProperty<String>('actions', actions.map((one) => one.label)),
      )
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
