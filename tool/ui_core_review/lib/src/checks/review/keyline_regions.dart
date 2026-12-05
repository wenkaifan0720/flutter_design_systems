// The keyline markers ui_core 3.1 deprecates stay read here until ui_core 4.0 removes them.
// ignore_for_file: deprecated_member_use
part of '../../review.dart';

/// The widgets a review reads as keyline regions and as faces, named by type
/// in a test, so a design system's own widgets carry no marker for it.
///
/// A [KeylineRegion] is a card or a section whose contents share keylines;
/// a [KeylineFace] is a control's face, a well or a picture with things
/// placed on it, read as one box. Each is read at the box of the widget it
/// names, as [RawKeylineRegion] and [RawKeylineFace] are, and those, where a
/// screen has them, are read as well.
///
/// ```dart
/// const regions = KeylineRegions({
///   SettingsCard: KeylineRegion(label: 'card'),
///   SettingsRow: KeylineRegion(indents: [40]),
///   SettingsCardFace: KeylineFace(),
/// });
/// final report = await const DesignKeylineCheck(
///   look: 'Mine',
///   regions: regions,
/// ).check(tester.element(find.byType(SettingsScreen)), runAsync: tester.runAsync);
/// report.verify();
/// ```
///
/// A widget a test cannot name by type (one private to its library) is
/// named by [where], from its element:
///
/// ```dart
/// KeylineRegions(
///   const {SettingsCard: KeylineRegion()},
///   where: (element) => element.widget.runtimeType.toString() == '_Panel'
///       ? const KeylineRegion()
///       : null,
/// )
/// ```
@immutable
class KeylineRegions {
  /// Names each widget type in [types] as a region or a face.
  const KeylineRegions(this.types, {this.where});

  /// No widget named: only [RawKeylineRegion] and [RawKeylineFace] are read.
  static const KeylineRegions none = KeylineRegions({});

  /// What each widget type is to a review.
  final Map<Type, KeylineMark> types;

  /// What an element no type in [types] names is to a review, or null.
  final KeylineMark? Function(Element element)? where;

  bool get _isEmpty => types.isEmpty && where == null;

  // What [element] is: a region marked with RawKeylineRegion, or what
  // [types] or [where] names it.
  KeylineMark? _of(Element element) {
    final widget = element.widget;
    if (widget is RawKeylineRegion) return KeylineRegion._of(widget);
    if (_isEmpty) return null;
    return types[widget.runtimeType] ?? where?.call(element);
  }
}

/// What a review reads a widget as: a [KeylineRegion] or a [KeylineFace].
@immutable
sealed class KeylineMark {
  const KeylineMark();
}

/// A card or a section whose contents share keylines: what starts each row
/// sits on one leading keyline, what ends it on one trailing keyline.
final class KeylineRegion extends KeylineMark {
  /// A region; [RawKeylineRegion]'s fields, which a marker sets on the
  /// widget it wraps.
  const KeylineRegion({
    this.label,
    this.indents = const [],
    this.trailingIndents = const [],
    this.mixedHeights,
    this.startAligned = false,
  });

  KeylineRegion._of(RawKeylineRegion marker)
    : this(
        label: marker.label,
        indents: marker.indents,
        trailingIndents: marker.trailingIndents,
        mixedHeights: marker.mixedHeights,
        startAligned: marker.startAligned,
      );

  /// What a check calls it in its messages.
  final String? label;

  /// The leading keylines allowed besides the first, each this many logical
  /// pixels further in: a nested level you mean, such as rows' words after
  /// their 40 px avatars.
  final List<double> indents;

  /// The same at the trailing side.
  final List<double> trailingIndents;

  /// Why controls that share a row here may differ in height or centre (a
  /// showcase's ladder of one control per size); null: they may not.
  final String? mixedHeights;

  /// Whether every row here starts on the leading keyline, however it is
  /// aligned: a showcase section's examples, each on its column's edge.
  final bool startAligned;
}

/// A control's face, a well (a field's, a list's, a table's) or a picture
/// with things placed on it, read as one box whatever its pixels show.
final class KeylineFace extends KeylineMark {
  /// A face.
  const KeylineFace();
}

// The regions under [context] (each widget [named] names a region, and each
// RawKeylineRegion, at its box, in tree order; of two at one box, the
// inner), and the boxes of the faces [named] names.
({
  List<(KeylineRegion, RenderBox, TextDirection)> regions,
  Set<RenderBox> faces,
})
_marksUnder(BuildContext context, KeylineRegions named) {
  final regions = <RenderBox, (KeylineRegion, TextDirection)>{};
  final faces = <RenderBox>{};
  void visit(Element element) {
    if (named._of(element) case final mark?) {
      final box = element.findRenderObject();
      if (box is RenderBox && box.attached && box.hasSize && _isShown(box)) {
        switch (mark) {
          case KeylineRegion():
            regions[box] = (
              mark,
              Directionality.maybeOf(element) ?? TextDirection.ltr,
            );
          case KeylineFace():
            faces.add(box);
        }
      }
    }
    element.visitChildElements(visit);
  }

  if (context is Element) visit(context);
  return (
    regions: [
      for (final MapEntry(key: box, value: (region, direction))
          in regions.entries)
        (region, box, direction),
    ],
    faces: faces,
  );
}

// Every face under [context]: each RawKeylineFace's box, and each face
// [named] names.
Set<RenderBox> _facesUnder(BuildContext context, KeylineRegions named) => {
  ..._markedFaces(context, const {}),
  if (!named._isEmpty) ..._marksUnder(context, named).faces,
};
