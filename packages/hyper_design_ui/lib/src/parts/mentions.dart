import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/motion.dart';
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
/// HyperMentions(
///   triggers: const [
///     RawMentionTrigger(
///       '@',
///       label: 'People',
///       options: [RawMentionOption('@Ada Lovelace')],
///     ),
///   ],
///   child: HyperTextField(labelText: 'Comment', controller: comment),
/// )
/// ```
///
/// {@category Inputs}
class HyperMentions extends StatelessWidget {
  /// Mentions for the text field in [child].
  const HyperMentions({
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

  /// The style of the list, over [HyperThemeData.mentionsStyle] and [HyperThemeData.menuStyle]: the background, the
  /// text and the icons.
  final HyperStyle? style;

  /// What has the text field in it.
  final Widget child;

  // The list's width at the reader's normal text size.
  static const double _wide = 300;

  @override
  Widget build(BuildContext context) {
    final theme = HyperTheme.of(context);
    final own = style?.merge(theme.mentionsStyle) ?? theme.mentionsStyle;
    final part = HyperPart(context, [own], const {});
    final c = part.colors;
    Color colorOf(RawMention mention) =>
        this.colorOf?.call(mention) ?? part.accent;
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      gap: 10,
      pieceStyle: (mention) => TextStyle(color: colorOf(mention)),
      piecePadding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
      pieceDecoration: (mention) => BoxDecoration(
        color: colorOf(mention).withValues(alpha: c.isDark ? 0.2 : 0.12),
        borderRadius: BorderRadius.circular(part.feel.corners == 0 ? 0 : 7),
      ),
      motion: HyperMotion.menu,
      closeMotion: HyperMotion.menuOut,
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          MediaQuery.textScalerOf(context).scale(_wide),
          MediaQuery.sizeOf(context).width - 32,
        ),
        child: Builder(
          builder: (context) => HyperMenuPanel(
            animation: RawMentions.placeOf(context)?.animation,
            style: own,
            child: Padding(padding: const EdgeInsets.all(6), child: list),
          ),
        ),
      ),
      headerBuilder: (context, label) {
        final theme = HyperTheme.of(context);
        return Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
          child: Text(
            label,
            style: theme.textTheme.secondary.copyWith(
              color: theme.colors.inkMuted,
            ),
          ),
        );
      },
      loadingBuilder: hyperSearching,
      errorBuilder: hyperSearchFailed,
      optionBuilder: (context, option, states) => HyperMenuRow(
        label: _Option(option),
        states: states,
        style: own,
        leading: option.leading,
        trailing: option.isList
            ? IconTheme.merge(
                data: const IconThemeData(size: 16),
                child: HyperTheme.glyph(context, RawGlyph.chevronEnd),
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
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

// An option's words over their second line.
class _Option extends StatelessWidget {
  const _Option(this.option);

  final RawMentionOption option;

  @override
  Widget build(BuildContext context) {
    final theme = HyperTheme.of(context);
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
