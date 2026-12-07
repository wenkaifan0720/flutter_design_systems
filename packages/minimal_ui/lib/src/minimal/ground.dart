import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';

import 'theme.dart';

/// The background a page stands on, which its chrome is drawn against: the
/// theme's own [surface], or [media], a full-bleed feed of video or
/// photographs.
///
/// On media the chrome is dark and solid: drawn in the host's dark colours
/// ([MinimalTheme.darkOf]) with light text and a light status bar, and
/// nothing in it blurs. A tab whose item is `MinimalNavItem.media` paints the
/// shell's bar so, and its root page ends at the bar's top; a page stands
/// on media through `MinimalPage(background:)`.
enum MinimalBackground {
  /// The theme's own background: every page's default.
  surface,

  /// A full-bleed media feed.
  media;

  /// The background published at [context] ([MinimalBackgroundScope]),
  /// [surface] when none is.
  static MinimalBackground of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_MinimalBackgroundMark>()
          ?.background ??
      surface;
}

/// The background a page stands on; the same as [MinimalBackground].
@Deprecated('Use MinimalBackground. This was deprecated in minimal_ui 4.1.0.')
enum MinimalGround {
  /// The theme's own background: every page's default.
  surface,

  /// A full-bleed media feed.
  media;

  /// The background published at [context], as a [MinimalGround].
  static MinimalGround of(BuildContext context) =>
      MinimalGround.values[MinimalBackground.of(context).index];

  /// The same value as a [MinimalBackground].
  MinimalBackground get background => MinimalBackground.values[index];
}

/// Stands [child] on [background]: on [MinimalBackground.media], in the
/// host's dark colours under a light status bar; on
/// [MinimalBackground.surface], as it is. The shell mounts one around its
/// bar, `MinimalPage(background:)` one around a page.
class MinimalBackgroundScope extends StatelessWidget {
  /// Stands [child] on [background].
  const MinimalBackgroundScope({
    required this.background,
    required this.child,
    super.key,
  });

  /// The background [child] stands on.
  final MinimalBackground background;

  /// What stands on it.
  final Widget child;

  @override
  Widget build(BuildContext context) => _MinimalBackgroundMark(
    background: background,
    child: background == MinimalBackground.surface
        ? child
        : MinimalTheme(
            data: MinimalTheme.darkOf(context),
            darkData: MinimalTheme.darkOf(context),
            child: AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle.light,
              child: child,
            ),
          ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<MinimalBackground>('background', background));
  }
}

/// Stands [child] on [ground]; the same as [MinimalBackgroundScope].
@Deprecated(
  'Use MinimalBackgroundScope. This was deprecated in minimal_ui 4.1.0.',
)
class MinimalGroundScope extends MinimalBackgroundScope {
  /// Stands [child] on [ground].
  const MinimalGroundScope({
    required MinimalGround ground,
    required super.child,
    super.key,
  }) : super(
         background: ground == MinimalGround.media
             ? MinimalBackground.media
             : MinimalBackground.surface,
       );

  /// The background [child] stands on.
  @Deprecated('Use background. This was deprecated in minimal_ui 4.1.0.')
  MinimalGround get ground => MinimalGround.values[background.index];
}

class _MinimalBackgroundMark extends InheritedWidget {
  const _MinimalBackgroundMark({
    required this.background,
    required super.child,
  });

  final MinimalBackground background;

  @override
  bool updateShouldNotify(_MinimalBackgroundMark oldWidget) =>
      background != oldWidget.background;
}
