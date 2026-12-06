/// A notice that stands in the page: an inline alert.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../component_themes.dart';
import '../glyphs.dart';
import '../helpers/kit_paint.dart';
import '../helpers/styled.dart';
import '../helpers/text_entry.dart';
import '../localizations.dart';
import '../shapes.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'button.dart';
import 'icon_button.dart';
import 'tag.dart';

/// A notice that stands in the page until it is dealt with — a trial that
/// ends Friday, a sync that failed, a setting that needs a look: a framed
/// block on the `shapes.medium` step, the [tone]'s glyph at its start, a
/// [title] in the ink, a quiet [message], at most two [actions] under them
/// (Minimal's buttons, small), and a close button at its end when
/// [onDismissed] is given.
///
/// It stays calm: the surface with a hairline and the tone in the glyph
/// alone, never a tinted slab or a coloured stripe — a page with a warning
/// is still the page. A screen reader hears it when it appears.
/// For a passing confirmation use `showMinimalSnackBar`; for a choice the
/// person must make now, a dialog.
///
/// [style] dresses one banner, `components.banner` every one: fill, edge
/// or side, shape, padding and textStyle.
///
/// ```dart
/// MinimalBanner(tone: MinimalTone.warning, title: Text('Your trial ends Friday'), message: Text('Add a card to keep your projects.'), actions: [MinimalButton(size: MinimalButtonSize.small, onPressed: billing, child: Text('Add card'))])
/// ```
class MinimalBanner extends StatelessWidget {
  /// A banner saying [title].
  const MinimalBanner({
    super.key,
    required this.title,
    this.message,
    this.tone = MinimalTone.neutral,
    this.icon,
    this.actions = const [],
    this.onDismissed,
    this.style,
  });

  /// What it says.
  final Widget title;

  /// A line under the title.
  final Widget? message;

  /// What kind of notice: neutral information, accent news, success,
  /// warn or danger.
  final MinimalTone tone;

  /// The glyph at its start; null takes the tone's own.
  final Widget? icon;

  /// At most two small buttons under the words.
  final List<Widget> actions;

  /// Shows a close button that calls this.
  final VoidCallback? onDismissed;

  /// This banner's style, over `components.banner`.
  /// It reads `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize`, `depth` and `shadows`.
  final MinimalStyle? style;

  // The tone's mark: the theme's status glyph, the accent's own sparkle.
  static Widget _glyph(MinimalTone tone) => switch (tone) {
    MinimalTone.neutral => const MinimalGlyph(RawGlyph.info),
    MinimalTone.primary => const Icon(LucideIcons.sparkles),
    MinimalTone.success => const MinimalGlyph(RawGlyph.success),
    MinimalTone.warning => const MinimalGlyph(RawGlyph.warning),
    MinimalTone.destructive => const MinimalGlyph(RawGlyph.error),
  };

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.banner], const {});
    final colours = t.tone(tone);
    final shape = so.outline(t, RawCorner.medium);
    final rim = so.rim(t.border, t.hairline);
    final message = this.message;
    final dismiss = onDismissed;
    final titleStyle = so.text(t.body.medium, t.foreground);
    final padding =
        so.paddingIn(context) ??
        EdgeInsetsDirectional.fromSTEB(
          MinimalSpacing.s12,
          MinimalSpacing.s12,
          dismiss == null ? MinimalSpacing.s8 : MinimalSpacing.s12,
          MinimalSpacing.s12,
        );
    final body = Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The glyph keeps its size and centres on the title's first
          // line, however large the text grows.
          SizedBox(
            height: minimalLineHeight(context, titleStyle),
            child: Center(
              widthFactor: 1,
              child: minimalGlyph(
                icon ?? _glyph(tone),
                size: so.iconSize ?? MinimalIconSize.i16,
                color: tone == MinimalTone.neutral
                    ? t.mutedForeground
                    : colours.foreground,
              ),
            ),
          ),
          const SizedBox.square(dimension: MinimalSpacing.s8 + 2),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                minimalWords(title, style: titleStyle),
                if (message != null) ...[
                  const SizedBox.square(dimension: MinimalSpacing.s2),
                  minimalWords(
                    message,
                    style: t.bodySmall.c(t.mutedForeground),
                  ),
                ],
                if (actions.isNotEmpty) ...[
                  const SizedBox.square(dimension: MinimalSpacing.s12),
                  Wrap(
                    spacing: MinimalSpacing.s8,
                    runSpacing: MinimalSpacing.s8,
                    children: actions,
                  ),
                ],
              ],
            ),
          ),
          if (dismiss != null) ...[
            const SizedBox.square(dimension: MinimalSpacing.s4),
            MinimalIconButton(
              const MinimalGlyph(RawGlyph.close),
              size: MinimalButtonSize.small,
              variant: MinimalIconButtonVariant.ghost,
              style: MinimalStyle(
                shape: WidgetStatePropertyAll(
                  MinimalShapes.inset(
                    shape,
                    padding.resolve(Directionality.of(context)).top,
                  ),
                ),
              ),
              semanticLabel: MinimalLocalizations.of(context).dismissAlert,
              onPressed: dismiss,
            ),
          ],
        ],
      ),
    );
    return Semantics(
      container: true,
      liveRegion: true,
      // A style's `minimumSize`, `fixedSize` and `maximumSize` hold the
      // banner's box.
      child: so.sized(
        DecoratedBox(
          decoration: minimalFrame(
            shape,
            fill: so.backgroundColor ?? t.card,
            side: rim,
            shadows: so.lift(t, null),
          ),
          child: MinimalGroundFill(
            fill: so.backgroundColor ?? t.card,
            child: body,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('message', message, defaultValue: null))
      ..add(
        EnumProperty<MinimalTone>(
          'tone',
          tone,
          defaultValue: MinimalTone.neutral,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onDismissed', onDismissed))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
