import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'app_bar.dart';
import 'navigation_bar.dart';

/// A page with a title bar above it and the main places of the app below it.
///
/// The page keeps above the on-screen keyboard, and the places go while it is
/// open.
///
/// ```dart
/// MacOs9Scaffold(
///   appBar: const MacOs9AppBar(title: Text('Tasks')),
///   body: TaskList(onOpen: open),
/// )
/// ```
///
/// {@category Navigation}
class MacOs9Scaffold extends StatelessWidget {
  /// A page of [body].
  const MacOs9Scaffold({
    super.key,
    this.appBar,
    required this.body,
    this.navigationBar,
    this.style,
  });

  /// The bar above the page, often a [MacOs9AppBar].
  final Widget? appBar;

  /// The page.
  final Widget body;

  /// The bar below the page, often a [MacOs9NavigationBar].
  final Widget? navigationBar;

  /// Its style, over [MacOs9ThemeData.scaffoldStyle]. Uses only
  /// `backgroundColor`.
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final look = MacOs9StyleOf([style, theme.scaffoldStyle], const {});
    final places = MediaQuery.viewInsetsOf(context).bottom > 0
        ? null
        : navigationBar;
    return ColoredBox(
      color: look.backgroundColor ?? theme.colors.face,
      child: RawAboveKeyboard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?appBar,
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: appBar != null,
                removeBottom: places != null,
                child: body,
              ),
            ),
            ?places,
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
    );
  }
}
