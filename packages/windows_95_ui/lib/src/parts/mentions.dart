import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'list_surface.dart';
import 'option_views.dart';
import 'unroll.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// A list of people, tasks or commands that opens as the user types a sign such
/// as "@" in the field in [child].
///
/// ```dart
/// Win95Mentions(
///   triggers: [
///     RawMentionTrigger(
///       '@',
///       options: [for (final name in team) RawMentionOption('@$name')],
///     ),
///   ],
///   child: Win95TextField(controller: message, maxLines: 4),
/// )
/// ```
///
/// With a [RawMentionsController] in the field, what was chosen stays one piece:
/// the controller tells where in the text it stands, and Backspace removes it
/// whole.
///
/// {@category Forms}
class Win95Mentions extends StatelessWidget {
  /// Opens a list for each of [triggers].
  const Win95Mentions({
    super.key,
    required this.triggers,
    required this.child,
    this.style,
  });

  /// The signs, each with what it offers.
  final List<RawMentionTrigger> triggers;

  /// The field, such as a [Win95TextField].
  final Widget child;

  /// The style of the list, over [Win95ThemeData.menuStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      gap: grid.size(4),
      motion: win95MotionOf(context),
      closeMotion: RawMotion.none,
      pieceStyle: (mention) => TextStyle(color: c.onSelection),
      piecePadding: EdgeInsets.symmetric(horizontal: grid.size(2)),
      pieceDecoration: (mention) => BoxDecoration(color: c.selection),
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          MediaQuery.textScalerOf(context).scale(grid.size(240)),
          MediaQuery.sizeOf(context).width - grid.size(24),
        ),
        child: Win95Unroll(
          animation: RawCombobox.animationOf(context),
          child: Win95ListSurface(style: style, child: list),
        ),
      ),
      headerBuilder: (context, label) => win95Padding(
        context,
        win95Label(
          context,
          Text(label),
          style: theme.textTheme.caption,
          color: c.secondaryText,
        ),
        start: Win95Theme.isTouched(context) ? 11 : 2,
        top: 2,
        end: 4,
        bottom: 1,
      ),
      loadingBuilder: win95OptionsLoading,
      errorBuilder: (context, error) =>
          win95OptionsFailed(context, error, style: style),
      optionBuilder: (context, option, states) => Win95ListRow(
        label: option.title,
        icon: option.leading,
        detail: option.subtitle,
        opens: option.isList,
        states: states.difference(const {WidgetState.selected}),
        style: style,
      ),
      child: child,
    );
  }
}
