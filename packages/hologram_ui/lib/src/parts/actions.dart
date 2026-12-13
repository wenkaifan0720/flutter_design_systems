import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A link: words in the light's colour that underline on hover, with no
/// plane of their own. Keyboard focus lights an emitter bar under them.
///
/// ```dart
/// HologramLink(const Text('Open the timesheet'), onPressed: openTimesheet)
/// ```
///
/// {@category Actions}
class HologramLink extends StatelessWidget {
  /// A link of [child].
  const HologramLink(
    this.child, {
    super.key,
    required this.onPressed,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The words.
  final Widget child;

  /// Called on a tap or Enter; null disables the link.
  final VoidCallback? onPressed;

  /// What a screen reader says in place of the words.
  final String? semanticLabel;

  /// The focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus first.
  final bool autofocus;

  /// Its style over [HologramThemeData.linkStyle]: `foregroundColor` (the
  /// words, per state), `textStyle`, `mouseCursor`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final layers = [style, theme.linkStyle];
    return RawButton(
      mouseCursor: hologramCursor(layers),
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      role: RawButtonRole.link,
      builder: (context, states, _) {
        final c = theme.colors;
        final look = RawStyleOf(layers, states);
        final off = states.contains(WidgetState.disabled);
        final hot =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed);
        final ink = off ? c.inkFaint : (look.foregroundColor ?? c.light);
        return HologramSurface(
          kind: HologramSurfaceKind.quiet,
          // The keyboard's focus only: a link has no plane to light.
          states: {
            if (states.contains(WidgetState.focused)) WidgetState.focused,
          },
          radius: 4,
          child: DefaultTextStyle.merge(
            style: theme.textTheme.body
                .copyWith(
                  color: ink,
                  decoration: hot ? TextDecoration.underline : null,
                  decorationColor: ink,
                  decorationThickness: 1.5,
                )
                .merge(look.textStyle),
            child: child,
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
    );
  }
}
