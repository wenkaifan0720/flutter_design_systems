import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'defaults.dart';
import 'title_bar.dart';

/// Opens a window at the side of the app, as high as the app, for more about
/// something or for a longer form.
///
/// A press beside it, Escape and its close button close it with null.
///
/// ```dart
/// showWin95SideSheet<void>(
///   context: context,
///   title: const Text('File details'),
///   builder: (context) => const Text('Owner: Mara Chen'),
/// );
/// ```
///
/// {@category Windows}
Future<T?> showWin95SideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> actions = const [],
  RawSheetEdge edge = RawSheetEdge.end,
  int width = 300,
  bool barrierDismissible = true,
  String? semanticLabel,
  Win95Style? style,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final grid = Win95Grid.of(context);
  return navigator.push<T>(
    RawSideSheetRoute<T>(
      edge: edge,
      width: grid.size(
        width * win95TimesOf(context, Win95Theme.of(context).textTheme.body),
      ),
      minGap: grid.size(24),
      motion: RawMotion.none,
      closeMotion: RawMotion.none,
      barrierDismissible: barrierDismissible,
      barrierColor: const Color(0x00000000),
      semanticLabel: semanticLabel,
      builder: (context, sheet) => themes.wrap(
        RawAboveKeyboard(
          child: _SideWindow(
            title: title,
            actions: actions,
            onClose: sheet.close,
            style: style,
            child: Builder(builder: builder),
          ),
        ),
      ),
    ),
  );
}

class _SideWindow extends StatelessWidget {
  const _SideWindow({
    required this.title,
    required this.actions,
    required this.onClose,
    required this.style,
    required this.child,
  });

  final Widget? title;
  final List<Widget> actions;
  final VoidCallback onClose;
  final Win95Style? style;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final grid = Win95Grid.of(context);
    final touched = Win95Theme.isTouched(context);
    final gap = grid.size(touched ? 8 : 6);
    return SafeArea(
      child: Win95Defaults(
        isDialog: true,
        child: Win95Frame(
          title: title ?? const SizedBox.shrink(),
          buttons: [Win95TitleButton.close(onPressed: onClose)],
          isActive: ModalRoute.isCurrentOf(context) ?? true,
          border: 3,
          layers: [style, theme.sheetStyle, theme.windowStyle],
          namesRoute: title != null,
          child: RawScrollingBody(
            expand: true,
            childMayScroll: true,
            minChildHeight: grid.size(
              3 * win95LineOf(context, theme.textTheme.body),
            ),
            padding: EdgeInsets.all(grid.size(touched ? 12 : 8)),
            bottom: actions.isEmpty
                ? null
                : Padding(
                    padding: EdgeInsets.only(top: 2 * gap),
                    child: RawWrap(
                      alignment: WrapAlignment.end,
                      spacing: gap,
                      runSpacing: gap,
                      children: actions,
                    ),
                  ),
            child: DefaultTextStyle(
              style: theme.textTheme.body.copyWith(color: theme.colors.text),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
