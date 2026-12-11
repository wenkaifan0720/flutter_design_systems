import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';

/// A row of controls that act on one thing (a document's text, a list's
/// view): Civic's buttons, icon buttons and toggles 8 apart on the page, with
/// no band of their own, as a public service sets its controls; down a column
/// with [direction] [Axis.vertical]. A row too long for its line wraps.
///
/// The row is one Tab stop: Tab enters on the control last used, else the
/// first, and the next Tab leaves. Left and Right (Up and Down down a column)
/// move between the controls, round the ends, mirrored right to left; Home
/// and End go to the first and the last; controls that are off are passed
/// over. A screen reader hears a group named [semanticLabel]. Each control
/// shows Civic's yellow focus.
///
/// ```dart
/// CivicToolbar(
///   semanticLabel: 'Text formatting',
///   children: [
///     CivicIconButton(icon: const Icon(LucideIcons.bold), tooltip: 'Bold', isSelected: bold, onPressed: toggleBold),
///   ],
/// )
/// ```
class CivicToolbar extends StatelessWidget {
  /// A toolbar of [children].
  const CivicToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
  });

  /// Its controls, in order.
  final List<Widget> children;

  /// What a screen reader calls the toolbar.
  final String? semanticLabel;

  /// Along a row (the default) or down a column.
  final Axis direction;

  @override
  Widget build(BuildContext context) => RawToolbar(
    orientation: direction,
    semanticLabel: semanticLabel,
    // A row too long for its line wraps, as a public service's button group
    // does; the keys still run in reading order.
    child: direction == Axis.horizontal
        ? Wrap(
            spacing: CivicSpacing.s8,
            runSpacing: CivicSpacing.s8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: children,
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CivicSpacing.s8,
            children: children,
          ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        EnumProperty<Axis>(
          'direction',
          direction,
          defaultValue: Axis.horizontal,
        ),
      );
  }
}
