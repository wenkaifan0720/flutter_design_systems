/// What stands on an inverse bar, and what opens from it.
library;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// Internal, not exported: keeps the [page]'s theme for what opens over the
/// page from a control on an inverse bar, whose own theme is turned over.
class TermInkScope extends InheritedWidget {
  /// Keeps [page] for [child].
  const TermInkScope({super.key, required this.page, required super.child});

  /// The theme round the bar.
  final TermThemeData page;

  @override
  bool updateShouldNotify(TermInkScope old) => page != old.page;
}

/// Internal, not exported: [builder] in the page's theme, for a menu or a
/// pane that opens over the page. Opened from a control on an inverse bar
/// ([TermInkScope]), it would come up in the control's.
Widget termOnPage(BuildContext context, WidgetBuilder builder) {
  final page = context.dependOnInheritedWidgetOfExactType<TermInkScope>()?.page;
  return page == null
      ? builder(context)
      : TermTheme(
          data: page,
          child: Builder(builder: builder),
        );
}
