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
import 'blink.dart';
import 'common.dart';
import 'joint.dart';
import 'menu_surface.dart';
import 'window_scope.dart';

/// Something else that a [MacOs9SplitButton] does, chosen in its menu.
typedef MacOs9SplitAction = RawSplitAction;

/// A button for the usual action, and beside it a menu with others.
///
/// ```dart
/// MacOs9SplitButton(
///   label: 'Save',
///   onPressed: save,
///   menuLabel: 'Save options',
///   actions: [MacOs9SplitAction(label: 'Save a Copy…', onPressed: saveCopy)],
/// )
/// ```
///
/// {@category Buttons}
class MacOs9SplitButton extends StatelessWidget {
  /// Does [onPressed], and offers [actions] in a menu.
  const MacOs9SplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.icon,
    this.menuLabel,
    this.style,
    this.menuStyle,
  });

  /// The name of the usual action.
  final String label;

  /// Called with a press of the label. Null switches it off; the menu stays.
  final VoidCallback? onPressed;

  /// The other actions.
  final List<MacOs9SplitAction> actions;

  /// A picture before the label, 16 pixels wide.
  final Widget? icon;

  /// What screen readers say for the arrow.
  final String? menuLabel;

  /// Its style, over [MacOs9ThemeData.bevelButtonStyle].
  final MacOs9Style? style;

  /// The style of the menu, over [MacOs9ThemeData.menuStyle].
  final MacOs9Style? menuStyle;

  @override
  Widget build(BuildContext context) {
    final layers = [style, MacOs9Theme.of(context).bevelButtonStyle];
    return MacOs9Blinking(
      builder: (context, blink) => RawSplitButton(
        label: label,
        onPressed: onPressed,
        actions: [
          for (final (i, action) in actions.indexed)
            RawSplitAction(
              label: action.label,
              labelWidget: action.labelWidget,
              leading: action.leading,
              checked: action.checked,
              data: i,
              onPressed: switch (action.onPressed) {
                null => null,
                final press => () => blink.choose(context, '$i', press),
              },
            ),
        ],
        menuLabel: menuLabel,
        minimumSize: Size.zero,
        mouseCursor: macOs9Cursor(layers),
        motion: RawMotion.none,
        closeMotion: MacOs9Blinking.closeMotionOf(context),
        placement: RawPopoverPlacement(
          align: RawPopoverAlign.end,
          gap: MacOs9Grid.of(context).unit,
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
        itemBuilder: (context, action, states) => ListenableBuilder(
          listenable: blink,
          builder: (context, _) => MacOs9MenuRow(
            label: action.label,
            icon: action.leading,
            isChecked: action.checked ?? false,
            isLit: blink.shows('${action.data}'),
            states: states,
            style: menuStyle,
          ),
        ),
        surfaceBuilder: (context, info, items) => MacOs9BlinkingSurface(
          blink: blink,
          animation: info.animation,
          child: MacOs9MenuSurface(
            maxSize: info.maxSize,
            style: menuStyle,
            rows: items.length == 1
                ? [SingleChildScrollView(child: items.single)]
                : items,
          ),
        ),
      ),
    );
  }

  Widget _half(
    BuildContext context,
    List<MacOs9Style?> layers,
    RawSplitButtonDetails details,
  ) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final states = macOs9Shown(context, {
      ...details.states,
      if (details.isOpen) WidgetState.pressed,
    });
    final look = MacOs9StyleOf(layers, states);
    final main = details.part == RawSplitPart.main;
    final joint = MacOs9Joint(start: !main, end: main);
    final touched = MacOs9Theme.isTouched(context);
    final disabled = states.contains(WidgetState.disabled);
    final pressed = states.contains(WidgetState.pressed);
    final text = look.text(theme.textTheme.body);
    final times = macOs9TimesOf(context, text);
    final ink =
        look.foregroundColor ??
        (disabled
            ? c.disabledText
            : pressed
            ? c.onPressed
            : c.text);
    final least = touched ? macOs9TouchHeight : 20;
    final side = touched ? 12 : 8;
    final words = macOs9Label(
      Text(label),
      style: text,
      color: ink,
      alignment: Alignment.center,
    );
    return MacOs9Paint(
      minSize: (main ? 0 : (touched ? 36 : 20) * times, least),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        macOs9BevelFace(
          canvas,
          c,
          disabled: disabled,
          pressed: pressed,
          joint: joint,
        );
        if (look.backgroundColor case final color?) {
          canvas.rect(3, 3, w - 6, h - 6, color);
        }
        if (!main) {
          final arrow = touched ? macOs9LargeArrowDown : macOs9ArrowDown;
          canvas.picture(
            arrow,
            (w - arrow.width * times) ~/ 2,
            (h - arrow.height * times) ~/ 2,
            c,
            color: ink,
            times: times,
          );
        }
        if (states.contains(WidgetState.focused) && !details.isOpen) {
          macOs9BevelFocus(canvas, c, joint);
        }
      },
      child: !main
          ? null
          : MacOs9Align(
              child: macOs9Padding(
                context,
                icon == null
                    ? words
                    : MacOs9Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          macOs9Icon(
                            context,
                            icon!,
                            times: times,
                            disabled: disabled,
                          ),
                          SizedBox(width: grid.size(6)),
                          Flexible(child: words),
                        ],
                      ),
                start: side,
                top: 2,
                end: side,
                bottom: 2,
              ),
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      );
  }
}
