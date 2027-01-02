import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'defaults.dart';
import 'dim.dart';
import 'icon.dart';
import 'icon_button.dart';
import 'title_bar.dart';
import 'unroll.dart';

/// Opens a [Win95Sheet] at the bottom of the screen and returns what it is closed
/// with.
///
/// The page behind it is dimmed. A drag down, a tap beside it, Escape and its
/// close button close it with null. In a window at least 600 wide it is a dialog
/// in the middle.
///
/// With [snapSizes], such as `[0.5, 1]`, it rests at these shares of the screen's
/// height, and the user drags it from one to the other; null makes it as high as
/// its content.
///
/// ```dart
/// final days = await showWin95BottomSheet<DateTimeRange>(
///   context: context,
///   title: const Text('Choose days'),
///   actions: [
///     Win95Button(isDefault: true, onPressed: choose, child: const Text('OK')),
///   ],
///   builder: (context) => const Days(),
/// );
/// ```
///
/// {@category Windows}
Future<T?> showWin95BottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> actions = const [],
  List<double>? snapSizes,
  bool barrierDismissible = true,
  bool showCloseButton = true,
  String? semanticLabel,
  Win95Style? style,
}) {
  return Navigator.of(context, rootNavigator: true).push<T>(
    win95SheetRoute<T>(
      context: context,
      builder: builder,
      title: title,
      actions: actions,
      snapSizes: snapSizes,
      barrierDismissible: barrierDismissible,
      showCloseButton: showCloseButton,
      semanticLabel: semanticLabel,
      style: style,
    ),
  );
}

/// The route of [showWin95BottomSheet], for what pushes it itself.
RawBottomSheetRoute<T> win95SheetRoute<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> actions = const [],
  List<double>? snapSizes,
  bool barrierDismissible = true,
  bool showCloseButton = true,
  String? semanticLabel,
  Win95Style? style,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return RawBottomSheetRoute<T>(
    snapSizes: snapSizes,
    useSafeArea: true,
    coversNavigationBar: true,
    dialogFrom: 600,
    constraints: const BoxConstraints(maxWidth: 560),
    motion: win95MotionOf(context),
    closeMotion: RawMotion.none,
    transitionBuilder: (context, _, _, child) => child,
    barrierDismissible: barrierDismissible,
    barrierBuilder: (context, animation) =>
        themes.wrap(Win95Dim(animation: animation)),
    semanticLabel: semanticLabel,
    builder: (context, details) => themes.wrap(
      Win95Sheet(
        title: title,
        actions: actions,
        onClose: showCloseButton ? details.close : null,
        scrollController: details.scrollController,
        fillsHeight: details.snapSizes.isNotEmpty && !details.isDialog,
        style: style,
        child: Builder(builder: builder),
      ),
    ),
  );
}

/// What [showWin95BottomSheet] opens: a title bar, a content that scrolls and
/// buttons. Use it by itself in a route of your own.
///
/// {@category Windows}
class Win95Sheet extends StatelessWidget {
  /// A sheet with [child].
  const Win95Sheet({
    super.key,
    this.title,
    this.actions = const [],
    this.onClose,
    this.scrollController,
    this.fillsHeight = false,
    this.style,
    required this.child,
  });

  /// The title, usually a [Text]; null for no title bar, when there is no close
  /// button either.
  final Widget? title;

  /// The buttons below the content, usually [Win95Button]s.
  final List<Widget> actions;

  /// Called when the close button is pressed; null for no such button.
  final VoidCallback? onClose;

  /// Scrolls the content: that of the route, so that a drag moves the sheet.
  final ScrollController? scrollController;

  /// Whether it takes all the height it gets, and not only that of its content.
  final bool fillsHeight;

  /// Its style, over [Win95ThemeData.sheetStyle].
  ///
  /// Uses only `backgroundColor` and, for the title, `textStyle`.
  final Win95Style? style;

