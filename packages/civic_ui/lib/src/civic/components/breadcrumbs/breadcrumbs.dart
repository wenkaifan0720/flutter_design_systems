import '../../parts/content.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';
import '../link/link.dart';
import '../../parts/glyph_slot.dart';

/// One place in a [CivicBreadcrumbs] trail.
@immutable
class CivicBreadcrumb {
  /// A place called [label].
  const CivicBreadcrumb({
    required this.label,
    this.labelWidget,
    this.onPressed,
    this.url,
  });

  /// Its name.
  final String label;

  /// What stands in place of [label]'s words (a label with a count, words in
  /// two styles); null shows [label], which stays its name to a screen
  /// reader.
  final Widget? labelWidget;

  /// Goes there; null for the page the reader is on, said in plain words.
  final VoidCallback? onPressed;

  /// The place's address, a route or a web address: with one, the crumb
  /// is read as a link to it ([CivicLink.url]); without one, as a button.
  final Uri? url;
}

/// Where a page sits in the service, above its heading: the places over
/// it, each a quiet link in the smaller size, a chevron between them that
/// points the reading way. It wraps rather than shrinks.
///
/// The trail leads to the page; leave the page itself out, or give it
/// last with no `onPressed`.
///
/// Reads [CivicStyle]'s textStyle (every place's words), foreground (their
/// text colour; the page the reader is on is the text colour when null) and
/// iconColor (the chevrons): its `style:`, then
/// [CivicThemeData.breadcrumbsStyle]. The links take [CivicThemeData.linkStyle]
/// too.
///
/// ```dart
/// CivicBreadcrumbs(
///   items: [
///     CivicBreadcrumb(label: 'Home', onPressed: goHome, url: Uri.parse('/')),
///     CivicBreadcrumb(
///       label: 'Your applications',
///       onPressed: goBack,
///       url: Uri.parse('/applications'),
///     ),
///   ],
/// )
/// ```
class CivicBreadcrumbs extends StatelessWidget {
  /// A trail of [items], from the top of the service down.
  const CivicBreadcrumbs({super.key, required this.items, this.style});

  /// The places, from the top down.
  final List<CivicBreadcrumb> items;

  /// Overrides for this trail's look.
  ///
  /// Reads only `foreground`, `iconColor` and `textStyle`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf([style, t.breadcrumbsStyle], const {});
    final ink = so.foregroundColor;
    final small = context.civicText.bodySmall.merge(so.textStyle);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      // The places and chevrons stand 4 apart face to face, a link's target
      // reaching into the room between (ui_core's RawChipGroup).
      child: RawChipGroup(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: CivicSpacing.s4,
        children: [
          for (final (i, item) in items.indexed) ...[
            if (i > 0)
              ExcludeSemantics(
                child: CivicGlyph(
                  RawGlyph.chevronEnd,
                  size: _chevron,
                  applyTextScaling: true,
                  color: so.iconColor ?? t.textSecondary,
                ),
              ),
            if (item.onPressed case final go?)
              CivicLink.quiet(
                onPressed: go,
                url: item.url,
                textStyle: ink == null ? small : small.copyWith(color: ink),
                child: item.labelWidget ?? Text(item.label),
              )
            else
              civicText(
                item.labelWidget ?? Text(item.label),
                small.copyWith(
                  color: ink ?? so.textStyle?.color ?? t.textPrimary,
                ),
              ),
          ],
        ],
      ),
    );
  }

  static const double _chevron = 16;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('items', items.map((i) => i.label)))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
