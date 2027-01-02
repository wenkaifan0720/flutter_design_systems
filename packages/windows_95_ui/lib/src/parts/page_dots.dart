import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Which of a few pages is open, as a row of small squares.
///
/// ```dart
/// Win95PageDots(
///   pageCount: 3,
///   page: page,
///   onPageChanged: (next) => setState(() => page = next),
/// )
/// ```
///
/// {@category Navigation}
class Win95PageDots extends StatelessWidget {
  /// A square for each page.
  const Win95PageDots({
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
  /// [Win95ThemeData.navigationStyle]: its foreground is the open page's.
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final grid = Win95Grid.of(context);
    final layers = [style, Win95Theme.of(context).navigationStyle];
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
      child: Row(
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
                mouseCursor: win95Cursor(layers),
                builder: (context, states, _) =>
                    _dot(context, layers, states, index == page, wide, high),
              ),
        ],
      ),
    );
  }

  Widget _dot(
    BuildContext context,
    List<Win95Style?> layers,
    Set<WidgetState> states,
    bool isOpen,
    int wide,
    int high,
  ) {
    final c = Win95Theme.of(context).colors;
    final look = Win95StyleOf(layers, {
      ...states,
      if (isOpen) WidgetState.selected,
    });
    final size = Win95Theme.isTouched(context) ? 9 : 7;
    return Win95Paint(
      size: (wide, high),
      painter: (canvas) {
        final x = (canvas.width - size) ~/ 2, y = (canvas.height - size) ~/ 2;
        canvas.rect(
          x,
          y,
          size,
          size,
          isOpen ? look.foregroundColor ?? c.selection : c.field,
        );
        canvas.edge(Win95Edge.status, c, area: (x: x, y: y, w: size, h: size));
        if (states.contains(WidgetState.pressed)) {
          canvas.outline(x, y, size, size, c.frame);
        }
        if (states.contains(WidgetState.focused)) {
          canvas.dots(x - 2, y - 2, size + 4, size + 4, c.text);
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
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
