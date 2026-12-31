import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/content.dart';
import '../../parts/corners.dart';
import '../../parts/dialog_actions.dart';
import '../../parts/menu_row.dart';
import '../../parts/paint.dart';
import '../../parts/route_theme.dart';
import '../../parts/spring.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../icon-button/icon_button.dart';
import '../../knobs.dart' show civicSpringOf;
import '../../parts/glyph_slot.dart';

/// The colour behind a sheet.
Color _scrim(CivicThemeData t) => t.isDark
    ? const Color(0xFF000000).withValues(alpha: 0.85)
    : const Color(0xFF0C1116).withValues(alpha: 0.6);

/// Opens a sheet at the bottom of the screen, for a short task such as a filter. Returns what it is closed with; null
/// when the user closes it another way.
///
/// In a window of [dialogFrom] or wider it is a dialog in the middle; null keeps it at the bottom.
///
/// With [snapSizes], fractions of the screen's height, it stops at each size when it is dragged. With [isDismissible]
/// false only its own buttons close it, and it has no close button.
///
/// [enableDrag] is whether it can be dragged; it then has a handle at its top. [showClose] is whether it has a close
/// button.
///
/// ```dart
/// showCivicBottomSheet<void>(
///   context: context,
///   title: Text('Filter applications'),
///   builder: (context) => const Text('Status'),
///   actions: [CivicButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Show applications'))],
/// );
/// ```
///
/// [style] is over [CivicThemeData.sheetStyle] and uses only `backgroundColor`, `foregroundColor`, `sideColor`,
/// `shape`, `borderRadius`, `corners`, `padding`, `textStyle` and `shadows`.
Future<T?> showCivicBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> actions = const [],
  List<double>? snapSizes,
  double? initialSize,
  bool isDismissible = true,
  bool enableDrag = true,
  bool showClose = true,
  bool useRootNavigator = true,
  String? semanticLabel,
  CivicStyle? style,
  double? dialogFrom = 600,
}) {
  final t = CivicTheme.of(context);
  final dressed = civicRouteTheme(context, rootNavigator: useRootNavigator);
  return Navigator.of(context, rootNavigator: useRootNavigator).push(
    RawBottomSheetRoute<T>(
      // Over the navigation bar, as on every phone.
      coversNavigationBar: true,
      dialogFrom: dialogFrom,
      motion: RawMotion.spring(
        dampingRatio: civicSpringOf(context.civicTheme.motion.panel)
            .dampingRatio,
        stiffness: civicSpringOf(context.civicTheme.motion.panel).stiffness,
      ),
      snapSizes: snapSizes,
      initialSize: initialSize,
      enableDrag: enableDrag,
      useSafeArea: true,
      barrierDismissible: isDismissible,
      barrierColor: _scrim(t),
      semanticLabel: semanticLabel ?? civicTextOf(title),
      builder: (sheetContext, details) => dressed(
        PopScope<T>(
          canPop: isDismissible,
          child: _BottomPanel(
            title: title,
            actions: actions,
            grabber: enableDrag,
            close: showClose && isDismissible ? details.close : null,
            scrollController: details.scrollController,
            fills: snapSizes != null && snapSizes.isNotEmpty,
            style: style,
            child: Builder(builder: builder),
          ),
        ),
      ),
    ),
  );
}

