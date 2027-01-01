/// Mentions and commands in a text field, chosen from a list while typing.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'glyphs.dart';
import 'parts/searching.dart';
import 'select.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Mentions in the text field in [child]: people after `@`, or something to
/// insert after `/`.
///
/// Typing one of the signs of [triggers] opens a list at that line, and typing
/// on makes it shorter. The arrow keys with Enter or Tab, or a press, choose;
/// Escape closes the list. The chosen name is one piece of the text, which one
/// Backspace removes.
///
/// Give the field a [RawMentionsController], whose `mentions` are the pieces
/// with their places in the text.
///
/// ```dart
/// StudioMentions(triggers: const [RawMentionTrigger('@', label: 'People', options: [RawMentionOption('@Ada Lovelace')])], child: StudioTextField(labelText: 'Comment', controller: comment))
/// ```
class StudioMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const StudioMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The characters that open a list, such as @, and what each list offers.
  final List<RawMentionTrigger> triggers;

  /// The colour of a piece; null uses the accent colour.
  final Color Function(RawMention mention)? colorOf;

  /// The text field, or a widget with it inside.
  final Widget child;

  /// The style of its list, over [StudioComponentThemes.mentions] and
  /// [StudioComponentThemes.menuRow].
  ///
  /// Uses only `foregroundColor`, `corners`, `textStyle` and `depth` for the
  /// rows, and `padding` for the space round them.
  final StudioStyle? style;

  // The list's width at the reader's normal text size.
  static const double _width = 288;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.components.mentions, theme.components.menuRow];
    final panel = RawStyleOf([style, theme.components.mentions], const {});
    Color ink(RawMention mention) => colorOf?.call(mention) ?? c.litLegend;
    Color top(RawMention mention) => Color.lerp(c.key, ink(mention), 0.12)!;
    Color foot(RawMention mention) => Color.lerp(c.keyLow, ink(mention), 0.12)!;
    return RawMentions(
      triggers: triggers,
      pieceStyle: (mention) => TextStyle(
        color: RawPalette.readableTone(
          ink(mention),
          on: [top(mention), foot(mention)],
          ratio: 4.5,
        ),
      ),
      pieceDecoration: (mention) => BoxDecoration(
        borderRadius: BorderRadius.circular(theme.radiusCap + 1),
        gradient: RawLinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top(mention), foot(mention)],
        ),
      ),
      motion: RawMotion.spring(
        dampingRatio: theme.motion.overlay.dampingRatio,
        stiffness: theme.motion.overlay.stiffness,
      ),
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          MediaQuery.textScalerOf(context).scale(_width),
          MediaQuery.sizeOf(context).width - 2 * StudioSpacing.regular,
        ),
        child: FadeTransition(
          opacity: RawMentions.placeOf(context)!.animation,
          child: StudioListBezel(
            padding:
                panel.padding(Directionality.of(context)) ??
                const EdgeInsets.all(StudioMetrics.recessInset),
            child: list,
          ),
        ),
      ),
      headerBuilder: (context, label) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          _start,
          StudioSpacing.small,
          StudioSpacing.medium,
          StudioSpacing.tight,
        ),
        child: Text(
          label,
          style: theme.textTheme.caption.copyWith(
            color: c.onDisplayMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      loadingBuilder: studioSearching,
      errorBuilder: studioSearchFailed,
      optionBuilder: (context, option, states) =>
          _Line(option: option, states: states, layers: layers),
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
        DiagnosticsProperty<StudioStyle>('style', style, defaultValue: null),
      );
  }
}

// Where a line's words start: under a field's own.
const double _start =
    StudioSpacing.medium + StudioSpacing.hair - StudioMetrics.recessInset;

// A line of the list: what leads it, its name, what is said under it, and a
// chevron where it opens a list of its own. The chosen one lies in the slot a
// pressed row has, its words lit.
class _Line extends StatelessWidget {
  const _Line({
    required this.option,
    required this.states,
    required this.layers,
  });

  final RawMentionOption option;
  final Set<WidgetState> states;
  final List<StudioStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final so = RawStyleOf(layers, states);
    final pressed = states.contains(WidgetState.pressed);
    final lit =
        pressed ||
        states.contains(WidgetState.focused) ||
        states.contains(WidgetState.selected) ||
        states.contains(WidgetState.hovered);
    final ink = so.foregroundColor ?? (lit ? c.litLegend : c.onDisplay);
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: theme.controlHeight),
      child: AnimatedStudioSurface(
        motion: theme.motion.lamp,
        decoration: so.reliefOn(
          StudioDecoration(
            fill: Color.lerp(c.displayLow, c.shadow, pressed ? 0.16 : 0.1)!,
            fillLow: Color.lerp(c.display, c.shadow, pressed ? 0.12 : 0.06)!,
            depth: StudioDepth.sunk,
            radius: theme.radiusBank - StudioMetrics.recessInset,
            foreground: ink,
            presence: lit ? 1 : 0,
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            _start,
            StudioSpacing.tight,
            StudioSpacing.medium,
            StudioSpacing.tight,
          ),
          child: IconTheme.merge(
            data: IconThemeData(
              size: MediaQuery.textScalerOf(context)
                  .scale(StudioIconSizes.medium),
              color: lit ? ink : c.onDisplayMuted,
            ),
            child: Row(
              spacing: StudioSpacing.medium,
              children: [
                ?option.leading,
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        option.title,
                        style: theme.textTheme.body
                            .copyWith(color: ink)
                            .merge(so.textStyle),
                      ),
                      if (option.subtitle case final said?)
                        Text(
                          said,
                          style: theme.textTheme.caption.copyWith(
                            color: c.onDisplayMuted,
                          ),
                        ),
                    ],
                  ),
                ),
                if (option.isList) const StudioGlyph(RawGlyph.chevronEnd),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
