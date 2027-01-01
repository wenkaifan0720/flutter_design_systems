import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'internal/page_node.dart';
import 'localizations.dart';

/// Says to a screen reader that what opened over a page is one of its own, and
/// its name.
///
/// The routes of this package do it themselves. This is for the surface of a
/// dialog or a sheet of yours, whatever opens it: on such a route it only gives
/// the route its name, and elsewhere it is what opened itself.
///
/// ```dart
/// const RawPageSemantics(
///   label: 'Share',
///   child: Column(children: [Text('Share'), Text('Only with your team')]),
/// )
/// ```
///
/// On macOS, Windows and Linux a screen reader reads the name as it opens, and
/// again when the focus comes back from a control that is gone.
///
/// {@category Overlays & routes}
class RawPageSemantics extends StatelessWidget {
  /// Says that [child] is a page that opened.
  const RawPageSemantics({
    super.key,
    this.label,
    this.fallbackLabel,
    required this.child,
  });

  /// The name; null for the first heading in [child].
  final String? label;

  /// The name where [child] has no heading; null for "Dialog". A route of this
  /// package has one of its own.
  final String? fallbackLabel;

  /// What opened.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (PageNode.isRound(context)) return PageName(name: label, child: child);
    // Not what is laid out on a page that was there.
    final hasOpened = switch (ModalRoute.of(context)) {
      PopupRoute() => true,
      PageRoute(:final fullscreenDialog) => fullscreenDialog,
      _ => false,
    };
    return PageNode(
      label: label,
      fallbackLabel:
          fallbackLabel ??
          (hasOpened ? RawWidgetsLocalizations.of(context).dialogLabel : null),
      takesFocus: hasOpened,
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(StringProperty('fallbackLabel', fallbackLabel, defaultValue: null));
  }
}
