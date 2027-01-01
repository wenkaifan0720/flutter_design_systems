import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'row_face.dart';

/// A list whose rows the user can put in another order: with the handle, with a
/// long press on a row, or with Alt and the arrow keys.
///
/// It doesn't change your list: do that in [onReorder].
///
/// ```dart
/// WeReorderableList<Stop>(
///   items: stops,
///   labelOf: (stop) => stop.name,
///   onReorder: (from, to) =>
///       setState(() => stops.insert(to, stops.removeAt(from))),
/// )
/// ```
///
/// {@category Containers}
class WeReorderableList<T extends Object> extends StatelessWidget {
  /// A list of [items].
  const WeReorderableList({
    super.key,
    required this.items,
    required this.onReorder,
    required this.labelOf,
    this.itemBuilder,
    this.keyOf,
    this.longPressToDrag = true,
    this.shrinkWrap = true,
    this.controller,
    this.style,
  });

  /// The items, in order.
  final List<T> items;

  /// Called to move the item at `from` to `to`. Remove it from your list first,
  /// then insert it at `to`.
  final void Function(int from, int to) onReorder;

  /// The label of an item, for its row and for a screen reader.
  final String Function(T item) labelOf;

  /// Builds the content of a row; the label when null.
  final Widget Function(BuildContext context, T item)? itemBuilder;

  /// The key of an item, different for each; the item itself when null.
  final Object Function(T item)? keyOf;

  /// Whether a long press on a row moves it, not only a drag of its handle.
  final bool longPressToDrag;

  /// Whether it is as tall as its rows; when false, it fills its parent and
  /// scrolls.
  final bool shrinkWrap;

  /// The controller for scrolling; null creates one.
  final ScrollController? controller;

  /// Its style, over [WeThemeData.reorderableListStyle]. `backgroundColor`,
  /// `side`, `borderRadius` and `shadows` are for the row that is being moved,
  /// `iconColor` and `iconSize` for the handles.
  ///
  /// Of `minimumSize` it uses only the height.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).reorderableListStyle];
    final part = WePart(context, layers, const {});
    final c = part.colors;
    return RawReorderableList<T>(
      items: items,
      onReorder: onReorder,
      labelOf: labelOf,
      keyOf: keyOf,
      longPressToDrag: longPressToDrag,
      shrinkWrap: shrinkWrap,
      controller: controller,
      mouseCursor:
          part.look.mouseCursor ??
          WidgetStateMouseCursor.resolveWith(
            (states) => states.contains(WidgetState.dragged)
                ? SystemMouseCursors.grabbing
                : SystemMouseCursors.grab,
          ),
      proxyDecorator: (child, index, animation) => WeSurface(
        face: part.face(WeFace(fill: c.raised, radius: 0, lift: 1)),
        child: child,
      ),
      itemBuilder: (context, item, reorder) => _lined(
        lined: reorder.index < reorder.count - 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: part.look.minimumSize?.height ?? part.rowHeight,
          ),
          child: Padding(
            padding: part.padding(
              // The grip itself ends on the edge, not the room round it.
              const EdgeInsetsDirectional.fromSTEB(weSide, 6, 1, 6),
            ),
            child: Row(
              children: [
                Expanded(
                  child: DefaultTextStyle(
                    style: part.text(part.type.body, part.ink(c.ink)),
                    child:
                        itemBuilder?.call(context, item) ?? Text(labelOf(item)),
                  ),
                ),
                const SizedBox(width: 8),
                reorder.buildHandle(
                  (context, states, _) =>
                      _handle(WePart(context, layers, states)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // A row with the line under it, from the words on.
  static Widget _lined({required bool lined, required Widget child}) => Stack(
    children: [
      child,
      if (lined)
        const PositionedDirectional(
          start: weSide,
          end: 0,
          bottom: 0,
          child: WeHairline(),
        ),
    ],
  );

  Widget _handle(WePart part) {
    final c = part.colors;
    return WePressable(
      child: part.surface(
        weRowFace(part, radius: part.corners.control),
        rim: false,
        child: SizedBox.square(
          dimension: part.isDesktop ? 32 : 44,
          child: Center(
            child: WeIcon(
              WeIcons.dragHandle,
              size: part.look.iconSize ?? part.iconSize,
              applyTextScaling: false,
              color: part.iconInk(c.inkFaint),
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
      ..add(
        FlagProperty(
          'longPressToDrag',
          value: longPressToDrag,
          ifFalse: 'by the handle only',
        ),
      )
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
