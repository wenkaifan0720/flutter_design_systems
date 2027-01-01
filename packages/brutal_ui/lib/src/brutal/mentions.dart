/// Mentions and commands in a text field: people after `@`, and something to
/// insert after `/`.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/glyph_slot.dart';
import 'shared/group_clip.dart';
import 'shared/keyed_row.dart';
import 'shared/search_lines.dart';
import 'shared/state_rule.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Mentions and commands in a text field: people after `@`, and something to
/// insert after `/`.
///
/// Typing one of the signs in [triggers] opens a list. The arrow keys and then
/// Enter, Tab or a tap choose, and Escape closes it. What was chosen has a
/// colour of its own in the text, and one Backspace deletes it.
///
/// Give the text field a [RawMentionsController]; its `mentions` are what was
/// chosen, with their places.
///
/// ```dart
/// BrutalMentions(triggers: const [RawMentionTrigger('@', label: 'People', options: [RawMentionOption('@Ada Lovelace')])], child: const BrutalTextField(labelText: 'Comment'))
/// ```
class BrutalMentions extends StatelessWidget {
  /// Mentions for the text field in [child].
  const BrutalMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The characters that open a list, such as @, and what each list offers.
  final List<RawMentionTrigger> triggers;

  /// The colour of a mention, as for a person or a project; null uses
  /// [BrutalColors.lead]. Its text is black or white, whichever is easier to
  /// read.
  final Color Function(RawMention mention)? colorOf;

  /// What holds the text field.
  final Widget child;

  /// The style of the list, over [BrutalThemeData.mentionsStyle] and
  /// [BrutalThemeData.menuStyle].
  ///
  /// Doesn't use `iconColor`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.mentionsStyle, theme.menuStyle];
    final panel = RawStyleOf(layers, const {});
    final rule = panel.ruleColor(c) ?? theme.ruleColor;
    Color block(RawMention mention) => colorOf?.call(mention) ?? c.lead;
    return RawMentions(
      triggers: triggers,
      pieceStyle: (mention) => TextStyle(color: c.onColor(block(mention))),
      pieceDecoration: (mention) => BoxDecoration(color: block(mention)),
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      motion: RawMotion.spring(
        dampingRatio: theme.motion.overlaySpring.dampingRatio,
        stiffness: theme.motion.overlaySpring.stiffness,
      ),
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          MediaQuery.textScalerOf(context).scale(_width),
          MediaQuery.sizeOf(context).width - 2 * BrutalSpacing.regular,
        ),
        // It fades, as a select's list.
        child: FadeTransition(
          opacity: RawMentions.placeOf(context)!.animation,
          child: Padding(
            // The shadow's room, so that a list at the page's edge shows it.
            padding: EdgeInsets.only(bottom: theme.shadowReach),
            child: BrutalSurface(
              decoration: panel.form(
                BrutalSurfaceDecoration(
                  fill: panel.backgroundColor ?? c.surface,
                  border: rule,
                  foreground: c.foreground,
                  shadow: theme.shadowColor,
                  borderWidth: 0,
                ),
              ),
              child: brutalShapedClip(
                theme,
                shape: panel.outlineIn(theme),
                DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: brutalFrame(
                    theme,
                    rule,
                    theme.borderWidth,
                    shape: panel.outlineIn(theme),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(theme.borderWidth),
                    child: BrutalRowsIn(
                      shape: panel.outlineIn(theme) ?? theme.shape,
                      rule: theme.borderWidth,
                      within: true,
                      child: list,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      // The list's name, turned over as a table's head is.
      headerBuilder: (context, label) => ColoredBox(
        color: c.foreground,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: BrutalSpacing.medium,
            vertical: BrutalSpacing.small,
          ),
          child: Text(
            theme.letters(label, locale: Localizations.maybeLocaleOf(context)),
            semanticsLabel: label,
            style: theme.textTheme.caption.copyWith(color: c.paper),
          ),
        ),
      ),
      loadingBuilder: brutalSearching,
      errorBuilder: brutalSearchFailed,
      optionBuilder: (context, option, states) =>
          _Line(option: option, states: states, layers: layers),
      child: child,
    );
  }

  // How wide the list stands, at the reader's normal text size.
  static const double _width = 300;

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
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

// A line of the list: what leads it, its name, what is said under it, and a
// chevron where it opens a list of its own. The one the keyboard is on has a rule
// round it, as a menu's row; pressed, it turns over.
class _Line extends StatelessWidget {
  const _Line({
    required this.option,
    required this.states,
    required this.layers,
  });

  final RawMentionOption option;
  final Set<WidgetState> states;
  final List<BrutalStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final so = RawStyleOf(layers, states);
    final pressed = states.contains(WidgetState.pressed);
    final here =
        states.contains(WidgetState.focused) ||
        states.contains(WidgetState.selected) ||
        states.contains(WidgetState.hovered);
    final ink = pressed ? c.paper : so.foregroundColor ?? c.foreground;
    return BrutalKeyedRow(
      color: here ? ink : null,
      child: ColoredBox(
        color: pressed ? c.foreground : c.foreground.withValues(alpha: 0),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: theme.controlHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: BrutalSpacing.medium,
              vertical: BrutalSpacing.small,
            ),
            child: IconTheme.merge(
              data: IconThemeData(
                size: MediaQuery.textScalerOf(context).scale(20),
                color: ink,
              ),
              child: Row(
                spacing: BrutalSpacing.medium,
                children: [
                  ?option.leading,
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          option.title,
                          style: so
                              .text(theme.textTheme.body)
                              .copyWith(color: ink),
                        ),
                        if (option.subtitle case final said?)
                          Text(
                            said,
                            style: theme.textTheme.secondary.copyWith(
                              color: pressed ? ink : c.textMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (option.isList) brutalGlyph(context, RawGlyph.chevronEnd),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
