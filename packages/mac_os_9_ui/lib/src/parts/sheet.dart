import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'actions.dart';
import 'common.dart';
import 'defaults.dart';
import 'frame.dart';

/// Opens a [MacOs9Sheet] at the bottom of the screen, or a dialog in a window at
/// least 600 wide, and returns what it is closed with.
///
/// A drag down, a tap on its tab and Escape close it with null, and so does a tap
/// beside it unless [barrierDismissible] is false.
///
/// With [snapSizes], such as `[0.5, 1]`, it rests at these shares of the screen's
/// height, and the user drags it from one to the other; null makes it as high as
/// its content.
///
/// ```dart
/// final days = await showMacOs9BottomSheet<MacOs9DateRange>(
///   context: context,
///   title: const Text('Choose Days'),
///   actions: [
///     MacOs9Button(isDefault: true, onPressed: choose, child: const Text('OK')),
///   ],
///   builder: (context) => const Days(),
/// );
/// ```
///
/// {@category Windows}
Future<T?> showMacOs9BottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> actions = const [],
  List<Widget> leadingActions = const [],
  List<double>? snapSizes,
  bool barrierDismissible = true,
  String? semanticLabel,
  MacOs9Style? style,
}) => Navigator.of(context, rootNavigator: true).push<T>(
  macOs9SheetRoute(
    context: context,
    builder: builder,
    title: title,
    actions: actions,
    leadingActions: leadingActions,
    snapSizes: snapSizes,
    barrierDismissible: barrierDismissible,
    semanticLabel: semanticLabel,
    style: style,
  ),
);

/// The route of [showMacOs9BottomSheet], for the root navigator.
Route<T> macOs9SheetRoute<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> actions = const [],
  List<Widget> leadingActions = const [],
  List<double>? snapSizes,
  bool barrierDismissible = true,
  String? semanticLabel,
  MacOs9Style? style,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  // A dialog is there at once and gone at once.
  final still =
      MediaQuery.disableAnimationsOf(context) ||
      MediaQuery.widthOf(context) >= _dialogFrom;
  return RawBottomSheetRoute<T>(
    snapSizes: snapSizes,
    useSafeArea: true,
    coversNavigationBar: true,
    dialogFrom: _dialogFrom,
    constraints: const BoxConstraints(maxWidth: 480),
    motion: still ? RawMotion.none : _motion,
    closeMotion: still ? RawMotion.none : _motion,
    transitionBuilder: (context, _, _, child) => child,
    barrierDismissible: barrierDismissible,
    barrierColor: const Color(0x00000000),
    semanticLabel: semanticLabel,
    builder: (context, details) => themes.wrap(
      MacOs9Sheet(
        title: title,
        actions: actions,
        leadingActions: leadingActions,
        onClose: details.close,
        scrollController: details.scrollController,
        fillsHeight: details.snapSizes.isNotEmpty && !details.isDialog,
        style: style,
        child: Builder(builder: builder),
      ),
    ),
  );
}

// The narrowest window in which a sheet is a dialog.
const double _dialogFrom = 600;

const RawMotion _motion = RawMotion.timed(
  duration: Duration(milliseconds: 140),
  curve: Curves.easeOut,
  exact: true,
);

/// What [showMacOs9BottomSheet] opens: a tab with the title, a content that
/// scrolls and buttons. Use it by itself in a route of your own.
///
/// {@category Windows}
class MacOs9Sheet extends StatelessWidget {
  /// A sheet with [child].
  const MacOs9Sheet({
    super.key,
    this.title,
    this.actions = const [],
    this.leadingActions = const [],
    this.onClose,
    this.scrollController,
    this.fillsHeight = false,
    this.style,
    required this.child,
  });

  /// The title, usually a [Text]; null for no tab.
  final Widget? title;

  /// The buttons below the content, usually [MacOs9Button]s, the default one last.
  final List<Widget> actions;

  /// What stands beside them at the other side, such as a [Text] about what is
  /// chosen.
  final List<Widget> leadingActions;

  /// Called when the tab is pressed; null when that does nothing.
  final VoidCallback? onClose;

  /// Scrolls the content: that of the route, so that a drag moves the sheet.
  final ScrollController? scrollController;

  /// Whether it takes all the height it gets, and not only that of its content.
  final bool fillsHeight;

  /// Its style, over [MacOs9ThemeData.sheetStyle].
  ///
  /// Uses only `backgroundColor` and, for the title, `foregroundColor` and
  /// `textStyle`.
  final MacOs9Style? style;

  /// The content. It can be a list that scrolls itself.
  final Widget child;

