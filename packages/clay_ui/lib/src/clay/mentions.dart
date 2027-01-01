/// Mentions in a text field: people after `@`, or something to insert after `/`.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'fonts.dart';
import 'shared/corners.dart';
import 'shared/glyph_slot.dart';
import 'shared/menu.dart';
import 'shared/searching.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Mentions in the text field in [child]: people after `@`, or something to insert after `/`. Typing one of the signs
/// of [triggers] opens a list, which gets shorter as the user types on. The arrow keys move through it, Enter, Tab or a
/// press chooses, and Escape closes it.
///
/// Give the field a [RawMentionsController]; its `mentions` say which are in the text, and where.
///
/// ```dart
/// ClayMentions(triggers: const [RawMentionTrigger('@', label: 'People', options: [RawMentionOption('@Ada Lovelace')])], child: ClayTextArea(labelText: 'Comment', controller: comment))
/// ```
class ClayMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const ClayMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The characters that open a list, such as @, and what each list offers.
  final List<RawMentionTrigger> triggers;

  /// The colour of a mention; null uses the accent colour.
  final Color Function(RawMention mention)? colorOf;

  /// The widget that contains the text field.
  final Widget child;

  /// The style; it overrides [ClayThemeData.mentionsStyle]. It is for the list that opens.
  ///
  /// Doesn't use `foregroundColor`, `minimumSize`, `maximumSize` and `fixedSize`.
  final ClayStyle? style;

  // The panel's width at the reader's normal text size.
  static const double _width = 296;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.mentionsStyle], const {});
    // A piece is a dab of clay with some of its colour in it, lying in the field.
    Color colour(RawMention mention) => colorOf?.call(mention) ?? c.accentText;
    Color dab(RawMention mention) => Color.lerp(
      c.clay,
      colour(mention),
      c.brightness == Brightness.dark ? 0.24 : 0.12,
    )!;
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: false,
      pieceStyle: (mention) => TextStyle(
        color: RawPalette.readableTone(
          colour(mention),
          on: [dab(mention)],
          ratio: 4.5,
        ),
        fontWeight: FontWeight.w600,
        fontVariations: clayWeight(FontWeight.w600),
      ),
      pieceDecoration: (mention) => RawBoxDecoration(
        color: dab(mention),
        borderRadius: BorderRadius.circular(clayCornerBetween(theme, 8)),
        boxShadow: [
          BoxShadow(
            color: c.shadeOf(c.well).withValues(alpha: 0.45),
            blurRadius: 3,
            offset: const Offset(0, 1.5),
          ),
        ],
      ),
      motion: RawMotion.spring(
        dampingRatio: theme.motion.panelSpring.dampingRatio,
        stiffness: theme.motion.panelSpring.stiffness,
      ),
      closeMotion: clayListCloses(context),
      surfaceBuilder: (context, list) {
        final place = RawMentions.placeOf(context)!;
        final own = clayMenuDecoration(theme);
        final fill = layered.backgroundColor;
        return SizedBox(
          width: math.min(
            MediaQuery.textScalerOf(context).scale(_width),
            MediaQuery.sizeOf(context).width - 2 * ClaySpacing.regular,
          ),
          child: clayGrownList(
            place.animation,
            place.side,
            ClaySurface(
              decoration: clayStyledDecoration(
                fill == null ? own : own.tinted(c, fill),
                theme,
                layered,
                RawCorner.large,
              ),
              child: Padding(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    const EdgeInsets.all(clayMenuInset),
                child: list,
              ),
            ),
          ),
        );
      },
      headerBuilder: (context, label) => Padding(
        padding: const EdgeInsets.fromLTRB(
          ClaySpacing.medium,
          ClaySpacing.small,
          ClaySpacing.medium,
          ClaySpacing.tight,
        ),
        child: Text(label, style: theme.textTheme.caption),
      ),
      loadingBuilder: claySearching,
      errorBuilder: claySearchFailed,
      optionBuilder: (context, option, states) =>
          // What Enter takes always shows, whatever opened the list.
          _Line(option, states, layered),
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
      ..add(DiagnosticsProperty<ClayStyle>('style', style, defaultValue: null));
  }
}

// A line of the panel: what leads it, its name and what is said under it, and a
// chevron where it opens a list of its own.
class _Line extends StatelessWidget {
  const _Line(this.option, this.states, this.layered);

  final RawMentionOption option;
  final Set<WidgetState> states;
  final RawStyleOf layered;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final body = theme.textTheme.body;
    final quiet = theme.textTheme.secondary;
    double line(TextStyle style) =>
        scaler.scale(style.fontSize ?? 15) * (style.height ?? 1.4);
    final subtitle = option.subtitle;
    return ClayMenuRow(
      states: states,
      style: layered,
      height: math.max(
        math.max(
          theme.density.height(ClayMetrics.controlHeight - 4, least: 16),
          RawTapTargets.of(context).sizeOn().height,
        ),
        line(body) +
            (subtitle == null ? 0 : line(quiet)) +
            2 * ClaySpacing.small,
      ),
      leading: option.leading,
      trailing: option.isList ? clayGlyph(context, RawGlyph.chevronEnd) : null,
      label: subtitle == null
          ? Text(option.title)
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(option.title),
                Text(subtitle, style: quiet),
              ],
            ),
    );
  }
}
