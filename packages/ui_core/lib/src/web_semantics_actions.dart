/// Custom semantics actions on the web: each a button a screen reader finds,
/// since Flutter's web engine offers none of them.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import 'internal/browser_menu.dart';

/// Gives a screen reader on the web the custom actions it would otherwise
/// not have.
///
/// VoiceOver and TalkBack offer a node's `Semantics.customSemanticsActions`
/// in a menu of their own. A browser has no such menu, and Flutter's web
/// engine leaves the actions out, so what only they do (archive a row, show a
/// chart's data table) can't be done there. This gives each of [actions] a
/// button of its own on the web: found after [child] (or before it,
/// [before]), named by the action, with nothing to see and no stop for the
/// Tab key. Anywhere else it is [child] alone.
///
/// Put it round the `Semantics` that offers the actions, with the same ones.
/// Leave out an action a control on the screen already does, so it is said
/// once.
///
/// ui_core's swipe rows, charts and pull to refresh hold one already.
///
/// ```dart
/// final actions = {
///   const CustomSemanticsAction(label: 'Archive'): () {},
/// };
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
  /// [actions] round [child], for the web.
  const RawWebSemanticsActions({
    super.key,
    required this.actions,
    this.before = false,
    required this.child,
  });

  /// The actions, as `Semantics.customSemanticsActions` takes them. One made
  /// with `CustomSemanticsAction.overridingAction` has no name and is left
  /// out.
  final Map<CustomSemanticsAction, VoidCallback> actions;

  /// Whether a screen reader finds the buttons before [child], not after it.
  final bool before;

  /// What the actions act on.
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
