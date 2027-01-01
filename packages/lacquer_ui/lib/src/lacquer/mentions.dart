/// Mentions after "@" and commands after "/" in a text field.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'corners.dart';
import 'plate.dart';
import 'searching.dart';
import 'text_field.dart'
    show LacquerMenuPanel, LacquerMenuReveal, LacquerMenuRow;
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Shows a list in a text field when the user types a sign such as "@" or "/",
/// to insert a name or something else.
///
/// Give the text field in [child] a [RawMentionsController]; its `mentions` has
/// what was inserted. One Backspace deletes an inserted name.
///
/// ```dart
/// LacquerMentions(triggers: const [RawMentionTrigger('@', label: 'People', options: [RawMentionOption('@Ada Lovelace')])], child: LacquerTextField(labelText: 'Comment', controller: comment))
/// ```
class LacquerMentions extends StatelessWidget {
  /// Lists for the text field in [child].
  const LacquerMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The characters that open a list, such as @, and what each list offers.
  final List<RawMentionTrigger> triggers;

  /// The colour of a mention in the text; null takes the accent colour.
  final Color Function(RawMention mention)? colorOf;

  /// Its style, over [LacquerThemeData.mentionsStyle], then
  /// [LacquerThemeData.menuStyle].
  ///
  /// Also uses `iconColor`, `depth` and `shadows`.
  final LacquerStyle? style;

  /// The widget with the text field.
  final Widget child;

  // The panel's width at the reader's normal text size.
  static const double _width = 296;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final over = lacquerStyleOver(style, theme.mentionsStyle);
    // A row's own share of the style: its outline and its size are the panel's.
    final row = over == null
        ? null
        : LacquerStyle(
            foregroundColor: over.foregroundColor,
            iconColor: over.iconColor,
            textStyle: over.textStyle,
            iconSize: over.iconSize,
          );
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: false,
      pieceStyle: (mention) => TextStyle(
        color: colorOf?.call(mention) ?? c.accent,
        fontWeight: FontWeight.w500,
      ),
      pieceDecoration: (mention) {
        final color = colorOf?.call(mention) ?? c.accent;
        return BoxDecoration(
          color: color.withValues(alpha: 0.12),
          border: Border(
            bottom: BorderSide(color: color, width: theme.stroke),
          ),
        );
      },
      // The typeface's spaces are narrow: some of each stays clear.
      piecePadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
      motion: RawMotion.spring(
        dampingRatio: LacquerMotion.of(context).panelSpring.dampingRatio,
        stiffness: LacquerMotion.of(context).panelSpring.stiffness,
      ),
      surfaceBuilder: (context, list) {
        final place = RawMentions.placeOf(context)!;
        return SizedBox(
          width: math.min(
            MediaQuery.textScalerOf(context).scale(_width),
            MediaQuery.sizeOf(context).width - 2 * LacquerSpacing.regular,
          ),
          child: LacquerMenuReveal(
            animation: place.animation,
            below: place.side != RawPopoverSide.above,
            child: LacquerMenuPanel(style: over, child: list),
          ),
        );
      },
      headerBuilder: (context, label) => Padding(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, LacquerSpacing.small),
        child: lacquerText(
          Text(label),
          caps: true,
          style: theme.textTheme.label,
        ),
      ),
      loadingBuilder: lacquerSearching,
      errorBuilder: lacquerSearchFailed,
      optionBuilder: (context, option, states) => LacquerMenuRow(
        label: option.subtitle == null
            ? Text(option.title)
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(option.title),
                  Text(option.subtitle!, style: theme.textTheme.secondary),
                ],
              ),
        leading: option.leading,
        trailing: option.isList
            ? lacquerGlyph(
                context,
                RawGlyph.chevronEnd,
                size: 16,
                color: c.textMuted,
              )
            : null,
        // What Enter takes always shows, whatever opened the list.
        highlighted: states.contains(WidgetState.focused),
        hovered: states.contains(WidgetState.hovered),
        style: row,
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
      ..add(ObjectFlagProperty.has('colorOf', colorOf))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}
