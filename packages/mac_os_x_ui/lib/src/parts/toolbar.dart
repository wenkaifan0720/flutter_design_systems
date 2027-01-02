import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gel.dart';
import '../paint/ground.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'icon.dart';
import 'menu.dart';

/// The commands of a window, as pictures with their names below.
///
/// The ones that don't fit move into a menu at its end.
///
/// ```dart
/// MacOsXWindow(
///   title: const Text('Notes'),
///   toolbar: MacOsXToolbar(
///     items: [
///       MacOsXToolbarItem(
///         label: 'New',
///         icon: const MacOsXIcon(MacOsXIcons.compose),
///         onPressed: add,
///       ),
///       const MacOsXToolbarItem.divider(),
///       MacOsXToolbarItem(
///         label: 'Delete',
///         icon: const MacOsXIcon(MacOsXIcons.trash),
///         onPressed: delete,
///       ),
///     ],
///   ),
///   child: const NoteList(),
/// )
/// ```
///
/// {@category Windows}
class MacOsXToolbar extends StatelessWidget {
  /// A tool bar with [items].
  const MacOsXToolbar({
    super.key,
    required this.items,
    this.semanticLabel,
    this.style,
  });

  /// The commands, from the start.
  final List<MacOsXToolbarItem> items;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [MacOsXThemeData.toolbarStyle].
  ///
  /// Uses only `foregroundColor`, `textStyle` and `mouseCursor`.
  final MacOsXStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.toolbarStyle];
    final scale = _scaleOf(context, layers);
    return MacOsXPaint(
      foregroundPainter: (canvas) => canvas.rect(
        0,
        canvas.size.height - 1,
        canvas.size.width,
        1,
        c.toolbarLine,
      ),
      child: MacOsXStripes(
        colors: c.toolbar,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(12 * scale, 6, 12 * scale, 0),
          child: RawToolbar(
            semanticLabel: semanticLabel,
            child: Align(
              alignment: AlignmentDirectional.topStart,
              heightFactor: 1,
              child: RawToolbarOverflow(
                spacing: 12 * scale,
                isSeparator: (index) => items[index]._isDivider,
                overflowBuilder: (context, hidden) => _More(
                  items: [for (final index in hidden) items[index]],
                  layers: layers,
                ),
                children: [
                  for (final item in items) _Item(item, layers: layers),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}

/// One command of a [MacOsXToolbar].
///
/// {@category Windows}
@immutable
class MacOsXToolbarItem {
  /// A command with a picture, usually one of [MacOsXIcons].
  const MacOsXToolbarItem({
    required this.label,
    required Widget this.icon,
    required this.onPressed,
  }) : control = null,
       _isDivider = false;

  /// A control of its own, such as a [MacOsXSegmentedControl], with a name
  /// below. The menu for what doesn't fit has only its name, switched off.
  const MacOsXToolbarItem.control({
    required this.label,
    required Widget this.control,
  }) : icon = null,
       onPressed = null,
       _isDivider = false;

  /// A dotted line between two groups.
  const MacOsXToolbarItem.divider()
    : label = '',
      icon = null,
      control = null,
      onPressed = null,
      _isDivider = true;

  /// Its name, which stands below.
  final String label;

  /// The picture, 32 pixels large.
  final Widget? icon;

  /// The control in place of a picture.
  final Widget? control;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  final bool _isDivider;
}

TextStyle _textOf(BuildContext context, List<MacOsXStyle?> layers) =>
    MacOsXTheme.of(context).textTheme.caption
        .merge(RawStyleOf(layers, const {}).textStyle);

// How much larger than with a mouse a bar is: its words are 11 high there.
double _scaleOf(BuildContext context, List<MacOsXStyle?> layers) => math.max(
  1,
  MediaQuery.textScalerOf(context).scale(_textOf(context, layers).fontSize!) /
      11,
);

// A picture or a control, and the name below.
class _Item extends StatelessWidget {
  const _Item(this.item, {required this.layers});

  final MacOsXToolbarItem item;
  final List<MacOsXStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final c = MacOsXTheme.of(context).colors;
    final scale = _scaleOf(context, layers);
    if (item._isDivider) {
      return ExcludeSemantics(
        child: MacOsXPaint(
          minSize: Size(3 * scale, 49 * scale),
          painter: (canvas) {
            for (var y = -3.0; y < 47 * scale; y += 3) {
              canvas.rect(2, y, 1, 1, c.text.withValues(alpha: .5));
            }
          },
        ),
      );
    }
    Widget column(Widget top, Set<WidgetState> states) {
      final look = RawStyleOf(layers, states);
      return ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: MacOsXTheme.isTouched(context) ? 40 : 32 * scale,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 32 * scale,
              child: Center(widthFactor: 1, child: top),
            ),
            SizedBox(height: scale),
            SizedBox(
              height: 17 * scale,
              child: macOsXLabel(
                Text(item.label),
                style: _textOf(context, layers).merge(look.textStyle),
                color: look.foregroundColor ?? c.text,
              ),
            ),
          ],
        ),
      );
    }

    if (item.control case final control?) return column(control, const {});
    return RawButton(
      onPressed: item.onPressed,
      mouseCursor: macOsXCursor(layers),
      builder: (context, states, _) {
        final disabled = states.contains(WidgetState.disabled);
        final picture = SizedBox.square(
          dimension: 32 * scale,
          child: FittedBox(child: item.icon),
        );
        return MacOsXPaint(
          painter: (canvas) {
            if (!states.contains(WidgetState.focused)) return;
            canvas.ring(
              -2,
              -2,
              canvas.size.width + 4,
              canvas.size.height,
              MacOsXRing(c.focus, radius: 3),
            );
          },
          child: column(
            states.contains(WidgetState.pressed)
                ? ColorFiltered(
                    colorFilter: const ColorFilter.mode(
                      Color(0xFF808080),
                      BlendMode.modulate,
                    ),
                    child: picture,
                  )
                : disabled
                ? Opacity(opacity: .5, child: picture)
                : picture,
            states,
          ),
        );
      },
    );
  }
}

// The button for what doesn't fit.
class _More extends StatelessWidget {
  const _More({required this.items, required this.layers});

  final List<MacOsXToolbarItem> items;
  final List<MacOsXStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final c = MacOsXTheme.of(context).colors;
    final scale = _scaleOf(context, layers);
    final touched = MacOsXTheme.isTouched(context);
    return MacOsXMenu(
      entries: [
        for (final item in items)
          if (item._isDivider)
            const MacOsXMenuEntry.divider()
          else
            MacOsXMenuEntry(
              label: item.label,
              icon: item.icon,
              onPressed: item.onPressed,
            ),
      ],
      builder: (context, anchor) => RawButton(
        onPressed: anchor.toggle,
        semanticLabel: RawWidgetsLocalizations.of(context).moreButtonTooltip,
        excludeSemantics: true,
        mouseCursor: macOsXCursor(layers),
        builder: (context, states, _) => MacOsXPaint(
          minSize: Size(touched ? 40 : 14 * scale, 49 * scale),
          painter: (canvas) {
            final x = canvas.size.width / 2, y = canvas.size.height / 2;
            for (final by in [-5.0, 0.0]) {
              canvas.fill(
                macOsXStroke([
                  Offset(x + by * scale, y - 4.5 * scale),
                  Offset(x + (by + 4.5) * scale, y),
                  Offset(x + by * scale, y + 4.5 * scale),
                ], 2 * scale),
                c.text,
              );
            }
          },
        ),
      ),
    );
  }
}
