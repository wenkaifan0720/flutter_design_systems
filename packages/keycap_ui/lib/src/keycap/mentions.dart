/// Mentions in a text field: people after `@`, or something to insert after `/`.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cap.dart';
import 'parts/search_lines.dart';
import 'select.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Mentions in the text field in [child]: people after `@`, or something to insert after `/`.
///
/// Typing one of the signs of [triggers] opens a list, which gets shorter as the user types on. The arrow keys move
/// through it, Enter, Tab or a press chooses, and Escape closes it. One Backspace removes a whole mention.
///
/// Give the field a [RawMentionsController]; its `mentions` are the chosen ones, with their places in the text.
///
/// ```dart
/// KeycapMentions(triggers: const [RawMentionTrigger('@', label: 'People', options: [RawMentionOption('@Ada Lovelace')])], child: const KeycapTextField(labelText: 'Comment'))
/// ```
class KeycapMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const KeycapMentions({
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

  /// The style; it overrides [KeycapThemeData.mentionsStyle] and [KeycapThemeData.menuStyle]. It is for the list that
  /// opens.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layer = style?.merge(theme.mentionsStyle) ?? theme.mentionsStyle;
    return RawMentions(
      triggers: triggers,
      pieceStyle: (mention) => TextStyle(
        color: colorOf?.call(mention) ?? c.accentText,
        fontWeight: FontWeight.w500,
      ),
      // A small light key, its front edge under it.
      pieceDecoration: (mention) => RawBoxDecoration(
        color: c.alpha.top,
        borderRadius: BorderRadius.circular(keycapSmallCorner(theme, 16)),
        boxShadow: [
          BoxShadow(color: c.alpha.front, offset: const Offset(0, 1.5)),
        ],
      ),
      highlightFollowsPointer: true,
      motion: RawMotion.spring(
        dampingRatio: theme.motion.panelSpring.dampingRatio,
        stiffness: theme.motion.panelSpring.stiffness,
      ),
      closeMotion: keycapListCloses(context),
      surfaceBuilder: (context, list) => KeycapMenuLayer(
        style: layer,
        child: SizedBox(
          width: math.min(
            MediaQuery.textScalerOf(context).scale(_width),
            MediaQuery.sizeOf(context).width - 2 * KeycapSpacing.regular,
          ),
          child: KeycapMenuReveal(
            animation: RawMentions.placeOf(context)!.animation,
            below: RawMentions.placeOf(context)!.side != RawPopoverSide.above,
            child: KeycapMenuPanel(scroll: false, child: list),
          ),
        ),
      ),
      headerBuilder: (context, label) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          KeycapSpacing.medium,
          KeycapSpacing.small,
          KeycapSpacing.medium,
          KeycapSpacing.tight,
        ),
        child: keycapText(
          Text(label),
          style: theme.textTheme.secondary.copyWith(
            color: c.textMuted,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      loadingBuilder: keycapSearching,
      errorBuilder: keycapSearchFailed,
      optionBuilder: (context, option, states) => KeycapMenuRow(
        highlighted:
            states.contains(WidgetState.focused) ||
            states.contains(WidgetState.hovered),
        height: option.subtitle == null
            ? 40
            : KeycapMetrics.grown(context, 56, theme.textTheme.secondary),
        leading: option.leading,
        trailing: option.isList
            ? keycapGlyph(context, RawGlyph.chevronEnd, size: 16)
            : null,
        label: Text(option.title),
        note: switch (option.subtitle) {
          null => null,
          final words => Text(words),
        },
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
        DiagnosticsProperty<KeycapStyle>('style', style, defaultValue: null),
      );
  }
}

// How wide the list is at the reader's normal text size.
const double _width = 300;
