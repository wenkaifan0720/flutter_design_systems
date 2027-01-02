import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'window_scope.dart';

/// Which of a few pages is open, as a row of dots.
///
/// ```dart
/// MacOs9PageDots(
///   pageCount: 3,
///   page: page,
///   onPageChanged: (next) => setState(() => page = next),
/// )
/// ```
///
/// {@category Navigation}
class MacOs9PageDots extends StatelessWidget {
  /// Draws a dot for each page.
  const MacOs9PageDots({
    super.key,
    required this.pageCount,
    required this.page,
    this.onPageChanged,
    this.pageLabel,
    this.style,
  });

  /// How many pages there are.
  final int pageCount;

  /// The open page; the first is 0.
  final int page;

  /// Called with the page whose dot is pressed. Null makes the dots only show.
  final ValueChanged<int>? onPageChanged;

  /// What a screen reader calls a page; "Page 1 of 3" without it.
  final String Function(int index, int count)? pageLabel;

  /// How the dots look where they differ from
  /// [MacOs9ThemeData.navigationStyle]: its foreground is the open page's.
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final grid = MacOs9Grid.of(context);
    final layers = [style, MacOs9Theme.of(context).navigationStyle];
    final change = onPageChanged;
    final target = RawTapTargets.of(context).sizeOn();
    final wide = change == null ? 13 : math.max(13, grid.ceil(target.width));
    final high = change == null ? 9 : math.max(13, grid.ceil(target.height));
    String label(int index) =>
        pageLabel?.call(index, pageCount) ??
        RawWidgetsLocalizations.of(context)
            .carouselSlideLabel(index, pageCount);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: MacOs9Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < pageCount; index++)
            if (change == null)
              Semantics(
                label: label(index),
                selected: index == page,
                child: _dot(
                  context,
                  layers,
                  const {},
                  index == page,
                  wide,
                  high,
                ),
              )
            else
              RawButton(
                onPressed: () => change(index),
                semanticLabel: label(index),
                semanticSelected: index == page,
                mouseCursor: macOs9Cursor(layers),
                builder: (context, states, _) => _dot(
                  context,
                  layers,
                  macOs9Shown(context, states),
                  index == page,
                  wide,
                  high,
                ),
              ),
        ],
      ),
    );
  }

  Widget _dot(
    BuildContext context,
    List<MacOs9Style?> layers,
    Set<WidgetState> states,
    bool isOpen,
    int wide,
    int high,
  ) {
    final c = MacOs9Theme.of(context).colors;
    final look = MacOs9StyleOf(layers, {
      ...states,
      if (isOpen) WidgetState.selected,
    });
    const size = 9;
    return MacOs9Paint(
      size: (wide, high),
      painter: (canvas) {
        final x = (canvas.width - size) ~/ 2, y = (canvas.height - size) ~/ 2;
        final pressed = states.contains(WidgetState.pressed);
        macOs9Disc(canvas, x, y, size, macOs9BoxLine(c));
        macOs9Disc(
          canvas,
          x + 1,
          y + 1,
          size - 2,
          isOpen
              ? look.foregroundColor ?? c.accent.base
              : c.shades[pressed ? 8 : 13],
        );
        // The light lies on the upper left.
        canvas.rect(
          x + 3,
          y + 2,
          2,
          2,
          isOpen ? c.accent.light : c.shades[pressed ? 9 : 15],
        );
        if (states.contains(WidgetState.focused)) {
          macOs9Ring(canvas, x - 2, y - 2, size + 4, c.focus, 2);
        }
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('pageCount', pageCount))
      ..add(IntProperty('page', page))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onPageChanged',
          onPageChanged,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
