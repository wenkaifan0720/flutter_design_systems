import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'menu_surface.dart';
import 'option_views.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// A list of people, tasks or commands that opens as the user types a sign such
/// as "@" in the field in [child].
///
/// ```dart
/// MacOs9Mentions(
///   triggers: [
///     RawMentionTrigger(
///       '@',
///       options: [for (final name in team) RawMentionOption('@$name')],
///     ),
///   ],
///   child: MacOs9TextField(controller: message, maxLines: 4),
/// )
/// ```
///
/// With a [RawMentionsController] in the field, what was chosen stays one piece:
/// the controller tells where in the text it stands, and Backspace removes it
/// whole.
///
/// {@category Forms}
class MacOs9Mentions extends StatelessWidget {
  /// Opens a list for each of [triggers].
  const MacOs9Mentions({
    super.key,
    required this.triggers,
    required this.child,
    this.style,
  });

  /// The signs, each with what it offers.
  final List<RawMentionTrigger> triggers;

  /// The field, such as a [MacOs9TextField].
  final Widget child;

  /// The style of the list, over [MacOs9ThemeData.menuStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      gap: grid.size(4),
      motion: RawMotion.none,
      closeMotion: RawMotion.none,
      pieceStyle: (mention) => TextStyle(color: c.fieldText),
      piecePadding: EdgeInsets.symmetric(horizontal: grid.size(2)),
      pieceDecoration: (mention) => BoxDecoration(color: c.selection),
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          MediaQuery.textScalerOf(context).scale(grid.size(240)),
          MediaQuery.sizeOf(context).width - grid.size(24),
        ),
        child: MacOs9MenuSurface(hugs: false, style: style, rows: [list]),
      ),
      headerBuilder: (context, label) => macOs9Padding(
        context,
        macOs9Label(
          Text(label),
          style: theme.textTheme.caption,
          color: c.secondaryText,
        ),
        start: 6,
        top: 3,
        end: 6,
        bottom: 1,
      ),
      loadingBuilder: macOs9OptionsLoading,
      errorBuilder: (context, error) =>
          macOs9OptionsFailed(context, error, style: style),
      optionBuilder: (context, option, states) => MacOs9MenuRow(
        label: option.title,
        icon: option.leading,
        detail: option.subtitle,
        hasSubmenu: option.isList,
        states: states.difference(const {WidgetState.selected}),
        style: style,
      ),
      child: child,
    );
  }
}
