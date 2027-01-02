import 'package:flutter/widgets.dart';

import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'list.dart';
import 'sheet.dart';

/// One thing to do in [showWin95ActionSheet].
///
/// {@category Menus}
@immutable
class Win95SheetAction {
  /// Names something to do.
  const Win95SheetAction(
    this.label, {
    required this.onPressed,
    this.icon,
    this.isDestructive = false,
  });

  /// What it is called.
  final String label;

  /// Does it, after the sheet has closed. Null switches it off.
  final VoidCallback? onPressed;

  /// A picture before the label, 16 pixels wide and high.
  final Widget? icon;

  /// Whether something is lost by it; its label is red.
  final bool isDestructive;
}

/// Asks what to do with something: a few rows at the bottom of a phone, in a
/// dialog on a desktop.
///
/// ```dart
/// showWin95ActionSheet(
///   context: context,
///   title: const Text('Lisbon.pdf'),
///   actions: [
///     Win95SheetAction('Rename', onPressed: rename),
///     Win95SheetAction('Delete', isDestructive: true, onPressed: delete),
///   ],
/// )
/// ```
///
/// {@category Menus}
Future<void> showWin95ActionSheet({
  required BuildContext context,
  required List<Win95SheetAction> actions,
  Widget? title,
  Widget? message,
  Win95Style? style,
}) async {
  final chosen = await showWin95BottomSheet<Win95SheetAction>(
    context: context,
    title: title,
    style: style,
    builder: (context) {
      final theme = Win95Theme.of(context);
      final c = theme.colors;
      final grid = Win95Grid.of(context);
      final times = win95TimesOf(context, theme.textTheme.body);
      return SizedBox(
        // As wide as the phone, and in a dialog as its rows need.
        width: Win95Theme.isTouched(context) ? null : grid.size(240 * times),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (message != null)
              win95Padding(
                context,
                win95Label(
                  context,
                  message,
                  style: theme.textTheme.body,
                  color: c.text,
                  maxLines: null,
                ),
                bottom: 10,
              ),
            Win95List(
              children: [
                for (final action in actions)
                  Win95ListTile(
                    title: Text(action.label),
                    leading: action.icon == null
                        ? null
                        : win95Icon(
                            context,
                            action.icon!,
                            times: times,
                            disabled: action.onPressed == null,
                          ),
                    enabled: action.onPressed != null,
                    onPressed: () => Navigator.of(context).pop(action),
                    style: action.isDestructive
                        ? Win95Style(
                            foregroundColor: WidgetStateProperty.resolveWith(
                              (states) => states.contains(WidgetState.pressed)
                                  ? null
                                  : c.error,
                            ),
                          )
                        : null,
                  ),
              ],
            ),
          ],
        ),
      );
    },
  );
  chosen?.onPressed?.call();
}
