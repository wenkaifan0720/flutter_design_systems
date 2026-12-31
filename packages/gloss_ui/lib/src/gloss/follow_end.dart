import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'parts/settle.dart';
import 'theme.dart';

/// Keeps a list at its end while rows are added (a chat, a log), until the
/// reader scrolls away; a button then leads back, with the number of new rows.
///
/// In a chat, set [keepInView] to the last question so that a long answer can
/// be read from its start.
///
/// ```dart
/// GlossFollowEnd(
///   controller: scroll,
///   newCount: unread,
///   child: ListView(controller: scroll, children: messages),
/// )
/// ```
class GlossFollowEnd extends StatelessWidget {
  /// Follows the end of [child], which scrolls with [controller].
  const GlossFollowEnd({
    super.key,
    required this.controller,
    required this.child,
    this.keepInView,
    this.alignment = Alignment.bottomCenter,
    this.newCount = 0,
    this.onFollowingChanged,
    this.semanticLabel,
    this.newLabel,
    this.style,
  });

  /// The controller of [child].
  final ScrollController controller;

  /// A vertical scroll view on [controller], its newest row last.
  final Widget child;

  /// The key of a row that stays in view, such as the last question in a chat;
  /// null always follows the end.
  final GlobalKey? keepInView;

  /// Where the button stands over the list.
  final AlignmentGeometry alignment;

  /// How many rows were added since the reader scrolled away; 0 shows no
  /// number.
  final int newCount;

  /// Called when the list stops following its end, and when it starts again.
  final ValueChanged<bool>? onFollowingChanged;

  /// The name of the button for a screen reader; "Go to the newest" in the
  /// app's language when null.
  final String? semanticLabel;

  /// Writes the text of the button for a number of new rows, such as "3 new";
  /// null writes that in the app's language.
  final String Function(int count)? newLabel;

  /// Its style, over [GlossThemeData.followEndStyle].
  ///
  /// Uses only `motion` and `padding`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final way = semanticLabel ?? words.followEndLabel;
    final inset =
        (style?.padding ?? theme.followEndStyle?.padding)?.resolve(const {}) ??
        const EdgeInsets.all(GlossSpacing.medium);
    return RawFollowEnd(
      controller: controller,
      keepInView: keepInView,
      alignment: alignment,
      onFollowingChanged: onFollowingChanged,
      motion:
          style?.motion ?? theme.followEndStyle?.motion ?? theme.motion.panel,
      builder: (context, details, child) => Stack(
        fit: StackFit.passthrough,
        children: [
          child,
          Positioned.fill(
            child: Padding(
              padding: inset,
              child: Align(
                alignment: details.alignment,
                child: RawSwap<bool>(
                  value: details.isFollowing,
                  motion: theme.motion.snap,
                  sizeMotion: RawMotion.none,
                  alignment: details.alignment,
                  clipBehavior: Clip.none,
                  transitionBuilder: (context, swap, child) => GlossRising(
                    presence: swap.presence,
                    covered: swap.isAhead ? null : () => swap.covered,
                    child: child,
                  ),
                  builder: (context, following) => following
                      ? const SizedBox.shrink()
                      : newCount == 0
                      ? GlossIconButton(
                          icon: const Icon(LucideIcons.chevronDown),
                          tooltip: way,
                          onPressed: details.toEnd,
                        )
                      : Semantics(
                          hint: way,
                          child: GlossButton(
                            icon: const Icon(LucideIcons.chevronDown),
                            onPressed: details.toEnd,
                            child: Text(
                              (newLabel ?? words.newCountLabel)(newCount),
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ScrollController>('controller', controller))
      ..add(
        DiagnosticsProperty<GlobalKey>(
          'keepInView',
          keepInView,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: Alignment.bottomCenter,
        ),
      )
      ..add(IntProperty('newCount', newCount, defaultValue: 0))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>?>.has(
          'onFollowingChanged',
          onFollowingChanged,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(int count)?>.has(
          'newLabel',
          newLabel,
        ),
      )
      ..add(
        DiagnosticsProperty<GlossStyle>('style', style, defaultValue: null),
      );
  }
}
