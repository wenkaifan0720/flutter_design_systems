import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'searching.dart';
import 'select.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// A list that opens when somebody types a sign in the text field in [child], such as people after `@` or commands
/// after `/`. What is chosen is one piece of the text, and one Backspace removes it.
///
/// Give the field a [RawMentionsController], whose `mentions` are these pieces.
///
/// ```dart
/// OneMentions(
///   triggers: const [
///     RawMentionTrigger(
///       '@',
///       label: 'People',
///       options: [RawMentionOption('@Ada Lovelace')],
///     ),
///   ],
///   child: OneTextField(labelText: 'Comment', controller: comment),
/// )
/// ```
///
/// {@category Inputs}
class OneMentions extends StatelessWidget {
  /// Mentions for the text field in [child].
  const OneMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The characters that open a list, such as @, and what each list offers.
  final List<RawMentionTrigger> triggers;

  /// The colour of a mention's text; null takes the accent colour.
  final Color Function(RawMention mention)? colorOf;

  /// The style of the list, over [OneThemeData.mentionsStyle] and [OneThemeData.menuStyle]: the background, the text
  /// and the icons.
  final OneStyle? style;

  /// What has the text field in it.
  final Widget child;

  // The list's width at the reader's normal text size.
  static const double _wide = 284;

  @override
  Widget build(BuildContext context) {
    final theme = OneTheme.of(context);
    final own = style?.merge(theme.mentionsStyle) ?? theme.mentionsStyle;
    final part = OnePart(context, [own], const {});
    final c = part.colors;
    return RawMentions(
      triggers: triggers,
      gap: 10,
      pieceStyle: (mention) =>
          TextStyle(color: colorOf?.call(mention) ?? part.accentInk),
      piecePadding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
      pieceDecoration: (mention) => BoxDecoration(
        color: (colorOf?.call(mention) ?? part.accent).withValues(
          alpha: c.isDark ? 0.28 : 0.14,
        ),
        borderRadius: BorderRadius.circular(part.feel.corners == 0 ? 0 : 8),
      ),
      motion: oneOpeningMotion,
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          MediaQuery.textScalerOf(context).scale(_wide),
          MediaQuery.sizeOf(context).width - 32,
        ),
        child: Builder(
          builder: (context) => OneMenuPanel(
            animation: RawMentions.placeOf(context)?.animation,
            style: own,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: list,
            ),
          ),
        ),
      ),
      headerBuilder: (context, label) {
        final theme = OneTheme.of(context);
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 10, 22, 4),
          child: Text(
            label,
            style: theme.textTheme.secondary.copyWith(
              color: theme.colors.inkMuted,
            ),
          ),
        );
      },
      loadingBuilder: oneSearching,
      errorBuilder: oneSearchFailed,
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      optionBuilder: (context, option, states) => OneMenuRow(
        label: _Option(option),
        states: states,
        style: own,
        leading: option.leading,
        trailing: option.isList
            ? IconTheme.merge(
                data: const IconThemeData(size: 16),
                child: OneTheme.glyph(context, RawGlyph.chevronEnd),
              )
            : null,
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

// An option's words over their second line.
class _Option extends StatelessWidget {
  const _Option(this.option);

  final RawMentionOption option;

  @override
  Widget build(BuildContext context) {
    final theme = OneTheme.of(context);
    final second = option.subtitle;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(option.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        if (second != null)
          Text(
            second,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.secondary.copyWith(
              color: theme.colors.inkMuted,
            ),
          ),
      ],
    );
  }
}