/// Opens a sheet at the side of the page, such as for the filters of a list. Returns what it is closed with; null when
/// the user closes it another way.
///
/// It is [width] wide; in a window below 600 it is almost as wide as the screen. On a phone, [showCivicBottomSheet] is
/// easier to reach.
///
/// [isDismissible] is whether a press outside and Escape close it.
///
/// ```dart
/// showCivicSideSheet<void>(
///   context: context,
///   title: Text('Filter applications'),
///   builder: (context) => const Text('Status'),
/// );
/// ```
///
/// [style] is over [CivicThemeData.sheetStyle] and uses only `backgroundColor`, `foregroundColor`, `sideColor`,
/// `padding` and `textStyle`.
Future<T?> showCivicSideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> actions = const [],
  RawSheetEdge edge = RawSheetEdge.end,
  double width = 400,
  bool isDismissible = true,
  bool useRootNavigator = true,
  String? semanticLabel,
  CivicStyle? style,
}) {
  final t = CivicTheme.of(context);
  final phone =
      (MediaQuery.maybeSizeOf(context)?.width ?? CivicLayout.medium) <
      CivicLayout.medium;
  final dressed = civicRouteTheme(context, rootNavigator: useRootNavigator);
  return Navigator.of(context, rootNavigator: useRootNavigator).push(
    RawSideSheetRoute<T>(
      motion: RawMotion.spring(
        dampingRatio: civicSpringOf(context.civicTheme.motion.panel)
            .dampingRatio,
        stiffness: civicSpringOf(context.civicTheme.motion.panel).stiffness,
      ),
      edge: edge,
      width: phone ? double.infinity : width,
      barrierDismissible: isDismissible,
      barrierColor: _scrim(t),
      semanticLabel: semanticLabel ?? civicTextOf(title),
      builder: (sheetContext, info) => dressed(
        PopScope<T>(
          canPop: isDismissible,
          child: _SidePanel(
            title: title,
            actions: actions,
            close: info.close,
            left: info.side == AxisDirection.left,
            style: style,
            child: Builder(builder: builder),
          ),
        ),
      ),
    ),
  );
}

/// An action of [showCivicActionSheet].
///
/// ```dart
/// CivicActionSheetAction(value: 'withdraw', label: 'Withdraw application', isDestructiveAction: true)
/// ```
@immutable
class CivicActionSheetAction<T> {
  /// An action with [label] that returns [value].
  const CivicActionSheetAction({
    required this.value,
    required this.label,
    this.labelWidget,
    this.icon,
    this.isDestructiveAction = false,
    this.enabled = true,
  });

  /// The value that [showCivicActionSheet] returns for it.
  final T value;

  /// The label.
  final String label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? labelWidget;

  /// An icon before the label.
  final Widget? icon;

  /// Whether the action is destructive, such as deleting. Its text is then red.
  final bool isDestructiveAction;

  /// Whether it can be pressed.
  final bool enabled;
}

/// Opens a sheet with [actions] for one thing, such as a document, and a cancel button. Returns the value of the
/// pressed action; null when the user cancels.
///
/// Put the actions on a page too. In a window of [dialogFrom] or wider it is a dialog in the middle.
///
/// ```dart
/// final action = await showCivicActionSheet<String>(
///   context: context,
///   title: Text('Application BRM-4821-K'),
///   actions: const [
///     CivicActionSheetAction(value: 'print', label: 'Print your answers'),
///     CivicActionSheetAction(value: 'withdraw', label: 'Withdraw application', isDestructiveAction: true),
///   ],
/// );
/// ```
///
/// [style] is over [CivicThemeData.sheetStyle] and uses only `backgroundColor`, `foregroundColor`, `sideColor`,
/// `shape`, `borderRadius`, `corners`, `padding`, `textStyle` and `shadows`.
Future<T?> showCivicActionSheet<T>({
  required BuildContext context,
  required List<CivicActionSheetAction<T>> actions,
  Widget? title,
  Widget? message,
  String? cancelLabel,
  bool useRootNavigator = true,
  CivicStyle? style,
  double? dialogFrom = 600,
}) => showCivicBottomSheet<T>(
  context: context,
  dialogFrom: dialogFrom,
  title: title,
  showClose: false,
  useRootNavigator: useRootNavigator,
  semanticLabel: civicTextOf(title),
  style: style,
  actions: [
    Builder(
      builder: (context) => CivicButton.secondary(
        expand: true,
        onPressed: () => Navigator.of(context).pop(),
        child: Text(
          cancelLabel ?? RawWidgetsLocalizations.of(context).cancelButtonLabel,
        ),
      ),
    ),
  ],
  builder: (sheetContext) => _ActionList<T>(
    actions: actions,
    message: message,
    onSelected: (value) => Navigator.of(sheetContext).pop(value),
  ),
);

class _ActionList<T> extends StatelessWidget {
  const _ActionList({
    required this.actions,
    required this.message,
    required this.onSelected,
  });

