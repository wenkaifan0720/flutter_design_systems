import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/metal.dart';
import '../theme/fonts.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field_rows.dart';
import 'menus.dart';
import 'rim_scroll.dart';
import 'searching.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Mentions and commands in the text field in [child], as people after `@` and things to insert after `/`.
///
/// Typing one of the [triggers] opens a list at that place in the text. Typing more filters it; the arrow keys with
/// Enter or Tab, or a press, choose an entry, and Escape closes the list. A chosen entry is one coloured piece of the
/// text: one Backspace removes it, and copying takes its text.
///
/// Give the field a [RawMentionsController]; its `mentions` are the pieces and where they stand.
///
/// ```dart
/// StreamlineMentions(
///   triggers: const [
///     RawMentionTrigger(
///       '@',
///       label: 'People',
///       options: [RawMentionOption('@Ada Lovelace')],
///     ),
///   ],
///   child: StreamlineTextField(label: 'Comment', controller: comment),
/// )
/// ```
///
/// {@category Inputs}
class StreamlineMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const StreamlineMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The characters that open a list, such as @, and what each list offers.
  final List<RawMentionTrigger> triggers;

  /// The colour of a piece; null uses the accent.
  final Color Function(RawMention mention)? colorOf;

  /// The style of the list, over [StreamlineThemeData.mentionsStyle] and [StreamlineThemeData.menuStyle]. Uses
  /// `backgroundColor` for the surface, `foregroundColor`, `textStyle`, `borderRadius` and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  /// What holds the text field.
  final Widget child;

  // The list's width at the reader's normal text size.
  static const double _wide = 300;

  @override
  Widget build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    Color colour(RawMention mention) =>
        colorOf?.call(mention) ??
        (theme.colors.isLight ? theme.colors.accent : theme.colors.litAccent);
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      pieceStyle: (mention) =>
          TextStyle(color: colour(mention), fontWeight: FontWeight.w600),
      pieceDecoration: (mention) => BoxDecoration(
        color: colour(mention)
            .withValues(alpha: theme.colors.isLight ? 0.13 : 0.2),
        borderRadius: BorderRadius.circular(Metal.of(context).corner(5)),
      ),
      motion: fieldListMotion(context),
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          MediaQuery.textScalerOf(context).scale(_wide),
          MediaQuery.sizeOf(context).width - 32,
        ),
        child: Builder(
          builder: (context) => StreamlineMenuSurface(
            animation: RawMentions.placeOf(context)?.animation,
            style: style?.merge(theme.mentionsStyle) ?? theme.mentionsStyle,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: RimScroll(clip: false, child: list),
            ),
          ),
        ),
      ),
      headerBuilder: (context, label) {
        final theme = StreamlineTheme.of(context);
        final shown = theme.textTheme.caps(
          label,
          Localizations.maybeLocaleOf(context),
        );
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
          child: Text(
            shown,
            semanticsLabel: label,
            style: streamlineScriptStyle(theme.textTheme.overline, shown),
          ),
        );
      },
      loadingBuilder: streamlineSearching,
      errorBuilder: streamlineSearchFailed,
      optionBuilder: (context, option, states) => StreamlineMenuItem(
        label: option.title,
        labelWidget: _Option(option),
        states: states,
        highlighted:
            states.contains(WidgetState.focused) ||
            states.contains(WidgetState.hovered),
        submenu: option.isList,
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
        DiagnosticsProperty<StreamlineStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('child', child));
  }
}

// An option's sign or face at its own size, then its words over their second
// line.
class _Option extends StatelessWidget {
  const _Option(this.option);

  final RawMentionOption option;

  @override
  Widget build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final second = option.subtitle;
    final sign = option.leading;
    return Row(
      children: [
        if (sign != null) ...[sign, const Gap(10)],
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(option.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              if (second != null)
                Text(
                  second,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.small.copyWith(
                    color: theme.colors.inkSoft,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
