/// Sketch's dialogs, sheets, action sheets and toasts.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'icons.dart';
import 'parts/styled.dart';
import 'parts/words.dart';
import 'pencil.dart';
import 'route_theme.dart';
import 'theme.dart';

/// A dialog with a [title], [content] and buttons. Show it with
/// [showSketchDialog].
///
/// The buttons are side by side, or below each other when they don't fit. A
/// long [content] scrolls between the title and the buttons.
///
/// ```dart
/// SketchDialog(title: const Text('Remove this book?'), content: const Text('Its notes go with it.'), actions: [SketchButton(onPressed: cancel, child: const Text('Keep')), SketchButton.primary(isDestructiveAction: true, onPressed: remove, child: const Text('Remove'))])
/// ```
///
/// {@category Overlays}
class SketchDialog extends StatelessWidget {
  /// A dialog.
  const SketchDialog({
    super.key,
    this.title,
    this.content,
    this.actions = const [],
    this.style,
  });

  /// The title, usually a [Text].
  final Widget? title;

  /// The content below the title.
  final Widget? content;

  /// The buttons, the main one last.
  final List<Widget> actions;

  /// The style; it overrides [SketchThemeData.dialogStyle]. [showSketchDialog]
  /// reads `motion` from the theme only. `overlayColor`, `iconColor` and
  /// `iconSize` do nothing.
  ///
  /// Doesn't use `mouseCursor` and `motion`.
  final SketchStyle? style;

