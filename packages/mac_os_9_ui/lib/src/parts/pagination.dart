import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'bevel_button.dart';
import 'common.dart';
import 'joint.dart';
import 'window_scope.dart';

/// Goes through the pages of a long list.
///
/// ```dart
/// MacOs9Pagination(
///   page: page,
///   pageCount: 12,
///   onChanged: (next) => setState(() => page = next),
/// )
/// ```
///
/// {@category Navigation}
class MacOs9Pagination extends StatelessWidget {
  /// Draws a row of numbers between two arrows.
  const MacOs9Pagination({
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
  /// [MacOs9ThemeData.segmentedControlStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final grid = MacOs9Grid.of(context);
    final touched = MacOs9Theme.isTouched(context);
    final words = RawWidgetsLocalizations.of(context);
    final layers = [style, theme.segmentedControlStyle];
    final text = MacOs9StyleOf(layers, const {}).text(theme.textTheme.body);
    final least = touched ? macOs9TouchHeight : 20;
    final high = math.max(least, macOs9LineOf(context, text) + 4);
    final wide = math.max(
      high,
      macOs9WidthOf(context, words.formatDecimal(pageCount), text) + 12,
    );
    return LayoutBuilder(
      builder: (context, box) => RawPagination(
        page: page,
        count: pageCount,
        onChanged: onChanged,
        semanticLabel: semanticLabel,
        mouseCursor: macOs9Cursor(layers),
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
            const MacOs9Joint(start: true, end: true),
            (ink) => macOs9Label(
              Text(item.isGap ? '…' : words.formatDecimal(item.first + 1)),
              style: text,
              color: item.isGap
                  ? MacOs9Theme.of(context).colors.secondaryText
                  : ink,
              alignment: Alignment.center,
            ),
          );
        },
        stepBuilder: (context, details) {
          final next = details.step == RawPageStep.next;
          final times = macOs9TimesOf(context, text) * (touched ? 2 : 1);
          return _button(
            context,
            layers,
            details.states,
            (high, high),
            MacOs9Joint(start: next, end: !next),
            (ink) => MacOs9Paint(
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
        layoutBuilder: (context, parts) => MacOs9JoinedRow(
          children: [?parts.previous, ...parts.items, ?parts.next],
        ),
      ),
    );
  }

  // How wide each row of an arrow is.
  static const List<int> _rows = [1, 2, 3, 4, 3, 2, 1];

  Widget _button(
    BuildContext context,
    List<MacOs9Style?> layers,
    Set<WidgetState> own,
    (int, int) size,
    MacOs9Joint joint,
    Widget Function(Color ink) child,
  ) {
    final c = MacOs9Theme.of(context).colors;
    final states = macOs9Shown(context, own);
    final look = MacOs9StyleOf(layers, states);
    final disabled = states.contains(WidgetState.disabled);
    final pressed = states.contains(WidgetState.pressed);
    return MacOs9Paint(
      minSize: size,
      painter: (canvas) {
        macOs9BevelFace(
          canvas,
          c,
          disabled: disabled,
          pressed: pressed,
          selected: states.contains(WidgetState.selected),
          joint: joint,
        );
        if (look.backgroundColor case final color?) {
          canvas.rect(3, 3, canvas.width - 6, canvas.height - 6, color);
        }
        if (states.contains(WidgetState.focused)) {
          macOs9BevelFocus(canvas, c, joint);
        }
      },
      child: MacOs9Align(
        child: child(
          look.foregroundColor ??
              (disabled
                  ? c.disabledText
                  : pressed
                  ? c.onPressed
                  : c.text),
        ),
      ),
    );
  }

  // The most pages around the open one that there is room for.
  RawPageWindow _windowFor(MacOs9Grid grid, double width, int wide, int high) {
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
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}

List<RawPageItem> _openOnly(int page, int count) => [
  if (count > 0) RawPageItem.page(page),
];
