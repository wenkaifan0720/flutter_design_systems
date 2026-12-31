import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'dropdown.dart';
import 'opening.dart';
import 'options.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Shows a list in a text field when the user types a sign such as "@" or "/",
/// to insert a name or something else.
///
/// Give the text field in [child] a [RawMentionsController]; its `mentions` has
/// what was inserted. One Backspace deletes an inserted name.
///
/// ```dart
/// AntMentions(
///   triggers: const [
///     RawMentionTrigger(
///       '@',
///       label: 'People',
///       options: [RawMentionOption('@Ada Lovelace')],
///     ),
///   ],
///   child: AntInput(labelText: 'Comment', controller: comment),
/// )
/// ```
///
/// {@category Inputs}
class AntMentions extends StatelessWidget {
  /// Lists for the text field in [child].
  const AntMentions({
    super.key,
    required this.triggers,
    this.style,
    required this.child,
  });

  /// The characters that open a list, such as @, and what each list offers.
  final List<RawMentionTrigger> triggers;

  /// The style of the list, over [AntThemeData.dropdownStyle].
  final AntStyle? style;

  /// The widget with the text field.
  final Widget child;

  // The list's width at the reader's normal text size.
  static const double _wide = 240;

  @override
  Widget build(BuildContext context) {
    final theme = AntTheme.of(context);
    final c = theme.colors;
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: true,
      gap: 4,
      motion: antPopoverMotion,
      pieceStyle: (mention) => TextStyle(color: c.primary.base),
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          MediaQuery.textScalerOf(context).scale(_wide),
          MediaQuery.sizeOf(context).width - 32,
        ),
        child: AntOptionsPiece(style: style, child: list),
      ),
      headerBuilder: (context, label) => Padding(
        padding: antRowPadding(AntPart(context, const [], const {})),
        child: Text(
          label,
          style: theme.textTheme.small.copyWith(color: c.textTertiary),
        ),
      ),
      loadingBuilder: antOptionsLoading,
      errorBuilder: (context, error) =>
          antOptionsFailed(context, error, style: style),
      optionBuilder: (context, option, states) => AntRow(
        label: Text(option.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        description: option.subtitle,
        states: antOptionStates(states),
        style: style,
        leading: option.leading,
        trailing: option.isList
            ? AntIcon(
                Directionality.of(context) == TextDirection.ltr
                    ? AntIcons.rightOutlined
                    : AntIcons.leftOutlined,
                size: 10,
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
      ..add(IntProperty('triggers', triggers.length))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
