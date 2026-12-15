/// A heading that is a control: one node on a phone or a desktop, a heading
/// round a button on the web, where one node can't be both.
///
/// @docImport 'data_table.dart';
/// @docImport 'disclosure.dart';
/// @docImport 'pressable.dart';
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'internal/browser_menu.dart';

/// Tells a screen reader that [child], a control, is a heading too: an
/// accordion's header, a table's sortable column, a list section that folds.
///
/// On iOS, Android and the desktops the two are one node, a button that is a
/// heading, found by swiping from heading to heading. A web page has no such
/// element: Flutter's web engine makes the node a plain `<h2>`, which takes
/// the focus but says neither that it can be pressed nor whether it is open,
/// and does nothing when a screen reader presses it. There this is a heading
/// with the button inside it, as WAI-ARIA's accordion has them.
///
/// Don't also set `Semantics.header` inside [child]: it would make the button
/// a heading again. `expanded`, `controlsNodes` and a value belong to the
/// button, inside [child].
///
/// [RawDisclosure] (with its `heading`) and [RawDataTable] hold one already.
///
/// ```dart
/// RawPressableHeading(
///   level: 3,
///   child: Semantics(
///     expanded: true,
///     child: RawButton(
///       onPressed: () {},
///       builder: (context, states, _) => const Text('Returns'),
///     ),
///   ),
/// )
/// ```
///
/// {@category Controls}
class RawPressableHeading extends StatelessWidget {
  /// [child] as a heading.
  const RawPressableHeading({super.key, this.level, required this.child})
    : assert(
        level == null || (level >= 1 && level <= 6),
        'a heading level is 1 to 6',
      );

  /// The heading's level in the page's outline, 1 to 6. Null: a heading with
  /// no level, which is an `<h2>` on the web.
  final int? level;

  /// The control: a [RawButton], or another one that is pressed.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawBrowserMenu.inBrowser
      ? Semantics(
          container: true,
          explicitChildNodes: true,
          header: true,
          // With children and no level the engine would make it a <header>,
          // the page's banner.
          headingLevel: level ?? 2,
          child: MergeSemantics(child: child),
        )
      : MergeSemantics(
          child: Semantics(header: true, headingLevel: level, child: child),
        );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('level', level, defaultValue: null));
  }
}
