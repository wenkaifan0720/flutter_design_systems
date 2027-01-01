/// Mentions and commands in a text field.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/corners.dart';
import 'parts/glyph.dart';
import 'parts/menu_parts.dart';
import 'parts/searching.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Mentions and commands in the text field [child]: people after `@`, something
/// to insert after `/`.
///
/// Typing one of the [triggers] opens a list, which narrows as typing goes on.
/// The arrow keys and Enter, Tab or a press choose from it, Escape closes it.
/// What is chosen stays one piece: one Backspace removes it.
///
/// Give the field a [RawMentionsController]; its `mentions` are the pieces with
/// their places in the text.
///
/// ```dart
/// GlossMentions(triggers: const [RawMentionTrigger('@', label: 'People', options: [RawMentionOption('@Ada Lovelace')])], child: GlossTextArea(labelText: 'Comment', controller: comment))
/// ```
class GlossMentions extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Mentions for the field [child].
  const GlossMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The characters that open a list, such as @, and what each list offers.
  final List<RawMentionTrigger> triggers;

  /// A piece's colour, adjusted so that it can be read; the accent colour when
  /// null.
  final Color Function(RawMention mention)? colorOf;

  /// Holds the field.
  final Widget child;

  /// Its style, over [GlossThemeData.mentionsStyle] and
  /// [GlossThemeData.menuStyle].
  ///
  /// Doesn't use `iconColor`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `alignment`, `iconSize`, `mouseCursor` and `tapTargetSize`.
  final GlossStyle? style;

  // The list's width at the reader's normal text size.
  static const double _width = 288;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final light = c.brightness == Brightness.light;
    final layers = [style, theme.mentionsStyle, theme.menuStyle];
    final panel = RawStyleOf(layers, const {});
    final direction = Directionality.of(context);
    final corner = glossCorner(theme, RawCorner.medium);
    var paper = glossPanelDecoration(c, radius: corner);
    if (panel.backgroundColor case final fill?) paper = paper.glazed(fill);
    Color ink(RawMention mention) => colorOf?.call(mention) ?? c.jadeText;
    Color tint(RawMention mention) =>
        Color.lerp(c.well, ink(mention), light ? 0.14 : 0.24)!;
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      pieceStyle: (mention) => TextStyle(
        color: RawPalette.readableTone(
          ink(mention),
          on: [tint(mention)],
          ratio: 4.5,
        ),
      ),
      // A drop of gel under the words: lighter at its crown, its foot deeper.
      pieceDecoration: (mention) => BoxDecoration(
        borderRadius: BorderRadius.circular(
          glossCorner(theme, RawCorner.extraSmall, 6),
        ),
        gradient: RawLinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(tint(mention), c.pearlTop, light ? 0.5 : 0.12)!,
            tint(mention),
          ],
        ),
      ),
      motion: RawMotion.spring(
        dampingRatio: theme.motion.panelSpring.dampingRatio,
        stiffness: theme.motion.panelSpring.stiffness,
      ),
      surfaceBuilder: (context, list) {
        final place = RawMentions.placeOf(context)!;
        return SizedBox(
          width: math.min(
            MediaQuery.textScalerOf(context).scale(_width),
            MediaQuery.sizeOf(context).width - 2 * GlossSpacing.regular,
          ),
          child: glossArrival(
            place.animation,
            place.side,
            GlossSurface(
              decoration: paper.copyWith(
                edge: panel.sideColor,
                side: panel.side,
                shape: glossMould(panel, theme),
                depth: panel.depth,
                shadows: panel.shadows,
                corners: glossCornersOf(
                  theme,
                  panel,
                  RawCorner.medium,
                  direction,
                ),
              ),
              child: Padding(
                padding:
                    panel.padding(direction) ??
                    const EdgeInsets.all(glossPanelInset),
                child: GlossGroundScope(ground: GlossGround.glaze, child: list),
              ),
            ),
          ),
        );
      },
      headerBuilder: (context, label) => Padding(
        padding: const EdgeInsets.fromLTRB(
          GlossSpacing.medium,
          GlossSpacing.small,
          GlossSpacing.medium,
          GlossSpacing.tight,
        ),
        child: Text(
          label,
          style: glossLetterpress(
            theme.textTheme.caption.copyWith(
              color: c.textSecondary,
              fontWeight: FontWeight.w600,
            ),
            c,
          ),
        ),
      ),
      loadingBuilder: glossSearching,
      errorBuilder: (context, failure) {
        final words = RawWidgetsLocalizations.of(context);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The list's own node says it as it appears.
            ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  GlossSpacing.medium,
                  GlossSpacing.medium,
                  GlossSpacing.medium,
                  GlossSpacing.small,
                ),
                child: Text(
                  words.searchFailedMessage,
                  style: theme.textTheme.secondary,
                ),
              ),
            ),
            ExcludeFocus(
              child: RawButton(
                onPressed: failure.retry,
                semanticLabel: words.retryButtonLabel,
                builder: (context, states, _) => _Line(
                  title: words.retryButtonLabel,
                  states: {...states, if (failure.focused) WidgetState.focused},
                  layers: layers,
                ),
              ),
            ),
          ],
        );
      },
      optionBuilder: (context, option, states) => _Line(
        title: option.title,
        subtitle: option.subtitle,
        leading: option.leading,
        opens: option.isList,
        states: states,
        layers: layers,
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>('triggers', [
          for (final trigger in triggers) trigger.sign,
        ]),
      )
      ..add(
        ObjectFlagProperty<Color Function(RawMention mention)>.has(
          'colorOf',
          colorOf,
        ),
      )
      ..add(
        DiagnosticsProperty<GlossStyle>('style', style, defaultValue: null),
      );
  }
}

// A line of the list, on the plate a menu's row has: what leads it, its name,
// what is said under it, and a chevron where it opens a list of its own.
class _Line extends StatelessWidget {
  const _Line({
    required this.title,
    this.subtitle,
    this.leading,
    this.opens = false,
    required this.states,
    required this.layers,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final bool opens;
  final Set<WidgetState> states;
  final List<GlossStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final so = RawStyleOf(layers, states);
    final ink = so.foregroundColor ?? c.text;
    final plate = glossRowPlate(
      c,
      highlighted:
          states.contains(WidgetState.focused) ||
          states.contains(WidgetState.selected) ||
          states.contains(WidgetState.hovered),
      pressed: states.contains(WidgetState.pressed),
      radius: glossCorner(theme, RawCorner.medium) - glossPanelInset,
    );
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: theme.controlHeight - 4),
      child: AnimatedGlossSurface(
        decoration: plate.copyWith(
          foreground: ink,
          corners: glossCornersInset(
            glossCornersOf(
              theme,
              so,
              RawCorner.medium,
              Directionality.of(context),
            ),
            glossPanelInset,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: GlossSpacing.medium,
            vertical: GlossSpacing.tight,
          ),
          child: IconTheme.merge(
            data: IconThemeData(
              size: MediaQuery.textScalerOf(context).scale(18),
              color: c.textSecondary,
            ),
            child: Row(
              spacing: GlossSpacing.medium,
              children: [
                ?leading,
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.body
                            .copyWith(color: ink)
                            .merge(so.textStyle),
                      ),
                      if (subtitle case final said?)
                        Text(
                          said,
                          style: theme.textTheme.caption.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                if (opens)
                  const GlossRoleIcon(
                    LucideIcons.chevronRight,
                    role: RawGlyph.chevronEnd,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
