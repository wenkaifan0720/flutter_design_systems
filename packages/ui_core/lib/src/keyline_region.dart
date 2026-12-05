/// A card or a section whose contents share keylines, and a visible box the
/// checks in `package:ui_core_test` cannot read from its pixels.
///
/// Both markers are deprecated: nothing reads them at run time, and the checks
/// name the widgets that draw such visible boxes by their type instead. ui_core
/// 4.0.0 removes them.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Marks [child] as a card or a section whose contents share keylines: a
/// keyline is the line that what starts a row (or ends one) sits on, so a
/// card's title, its rows' text, its fields and its dividers start on one line,
/// and its switches, chevrons and selects end on another.
///
/// It lays out and paints nothing. A design system's own card and section
/// widgets put it around their content once, so a keyline review of your own
/// can read every screen built from them. No check in `package:ui_core_test`
/// reads it or its fields; its checks read [RawKeylineFace].
///
/// A page that shows examples in a column marks each section too, with
/// [startAligned], so every example starts on the column's edge.
///
/// ```dart
/// RawKeylineRegion(
///   label: 'Settings',
///   indents: const [40],
///   child: const Text('Settings'),
/// )
/// ```
///
/// Deprecated: it has no effect, and a keyline review names the widgets
/// that hold its regions (a card, a section) by their type.
///
/// {@category Layout}
@Deprecated(
  'It has no effect; a keyline review names the widgets that hold regions '
  'by their type. This was deprecated in ui_core 3.1.0.',
)
class RawKeylineRegion extends StatelessWidget {
  /// Marks [child] as a card or a section whose contents share keylines.
  const RawKeylineRegion({
    super.key,
    this.label,
    this.indents = const [],
    this.trailingIndents = const [],
    this.mixedHeights,
    this.startAligned = false,
    required this.child,
  });

  /// What a check calls it in its messages.
  final String? label;

  /// The leading keylines allowed besides the first, each this many logical
  /// pixels further in: a nested level you mean, such as rows' text after their
  /// 40 px avatars.
  final List<double> indents;

  /// The same at the trailing side: keylines allowed this many pixels in
  /// from the first trailing one.
  final List<double> trailingIndents;

  /// Why controls that share a row here may differ in height or centre
  /// (a showcase's ladder of one control per size, side by side on
  /// purpose); null: they may not. A row check leaves such rows unheld, and
  /// names a to-do given here.
  final String? mixedHeights;

  /// Whether every row here starts on the leading keyline, however it is
  /// aligned: a showcase section's examples, each on its column's edge, where
  /// one centred (a stepper, a sum, a line of text centred in its box) or set
  /// at the trailing end is off. False (a card, a dialog): a row of one item
  /// may stand centred (an empty state) or at the end (a dialog's actions).
  final bool startAligned;

  /// The card's or the section's content.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(
        IterableProperty<double>(
          'indents',
          indents,
          defaultValue: const <double>[],
        ),
      )
      ..add(
        IterableProperty<double>(
          'trailingIndents',
          trailingIndents,
          defaultValue: const <double>[],
        ),
      )
      ..add(StringProperty('mixedHeights', mixedHeights, defaultValue: null))
      ..add(
        FlagProperty(
          'startAligned',
          value: startAligned,
          ifTrue: 'startAligned',
          defaultValue: false,
        ),
      );
  }
}

/// Marks [child] as one visible box for the checks in `package:ui_core_test`: a
/// control's visible box or a well (a field's, a list's, a table's) whose
/// pixels may not show it, or a picture with things placed on it.
///
/// It lays out and paints nothing. The checks find a visible box by what it
/// paints, so a design system marks its own widgets that draw a visible box or
/// a well when their pixels cannot show them: a visible box in the colour of
/// the background drawn only by its shadows, a pane of glass, or a picture
/// whose marks (a floor plan's room keys) are not items to line up. A keyline
/// check takes the marked box as one item, before it looks at pixels, and reads
/// nothing inside it as an item of the region around it; to have what a well
/// holds judged by keylines of its own, put a [RawKeylineRegion] inside it.
/// `DesignLabelCheck` and `DesignFaceInsetCheck` in `package:ui_core_test` take
/// it as the visible box of the control it is in.
///
/// ```dart
/// RawKeylineFace(child: SizedBox(width: 120, height: 40))
/// ```
///
/// Deprecated: pass the widget types that draw such visible boxes to the checks
/// instead (`DesignLabelCheck(faces: {GlassPane})`); they read this marker
/// until ui_core 4.0.0 removes it.
///
/// {@category Layout}
@Deprecated(
  "Pass the widget types that draw such faces to ui_core_test's checks "
  '(faces:). This was deprecated in ui_core 3.1.0.',
)
class RawKeylineFace extends StatelessWidget {
  /// Marks [child] as one visible box for the checks in `package:ui_core_test`.
  const RawKeylineFace({super.key, required this.child});

  /// The control's visible box, the well or the picture the checks take as one
  /// item.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}
