import 'package:flutter/widgets.dart';

import '../material/moulding.dart';
import '../material/surface.dart';
import '../theme/bands.dart';
import '../theme/theme.dart';
import '../material/merge.dart';

/// A plate of clear plastic: a card, a panel. Parts resting on it share its
/// stress, so a press on the plate runs on under them.
///
/// ```dart
/// PolariscopeCard(child: Text('Today'))
/// ```
///
/// {@category Containers}
class PolariscopeCard extends StatelessWidget {
  /// A plate holding [child], [padding] inside its edge.
  const PolariscopeCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.bands,
    this.merge,
  });

  /// The content.
  final Widget child;

  /// The space between the plate's edge and [child].
  final EdgeInsetsGeometry padding;

  /// The colour this plate holds at rest, or null for the theme's.
  final PolariscopeBands? bands;

  /// Whether the plate, lying in another piece (a sheet, a dialog), is cut
  /// from it and shows its bands, or is a piece of its own; null leaves it
  /// to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    return Moulding(
      kind: PolariscopeCard,
      merge: merge,
      mould: Mould(
        ground: c.plate,
        radius: theme.shapes.plate,
        plate: true,
        bands: bands,
      ),
      child: Padding(
        padding: padding,
        child: DefaultTextStyle.merge(
          style: TextStyle(color: c.ink),
          child: child,
        ),
      ),
    );
  }
}
