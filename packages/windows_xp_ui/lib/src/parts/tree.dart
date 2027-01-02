import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'looks.dart';
import 'rows.dart';

/// The items of a [WinXpTree], and which of them are open and chosen.
///
/// {@category Lists}
typedef WinXpTreeController<T extends Object> = RawTreeController<T>;

/// A list of items inside items, such as the folders of a disk, joined by dotted
/// lines.
///
/// A press on the small box, a double click or the right and left arrow keys
/// open and close an item. Give the tree a height.
///
/// ```dart
/// WinXpTree<Folder>(
///   controller: folders,
///   labelOf: (folder) => folder.name,
///   onSelected: show,
/// )
/// ```
///
/// {@category Lists}
class WinXpTree<T extends Object> extends StatelessWidget {
  /// A tree of the items in [controller].
  const WinXpTree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.onSelected,
    this.onActivate,
    this.iconOf,
    this.isBold,
    this.countOf,
    this.autofocus = false,
    this.semanticLabel,
    this.style,
  });

  /// The items, and which of them are open and chosen.
  final WinXpTreeController<T> controller;

  /// The text of an item.
  final String Function(T node) labelOf;

  /// Called with an item when it is chosen.
  final ValueChanged<T>? onSelected;

  /// Called for an item without items in it with a double click or Enter.
  final ValueChanged<T>? onActivate;

  /// An icon before the text, 16 pixels wide and high; null for none.
  final Widget? Function(T node, {required bool expanded})? iconOf;

  /// Whether an item has bold letters, such as a folder with something new; null
  /// for none.
  final bool Function(T node)? isBold;

  /// The number in brackets behind an item, such as how many are new in it; null
  /// for none.
  final int? Function(T node)? countOf;

  /// Whether it takes the focus when it first appears, on the chosen item: there it
  /// shows what is chosen.
  final bool autofocus;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [WinXpThemeData.treeStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle` and
  /// `mouseCursor`.
  final WinXpStyle? style;

  /// How far an item stands in from the one it is in, in pixels.
  static const int _indent = 19;

  // Where the box of the outermost items begins in a row.
  static const int _start = 5;

  void _select(Set<T> next) {
    final changed = controller.multiSelectionEnabled
        ? {
            ...controller.selected.difference(next),
            ...next.difference(controller.selected),
          }
        : next.difference(controller.selected);
    changed.forEach(controller.select);
    if (changed.isNotEmpty && next.isNotEmpty) onSelected?.call(next.last);
  }

  KeyEventResult _key(
    BuildContext context,
    KeyEvent event,
    ValueChanged<T> go,
  ) {
    final node = controller.selected.firstOrNull;
    if (node == null) return KeyEventResult.ignored;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final key = event.logicalKey;
    final inward = rtl
            ? LogicalKeyboardKey.arrowLeft
            : LogicalKeyboardKey.arrowRight,
        outward = rtl
            ? LogicalKeyboardKey.arrowRight
            : LogicalKeyboardKey.arrowLeft;
    final open = controller.isExpanded(node);
    if (key == inward) {
      if (!controller.hasChildren(node)) return KeyEventResult.handled;
      open ? go(controller.childrenOf(node).first) : controller.expand(node);
    } else if (key == outward && open) {
      controller.collapse(node);
    } else if (key == outward || key == LogicalKeyboardKey.backspace) {
      final parent = controller.rows
          .where((row) => row.node == node)
          .firstOrNull
          ?.parent;
      if (parent != null) go(parent);
    } else if (key == LogicalKeyboardKey.numpadAdd || event.character == '+') {
      controller.expand(node);
    } else if (key == LogicalKeyboardKey.numpadSubtract ||
        event.character == '-') {
      controller.collapse(node);
    } else if (key == LogicalKeyboardKey.numpadMultiply ||
        event.character == '*') {
      controller.expandAll(under: node);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _activate(T node) => controller.hasChildren(node)
      ? controller.toggle(node)
      : onActivate?.call(node);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => _tree(context),
  );

  Widget _tree(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final layers = [style, theme.treeStyle];
    final base = WinXpStyleOf(layers, const {});
    final words = base.text(theme.textTheme.body);
    final line = winXpLineOf(context, words);
    final height = winXpRowHeight(context, 4 + line);
    final times = winXpTimesOf(context, words);
    final touch = !RawTapTargets.of(context).sizeOn().isEmpty;
    final rows = controller.rows;
    final rails = _railsOf(rows);
    final icons = iconOf != null;
    final bold = words.copyWith(fontWeight: FontWeight.w700);
    TextStyle lettersOf(T node) => isBold?.call(node) ?? false ? bold : words;
    var width = 0;
    for (final RawTreeRow(:node, :depth) in rows) {
      final count = countOf?.call(node);
      width = math.max(
        width,
        _wordAt(depth, times, icons: icons) +
            7 +
            winXpWidthOf(context, labelOf(node), lettersOf(node)) +
            (count == null ? 0 : 1 + winXpWidthOf(context, '($count)', words)),
      );
    }
    final translated = RawWidgetsLocalizations.of(context);
    return WinXpRows<T>(
      autofocus: autofocus,
      values: [for (final row in rows) row.node],
      selected: controller.selected,
      onSelected: _select,
      multiple: controller.multiSelectionEnabled,
      labelOf: labelOf,
      onActivate: _activate,
      rowHeight: height,
      width: width,
      background: base.backgroundColor,
      mouseCursor: winXpCursor(layers),
      semanticLabel: semanticLabel,
      expandedOf: (node) =>
          controller.hasChildren(node) ? controller.isExpanded(node) : null,
      hintOf: (node) {
        final row = rows.firstWhere((row) => row.node == node);
        return translated.treeLevelHint(
          row.depth + 1,
          row.position + 1,
          row.siblingCount,
        );
      },
      onKey: (event, go) => _key(context, event, go),
      onPressedAt: (node, at) {
        if (!controller.hasChildren(node)) return false;
        if (at == null) {
          // A screen reader has only the one press for both.
          controller.toggle(node);
          return false;
        }
        final depth = rows.firstWhere((row) => row.node == node).depth;
        final box = _start + _indent * times * depth - 1;
        final x = at / grid.unit;
        if (x < box - (touch ? 12 : 0) ||
            x >= box + (touch ? 24 : 9 * times + 2)) {
          return false;
        }
        controller.toggle(node);
        return true;
      },
      rowBuilder: (context, index, state) {
        final row = rows[index];
        final node = row.node;
        final look = WinXpStyleOf(layers, {
          if (state.chosen) WidgetState.selected,
        });
        final above = (height - line) ~/ 2;
        final wordAt = _wordAt(row.depth, times, icons: icons);
        return WinXpPaint(
          painter: (canvas) => _joints(
            canvas,
            row,
            rails[index],
            isFirst: index == 0,
            times: times,
            c: c,
          ),
          child: Stack(
            children: [
              if (iconOf?.call(node, expanded: controller.isExpanded(node))
                  case final icon?)
                PositionedDirectional(
                  start: grid.size(wordAt - 19 * times),
                  top: grid.size((height - 16 * times) ~/ 2),
                  width: grid.size(16 * times),
                  height: grid.size(16 * times),
                  child: icon,
                ),
              PositionedDirectional(
                start: grid.size(wordAt),
                top: 0,
                bottom: 0,
                child: Row(
                  children: [
                    WinXpPaint(
                      painter: (canvas) => state.paint(
                        canvas,
                        c,
                        color: state.active ? look.backgroundColor : null,
                      ),
                      child: winXpPadding(
                        context,
                        winXpLabel(
                          context,
                          Text(labelOf(node)),
                          style: lettersOf(node),
                          color: look.foregroundColor ?? state.ink(c),
                        ),
                        start: 1,
                        top: above,
                        end: 6,
                        bottom: height - line - above,
                      ),
                    ),
                    if (countOf?.call(node) case final count?)
                      winXpPadding(
                        context,
                        winXpLabel(
                          context,
                          Text('($count)'),
                          style: words,
                          color: c.link,
                        ),
                        start: 1,
                        top: above,
                        bottom: height - line - above,
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Where the words of an item begin, in pixels from the start of its row.
  static int _wordAt(int depth, int times, {required bool icons}) =>
      _start + (_indent * depth + (icons ? 34 : 15)) * times;

  // For each row, which of the items it is in have another one below them, by
  // depth.
  static List<List<bool>> _railsOf(List<RawTreeRow<Object>> rows) {
    final goesOn = <bool>[];
    return [
      for (final row in rows)
        () {
          goesOn.length = math.min(goesOn.length, row.depth);
          final rails = [...goesOn];
          goesOn.add(row.position < row.siblingCount - 1);
          return rails;
        }(),
    ];
  }

  void _joints(
    WinXpCanvas canvas,
    RawTreeRow<T> row,
    List<bool> rails, {
    required bool isFirst,
    required int times,
    required WinXpColors c,
  }) {
    final h = canvas.height;
    final step = _indent * times, size = 9 * times;
    final x = _start + step * row.depth, top = (h - size + 1) ~/ 2;
    // From the start and the top of the box to its middle.
    final half = (size - 1) ~/ 2;
    final line = c.line;
    // Every second pixel, so that it goes on from row to row.
    void down(int at, int from, int to) {
      for (var y = from + (canvas.row + from) % 2; y < to; y += 2) {
        canvas.rect(at, y, 1, 1, line);
      }
    }

    // On a row with dots.
    final middle = top + half + (canvas.row + top + half) % 2;
    final isLast = row.position == row.siblingCount - 1;
    down(x + half, isFirst ? middle : 0, isLast ? middle + 1 : h);
    for (final (depth, goesOn) in rails.indexed) {
      if (goesOn) down(_start + step * depth + half, 0, h);
    }
    for (var at = x + half; at < x + 15 * times; at += 2) {
      canvas.rect(at, middle, 1, 1, line);
    }
    if (!controller.hasChildren(row.node)) return;
    canvas.surface(
      winXpTreeBoxLook(c, isOpen: controller.isExpanded(row.node)),
      area: (x: x, y: top, w: 9, h: 9),
      times: times,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}