  final List<CivicActionSheetAction<T>> actions;
  final Widget? message;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final glyphs = actions.any((a) => a.icon != null);
    final words = message;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (words != null)
          Padding(
            padding: const EdgeInsets.only(bottom: CivicSpacing.s12),
            child: civicText(words, text.body.copyWith(color: t.textSecondary)),
          ),
        // The rows reach the sheet's edges, as a menu's reach its panel's.
        _Bleed(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final a in actions)
                RawButton(
                  onPressed: a.enabled ? () => onSelected(a.value) : null,
                  semanticLabel: a.label,
                  excludeSemantics: true,
                  mouseCursor: a.enabled
                      ? SystemMouseCursors.click
                      : SystemMouseCursors.basic,
                  builder: (context, states, _) => CivicMenuRow(
                    label: a.label,
                    labelWidget: a.labelWidget,
                    states: states,
                    icon: a.icon,
                    glyphColumn: glyphs,
                    destructive: a.isDestructiveAction,
                    // Its words start with the title's.
                    inset: _margin(context) - _hairline,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Lets [child] reach the sides of the sheet.
class _Bleed extends StatelessWidget {
  const _Bleed({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reach = _margin(context) - _hairline;
    return LayoutBuilder(
      builder: (context, box) => OverflowBox(
        minWidth: box.maxWidth + 2 * reach,
        maxWidth: box.maxWidth + 2 * reach,
        // As tall as its rows: a sheet's content is measured by them.
        fit: OverflowBoxFit.deferToChild,
        child: child,
      ),
    );
  }
}

/// The width of the sheet's border.
const double _hairline = 1;

/// The space at the sides of a sheet.
double _margin(BuildContext context) =>
    (MediaQuery.maybeSizeOf(context)?.width ?? 0) < CivicLayout.medium
    ? CivicSpacing.s16
    : CivicSpacing.s24;

/// The title with the close button.
class _Head extends StatelessWidget {
  const _Head({required this.title, required this.close, required this.so});

  final Widget? title;
  final VoidCallback? close;
  final RawStyleOf so;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final heading = title;
    final shut = close;
    if (heading == null && shut == null) return const SizedBox.shrink();
    final words = RawWidgetsLocalizations.of(context).closeButtonLabel;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: heading == null
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(top: CivicSpacing.s8),
                  child: Semantics(
                    header: true,
                    child: civicText(
                      heading,
                      text.headingM
                          .merge(so.textStyle)
                          .copyWith(color: so.foregroundColor ?? t.textPrimary),
                    ),
                  ),
                ),
        ),
        if (shut != null)
          // Its corner meets the sheet's margin, so the glyph lines up with
          // the content's end.
          Transform.translate(
            offset: Offset(
              Directionality.of(context) == TextDirection.rtl
                  ? -CivicSpacing.s12
                  : CivicSpacing.s12,
              0,
            ),
            child: CivicIconButton(
              icon: const CivicGlyph(RawGlyph.close),
              semanticLabel: words,
              tooltip: words,
              onPressed: shut,
            ),
          ),
      ],
    );
  }
}

/// The buttons at the bottom of a sheet.
class _Foot extends StatelessWidget {
  const _Foot({required this.actions, required this.margin});

  final List<Widget> actions;
  final double margin;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: t.rule)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          margin,
          CivicSpacing.s16,
          margin,
          CivicSpacing.s16,
        ),
        child: CivicDialogActions(actions: actions),
      ),
    );
  }
}

class _BottomPanel extends StatelessWidget {
  const _BottomPanel({
    required this.title,
    required this.actions,
    required this.grabber,
    required this.close,
    required this.scrollController,
    required this.fills,
    required this.style,
    required this.child,
  });

