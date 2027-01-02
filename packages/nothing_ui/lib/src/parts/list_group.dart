import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'ground.dart';
import 'row_place.dart';
import 'section_header.dart';

/// Rows that belong together, each on a card, with a title above and a note
/// below. For a long list in a [CustomScrollView], use a
/// [NothingSliverListGroup].
///
/// ```dart
/// NothingListGroup(
///   header: const Text('Reminders'),
///   footer: const Text('Sent at nine in the morning.'),
///   children: [
///     for (final day in days)
///       NothingListTile(title: Text(day.name), onTap: () => choose(day)),
///   ],
/// )
/// ```
///
/// {@category Containers}
class NothingListGroup extends StatelessWidget {
  /// A group of [children].
  const NothingListGroup({
    super.key,
    required this.children,
    this.header,
    this.footer,
    this.style,
  });

  /// The rows.
  final List<Widget> children;

  /// The title above the rows.
  final Widget? header;

  /// The note below the rows.
  final Widget? footer;

  /// Its style, over [NothingThemeData.listGroupStyle]: the cards, the corners
  /// and the space around the rows.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, [
      style,
      NothingTheme.of(context).listGroupStyle,
    ], const {});
    final head = header;
    final foot = footer;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (head != null)
          nothingHeading(
            head,
            Padding(
              padding: EdgeInsets.fromLTRB(8, 0, 8, part.isCompact ? 9 : 16),
              child: Semantics(
                container: true,
                header: true,
                child: DefaultTextStyle(
                  style: nothingSectionWords(part),
                  child: head,
                ),
              ),
            ),
          ),
        NothingPanel(part: part, children: children),
        if (foot != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Semantics(
              container: true,
              child: DefaultTextStyle(style: part.type.secondary, child: foot),
            ),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

/// A [NothingListGroup] for a long list in a [CustomScrollView]. It builds only
/// the rows that can be seen.
///
/// ```dart
/// NothingSliverListGroup(
///   itemCount: tasks.length,
///   itemBuilder: (context, index) =>
///       NothingListTile(title: Text(tasks[index].name)),
/// )
/// ```
///
/// {@category Containers}
class NothingSliverListGroup extends StatelessWidget {
  /// A group of [itemCount] rows.
  const NothingSliverListGroup({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.findChildIndexCallback,
    this.style,
  });

  /// How many rows there are.
  final int itemCount;

  /// Builds the row at an index.
  final IndexedWidgetBuilder itemBuilder;

  /// The index of the row with a key, so that a row keeps its state when the
  /// list changes.
  final int? Function(Key key)? findChildIndexCallback;

  /// Its style, over [NothingThemeData.listGroupStyle].
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, [
      style,
      NothingTheme.of(context).listGroupStyle,
    ], const {});
    final find = findChildIndexCallback;
    return SliverList.builder(
      itemCount: itemCount,
      findChildIndexCallback: find == null
          ? null
          : (key) => switch (key) {
              ValueKey<Key>(:final value) => find(value),
              _ => null,
            },
      itemBuilder: (context, index) {
        final row = itemBuilder(context, index);
        final key = row.key;
        return Padding(
          key: key == null ? null : ValueKey<Key>(key),
          padding: EdgeInsets.only(top: index == 0 ? 0 : 1),
          child: NothingGround.card(
            child: NothingRowPiece(
              part: part,
              first: index == 0,
              last: index == itemCount - 1,
              child: row,
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('itemCount', itemCount))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

/// The cards below the rows of a group.
class NothingPanel extends StatelessWidget {
  /// The cards of [part] with [children].
  const NothingPanel({super.key, required this.part, required this.children});

  /// The component it belongs to.
  final NothingPart part;

  /// The rows.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => NothingGround.card(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, row) in children.indexed)
          Padding(
            key: row.key == null ? null : ValueKey(row.key),
            padding: EdgeInsets.only(top: i == 0 ? 0 : 1),
            child: NothingRowPiece(
              part: part,
              first: i == 0,
              last: i == children.length - 1,
              child: row,
            ),
          ),
      ],
    ),
  );
}

/// The card below one row of a group.
class NothingRowPiece extends StatelessWidget {
  /// A card with [child], with rounder corners if it is the [first] or the
  /// [last].
  const NothingRowPiece({
    super.key,
    required this.part,
    this.first = false,
    this.last = false,
    required this.child,
  });

  /// The group it belongs to.
  final NothingPart part;

  /// Whether it is the first one.
  final bool first;

  /// Whether it is the last one.
  final bool last;

  /// The row.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final given = part.look.borderRadius?.resolve(part.direction);
    final outer = given?.topLeft ?? Radius.circular(part.corners.group);
    final inner = Radius.circular(part.corners.inner);
    final corners = BorderRadiusDirectional.vertical(
      top: first ? outer : inner,
      bottom: last ? outer : inner,
    );
    return NothingSurface(
      face: part.rimmed(
        NothingFace(
          fill: part.look.backgroundColor ?? part.colors.card,
          line: part.look.sideColor,
          corners: corners.resolve(part.direction),
        ),
      ),
      child: Padding(
        padding: part.padding(EdgeInsets.zero),
        child: NothingRowPlace(corners: corners, child: child),
      ),
    );
  }
}
