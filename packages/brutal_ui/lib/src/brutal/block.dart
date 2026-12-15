/// Brutal's blocks: [BrutalBlock], a square panel in the rule (the card),
/// flat at rest and raised on its hard shadow when it can be pressed or
/// leads its screen; and [BrutalTag], a small square label.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'surface.dart';
import 'theme.dart';
import 'shared/slot.dart';
import 'shared/pointer_rule.dart';

/// A square panel in the look's rule: the card.
///
/// It is flat (no shadow) unless it can be pressed ([onTap]) or [lead] is
/// set: one block per screen may lead, the screen's one colour block,
/// raised on the hard shadow. A pressed block slides into its shadow like a
/// button.
///
/// [color] fills it with one of the flat colours
/// ([BrutalColors.signal], [BrutalColors.lead], [BrutalColors.blue],
/// [BrutalColors.pink], [BrutalColors.violet]); the text on it are the
/// ones [BrutalColors.onColor] gives (black on the blocks whatever the mode,
/// black or white by contrast on a colour of the app's own). Use one per
/// screen and make it large.
///
/// Reads [style]'s `fill` (under [color]), `foreground`, `edge` and
/// `padding` (under [padding]), then [BrutalThemeData.blockStyle]'s.
///
/// The block marks itself a keyline region, so what it holds starts on one
/// line.
///
/// ```dart
/// BrutalBlock(lead: true, color: context.brutalTheme.colors.lead, onTap: () {}, child: const Text('Tonight: Low Tide, Hall 4'))
/// ```
class BrutalBlock extends StatelessWidget {
  /// A block holding [child].
  const BrutalBlock({
    super.key,
    required this.child,
    this.onTap,
    this.lead = false,
    this.color,
    this.padding,
    this.semanticLabel,
    this.style,
  });

  /// What it holds.
  final Widget child;

  /// Called when the block is pressed; null: it is not a button.
  final VoidCallback? onTap;

  /// Whether it is the screen's lead block, raised on the hard shadow.
  final bool lead;

  /// A flat colour to fill it; the surface when null.
  final Color? color;

  /// The space inside the rule; 16 all round when neither this nor a style
  /// says.
  final EdgeInsetsGeometry? padding;

  /// What a screen reader calls it when it is a button.
  final String? semanticLabel;

  /// Its style, over [BrutalThemeData.blockStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `mouseCursor`, `depth`, `shadows`,
  /// `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final raised = lead || onTap != null;
    BrutalSurfaceDecoration face(RawStyleOf layered, Set<WidgetState> states) {
      final fill = color ?? layered.backgroundColor ?? c.surface;
      return layered.form(
        BrutalSurfaceDecoration(
          fill: fill,
          border: layered.side?.color ?? layered.sideColor ?? theme.ruleColor,
          foreground:
              layered.foregroundColor ??
              (fill == c.surface ? c.foreground : c.onColor(fill)),
          shadow: raised
              ? theme.shadowColor
              : theme.shadowColor.withValues(alpha: 0),
          travel: brutalTravel(states),
          focus: states.contains(WidgetState.focused)
              ? theme.focusColorOn(c.foreground)
              : c.foreground.withValues(alpha: 0),
        ),
      );
    }

    Widget inside(RawStyleOf layered) => Padding(
      padding:
          padding ??
          layered.padding(Directionality.of(context)) ??
          const EdgeInsets.all(BrutalSpacing.regular),
      child: child,
    );
    final layers = [style, theme.blockStyle];
    if (onTap == null) {
      final layered = RawStyleOf(layers, const {});
      return BrutalSurface(
        decoration: face(layered, const {}),
        child: inside(layered),
      );
    }
    return RawButton(
      mouseCursor: brutalCursor(layers),
      onPressed: onTap,
      semanticLabel: semanticLabel,
      // Named, it is read by its name alone, not its name and then its words.
      excludeSemantics: semanticLabel != null,
      builder: (context, states, _) {
        final layered = RawStyleOf(layers, states);
        return AnimatedBrutalSurface(
          decoration: face(layered, states),
          child: inside(layered),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('lead', value: lead, ifTrue: 'lead'))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(
        FlagProperty('pressable', value: onTap != null, ifTrue: 'pressable'),
      );
  }
}

/// How a [BrutalTag] reads.
enum BrutalTagTone {
  /// Text colour on the surface, in the rule.
  plain,

  /// Paper on text colour.
  strong,

  /// Black on the signal colour.
  signal,

  /// White on the danger colour (black in dark mode).
  danger,
}

/// A small square label: a status, a count, a kind. Caption type, in the
/// rule, never pressed.
///
/// Reads [style]'s `fill`, `foreground`, `edge`, `padding` and `textStyle`,
/// then [BrutalThemeData.tagStyle]'s.
///
/// ```dart
/// const BrutalTag(Text('Sold out'), tone: BrutalTagTone.strong)
/// ```
class BrutalTag extends StatelessWidget {
  /// A tag reading [label].
  const BrutalTag(
    this.label, {
    super.key,
    this.tone = BrutalTagTone.plain,
    this.style,
  });

  /// The text; shown in capitals.
  final Widget label;

  /// How it reads.
  final BrutalTagTone tone;

  /// Its style, over [BrutalThemeData.tagStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `textStyle`, `depth`, `shadows`,
  /// `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final (fill, words) = switch (tone) {
      BrutalTagTone.plain => (c.surface, c.foreground),
      BrutalTagTone.strong => (c.foreground, c.paper),
      BrutalTagTone.signal => (c.signal, c.onSignal),
      BrutalTagTone.danger => (c.danger, c.onDanger),
    };
    final layered = RawStyleOf([style, theme.tagStyle], const {});
    final face = layered.on(
      BrutalSurfaceDecoration(
        fill: fill,
        border: theme.ruleColor,
        foreground: words,
      ),
    );
    return BrutalSurface(
      decoration: face,
      child: Padding(
        padding:
            layered.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(
              horizontal: BrutalSpacing.small,
              vertical: BrutalSpacing.tight,
            ),
        child: brutalSlot(
          label,
          layered.text(
            theme.textTheme.caption.copyWith(color: face.foreground),
          ),
          (w, s) => RawCapCenter(
            capHeightFactor: BrutalTheme.of(context).capHeightFactor,
            child: Text(
              theme.letters(w, locale: Localizations.maybeLocaleOf(context)),
              semanticsLabel: w,
              maxLines: 1,
              style: s,
            ),
          ),
          maxLines: 1,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(EnumProperty<BrutalTagTone>('tone', tone));
  }
}
