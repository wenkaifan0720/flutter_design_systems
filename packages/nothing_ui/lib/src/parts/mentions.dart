import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'opening.dart';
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
/// NothingMentions(
///   triggers: const [
///     RawMentionTrigger(
///       '@',
///       label: 'People',
///       options: [RawMentionOption('@Ada Lovelace')],
///     ),
///   ],
///   child: NothingTextField(labelText: 'Comment', controller: comment),
/// )
/// ```
///
/// {@category Inputs}
class NothingMentions extends StatelessWidget {
  /// Mentions for the text field in [child].
  const NothingMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The characters that open a list, such as @, and what each list offers.
  final List<RawMentionTrigger> triggers;

  /// The colour of a mention's text; null takes that of the other text.
  final Color Function(RawMention mention)? colorOf;

  /// The style of the list, over [NothingThemeData.mentionsStyle] and [NothingThemeData.menuStyle]: the background, the
  /// text and the icons.
  final NothingStyle? style;

  /// What has the text field in it.
  final Widget child;

  // The list's width at the reader's normal text size.
  static const double _wide = 280;

  @override
  Widget build(BuildContext context) {
    final theme = NothingTheme.of(context);
    final own = style?.merge(theme.mentionsStyle) ?? theme.mentionsStyle;
    final c = theme.colors;
    final round = theme.corners.control;
    return RawMentions(
      triggers: triggers,
      gap: 10,
      pieceStyle: (mention) =>
          TextStyle(color: colorOf?.call(mention) ?? c.ink),
      piecePadding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
      pieceDecoration: (mention) => BoxDecoration(
        color: c.ink.withValues(alpha: c.isDark ? 0.16 : 0.11),
        borderRadius: BorderRadius.circular(math.min(round, 7)),
      ),
      motion: nothingOpeningMotion,
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          MediaQuery.textScalerOf(context).scale(_wide),
          MediaQuery.sizeOf(context).width - 32,
        ),
        child: Builder(
          builder: (context) => NothingMenuPanel(
            animation: RawMentions.placeOf(context)?.animation,
            alignment:
                RawMentions.placeOf(context)?.side == RawPopoverSide.above
                ? AlignmentDirectional.bottomStart
                : AlignmentDirectional.topStart,
            style: own,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: list,
            ),
          ),
        ),
      ),
      headerBuilder: (context, label) {
        final theme = NothingTheme.of(context);
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 4),
          child: Text(
            label,
            style: theme.textTheme.secondary.copyWith(
              color: theme.colors.inkMuted,
            ),
          ),
        );
      },
      loadingBuilder: nothingSearching,
      errorBuilder: nothingSearchFailed,
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      optionBuilder: (context, option, states) => NothingMenuRow(
        label: _Option(option),
        states: states,
        style: own,
        leading: option.leading,
        trailing: option.isList
            ? IconTheme.merge(
                data: const IconThemeData(size: 20),
                child: NothingTheme.glyph(context, RawGlyph.chevronEnd),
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
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

// An option's words over their second line.
class _Option extends StatelessWidget {
  const _Option(this.option);

  final RawMentionOption option;

  @override
  Widget build(BuildContext context) {
    final theme = NothingTheme.of(context);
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
