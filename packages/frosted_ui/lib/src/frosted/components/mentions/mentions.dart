import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../glyphs.dart';
import '../../parts/face.dart';
import '../../parts/menu_wake.dart';
import '../../parts/panel.dart';
import '../../parts/searching.dart';
import '../../parts/styled.dart';
import '../../theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Adds mentions and commands to the text field in [child]: people after @, or something to insert after /.
///
/// A sign of one of the [triggers] opens a list, and what is typed after it filters the list. The arrow keys move
/// through it, Enter, Tab or a press selects, and Escape closes it.
///
/// What was selected is one coloured piece of the text, which Backspace removes as a whole. Give the field a
/// [RawMentionsController], whose `mentions` are these pieces.
///
/// ```dart
/// FrostedMentions(triggers: [RawMentionTrigger('@', label: 'People', options: people)], child: FrostedTextArea(labelText: 'Comment', controller: comment))
/// ```
class FrostedMentions extends StatelessWidget {
  /// Mentions for the text field in [child].
  const FrostedMentions({
    super.key,
    required this.triggers,
    this.hueOf,
    this.style,
    required this.child,
  });

  /// The characters that open a list, such as @, and what each list offers.
  final List<RawMentionTrigger> triggers;

  /// The colour of a mention; null uses a blue.
  final FrostedHue Function(RawMention mention)? hueOf;

  /// The text field, or what contains it.
  final Widget child;

  /// The style of the list, over [FrostedComponentThemes.mentions], for its surface, its text and its icons.
  ///
  /// Also uses `overlayColor`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    FrostedLastInput.watch();
    final t = context.frostedTheme;
    FrostedHue hue(RawMention mention) =>
        hueOf?.call(mention) ?? t.hues.periwinkle;
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: true,
      pieceStyle: (mention) =>
          TextStyle(color: hue(mention).foreground).semibold,
      pieceDecoration: (mention) => BoxDecoration(
        color: hue(mention).tint,
        borderRadius: BorderRadius.circular(
          t.corner(RawCorner.small, FrostedCorners.r6),
        ),
        border: Border.all(
          color: hue(mention).edge,
          width: FrostedChromeMetrics.outline,
        ),
      ),
      // As a popover's.
      motion: const RawMotion.spring(dampingRatio: 1, stiffness: 1400),
      surfaceBuilder: (context, list) => FrostedStyled.surface(
        layers: [style, t.components.mentions],
        child: Builder(
          builder: (context) => FrostedPanel(
            presence: RawMentions.placeOf(context)!.animation,
            width: math.min(
              MediaQuery.textScalerOf(context).scale(_width),
              MediaQuery.sizeOf(context).width - 2 * FrostedSpacing.s16,
            ),
            child: list,
          ),
        ),
      ),
      headerBuilder: (context, label) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 7, 12, 4),
        child: Text(label, style: t.textTheme.labelSmall),
      ),
      loadingBuilder: frostedSearching,
      errorBuilder: frostedSearchFailed,
      optionBuilder: (context, option, states) => _Line(option, states),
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
      ..add(ObjectFlagProperty.has('hueOf', hueOf))
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

const double _width = 290;

// A line of the list: what leads it, its name and what is said under it, and a
// chevron where it opens a list of its own.
class _Line extends StatelessWidget {
  const _Line(this.option, this.states);

  final RawMentionOption option;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final held = states.contains(WidgetState.focused);
    final pressed = states.contains(WidgetState.pressed);
    final corner = BorderRadius.circular(
      t.corner(RawCorner.large, FrostedChromeMetrics.menuItemRadius),
    );
    final nested = FrostedNested.of(context);
    return FrostedCleared(
      level: held ? 1 : 0,
      lit: held && FrostedLastInput.keyed ? 1 : 0,
      outline: nested ?? RoundedRectangleBorder(borderRadius: corner),
      inside: true,
      child: FrostedGlass(
        material: FrostedMaterial.paint,
        radius: corner,
        shape: nested,
        color: pressed ? t.glass.tint : null,
        padding: const EdgeInsets.symmetric(
          horizontal: FrostedChromeMetrics.menuItemInset,
          vertical: 5,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight:
                math.max(
                  t.controlHeights.atDensity(t.density).medium,
                  FrostedBreakpoints.touchTargetOf(context),
                ) -
                10,
          ),
          child: Row(
            spacing: FrostedChromeMetrics.menuItemGap,
            children: [
              ?option.leading,
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.textTheme.link.c(t.colorScheme.textPrimary),
                    ),
                    if (option.subtitle case final subtitle?)
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              if (option.isList)
                FrostedGlyph(
                  RawGlyph.chevronEnd,
                  size: FrostedChromeMetrics.menuItemGlyph,
                  color: t.colorScheme.textTertiary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