  /// The largest width of a dialog, unless its style sets one.
  static const double maxWidth = 440;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.dialogStyle], const {});
    final narrow = MediaQuery.widthOf(context) < 600;
    final room =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.fromLTRB(
          SketchSpacing.large,
          SketchSpacing.large,
          SketchSpacing.large,
          SketchSpacing.regular + 4,
        );
    // The frame's lines: what scrolls stays off them.
    final edge = EdgeInsets.only(
      top: math.min(3, room.top),
      bottom: math.min(3, room.bottom),
    );
    const box = Size(400, 240);
    return ConstrainedBox(
      constraints: sketchConstraints(layered, maxWidth: maxWidth),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        namesRoute: title == null ? true : null,
        label: title == null
            ? RawWidgetsLocalizations.of(context).dialogLabel
            : null,
        child: sketchLayers(
          layered,
          const {},
          SketchFrame(
            seed: sketchSeed('dialog${sketchStringOf(title) ?? ''}'),
            decoration: sketchDecoration(
              theme,
              layered,
              SketchDecoration(
                fill: c.raised,
                edge: c.textMuted,
                stroke: theme.stroke,
                wobbleScale: 1.1,
                drawnShadow: theme.shadow,
                radii: theme.radiiFor(
                  const RawCorners.all(RawCorner.large),
                  box,
                ),
              ),
              corners: const RawCorners.all(RawCorner.large),
              size: box,
            ),
            // Words longer than the screen scroll between the title and the
            // actions, with the app's one bar.
            child: Padding(
              padding: edge,
              child: RawScrollingBody(
                minChildHeight: sketchFieldRoom(context),
                padding: room - edge,
                top: title == null
                    ? null
                    : Padding(
                        padding: EdgeInsets.only(
                          bottom: content == null ? 0 : SketchSpacing.small,
                        ),
                        child: Semantics(
                          header: true,
                          namesRoute: true,
                          child: sketchSlotText(
                            title!,
                            style: theme.textTheme.title
                                .merge(layered.textStyle)
                                .copyWith(color: layered.foregroundColor),
                          ),
                        ),
                      ),
                bottom: actions.isEmpty
                    ? null
                    : Padding(
                        padding: const EdgeInsets.only(
                          top: SketchSpacing.large,
                        ),
                        child: RawActionBar(
                          spacing: SketchSpacing.small,
                          overflowSpacing: SketchSpacing.small,
                          expanded: narrow,
                          children: actions,
                        ),
                      ),
                child: DefaultTextStyle.merge(
                  style: theme.textTheme.body.copyWith(color: c.textMuted),
                  child: content ?? const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows a dialog over the page and completes with the value it is closed with.
///
/// Escape and going back close it. A press outside closes a dialog, but not an
/// alert ([isAlert]), unless you set [barrierDismissible]. It opens on the root
/// navigator.
///
/// ```dart
/// showSketchDialog<bool>(context: context, builder: (context) => const SketchDialog(title: Text('Remove this book?')))
/// ```
///
/// {@category Overlays}
Future<T?> showSketchDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool? barrierDismissible,
  bool isAlert = false,
}) {
  final theme = SketchTheme.of(context);
  final spring =
      sketchSpring(RawStyleOf([theme.dialogStyle], const {})) ??
      SketchMotion.of(context).panelSpring;
  final dressed = sketchRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawModalDialogRoute<T>(
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      isAlert: isAlert,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      builder: (context, details) => dressed(
        RawAboveKeyboard(
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(SketchSpacing.large),
                child: _LaidDown(
                  animation: details.animation,
                  child: Builder(builder: builder),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

// Paper laid on the page on the route's spring: down from 10 px above,
// turned a hair and straightening (SketchEffects.tilt), opaque within the
// first third. Under
// Reduce Motion the route fades it.
class _LaidDown extends StatelessWidget {
  const _LaidDown({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    child: child,
    builder: (context, child) {
      final t = animation.value;
      // The hair's turn is SketchEffects.tilt; without it the paper only
      // settles.
      final tilt = SketchTheme.of(context).effects.tilt;
      return Opacity(
        opacity: (t / 0.3).clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, -10 * (1 - t)),
          child: tilt
              ? Transform.rotate(angle: -0.012 * (1 - t), child: child)
              : child,
        ),
      );
    },
  );
}

class _SheetScroll extends InheritedWidget {
  const _SheetScroll({required this.controller, required super.child});

  final ScrollController controller;

  static ScrollController? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SheetScroll>()?.controller;

  @override
  bool updateShouldNotify(_SheetScroll old) => controller != old.controller;
}

class _AtTheFoot extends StatelessWidget {
  const _AtTheFoot({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    excludeFromSemantics: true,
    onTap: onTap,
    child: Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: onTap == null ? null : () {},
        child: child,
      ),
    ),
  );
}

/// A sheet with [child], an optional [title] and buttons at the bottom.
///
/// [showSketchBottomSheet] shows one over the page. Build one yourself for a
/// sheet that stays on a page.
///
/// ```dart
/// SketchSheet(title: const Text('Sort by'), onClose: close, child: choices)
/// ```
///
/// {@category Overlays}
class SketchSheet extends StatelessWidget {
  /// A sheet with [child].
  const SketchSheet({
    super.key,
    required this.child,
    this.title,
    this.onClose,
    this.footer = const [],
    this.style,
  });

  /// The content. It scrolls when it is too long.
  final Widget child;

  /// The title, usually a [Text].
  final Widget? title;

  /// Called by the close button; null shows no close button.
  final VoidCallback? onClose;

  /// Buttons at the bottom, the main one last.
  final List<Widget> footer;

  /// The style; it overrides [SketchThemeData.sheetStyle] and
  /// [SketchThemeData.dialogStyle]. [showSketchBottomSheet] reads `motion` from
  /// the theme only. `overlayColor`, `iconColor` and `iconSize` do nothing.
  ///
  /// Doesn't use `mouseCursor` and `motion`.
  final SketchStyle? style;

  /// The largest width of a sheet, unless its style sets one.
  static const double maxWidth = 560;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([
      style,
      theme.sheetStyle,
      theme.dialogStyle,
    ], const {});
    final media = MediaQuery.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final pad =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.fromLTRB(
          SketchSpacing.large,
          SketchSpacing.small,
          SketchSpacing.large,
          SketchSpacing.large,
        );
    const box = Size(400, 300);
    final dialog = RawBottomSheetRoute.isDialogOf(context);
    // Risen from the screen's bottom its paper runs off it, its bottom line out
    // of sight; one that a page keeps standing, and one with an outline of its
    // own, is drawn whole.
    final runsOff =
        !dialog &&
        _SheetScroll.of(context) != null &&
        layered.shape == null &&
        layered.borderRadius == null &&
        layered.corners == null;
    final foot = dialog ? RawCorner.large : RawCorner.none;
    final corners = RawCorners(
      topStart: RawCorner.large,
      topEnd: RawCorner.large,
      bottomStart: foot,
      bottomEnd: foot,
    );
    return ConstrainedBox(
      constraints: sketchConstraints(
        layered,
        maxWidth: maxWidth,
        maxHeight: media.size.height * 0.9,
      ),
      child: Semantics(
        explicitChildNodes: true,
        // The frame stands a hair under the sheet's top, so its line (its
        // wobble, its run past the corners) is drawn whole as it slides up.
        child: Padding(
          padding: const EdgeInsets.only(top: 3),
          child: sketchLayers(
            layered,
            const {},
            SketchFrame(
              seed: sketchSeed('sheet${sketchStringOf(title) ?? ''}'),
              extendBelow: runsOff ? 16 : 0,
              decoration: sketchDecoration(
                theme,
                layered,
                SketchDecoration(
                  fill: c.raised,
                  edge: c.textMuted,
                  stroke: theme.stroke,
                  wobbleScale: 1.1,
                  drawnShadow: theme.shadow,
                  radii: theme.radiiFor(corners, box),
                ),
                corners: corners,
                size: box,
              ),
              child: Padding(
                padding: EdgeInsets.only(bottom: media.padding.bottom),
                child: Stack(
                  children: [
                    RawScrollingBody(
                      controller: _SheetScroll.of(context),
                      minChildHeight: sketchFieldRoom(context) + pad.vertical,
                      top: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Room for the grip.
                          if (!dialog)
                            const SizedBox(height: SketchSpacing.regular),
                          if (title != null || onClose != null)
                            Padding(
                              padding: EdgeInsetsDirectional.fromSTEB(
                                SketchSpacing.large,
                                dialog
                                    ? SketchSpacing.regular
                                    : SketchSpacing.small,
                                SketchSpacing.regular,
                                0,
                              ),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: RawTapTargets.of(context)
                                      .touch
                                      .height,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: title == null
                                          ? const SizedBox()
                                          : Semantics(
                                              header: true,
                                              // A title wraps, as the dialog's
                                              // does.
                                              child: sketchSlotText(
                                                title!,
                                                maxLines: 3,
                                                overflow: TextOverflow.ellipsis,
                                                style: theme.textTheme.title
                                                    .merge(layered.textStyle)
                                                    .copyWith(
                                                      color: layered
                                                          .foregroundColor,
                                                    ),
                                              ),
                                            ),
                                    ),
                                    if (onClose != null)
                                      SketchIconButton(
                                        icon: sketchGlyph(
                                          context,
                                          RawGlyph.close,
                                        ),
                                        semanticLabel: words.closeButtonLabel,
                                        onPressed: onClose,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                      bottom: footer.isEmpty
                          ? null
                          : Padding(
                              padding: const EdgeInsets.fromLTRB(
                                SketchSpacing.large,
                                0,
                                SketchSpacing.large,
                                SketchSpacing.large,
                              ),
                              child: RawActionBar(
                                spacing: SketchSpacing.small,
                                overflowSpacing: SketchSpacing.small,
                                expanded: true,
                                children: footer,
                              ),
                            ),
                      child: Padding(padding: pad, child: child),
                    ),
                    // The grip: a short pencil stroke; after a key, the zigzag
                    // under it.
                    PositionedDirectional(
                      top: 0,
                      start: 0,
                      end: 0,
                      child: Center(
                        child: RawBottomSheetDragHandle(
                          builder: (context, states) => RawTapTargetPadding(
                            alignment: AlignmentDirectional.topCenter,
                            child: SizedBox(
                              width: 48,
                              height: 24,
                              child: Align(
                                alignment: Alignment.topCenter,
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: SketchScribble(
                                    shown: states.contains(WidgetState.focused),
                                    width: 36,
                                    seed: 0x6772,
                                    child: SizedBox(
                                      width: 36,
                                      height: 5,
                                      child: CustomPaint(
                                        painter: _GripPainter(
                                          color: c.textMuted,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// The grip: a short pencil stroke and a lighter second pass beside it.
class _GripPainter extends CustomPainter {
  const _GripPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = SketchRandom(0x6772);
    final first = Path();
    SketchPencil.stroke(
      first,
      r,
      Offset(1, size.height * 0.4),
      Offset(size.width - 1, size.height * 0.35),
      0.8,
      0,
    );
    final second = Path();
    SketchPencil.stroke(
      second,
      r,
      Offset(3, size.height * 0.75),
      Offset(size.width - 2, size.height * 0.8),
      0.8,
      0,
    );
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawPath(first, pen)
      ..drawPath(
        second,
        pen
          ..strokeWidth = 1.4
          ..color = color.withValues(alpha: color.a * 0.7),
      );
  }

  @override
  bool shouldRepaint(_GripPainter old) => old.color != color;
}

// Slides [builder]'s sheet up from the screen's foot on the app's root
// navigator: the page dims; a tap on the dim (unless [barrierDismissible]
// is false), Escape or a drag down closes it. In a window [dialogFrom] wide it
// stands in the middle.
Future<T?> _showSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  required double? dialogFrom,
  bool barrierDismissible = true,
  String? semanticLabel,
}) {
  final theme = SketchTheme.of(context);
  final spring =
      sketchSpring(RawStyleOf([theme.sheetStyle], const {})) ??
      SketchMotion.of(context).sheetSpring;
  final dressed = sketchRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawBottomSheetRoute<T>(
      // Clear of a phone's status bar, and over its navigation bar.
      useSafeArea: true,
      coversNavigationBar: true,
      dialogFrom: dialogFrom,
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      barrierColor: theme.colors.scrim,
      barrierDismissible: barrierDismissible,
      semanticLabel: semanticLabel,
      builder: (context, details) => dressed(
        _SheetScroll(
          controller: details.scrollController,
          child: _AtTheFoot(
            onTap: barrierDismissible ? details.close : null,
            child: Builder(builder: builder),
          ),
        ),
      ),
    ),
  );
}

/// The width of a window from which `SketchScaffold` shows its side navigation.
///
/// {@category Overlays}
const double sketchDeskWidth = 1024;

/// Shows a [SketchSheet] with the content of [builder] and completes with the
/// value it is closed with.
///
/// In a window at least [dialogFrom] wide it opens in the middle, as a dialog;
/// null always opens it at the bottom. The close button, Escape and a drag down
/// close it, and so does a press outside unless [barrierDismissible] is false.
/// It opens on the root navigator.
///
/// ```dart
/// showSketchBottomSheet(context: context, title: const Text('Sort by'), builder: (context) => choices)
/// ```
///
/// {@category Overlays}
Future<T?> showSketchBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> footer = const [],
  bool barrierDismissible = true,
  double? dialogFrom = 600,
  @Deprecated('Use dialogFrom: null.') bool dialogOnDesk = true,
}) {
  return _showSheet<T>(
    context: context,
    dialogFrom: dialogOnDesk ? dialogFrom : null,
    barrierDismissible: barrierDismissible,
    semanticLabel: sketchStringOf(title),
    builder: (context) => SketchSheet(
      title: title,
      footer: footer,
      onClose: () => Navigator.of(context).maybePop(),
      child: Builder(builder: builder),
    ),
  );
}

/// The side of the window that a side sheet comes from.
///
/// {@category Overlays}
typedef SketchSheetEdge = RawSheetEdge;

/// Shows the content of [builder] in a sheet at one side of the window, as high
/// as the window, and completes with the value it is closed with.
///
/// [edge] is the side, by default the end. The close button, a press outside,
/// Escape, going back and a drag towards that side close it.
///
/// ```dart
/// showSketchSideSheet<void>(context: context, title: const Text('Filters'), builder: (context) => filters)
/// ```
///
/// {@category Overlays}
Future<T?> showSketchSideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> footer = const [],
  SketchSheetEdge edge = SketchSheetEdge.end,
  double width = 400,
}) {
  final theme = SketchTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  final spring =
      sketchSpring(RawStyleOf([theme.sheetStyle], const {})) ??
      SketchMotion.of(context).sheetSpring;
  final dressed = sketchRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawSideSheetRoute<T>(
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      edge: edge,
      width: width,
      barrierColor: theme.colors.scrim,
      barrierLabel: words.modalBarrierDismissLabel,
      semanticLabel: sketchStringOf(title),
      builder: (context, details) => dressed(
        _SidePanel(
          details: details,
          title: title,
          footer: footer,
          builder: builder,
        ),
      ),
    ),
  );
}

class _SidePanel extends StatelessWidget {
  const _SidePanel({
    required this.details,
    required this.title,
    required this.footer,
    required this.builder,
  });

  final RawSideSheetDetails details;
  final Widget? title;
  final List<Widget> footer;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final pad = MediaQuery.paddingOf(context);
    // The theme's sheet style: its paper, the line down its inner edge, the
    // room round its content and its title's words.
    final layered = RawStyleOf([theme.sheetStyle], const {});
    final pen = layered.side;
    return Semantics(
      explicitChildNodes: true,
      child: ColoredBox(
        color: layered.backgroundColor ?? c.raised,
        child: SketchRule(
          color: pen?.style == BorderStyle.none
              ? const Color(0x00000000)
              : pen?.color ?? layered.sideColor ?? c.textMuted,
          width: pen?.width ?? theme.stroke,
          side: details.side == AxisDirection.left
              ? AxisDirection.right
              : AxisDirection.left,
          seed: 0x7364,
          child: Padding(
            padding: EdgeInsets.only(top: pad.top, bottom: pad.bottom),
            child: RawScrollingBody(
              minChildHeight: sketchFieldRoom(context),
              expand: true,
              top: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      24,
                      16,
                      12,
                      12,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: title == null
                              ? const SizedBox.shrink()
                              : Semantics(
                                  header: true,
                                  child: sketchSlotText(
                                    title!,
                                    style: theme.textTheme.title
                                        .merge(layered.textStyle)
                                        .copyWith(
                                          color:
                                              layered.foregroundColor ?? c.text,
                                        ),
                                  ),
                                ),
                        ),
                        SketchIconButton(
                          onPressed: details.close,
                          semanticLabel: words.closeButtonLabel,
                          icon: sketchGlyph(context, RawGlyph.close),
                        ),
                      ],
                    ),
                  ),
                  SketchRule(
                    color: c.hairline,
                    seed: 0x7368,
                    child: const SizedBox(height: 1),
                  ),
                ],
              ),
              bottom: footer.isEmpty
                  ? null
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SketchRule(
                          color: c.hairline,
                          seed: 0x7366,
                          child: const SizedBox(height: 1),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(SketchSpacing.regular),
                          child: Wrap(
                            alignment: WrapAlignment.end,
                            spacing: SketchSpacing.small,
                            runSpacing: SketchSpacing.small,
                            children: footer,
                          ),
                        ),
                      ],
                    ),
              child: Padding(
                padding: sketchPadding(
                  layered,
                  context,
                  const EdgeInsets.all(SketchSpacing.large),
                ),
                child: DefaultTextStyle(
                  style: theme.textTheme.body.copyWith(color: c.text),
                  child: Builder(builder: builder),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// An action of [showSketchActionSheet].
///
/// {@category Overlays}
@immutable
class SketchSheetAction<T> {
  /// An action with [label] that gives [value].
  const SketchSheetAction({
    required this.label,
    required this.value,
    this.icon,
    this.isDestructiveAction = false,
    this.enabled = true,
  });

  /// Its text.
  final String label;

  /// The value that [showSketchActionSheet] completes with when it is chosen.
  final T value;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it destroys something. Its button is then red.
  final bool isDestructiveAction;

  /// Whether it can be chosen.
  final bool enabled;
}

/// Shows a sheet with a button for each of [actions] and one to cancel, and
/// completes with the value of the chosen action, or null.
///
/// In a window at least [dialogFrom] wide it opens in the middle, as a dialog;
/// null always opens it at the bottom. [style] overrides
/// [SketchThemeData.actionSheetStyle] and uses the same properties as
/// [SketchSheet.style].
///
/// ```dart
/// showSketchActionSheet<String>(context: context, title: const Text('Middlemarch'), actions: const [SketchSheetAction(label: 'Move to shelf', value: 'move')])
/// ```
///
/// {@category Overlays}
Future<T?> showSketchActionSheet<T>({
  required BuildContext context,
  required List<SketchSheetAction<T>> actions,
  Widget? title,
  Widget? message,
  String? cancelLabel,
  SketchStyle? style,
  double? dialogFrom = 600,
}) {
  final words = RawWidgetsLocalizations.of(context);
  return _showSheet<T>(
    context: context,
    dialogFrom: dialogFrom,
    semanticLabel: sketchStringOf(title),
    builder: (context) => _ActionSheet<T>(
      title: title,
      message: message,
      actions: actions,
      cancelLabel: cancelLabel ?? words.cancelButtonLabel,
      style: style,
    ),
  );
}

class _ActionSheet<T> extends StatelessWidget {
  const _ActionSheet({
    required this.title,
    required this.message,
    required this.actions,
    required this.cancelLabel,
    required this.style,
  });

  final Widget? title;
  final Widget? message;
  final List<SketchSheetAction<T>> actions;
  final String cancelLabel;
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final navigator = Navigator.of(context);
    final own = style?.merge(theme.actionSheetStyle) ?? theme.actionSheetStyle;
    final layered = RawStyleOf([own], const {});
    return SketchSheet(
      style: own,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Semantics(
              header: true,
              child: sketchSlotText(
                title!,
                textAlign: TextAlign.center,
                style: theme.textTheme.title
                    .merge(layered.textStyle)
                    .copyWith(color: layered.foregroundColor ?? c.text),
              ),
            ),
          if (message != null) ...[
            const SizedBox(height: SketchSpacing.small),
            sketchSlotText(
              message!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall.copyWith(color: c.textMuted),
            ),
          ],
          if (title != null || message != null)
            const SizedBox(height: SketchSpacing.large),
          for (final (i, a) in actions.indexed) ...[
            if (i > 0) const SizedBox(height: SketchSpacing.small),
            SketchButton(
              expand: true,
              icon: a.icon,
              isDestructiveAction: a.isDestructiveAction,
              onPressed: a.enabled ? () => navigator.pop<T>(a.value) : null,
              child: Text(a.label),
            ),
          ],
          const SizedBox(height: SketchSpacing.regular),
          SketchRule(
            color: c.hairline,
            seed: 0x6173,
            child: const SizedBox(height: 1),
          ),
          const SizedBox(height: SketchSpacing.small),
          SketchButton.text(
            expand: true,
            onPressed: () => navigator.pop(),
            child: Text(cancelLabel),
          ),
        ],
      ),
    );
  }
}

/// Shows toasts over [child]: short messages at the bottom of the screen.
/// `SketchHost` has one already; without it, put this one below the
/// [SketchTheme]. Call [showSketchToast] to show a toast.
///
/// ```dart
/// SketchToaster(child: app)
/// ```
///
/// {@category Overlays}
class SketchToaster extends StatelessWidget {
  /// Shows toasts over [child].
  const SketchToaster({super.key, required this.child, this.style});

  /// The app.
  final Widget child;

  /// The style; it overrides [SketchThemeData.toastStyle]. `overlayColor` does
  /// nothing. A toast is at most 440 wide by default.
  ///
  /// Doesn't use `mouseCursor`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final layered = RawStyleOf([
      style,
      SketchTheme.of(context).toastStyle,
    ], const {});
    final spring =
        sketchSpring(layered) ?? SketchMotion.of(context).panelSpring;
    return RawToaster(
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      constraints: BoxConstraints(
        maxWidth: layered.fixedSize?.width ?? layered.maximumSize?.width ?? 440,
      ),
      gap: SketchSpacing.medium,
      toastBuilder: (context, details) => _Toast(details, style),
      child: child,
    );
  }
}

class _Toast extends StatelessWidget {
  const _Toast(this.details, this.style);

  final RawToastDetails details;
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final t = details.toast;
    final layered = RawStyleOf([style, theme.toastStyle], const {});
    final ink = layered.foregroundColor ?? c.text;
    const box = Size(400, 56);
    final words = RawWidgetsLocalizations.of(context);
    final action = c.accent;
    final opacity = details.animation.drive(
      Animatable<double>.fromCallback((v) => v.clamp(0.0, 1.0)),
    );
    return FadeTransition(
      opacity: opacity,
      child: Semantics(
        liveRegion: true,
        container: true,
        child: SketchScribble(
          // The toast region reached by F6: the zigzag along its foot.
          shown: details.focused,
          width: 40,
          gap: 3,
          seed: 0x746f,
          child: sketchSized(
            layered,
            sketchLayers(
              layered,
              const {},
              SketchFrame(
                seed: sketchSeed('toast${t.message}'),
                decoration: sketchDecoration(
                  theme,
                  layered,
                  SketchDecoration(
                    fill: c.raised,
                    edge: c.textMuted,
                    stroke: theme.stroke,
                    wobbleScale: 1.1,
                    drawnShadow: theme.shadow,
                    radii: theme.radiiFor(
                      const RawCorners.all(RawCorner.medium),
                      box,
                    ),
                  ),
                  corners: const RawCorners.all(RawCorner.medium),
                  size: box,
                ),
                child: Padding(
                  padding: sketchPadding(
                    layered,
                    context,
                    const EdgeInsetsDirectional.fromSTEB(
                      SketchSpacing.regular,
                      SketchSpacing.tight,
                      SketchSpacing.tight,
                      SketchSpacing.tight,
                    ),
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Row(
                      children: [
                        // The action stands on the line of the words, and in the middle of
                        // several.
                        Expanded(
                          child: Row(
                            crossAxisAlignment:
                                t.title == null && !t.message.contains('\n')
                                ? CrossAxisAlignment.baseline
                                : CrossAxisAlignment.center,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: SketchSpacing.small,
                                  ),
                                  child: _MidLine(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (t.title != null)
                                          Text(
                                            t.title!,
                                            style: theme.textTheme.label
                                                .merge(layered.textStyle)
                                                .copyWith(color: ink),
                                          ),
                                        Text(
                                          t.message,
                                          style: theme.textTheme.body
                                              .copyWith(color: ink)
                                              .merge(layered.textStyle),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              if (t.actionLabel != null &&
                                  details.runAction != null) ...[
                                const SizedBox(width: SketchSpacing.small),
                                SketchButton.text(
                                  onPressed: details.runAction!,
                                  style: RawStyle(
                                    foregroundColor: WidgetStatePropertyAll(
                                      action,
                                    ),
                                  ),
                                  child: Text(t.actionLabel!),
                                ),
                              ],
                            ],
                          ),
                        ),
                        SketchIconButton(
                          icon: sketchGlyph(
                            context,
                            RawGlyph.close,
                            size: layered.iconSize ?? 18,
                            color: layered.iconColor ?? ink,
                          ),
                          semanticLabel: words.closeButtonLabel,
                          onPressed: details.dismiss,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The text of a toast, which its button lines up with.
class _MidLine extends SingleChildRenderObjectWidget {
  const _MidLine({required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMidLine();
}

class _RenderMidLine extends RenderProxyBox {
  /// How far the middle of a text of [height] is below the middle of its first
  /// line.
  double _down(double height) =>
      (height - child!.getMinIntrinsicHeight(double.infinity)) / 2;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final first = super.computeDistanceToActualBaseline(baseline);
    return first == null ? null : first + _down(size.height);
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final first = super.computeDryBaseline(constraints, baseline);
    return first == null
        ? null
        : first + _down(getDryLayout(constraints).height);
  }
}

/// Shows [message] in a toast at the bottom, with an optional button, such as
/// "Undo". It needs a [SketchToaster] above it.
///
/// It goes away after [duration], but with a button not before 10 seconds; null
/// keeps it until it is closed.
///
/// ```dart
/// showSketchToast(context, 'Added to your shelf', actionLabel: 'Undo', onAction: undo)
/// ```
///
/// {@category Feedback}
RawToastController showSketchToast(
  BuildContext context,
  String message, {
  String? title,
  String? actionLabel,
  VoidCallback? onAction,
  Duration? duration = const Duration(seconds: 4),
}) => RawToaster.of(context).show(
  RawToast(
    message: message,
    title: title,
    actionLabel: actionLabel,
    onAction: onAction,
    duration: actionLabel != null && duration != null && duration < _withAction
        ? _withAction
        : duration,
  ),
);

/// How long a toast with a button stays at least.
const Duration _withAction = Duration(seconds: 10);
