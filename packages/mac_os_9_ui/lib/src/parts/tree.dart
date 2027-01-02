import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'table.dart';

/// Items that contain others, such as projects with their tasks.
///
/// A press on the triangle opens and closes an item, as do a double click on it
/// and the arrow keys to the end and the start. Give the tree a height;
/// otherwise it is as high as its rows. For columns beside the names use
/// [MacOs9Table.tree].
///
/// ```dart
/// final projects = MacOs9TreeController<Item>(
///   roots: items,
///   childrenOf: (item) => item.parts,
/// );
///
/// MacOs9Tree<Item>(controller: projects, labelOf: (item) => item.name)
/// ```
///
/// {@category Lists}
class MacOs9Tree<T extends Object> extends StatelessWidget {
  /// The tree of [controller].
  const MacOs9Tree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.onSelected,
    this.onActivate,
    this.iconOf,
    this.hasFrame = true,
    this.autofocus = false,
    this.semanticLabel,
    this.style,
  });

  /// The items, and which of them are open and chosen.
  final MacOs9TreeController<T> controller;

  /// The text of an item.
  final String Function(T node) labelOf;

  /// Called with the item that was chosen last, also when it is pressed once more.
  final ValueChanged<T>? onSelected;

  /// Called for an item without others in it, with a double click or Enter.
  final ValueChanged<T>? onActivate;

  /// An icon before the text of an item, 16 pixels wide and high; null for none.
  /// It is darker while the item is chosen.
  final Widget? Function(T node)? iconOf;

  /// Whether there is a line round it. Without one it fills a [MacOs9Window],
  /// whose own line it shares.
  final bool hasFrame;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [MacOs9ThemeData.treeStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle` and
  /// `mouseCursor`.
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, MacOs9Theme.of(context).treeStyle];
    final words = macOs9ListText(context, layers);
    final times = macOs9TimesOf(context, words);
    final select = onSelected;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => MacOs9ListView<T>(
        columns: [MacOs9TableColumn(label: '', textOf: labelOf)],
        widths: [
          controller.rows.fold(
            0,
            (most, row) => math.max(
              most,
              7 +
                  macOs9WidthOf(context, labelOf(row.node), words) +
                  macOs9NameStart(
                    context,
                    times,
                    depth: row.depth,
                    tree: true,
                    box: false,
                    icon: iconOf != null,
                  ),
            ),
          ),
        ],
        rows: const [],
        controller: controller,
        selected: const {},
        multiple: false,
        onSelected: select == null
            ? null
            : (nodes) => nodes.isEmpty ? null : select(nodes.last),
        onActivate: onActivate,
        iconOf: iconOf,
        isChecked: null,
        onChecked: null,
        hasFrame: hasFrame,
        autofocus: autofocus,
        semanticLabel: semanticLabel,
        layers: layers,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
