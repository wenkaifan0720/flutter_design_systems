// A place in Minimal's navigation, in a file of its own so a copy of the bar
// keeps the package's place.
import 'package:flutter/widgets.dart';

import '../ground.dart';
import 'nav_bar.dart';

/// A destination in a [MinimalNavigationBar].
/// The standard constructor shows its icon and text. [MinimalNavItem.iconOnly]
/// uses [semanticLabel] to announce a destination with a hidden label.
@immutable
class MinimalNavItem {
  /// A destination showing [icon] and [label].
  const MinimalNavItem(this.icon, [this.label, this.key])
    : semanticLabel = null,
      background = MinimalBackground.surface,
      assert(
        label != null,
        'A tab needs words: pass its label, or use '
        'MinimalNavItem.iconOnly(icon, semanticLabel: ...).',
      );

  /// A tab that prints only its glyph; a screen reader still hears
  /// [semanticLabel].
  const MinimalNavItem.iconOnly(
    this.icon, {
    required String this.semanticLabel,
    this.key,
    MinimalBackground background = MinimalBackground.surface,
    @Deprecated('Use background. This was deprecated in minimal_ui 4.1.0.')
    MinimalGround? ground,
  }) : label = null,
       background = ground == null
           ? background
           : ground == MinimalGround.media
           ? MinimalBackground.media
           : MinimalBackground.surface;

  /// A tab whose root stands on the media background: while it is selected
  /// the shell draws its bar in the dark colours and the root ends at the
  /// bar's top. Its root page stands on media through
  /// `MinimalPage(background: MinimalBackground.media)`.
  ///
  /// ```dart
  /// MinimalNavItem.media(Icon(LucideIcons.play), 'Watch')
  /// ```
  const MinimalNavItem.media(this.icon, String this.label, [this.key])
    : semanticLabel = null,
      background = MinimalBackground.media;

  /// Its glyph.
  final Widget icon;

  /// The label printed under the glyph; null only for
  /// [MinimalNavItem.iconOnly].
  final String? label;

  /// A key for its tab, for tests to find it.
  final Key? key;

  /// What a screen reader announces for a glyph-only tab.
  final String? semanticLabel;

  /// The background this tab's root stands on. It paints the shell's bar while
  /// the tab is selected; the root page publishes its own.
  final MinimalBackground background;

  /// The background this tab's root stands on.
  @Deprecated('Use background. This was deprecated in minimal_ui 4.1.0.')
  MinimalGround get ground => MinimalGround.values[background.index];
}