  /// The content. It can be a list that scrolls itself.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final touched = Win95Theme.isTouched(context);
    final isDialog = RawBottomSheetRoute.isDialogOf(context);
    final layers = [style, theme.sheetStyle];
    final look = Win95StyleOf(layers, const {});
    final gap = grid.size(touched ? 8 : 6);
    final (side, above, below) = touched ? (10, 12, 10) : (6, 7, 7);
    final edge = touched && !isDialog ? 0 : 3;
    final inset = isDialog ? 0.0 : MediaQuery.paddingOf(context).bottom;
    Widget body = RawScrollingBody(
      // A field with its label.
      minChildHeight: MediaQuery.textScalerOf(context).scale(44) + 28,
      childMayScroll: true,
      controller: scrollController,
      expand: fillsHeight,
      padding: EdgeInsets.fromLTRB(
        grid.size(side),
        grid.size(above),
        grid.size(side),
        grid.size(math.max(below, edge + grid.ceil(inset))),
      ),
      bottom: actions.isEmpty
          ? null
          : Padding(
              padding: EdgeInsets.only(top: grid.size(touched ? 12 : 7)),
              child: RawWrap(
                alignment: WrapAlignment.end,
                spacing: gap,
                runSpacing: gap,
                children: actions,
              ),
            ),
      child: child,
    );
    body = MediaQuery.removePadding(
      context: context,
      removeBottom: true,
      child: DefaultTextStyle(
        style: theme.textTheme.body.copyWith(color: c.text),
        child: body,
      ),
    );
    final Widget sheet;
    if (isDialog || !touched) {
      sheet = Win95Frame(
        title: title ?? const SizedBox.shrink(),
        buttons: [
          if (onClose != null) Win95TitleButton.close(onPressed: onClose),
        ],
        isActive: ModalRoute.isCurrentOf(context) ?? true,
        border: 3,
        layers: layers,
        namesRoute: title != null,
        child: body,
      );
    } else {
      final hasBar = title != null || onClose != null;
      sheet = Win95Paint(
        painter: (canvas) => canvas
          ..rect(
            0,
            0,
            canvas.width,
            canvas.height,
            look.backgroundColor ?? c.face,
          )
          ..rect(0, 1, canvas.width, 1, c.light),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasBar)
              win95Padding(
                context,
                _SheetBar(
                  title: title,
                  onClose: onClose,
                  words: look.text(theme.textTheme.heading),
                ),
                start: 3,
                top: 4,
                end: 3,
              ),
            Flexible(
              fit: fillsHeight ? FlexFit.tight : FlexFit.loose,
              child: body,
            ),
          ],
        ),
      );
    }
    return Win95Defaults(isDialog: true, child: sheet);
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
          ifFalse: 'no close button',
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
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

// The title bar of a sheet on a phone.
class _SheetBar extends StatelessWidget {
  const _SheetBar({
    required this.title,
    required this.onClose,
    required this.words,
  });

  final Widget? title;
  final VoidCallback? onClose;
  final TextStyle words;

  @override
  Widget build(BuildContext context) {
    final c = Win95Theme.of(context).colors;
    final grid = Win95Grid.of(context);
    final line = win95LineOf(context, words);
    final height = math.max(34, line + 8);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Semantics(
          header: true,
          namesRoute: title == null ? null : true,
          child: Win95Paint(
            painter: (canvas) => win95TitleGround(
              canvas,
              c.title,
              win95IsLate(context) ? c.titleEnd : c.title,
              canvas.width,
            ),
            child: SizedBox(
              height: grid.size(height),
              width: double.infinity,
              child: title == null
                  ? null
                  : win95Padding(
                      context,
                      win95Label(
                        context,
                        title!,
                        style: words,
                        color: c.onTitle,
                        alignment: AlignmentDirectional.topStart,
                      ),
                      start: 11,
                      top: (height - line) ~/ 2,
                      end: onClose == null ? 11 : 44,
                    ),
            ),
          ),
        ),
        if (onClose != null)
          // The button is drawn in the middle of the area for a finger.
          PositionedDirectional(
            top: grid.size((height - 40) ~/ 2),
            end: grid.size(1),
            child: Win95IconButton(
              icon: const Win95Icon(Win95Icons.close),
              semanticLabel: RawWidgetsLocalizations.of(context)
                  .closeButtonLabel,
              onPressed: onClose,
            ),
          ),
      ],
    );
  }
}
