import 'package:flutter/widgets.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'list.dart';
import 'sheet.dart';

/// One thing to do in [showMacOs9ActionSheet].
///
/// {@category Menus}
@immutable
class MacOs9SheetAction {
  /// Names something to do.
  const MacOs9SheetAction(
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
/// showMacOs9ActionSheet(
///   context: context,
///   title: const Text('Lisbon.pdf'),
///   actions: [
///     MacOs9SheetAction('Rename', onPressed: rename),
///     MacOs9SheetAction('Delete', isDestructive: true, onPressed: delete),
///   ],
/// )
/// ```
///
/// {@category Menus}
Future<void> showMacOs9ActionSheet({
  required BuildContext context,
  required List<MacOs9SheetAction> actions,
  Widget? title,
  Widget? message,
  MacOs9Style? style,
}) async {
  final chosen = await showMacOs9BottomSheet<MacOs9SheetAction>(
    context: context,
    title: title,
    style: style,
    builder: (context) {
      final theme = MacOs9Theme.of(context);
      final c = theme.colors;
      return ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 200),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (message != null)
              macOs9Padding(
                context,
                macOs9Label(
                  message,
                  style: theme.textTheme.list,
                  color: c.text,
                  maxLines: null,
                ),
                bottom: 10,
              ),
            MacOs9List(
              children: [
                for (final action in actions)
                  MacOs9ListTile(
                    title: Text(action.label),
                    leading: action.icon == null
                        ? null
                        : macOs9Icon(
                            context,
                            action.icon!,
                            times: macOs9TimesOf(context, theme.textTheme.list),
                            disabled: action.onPressed == null,
                          ),
                    enabled: action.onPressed != null,
                    onPressed: () => Navigator.of(context).pop(action),
                    style: action.isDestructive
                        ? MacOs9Style(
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
