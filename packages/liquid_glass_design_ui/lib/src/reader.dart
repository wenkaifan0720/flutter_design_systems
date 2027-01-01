/// What a screen reader is told by itself. Not exported.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

/// Has a screen reader read [words] now, on a system that takes announcements. Empty words are none.
void tellReader(BuildContext context, String words) {
  if (words.isEmpty || !MediaQuery.supportsAnnounceOf(context)) return;
  SemanticsService.sendAnnouncement(
    View.of(context),
    words,
    Directionality.of(context),
  );
}

/// Whether Flutter passes on only a control's flags here, and no [SemanticsRole]: in an app on a Mac, Windows and Linux. There a menu's item
/// is a text that can't be pressed, unless it is a button too.
bool get knowsFlagsAlone =>
    !kIsWeb &&
    switch (defaultTargetPlatform) {
      TargetPlatform.macOS ||
      TargetPlatform.windows ||
      TargetPlatform.linux => true,
      _ => false,
    };

/// Something that has opened over the page, with a [name]. Where it holds the keyboard, a screen reader goes to it as to a page and reads the
/// name.
class OpenedPage extends StatelessWidget {
  /// Goes round all that has opened.
  const OpenedPage({
    super.key,
    required this.name,
    this.holds = true,
    required this.child,
  });

  /// What it is called; null: nothing.
  final String? name;

  /// Whether the page under it can't be used meanwhile.
  final bool holds;

  /// What has opened.
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    scopesRoute: holds ? true : null,
    explicitChildNodes: true,
    namesRoute: holds && name != null ? true : null,
    label: name,
    child: child,
  );
}
