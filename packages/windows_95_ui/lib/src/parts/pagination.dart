import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'plate.dart';

/// Goes through the pages of a long list.
///
/// ```dart
/// Win95Pagination(
///   page: page,
///   pageCount: 12,
///   onChanged: (next) => setState(() => page = next),
/// )
/// ```
///
/// {@category Navigation}
class Win95Pagination extends StatelessWidget {
  /// Draws a row of numbers between two arrows.
  const Win95Pagination({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onChanged,
    this.semanticLabel,
    this.style,
  });

  /// The open page; the first is 0.
  final int page;

  /// How many pages there are.
  final int pageCount;

  /// Called with the page to open. Null switches the row off.
  final ValueChanged<int>? onChanged;

  /// What a screen reader calls the row.
  final String? semanticLabel;

  /// How its buttons look where they differ from
  /// [Win95ThemeData.segmentedControlStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final grid = Win95Grid.of(context);
    final touched = Win95Theme.isTouched(context);
    final words = RawWidgetsLocalizations.of(context);
    final layers = [style, theme.segmentedControlStyle];
    final text = Win95StyleOf(layers, const {}).text(theme.textTheme.body);
    final least = touched ? 40 : 23;
    final high = math.max(least, win95LineOf(context, text) + 4);
    final wide = math.max(
      high,
      win95WidthOf(context, words.formatDecimal(pageCount), text) + 12,
    );
    return LayoutBuilder(
      builder: (context, box) => RawPagination(
        page: page,
        count: pageCount,
        onChanged: onChanged,
        semanticLabel: semanticLabel,
        mouseCursor: win95Cursor(layers),
        window: _windowFor(grid, box.maxWidth, wide, high),
        itemBuilder: (context, details) {
          final item = details.item;
          return _button(
            context,
            layers,
            {
              if (!item.isGap) ...details.states else WidgetState.disabled,
              if (details.current) WidgetState.selected,
            },
            (wide, high),
            (ink) => win95Label(
              context,
              Text(item.isGap ? '…' : words.formatDecimal(item.first + 1)),
              style: text,
              // No button that is switched off, but pages left out.
              color: item.isGap ? Win95Theme.of(context).colors.text : ink,
              alignment: Alignment.center,
            ),
          );
        },
        stepBuilder: (context, details) {
          final next = details.step == RawPageStep.next;
          final times = win95TimesOf(context, text) * (touched ? 2 : 1);
          return _button(
            context,
            layers,
            details.states,
            (high, high),
            (ink) => Win95Paint(
              size: (4 * times, 7 * times),
              painter: (canvas) {
                for (final (y, row) in _rows.indexed) {
                  canvas.rect(
                    next ? 0 : (4 - row) * times,
                    y * times,
                    row * times,
                    times,
                    ink,
                  );
                }
              },
            ),
          );
        },
        layoutBuilder: (context, parts) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [?parts.previous, ...parts.items, ?parts.next],
        ),
      ),
    );
  }

  // How wide each row of an arrow is.
  static const List<int> _rows = [1, 2, 3, 4, 3, 2, 1];

  Widget _button(
    BuildContext context,
    List<Win95Style?> layers,
    Set<WidgetState> states,
    (int, int) size,
    Widget Function(Color ink) child,
  ) {
    final c = Win95Theme.of(context).colors;
    final look = Win95StyleOf(layers, states);
    final disabled = states.contains(WidgetState.disabled);
    return Win95Plate(
      states: states,
      isOn: states.contains(WidgetState.selected),
      color: look.backgroundColor,
      minSize: size,
      child: child(
        look.foregroundColor ?? (disabled ? c.disabledText : c.text),
      ),
    );
  }

  // The most pages around the open one that there is room for.
  RawPageWindow _windowFor(Win95Grid grid, double width, int wide, int high) {
    const windows = [
      RawPageWindow(),
      RawPageWindow(siblings: 0),
      RawPageWindow(siblings: 0, boundaries: 0),
      RawPageWindow.from(_openOnly),
    ];
    return windows.firstWhere(
      (window) =>
          grid.size(
            2 * high + window.itemsFor(page, pageCount).length * wide,
          ) <=
          width,
      orElse: () => windows.last,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('page', page))
      ..add(IntProperty('pageCount', pageCount))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

List<RawPageItem> _openOnly(int page, int count) => [
  if (count > 0) RawPageItem.page(page),
];
