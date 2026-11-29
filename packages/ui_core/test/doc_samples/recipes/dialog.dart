// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Asks before discarding: true to discard, false or null to keep.
Future<bool?> confirmDiscard(BuildContext context) {
  return Navigator.of(context).push<bool>(
    RawModalDialogRoute<bool>(
      isAlert: true,
      builder: (context, details) => ScaleTransition(
        scale: Tween(begin: 0.96, end: 1.0).animate(details.animation),
        child: RawAlertDialog(
          title: 'Discard changes?',
          content: const Text('Your edits to this note will be lost.'),
          actions: [
            RawDialogAction(
              label: 'Keep editing',
              onPressed: () => Navigator.of(context).pop(false),
            ),
            RawDialogAction(
              label: 'Discard',
              isDestructiveAction: true,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
          titleBuilder: (context, title) => Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          // The dialog presses each action; this paints its face.
          actionBuilder: (context, action, details) => Container(
            constraints: const BoxConstraints(minHeight: 40),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: action.isDestructiveAction
                  ? const Color(0xFFB91C1C)
                  : const Color(0xFFE2E8F0),
              border: details.states.contains(WidgetState.focused)
                  ? Border.all(color: const Color(0xFF0F172A), width: 2)
                  : null,
            ),
            child: Text(
              action.label,
              style: TextStyle(
                color: action.isDestructiveAction
                    ? const Color(0xFFFFFFFF)
                    : const Color(0xFF0F172A),
              ),
            ),
          ),
          frameBuilder: (context, details, child) => DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFFFFFFFF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(padding: const EdgeInsets.all(24), child: child),
          ),
        ),
      ),
    ),
  );
}