  // The edge round the content, in pixels.
  static const int _edge = 6;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final touched = MacOs9Theme.isTouched(context);
    final isDialog = RawBottomSheetRoute.isDialogOf(context) || !touched;
    final layers = [style, theme.sheetStyle];
    final look = MacOs9StyleOf(layers, const {});
    final side = touched ? (isDialog ? 14 : 18) : 10;
    final below = touched ? 14 : 8;
    final inset = isDialog ? 0.0 : MediaQuery.paddingOf(context).bottom;
    Widget body = RawScrollingBody(
      // A field with its label.
      minChildHeight: grid.size(
        3 * macOs9LineOf(context, theme.textTheme.body) + 28,
      ),
      childMayScroll: true,
      controller: scrollController,
      expand: fillsHeight,
      padding: EdgeInsets.fromLTRB(
        grid.size(side),
        grid.size(touched && !isDialog ? _edge + 12 : side),
        grid.size(side),
        grid.size(math.max(below, grid.ceil(inset))),
      ),
      bottom: actions.isEmpty && leadingActions.isEmpty
          ? null
          : macOs9Padding(
              context,
              MacOs9Actions(
                actions,
                leading: [
                  for (final action in leadingActions)
                    MacOs9Align(
                      height: touched ? macOs9TouchHeight : 20,
                      child: macOs9Label(
                        action,
                        style: theme.textTheme.caption,
                        color: c.secondaryText,
                      ),
                    ),
                ],
                gap: 12,
              ),
              top: touched ? 14 : 12,
            ),
      child: child,
    );
    body = MediaQuery.removePadding(
      // What it holds stays as the window grows wide and a dialog has it.
      key: GlobalObjectKey(context),
      context: context,
      removeBottom: true,
      child: DefaultTextStyle(
        style: theme.textTheme.body.copyWith(color: c.text),
        child: body,
      ),
    );
    return MacOs9Defaults(
      isDialog: true,
      child: isDialog
          ? MacOs9Frame(
              kind: MacOs9FrameKind.dialog,
              title: title,
              isActive: ModalRoute.isCurrentOf(context) ?? true,
              layers: layers,
              namesRoute: title != null,
              child: body,
            )
          : _atFoot(context, look, body),
    );
  }

  Widget _atFoot(BuildContext context, MacOs9StyleOf look, Widget body) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final words = look.text(theme.textTheme.body);
    final line = macOs9LineOf(context, words);
    final tab = title == null ? 0 : math.max(34, line + 14);
    final room = MediaQuery.sizeOf(context).width;
    Widget stripes() => SizedBox(
      width: grid.size(17),
      height: grid.size(tab),
      child: MacOs9Paint(
        painter: (canvas) =>
            macOs9Stripes(canvas, tab, light: c.shades[15], dark: c.shades[7]),
      ),
    );
    return Stack(
      children: [
        macOs9Padding(
          context,
          MacOs9Paint(
            painter: (canvas) {
              final s = c.shades;
              final w = canvas.width, h = canvas.height;
              canvas
                ..rect(0, 0, w, 1, s[0])
                ..rect(0, 1, w, h - 1, c.frame)
                ..rect(0, 1, w, 1, s[15])
                ..rect(_edge - 2, _edge + 1, w - 2 * _edge + 3, 1, s[9])
                ..rect(_edge - 2, _edge + 1, 1, h - _edge - 1, s[9])
                ..rect(w - _edge + 1, _edge + 2, 1, h - _edge - 2, s[15])
                ..rect(_edge - 1, _edge + 2, w - 2 * _edge + 2, h, s[0])
                ..rect(
                  _edge,
                  _edge + 3,
                  w - 2 * _edge,
                  h - _edge - 3,
                  look.backgroundColor ?? c.face,
                )
                ..rect(_edge, _edge + 3, w - 2 * _edge - 1, 1, s[15])
                ..rect(_edge, _edge + 3, 1, h - _edge - 3, s[15]);
              // In a wider window its sides can be seen.
              if (grid.size(w) < room - 1) {
                canvas
                  ..rect(0, 0, 1, h, s[0])
                  ..rect(w - 1, 0, 1, h, s[0]);
              }
            },
            child: body,
          ),
          top: tab,
        ),
        if (title case final title?)
          PositionedDirectional(
            start: grid.size(13),
            top: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: onClose,
              child: MacOs9Paint(
                painter: (canvas) {
                  final s = c.shades;
                  // Its last rows lie over the edge of the sheet.
                  final w = canvas.width, h = canvas.height;
                  canvas
                    ..rect(1, 0, w - 2, h - 2, s[0])
                    ..rect(0, 2, w, h - 4, s[0])
                    ..rect(0, h - 2, 1, 1, s[0])
                    ..rect(w - 1, h - 2, 1, 1, s[0])
                    ..rect(2, 1, w - 4, h - 1, c.frame)
                    ..rect(1, 2, w - 2, h - 2, c.frame)
                    ..rect(2, 1, w - 4, 1, s[15])
                    ..rect(1, 2, 1, h - 2, s[15])
                    ..rect(w - 2, 3, 1, h - 5, s[9]);
                },
                child: SizedBox(
                  height: grid.size(tab + 2),
                  child: macOs9Padding(
                    context,
                    MacOs9Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        stripes(),
                        macOs9Padding(
                          context,
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: math.max(0, room - grid.size(120)),
                            ),
                            child: Semantics(
                              container: true,
                              header: true,
                              namesRoute: true,
                              child: macOs9Label(
                                title,
                                style: words,
                                color: look.foregroundColor ?? c.text,
                              ),
                            ),
                          ),
                          start: 8,
                          end: 8,
                        ),
                        stripes(),
                      ],
                    ),
                    start: 9,
                    end: 9,
                    bottom: 2,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('actions', actions.length))
      ..add(
        FlagProperty(
          'onClose',
          value: onClose != null,
          ifFalse: 'its tab does nothing',
        ),
      )
      ..add(
        FlagProperty(
          'fillsHeight',
          value: fillsHeight,
          ifTrue: 'fills the height',
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
