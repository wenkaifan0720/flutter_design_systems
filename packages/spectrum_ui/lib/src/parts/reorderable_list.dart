import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A list whose rows the user can put in another order: with the handle, with a
/// long press on a row, or with Alt and the arrow keys.
///
/// It doesn't change your list: do that in [onReorder].
///
/// ```dart
/// SpectrumReorderableList<Stop>(
///   items: stops,
///   labelOf: (stop) => stop.name,
///   onReorder: (from, to) =>
///       setState(() => stops.insert(to, stops.removeAt(from))),
/// )
/// ```
///
/// {@category Containers}
class SpectrumReorderableList<T extends Object> extends StatelessWidget {
  /// A list of [items].
  const SpectrumReorderableList({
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

  /// Whether a long press on a row moves it. Else only the handle does.
  final bool longPressToDrag;

  /// Whether it is as tall as its rows; when false, it fills its parent and
  /// scrolls.
  final bool shrinkWrap;

  /// The controller for scrolling; null creates one.
  final ScrollController? controller;

  /// Its style, over [SpectrumThemeData.reorderableListStyle].
  /// `backgroundColor`, the border, `borderRadius` and `shadows` are for the
  /// row that is moved, `iconColor` and `iconSize` for the handles.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).reorderableListStyle];
    final part = SpectrumPart(context, layers, const {});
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
      proxyDecorator: (child, index, animation) => SpectrumSurface(
        face: part.face(
          SpectrumFace(
            fill: c.layer2,
            radius: part.corners.control,
            elevation: SpectrumElevation.dragged,
          ),
        ),
        child: child,
      ),
      itemBuilder: (context, item, reorder) => DecoratedBox(
        decoration: BoxDecoration(
          border: reorder.index == reorder.count - 1
              ? null
              : Border(bottom: BorderSide(color: c.gray[200])),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: part.look.minimumSize?.height ?? part.px(40),
          ),
          child: Padding(
            padding: part.padding(
              const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            ),
            child: Row(
              children: [
                reorder.buildHandle(
                  (context, states, _) => _handle(
                    SpectrumPart(context, [spectrumInnerStyle(layers)], states),
                  ),
                ),
                // A finger's handle has room behind its grip already.
                SizedBox(width: part.isMedium ? 4 : 0),
                Expanded(
                  child: DefaultTextStyle(
                    style: part.text(part.type.body.s, part.ink(c.body)),
                    child:
                        itemBuilder?.call(context, item) ?? Text(labelOf(item)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _handle(SpectrumPart part) {
    final c = part.colors;
    final box = part.px(32), grip = part.look.iconSize ?? part.px(10);
    final over = math.max(0.0, (box - grip) / 2);
    return SpectrumPressable(
      alignment: AlignmentDirectional.centerStart,
      // The grip begins where the row's room ends, on the line of what stands
      // over the list; the ring round it runs past that.
      child: Transform.translate(
        offset: Offset(part.direction == TextDirection.ltr ? -over : over, 0),
        child: part.surface(
          // The row it belongs to is what changes.
          SpectrumFace(
            fill: c.gray[100].withValues(alpha: 0),
            radius: part.corners.control,
          ),
          child: SizedBox.square(
            dimension: box,
            child: Center(
              child: SpectrumMark(
                SpectrumMarks.dragHandle,
                width: grip,
                color: part.iconInk(part.isActive ? c.body : c.subdued),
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
      ..add(
        FlagProperty(
          'longPressToDrag',
          value: longPressToDrag,
          ifFalse: 'by the handle only',
        ),
      )
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
