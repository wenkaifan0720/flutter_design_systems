/// Makes custom actions for a screen reader work on the web
/// ([RawWebSemanticsActions]).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import 'internal/browser_menu.dart';

/// Gives a screen reader on the web a button for each of [actions].
///
/// Flutter doesn't support `Semantics.customSemanticsActions` there. Put this
/// round that `Semantics`, with the same actions. The buttons can't be seen,
/// and on other platforms it does nothing. Leave out what a visible button
/// already does.
///
/// ```dart
/// RawWebSemanticsActions(
///   actions: actions,
///   child: Semantics(
///     container: true,
///     customSemanticsActions: actions,
///     child: const Text('Route note'),
///   ),
/// )
/// ```
///
/// {@category Controls}
class RawWebSemanticsActions extends StatelessWidget {
  /// Adds [actions] to [child] on the web.
  const RawWebSemanticsActions({
    super.key,
    required this.actions,
    this.before = false,
    required this.child,
  });

  /// The actions, each with a label, as in `Semantics.customSemanticsActions`.
  final Map<CustomSemanticsAction, VoidCallback> actions;

  /// Whether the buttons come before [child] for a screen reader, not after it.
  final bool before;

  /// What the actions are for.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!RawBrowserMenu.inBrowser) return child;
    final named = [
      for (final MapEntry(:key, :value) in actions.entries)
        if (key.label case final label?) (label, value),
    ];
    // A line a pixel tall for each, one under the other in the order given:
    // a node with no size is left out, and a taller one would take clicks
    // meant for the child. The Stack stays with no actions, so the child
    // keeps its state as they come and go.
    return Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        child,
        for (final (i, (label, run)) in named.indexed)
          Positioned(
            left: 0,
            right: 0,
            top: before ? i.toDouble() : null,
            bottom: before ? null : (named.length - 1 - i).toDouble(),
            height: 1,
            child: Semantics(
              container: true,
              button: true,
              label: label,
              onTap: run,
              child: const SizedBox.expand(),
            ),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>('actions', [
          for (final action in actions.keys) ?action.label,
        ]),
      )
      ..add(
        FlagProperty('before', value: before, ifTrue: 'found before the child'),
      );
  }
}

/// Makes widgets such as a `RawProgressSemantics` tell a screen reader what they
/// do in a browser (true) or outside one (false) in a test; null uses the real
/// platform.
///
/// {@category Accessibility}
bool? debugRawWebSemanticsOverride;
