import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gel.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'card.dart';
import 'choices.dart';
import 'common.dart';

/// A row of a [MacOsXCard]: a picture or a checkbox, a title and what goes with
/// it.
///
/// [leading] and [trailing] are pressed apart from the row when they are controls,
/// such as a [MacOsXCheckbox].
///
/// ```dart
/// MacOsXListTile(
///   leading: MacOsXCheckbox(
///     value: isDone,
///     onChanged: (value) => setState(() => isDone = value!),
///     semanticLabel: 'Proof the studio map',
///   ),
///   title: const Text('Proof the studio map'),
///   description: const Text('Open studio'),
///   onPressed: open,
/// )
/// ```
///
/// {@category Lists}
class MacOsXListTile extends StatelessWidget {
  /// A row with [title].
  const MacOsXListTile({
    super.key,
    required this.title,
    this.description,
    this.detail,
    this.leading,
    this.trailing,
    this.isSelected = false,
    this.onPressed,
    this.onLongPress,
    this.semanticLabel,
    this.focusNode,
    this.style,
  });

  /// The title.
  final Widget title;

  /// A note below the title.
  final Widget? description;

  /// A short text at the end, such as a time.
  final Widget? detail;

  /// A picture or a control before the title.
  final Widget? leading;

  /// A picture or a control at the end.
  final Widget? trailing;

  /// Whether it is the chosen one of its list, and blue.
  final bool isSelected;

  /// Called when it is pressed; null for a row that only shows something.
  final VoidCallback? onPressed;

  /// Called when it is held.
  final VoidCallback? onLongPress;

  /// The name for a screen reader, in place of the texts.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [MacOsXThemeData.listTileStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle`,
  /// `minimumSize` and `mouseCursor`.
  final MacOsXStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final layers = [style, theme.listTileStyle];
    final press = onPressed;
    final before = leading, after = trailing;
    Widget row(Widget? start, Widget? end) => press == null
        ? _face(
            context,
            layers,
            {if (isSelected) WidgetState.selected},
            start,
            end,
          )
        : RawButton(
            onPressed: press,
            onLongPress: onLongPress,
            selected: isSelected,
            semanticSelected: isSelected ? true : null,
            semanticLabel: semanticLabel,
            excludeSemantics: semanticLabel != null,
            focusNode: focusNode,
            mouseCursor: macOsXCursor(layers),
            builder: (context, states, _) =>
                _face(context, layers, states, start, end),
          );
    Widget ended(Widget? start) => after == null
        ? row(start, null)
        : RawListRow(
            control: after,
            builder: (context, room) => row(start, room),
          );
    return before == null
        ? ended(null)
        : RawListRow(control: before, builder: (context, room) => ended(room));
  }

  Widget _face(
    BuildContext context,
    List<MacOsXStyle?> layers,
    Set<WidgetState> states,
    Widget? start,
    Widget? end,
  ) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final touched = MacOsXTheme.isTouched(context);
    final look = RawStyleOf(layers, states);
    final lit =
        states.contains(WidgetState.pressed) ||
        states.contains(WidgetState.selected);
    final ink = look.foregroundColor ?? c.text;
    final quiet = lit ? ink : c.secondaryText;
    final small = theme.textTheme.caption;
    final words = theme.textTheme.body.merge(look.textStyle);
    final under = description, note = detail;
    final side = touched ? 12.0 : 8.0;
    // A checkbox has room of its own to be pressed in.
    final own = switch (leading) {
      MacOsXCheckbox() || MacOsXRadio() => math.max(
        0.0,
        (RawTapTargets.of(context).sizeOn().width -
                14 * macOsXScaleOf(context, theme.textTheme.body)) /
            2,
      ),
      _ => 0.0,
    };
    final least = touched ? (under == null ? 44.0 : 46.0) : 24.0;
    return MacOsXPaint(
      minSize: look.minimumSize ?? Size(0, least),
      painter: (canvas) {
        final Size(:width, :height) = canvas.size;
        final ground = look.backgroundColor ?? (lit ? c.selection : null);
        if (ground != null) canvas.rect(0, 0, width, height, ground);
      },
      foregroundPainter: (canvas) {
        if (!states.contains(WidgetState.focused)) return;
        final Size(:width, :height) = canvas.size;
        canvas.ring(
          3,
          3,
          width - 6,
          height - 6,
          MacOsXRing(c.focus, radius: 2),
        );
      },
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: start == null ? side : math.max(0, side - own),
          end: side,
        ),
        child: Row(
          children: [
            // The row is as high as its words: the control is centred beside them.
            if (start != null) ...[
              start,
              SizedBox(width: math.max(2, side - own)),
            ],
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: touched ? 5 : 3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    macOsXLabel(title, style: words, color: ink, maxLines: 2),
                    if (under != null)
                      macOsXLabel(
                        under,
                        style: small,
                        color: quiet,
                        maxLines: null,
                      ),
                  ],
                ),
              ),
            ),
            if (note != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8),
                child: macOsXLabel(note, style: small, color: quiet),
              ),
            if (end != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8),
                child: end,
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('isSelected', value: isSelected, ifTrue: 'selected'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}
