import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'actions.dart';
import 'common.dart';
import 'defaults.dart';
import 'frame.dart';

/// Opens a window at the side of the app, as high as the app, for more about
/// something or for a longer form.
///
/// ```dart
/// showMacOs9SideSheet<void>(
///   context: context,
///   title: const Text('File details'),
///   builder: (context) => const Text('Owner: Mara Chen'),
/// )
/// ```
///
/// {@category Windows}
Future<T?> showMacOs9SideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> actions = const [],
  RawSheetEdge edge = RawSheetEdge.end,
  int width = 300,
  bool barrierDismissible = true,
  String? semanticLabel,
  MacOs9Style? style,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final grid = MacOs9Grid.of(context);
  final motion = MediaQuery.disableAnimationsOf(context)
      ? RawMotion.none
      : const RawMotion.timed(
          duration: Duration(milliseconds: 140),
          curve: Curves.easeOut,
          exact: true,
        );
  return navigator.push<T>(
    RawSideSheetRoute<T>(
      edge: edge,
      width: grid.size(
        width * macOs9TimesOf(context, MacOs9Theme.of(context).textTheme.body),
      ),
      minGap: grid.size(24),
      motion: motion,
      closeMotion: motion,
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
  final MacOs9Style? style;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final grid = MacOs9Grid.of(context);
    final side = MacOs9Theme.isTouched(context) ? 14 : 10;
    return SafeArea(
      child: macOs9Padding(
        context,
        MacOs9Defaults(
          isDialog: true,
          child: MacOs9Frame(
            title: title,
            isActive: ModalRoute.isCurrentOf(context) ?? true,
            onClose: onClose,
            layers: [style, theme.sheetStyle, theme.windowStyle],
            namesRoute: title != null,
            child: RawScrollingBody(
              expand: true,
              childMayScroll: true,
              minChildHeight: grid.size(
                3 * macOs9LineOf(context, theme.textTheme.body),
              ),
              padding: EdgeInsets.all(grid.size(side)),
              bottom: actions.isEmpty
                  ? null
                  : macOs9Padding(
                      context,
                      MacOs9Actions(actions, gap: 12),
                      top: 12,
                    ),
              child: DefaultTextStyle(
                style: theme.textTheme.list.copyWith(color: theme.colors.text),
                child: child,
              ),
            ),
          ),
        ),
        start: 4,
        top: 4,
        end: 4,
        bottom: 4,
      ),
    );
  }
}
