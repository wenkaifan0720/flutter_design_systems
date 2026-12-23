/// What stands on the ink of a chosen or pressed row, and what opens from it.
library;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// Internal, not exported: keeps the [page]'s theme for what opens over the page from a control that stands on ink, in
/// the look turned over.
class BrutalInkScope extends InheritedWidget {
  /// Keeps [page] for [child].
  const BrutalInkScope({super.key, required this.page, required super.child});

  /// The theme round the ink.
  final BrutalThemeData page;

  @override
  bool updateShouldNotify(BrutalInkScope old) => page != old.page;
}

/// Internal, not exported: [builder] in the page's theme, for a menu or a panel that opens over the page. Opened from a
/// control on ink ([BrutalInkScope]), it would come up in the control's.
Widget brutalOnPage(BuildContext context, WidgetBuilder builder) {
  final page = context
      .dependOnInheritedWidgetOfExactType<BrutalInkScope>()
      ?.page;
  return page == null
      ? builder(context)
      : BrutalTheme(
          data: page,
          child: Builder(builder: builder),
        );
}
