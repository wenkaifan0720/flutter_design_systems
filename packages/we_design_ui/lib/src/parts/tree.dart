import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'row_face.dart';
import 'row_place.dart';

/// The items of a [WeTree], and which of them are open and selected.
///
/// {@category Containers}
typedef WeTreeController<T extends Object> = RawTreeController<T>;

/// Rows that open to show more rows, such as folders and files.
///
/// The arrow keys move between the rows, and open and close them.
///
/// ```dart
/// WeTree<Folder>(
///   controller: folders,
///   labelOf: (folder) => folder.name,
///   iconOf: (folder, {required expanded}) =>
///       const WeIcon(WeIcons.folder),
///   onActivate: open,
/// )
/// ```
///
/// {@category Containers}
class WeTree<T extends Object> extends StatelessWidget {
  /// A tree with the items of [controller].
  const WeTree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.iconOf,
    this.onActivate,
    this.semanticLabel,
    this.style,
  });

  /// The items, and which of them are open and selected.
  final WeTreeController<T> controller;

  /// The label of an item.
  final String Function(T node) labelOf;

  /// Returns the icon of an item, such as an open folder when it is `expanded`;
  /// null for none.
  final Widget? Function(T node, {required bool expanded})? iconOf;

  /// Called when an item is opened: with Enter, or with a press on one without
  /// rows in it.
  final ValueChanged<T>? onActivate;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [WeThemeData.treeStyle].
  ///
  /// Doesn't use `side`, `shadows` and `padding`, and only the height of
  /// `minimumSize`.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).treeStyle];
    return RawTree<T>(
      controller: controller,
      labelOf: labelOf,
      onActivate: onActivate,
      semanticLabel: semanticLabel,
      mouseCursor: WePart.cursor(layers),
      rowBuilder: (context, item) =>
          _row(context, WePart(context, layers, item.states), item),
    );
  }

  Widget _row(BuildContext context, WePart part, RawTreeItem<T> item) {
    final c = part.colors;
    final icon = iconOf?.call(item.row.node, expanded: item.expanded);
    final quiet = part.iconInk(c.inkMuted);
    // Room for the arrow, which grows with the words.
    final room = math.max(24.0, MediaQuery.textScalerOf(context).scale(24));
    final into = weSide + item.row.depth * 24;
    final rows = controller.rows;
    final isFirst = rows.isNotEmpty && rows.first.node == item.row.node;
    final isLast = rows.isNotEmpty && rows.last.node == item.row.node;
    // In a group its first and last rows have the corners of the block.
    final place = WeRowPlace.maybeOf(context)?.resolve(part.direction);
    final row = part.surface(
      weRowFace(
        part,
        selected: item.selected,
        corners: weRowCorners(place, isFirst: isFirst, isLast: isLast),
      ),
      rim: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: part.look.minimumSize?.height ?? part.rowHeight,
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            into - 4,
            part.rowRoom,
            weSide,
            part.rowRoom,
          ),
          child: Row(
            children: [
              SizedBox(
                width: room,
                child: item.hasChildren
                    ? _arrow(item, part.iconInk(c.inkFaint), room)
                    : null,
              ),
              const SizedBox(width: 4),
              if (icon != null) ...[
                IconTheme.merge(
                  data: IconThemeData(
                    color: quiet,
                    size: part.look.iconSize ?? part.iconSize,
                  ),
                  child: icon,
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  labelOf(item.row.node),
                  style: part.text(part.type.body, part.ink(c.ink)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    // The last row has no other to be parted from.
    if (isLast) return row;
    return Stack(
      children: [
        row,
        PositionedDirectional(
          start: into + room,
          end: 0,
          bottom: 0,
          child: const WeHairline(),
        ),
      ],
    );
  }

  // Points to the reading end, and down once its row is open.
  Widget _arrow(RawTreeItem<T> item, Color color, double room) =>
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: item.toggle,
        child: SizedBox.square(
          dimension: room,
          child: Builder(
            builder: (context) => AnimatedRotation(
              turns: !item.expanded
                  ? 0
                  : Directionality.of(context) == TextDirection.rtl
                  ? -0.25
                  : 0.25,
              duration: rawReduceMotionOf(context) ? Duration.zero : weSlow,
              curve: weEase,
              child: Center(
                child: WeIcon(WeIcons.arrow, size: 24, color: color),
              ),
            ),
          ),
        ),
      );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<WeTreeController<T>>('controller', controller))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