  final Widget? title;
  final List<Widget> actions;
  final bool grabber;
  final VoidCallback? close;
  final ScrollController scrollController;
  final bool fills;
  final CivicStyle? style;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf([style, t.sheetStyle], const {});
    final margin = _margin(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    final dialog = RawBottomSheetRoute.isDialogOf(context);
    // Its top corners a card's; its foot stands on the screen's edge, and a
    // dialog's is round as its top.
    final foot = dialog ? RawCorner.medium : RawCorner.none;
    final shape = civicShapeOf(
      t,
      so,
      RawCorners.only(
        topStart: RawCorner.medium,
        topEnd: RawCorner.medium,
        bottomStart: foot,
        bottomEnd: foot,
      ),
      bottom: dialog,
    );
    final face = so.backgroundColor ?? t.background;
    final sheet = DecoratedBox(
      decoration: civicFloating(
        color: face,
        hairline: so.sideColor ?? t.floatingEdge,
        dark: t.isDark,
        shape: shape,
        shadows: so.shadows,
        atBottom: !dialog,
      ),
      child: ClipPath.shape(
        shape: shape,
        child: RawScrollingBody(
          controller: scrollController,
          // A dialog is as tall as what it holds.
          expand: fills && !dialog,
          minChildHeight: civicFieldRoom(context),
          top: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (grabber && !dialog)
                const Center(child: _Grabber())
              else
                const SizedBox(height: CivicSpacing.s16),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: margin),
                child: _Head(title: title, close: close, so: so),
              ),
            ],
          ),
          bottom: actions.isEmpty
              ? null
              : Padding(
                  padding: EdgeInsets.only(bottom: bottom),
                  child: _Foot(actions: actions, margin: margin),
                ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              so.padding(Directionality.of(context))?.left ?? margin,
              CivicSpacing.s16,
              so.padding(Directionality.of(context))?.right ?? margin,
              actions.isEmpty ? CivicSpacing.s24 + bottom : 24,
            ),
            child: DefaultTextStyle(
              style: context.civicText.body.copyWith(color: t.textPrimary),
              child: child,
            ),
          ),
        ),
      ),
    );
    return Align(
      alignment: Alignment.bottomCenter,
      // As tall as the sheet: a press over it is a press on the scrim.
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: context.civicTheme.measure),
        child: sheet,
      ),
    );
  }
}

/// The handle to drag the sheet, which is also a button to change its size.
class _Grabber extends StatelessWidget {
  const _Grabber();

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    return RawBottomSheetDragHandle(
      // The keyboard's focus lays the yellow plate round the rule, which
      // turns to the ink bar.
      builder: (context, states) => CivicSpringValue(
        value: states.contains(WidgetState.focused) ? 1 : 0,
        role: CivicMotionRole.focus,
        effects: true,
        builder: (context, focus, _) => SizedBox(
          width: CivicMetrics.controlHeight * 2,
          height: CivicSpacing.s24,
          child: Center(
            child: DecoratedBox(
              decoration: RawBoxDecoration(
                color: Color.lerp(t.rule, t.focusBar, focus),
                borderRadius: BorderRadius.circular(
                  t.shapeScheme.corners.extraSmall,
                ),
                boxShadow: [
                  BoxShadow(
                    color: t.focus.withValues(alpha: focus),
                    spreadRadius: 6 * focus,
                  ),
                ],
              ),
              child: const SizedBox(width: 40, height: 4),
            ),
          ),
        ),
      ),
    );
  }
}

class _SidePanel extends StatelessWidget {
  const _SidePanel({
    required this.title,
    required this.actions,
    required this.close,
    required this.left,
    required this.style,
    required this.child,
  });

  final Widget? title;
  final List<Widget> actions;
  final VoidCallback close;
  final bool left;
  final CivicStyle? style;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf([style, t.sheetStyle], const {});
    final padding = MediaQuery.paddingOf(context);
    const margin = CivicSpacing.s24;
    final hairline = BorderSide(color: so.sideColor ?? t.rule);
    return DecoratedBox(
      decoration: RawBoxDecoration(
        color: so.backgroundColor ?? t.background,
        border: Border(
          right: left ? hairline : BorderSide.none,
          left: left ? BorderSide.none : hairline,
        ),
        boxShadow: [
          BoxShadow(
            color: Color(t.isDark ? 0x99000000 : 0x2E0C1116),
            blurRadius: 24,
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.only(top: padding.top, bottom: padding.bottom),
        child: RawScrollingBody(
          minChildHeight: civicFieldRoom(context),
          expand: true,
          top: Padding(
            padding: const EdgeInsets.fromLTRB(
              margin,
              CivicSpacing.s16,
              margin,
              0,
            ),
            child: _Head(title: title, close: close, so: so),
          ),
          bottom: actions.isEmpty
              ? null
              : _Foot(actions: actions, margin: margin),
          child: Padding(
            padding:
                so.padding(Directionality.of(context)) ??
                const EdgeInsets.fromLTRB(
                  margin,
                  CivicSpacing.s16,
                  margin,
                  CivicSpacing.s24,
                ),
            child: DefaultTextStyle(
              style: context.civicText.body.copyWith(color: t.textPrimary),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
