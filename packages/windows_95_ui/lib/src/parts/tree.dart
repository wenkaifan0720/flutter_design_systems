import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'rows.dart';

/// The items of a [Win95Tree], and which of them are open and chosen.
///
/// {@category Lists}
typedef Win95TreeController<T extends Object> = RawTreeController<T>;

/// A list of items inside items, such as the folders of a disk, joined by dotted
/// lines.
///
/// A press on the small box, a double click or the right and left arrow keys
/// open and close an item. Give the tree a height.
///
/// ```dart
/// Win95Tree<Folder>(
///   controller: folders,
///   labelOf: (folder) => folder.name,
///   onSelected: show,
/// )
/// ```
///
/// {@category Lists}
class Win95Tree<T extends Object> extends StatelessWidget {
  /// A tree of the items in [controller].
  const Win95Tree({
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
  final Win95TreeController<T> controller;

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

  /// Its style, over [Win95ThemeData.treeStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle` and
  /// `mouseCursor`.
  final Win95Style? style;

  /// How far an item stands in from the one it is in, in pixels.
  static const int _indent = 19;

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
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final layers = [style, theme.treeStyle];
    final base = Win95StyleOf(layers, const {});
    final words = base.text(theme.textTheme.body);
    final line = win95LineOf(context, words);
    final height = win95RowHeight(context, 3 + line);
    final times = win95TimesOf(context, words);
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
            4 +
            win95WidthOf(context, labelOf(node), lettersOf(node)) +
            (count == null ? 0 : 1 + win95WidthOf(context, '($count)', words)),
      );
    }
    final translated = RawWidgetsLocalizations.of(context);
    return Win95Rows<T>(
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
      mouseCursor: win95Cursor(layers),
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
        final box = 4 + _indent * times * depth - 1;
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
        final look = Win95StyleOf(layers, {
          if (state.chosen) WidgetState.selected,
        });
        final above = (height - line) ~/ 2;
        final wordAt = _wordAt(row.depth, times, icons: icons);
        return Win95Paint(
          painter: (canvas) => _joints(
            canvas,
            row,
            rails[index],
            isFirst: index == 0,
            times: times,
            light: c.field,
            line: c.treeLine,
            ink: c.fieldText,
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
                    Win95Paint(
                      painter: (canvas) => state.paint(
                        canvas,
                        c,
                        color: state.active ? look.backgroundColor : null,
                      ),
                      child: win95Padding(
                        context,
                        win95Label(
                          context,
                          Text(labelOf(node)),
                          style: lettersOf(node),
                          color: look.foregroundColor ?? state.ink(c),
                        ),
                        start: 2,
                        top: above,
                        end: 2,
                        bottom: height - line - above,
                      ),
                    ),
                    if (countOf?.call(node) case final count?)
                      win95Padding(
                        context,
                        win95Label(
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
      4 + (_indent * depth + (icons ? 34 : 15)) * times;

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
    Win95Canvas canvas,
    RawTreeRow<T> row,
    List<bool> rails, {
    required bool isFirst,
    required int times,
    required Color light,
    required Color line,
    required Color ink,
  }) {
    final h = canvas.height;
    final step = _indent * times, size = 9 * times;
    final x = 4 + step * row.depth, top = (h - size + 1) ~/ 2;
    // From the start and the top of the box to its middle.
    final half = (size - 1) ~/ 2;
    void down(int at, int from, int to) {
      for (var y = from + from % 2; y < to; y += 2) {
        canvas.rect(at, y, 1, 1, line);
      }
    }

    final middle = top + half;
    final isLast = row.position == row.siblingCount - 1;
    down(x + half, isFirst ? middle : 0, isLast ? middle + 1 : h);
    for (final (depth, goesOn) in rails.indexed) {
      if (goesOn) down(4 + step * depth + half, 0, h);
    }
    for (var at = x + half; at < x + 15 * times; at += 2) {
      canvas.rect(at, middle, 1, 1, line);
    }
    if (!controller.hasChildren(row.node)) return;
    void box(int left, int above, int w, int h, Color color) => canvas.rect(
      x + left * times,
      top + above * times,
      w * times,
      h * times,
      color,
    );
    box(0, 0, 9, 9, line);
    box(1, 1, 7, 7, light);
    box(2, 4, 5, 1, ink);
    if (!controller.isExpanded(row.node)) box(4, 2, 1, 5, ink);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
