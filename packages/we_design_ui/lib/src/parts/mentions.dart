import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';
import 'option_views.dart';
import 'row_face.dart';
import 'select.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Shows a list in a text field when the user types a sign such as "@" or "/",
/// to insert a name or something else.
///
/// Give the text field in [child] a [RawMentionsController]; its `mentions` has
/// what was inserted. One Backspace deletes an inserted name.
///
/// ```dart
/// WeMentions(
///   triggers: const [
///     RawMentionTrigger(
///       '@',
///       label: 'People',
///       options: [RawMentionOption('@Ada Lovelace')],
///     ),
///   ],
///   child: WeTextField(labelText: 'Comment', controller: comment),
/// )
/// ```
///
/// {@category Inputs}
class WeMentions extends StatelessWidget {
  /// Lists for the text field in [child].
  const WeMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The characters that open a list, such as @, and what each list offers.
  final List<RawMentionTrigger> triggers;

  /// Returns the colour of a mention; that of a link when null.
  final Color Function(RawMention mention)? colorOf;

  /// The style of the list, over [WeThemeData.mentionsStyle] and
  /// [WeThemeData.menuStyle].
  final WeStyle? style;

  /// The widget with the text field.
  final Widget child;

  // The list's width at the reader's normal text size.
  static const double _wide = 280;

  @override
  Widget build(BuildContext context) {
    final theme = WeTheme.of(context);
    final own = style?.merge(theme.mentionsStyle) ?? theme.mentionsStyle;
    final c = theme.colors;
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      gap: 10,
      pieceStyle: (mention) =>
          TextStyle(color: colorOf?.call(mention) ?? c.link),
      motion: weOpeningMotion,
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          MediaQuery.textScalerOf(context).scale(_wide),
          MediaQuery.sizeOf(context).width - 32,
        ),
        child: Builder(
          builder: (context) => weOptions(
            list,
            animation: RawMentions.placeOf(context)?.animation,
            style: own,
          ),
        ),
      ),
      headerBuilder: (context, label) {
        final theme = WeTheme.of(context);
        return Padding(
          padding: const EdgeInsets.fromLTRB(weSide, 12, weSide, 4),
          child: Text(
            label,
            style: theme.textTheme.secondary.copyWith(
              color: theme.colors.inkMuted,
            ),
          ),
        );
      },
      loadingBuilder: weOptionsLoading,
      errorBuilder: weOptionsFailed,
      optionBuilder: (context, option, states) => WeMenuRow(
        label: _Option(option),
        states: states,
        lined: true,
        style: own,
        leading: option.leading,
        trailing: option.isList ? const WeRowArrow() : null,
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

// An option's words over their second line.
class _Option extends StatelessWidget {
  const _Option(this.option);

  final RawMentionOption option;

  @override
  Widget build(BuildContext context) {
    final theme = WeTheme.of(context);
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
