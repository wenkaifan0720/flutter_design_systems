/// What Sketch lays over a page: a dialog (a sheet of paper laid on the
/// notebook, a darker pencil drawn round it, the page dimmed under it), a
/// sheet (paper sliding up from the foot) and a toast (a note at the foot).
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'icons.dart';
import 'parts/styled.dart';
import 'parts/words.dart';
import 'pencil.dart';
import 'theme.dart';

/// A dialog: paper laid over the page, a darker pencil drawn round it,
/// with a [title] in the hand, its [content] and its [actions] at the
/// foot. Below 600 wide the actions share the row; wider they stand at its
/// end; when they do not fit they stack, the main one on top.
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

  /// The dialog's question or name, in the hand (a [Text] takes the title
  /// style).
  final Widget? title;

  /// What it says; longer than the screen, it scrolls between the title
  /// and the actions.
  final Widget? content;

  /// Its keys, the main one last.
  final List<Widget> actions;

  /// Overrides, over [SketchThemeData.dialogStyle]: its paper
  /// ([RawStyle.backgroundColor]), its line ([RawStyle.side], else [RawStyle.sideColor]),
  /// its outline ([RawStyle.shape], [RawStyle.borderRadius] or
  /// [RawStyle.corners], each corner's step), [RawStyle.shadows], the space
  /// inside ([RawStyle.padding]), the title's text ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]), its size ([RawStyle.minimumSize],
  /// [RawStyle.maximumSize], [RawStyle.fixedSize]; [maxWidth] at most of
  /// its own) and what stands under and over it
  /// ([RawStyle.backgroundBuilder], [RawStyle.foregroundBuilder]); the
  /// theme's [RawStyle.motion] is the spring [showSketchDialog] lays it down
  /// on. `overlay`, `iconColor` and `iconSize` don't apply: the paper is
  /// not a key and holds no glyph of its own.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  /// The widest a dialog stands.
  static const double maxWidth = 440;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.dialogStyle], const {});
    final narrow = MediaQuery.widthOf(context) < 600;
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
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  const EdgeInsets.fromLTRB(
                    SketchSpacing.large,
                    SketchSpacing.large,
                    SketchSpacing.large,
                    SketchSpacing.regular + 4,
                  ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (title != null)
                    Semantics(
                      header: true,
                      namesRoute: true,
                      child: sketchSlotText(
                        title!,
                        style: theme.textTheme.title
                            .merge(layered.textStyle)
                            .copyWith(color: layered.foregroundColor),
                      ),
                    ),
                  if (content != null) ...[
                    if (title != null)
                      const SizedBox(height: SketchSpacing.small),
                    // Words longer than the screen scroll between the title
                    // and the actions, with the app's one bar.
                    Flexible(
                      child: SingleChildScrollView(
                        child: DefaultTextStyle.merge(
                          style: theme.textTheme.body.copyWith(
                            color: c.textMuted,
                          ),
                          child: content!,
                        ),
                      ),
                    ),
                  ],
                  if (actions.isNotEmpty) ...[
                    const SizedBox(height: SketchSpacing.large),
                    RawActionBar(
                      spacing: SketchSpacing.small,
                      overflowSpacing: SketchSpacing.small,
                      expanded: narrow,
                      children: actions,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lays [builder]'s dialog over the page on the app's root navigator: the
/// page dims, the paper settles onto it, and Escape or a tap on the dim
/// (unless [barrierDismissible] is false) closes it. [isAlert] marks it an
/// alert for a screen reader.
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
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawModalDialogRoute<T>(
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      isAlert: isAlert,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      builder: (context, details) => SketchTheme(
        data: theme,
        child: _ClearOfKeyboard(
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

class _ClearOfKeyboard extends StatelessWidget {
  const _ClearOfKeyboard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: MediaQuery.removeViewInsets(
      context: context,
      removeBottom: true,
      child: child,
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

/// A sheet: paper sliding up from the foot, a pencil grip at its top
/// (pressed, or Down on it, closes it), a [title] in the hand, a close
/// key, its [child] scrolling, and [footer] keys sharing its foot. Its top
/// corners are round, its foot square on the screen's edge.
///
/// [showSketchBottomSheet] shows one round its content; a page that keeps a
/// sheet standing builds one itself.
///
/// ```dart
/// SketchSheet(title: const Text('Sort by'), onClose: close, child: choices)
/// ```
///
/// {@category Overlays}
class SketchSheet extends StatelessWidget {
  /// A sheet.
  const SketchSheet({
    super.key,
    required this.child,
    this.title,
    this.onClose,
    this.footer = const [],
    this.style,
  });

  /// What the sheet holds.
  final Widget child;

  /// Its name, in the hand on one line (a [Text] takes the title style).
  final Widget? title;

  /// Called by its close key; shows one when given.
  final VoidCallback? onClose;

  /// Keys at its foot, sharing the row.
  final List<Widget> footer;

  /// Overrides, over [SketchThemeData.sheetStyle] (then
  /// [SketchThemeData.dialogStyle]): its paper ([RawStyle.backgroundColor]), its line
  /// ([RawStyle.side], else [RawStyle.sideColor]), its outline ([RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners] over its own, the top two
  /// large and the foot square), [RawStyle.shadows], the space round what it
  /// holds ([RawStyle.padding]), the title's text ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]), its size ([RawStyle.minimumSize],
  /// [RawStyle.maximumSize], [RawStyle.fixedSize]; [maxWidth] wide and nine
  /// tenths of the screen high at most of its own) and what stands under
  /// and over it ([RawStyle.backgroundBuilder],
  /// [RawStyle.foregroundBuilder]); the theme's [RawStyle.motion] is the
  /// spring it slides up on. `overlay`, `iconColor` and `iconSize` don't
  /// apply: the paper is not a key and holds no glyph of its own.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  /// The widest a sheet stands.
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
    const box = Size(400, 300);
    const corners = RawCorners(
      topStart: RawCorner.large,
      topEnd: RawCorner.large,
      bottomStart: RawCorner.none,
      bottomEnd: RawCorner.none,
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
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: SketchSpacing.regular),
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            SketchSpacing.large,
                            SketchSpacing.small,
                            SketchSpacing.regular,
                            0,
                          ),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: RawTapTargets.of(context).touch.height,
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
                                                  color:
                                                      layered.foregroundColor,
                                                ),
                                          ),
                                        ),
                                ),
                                if (onClose != null)
                                  SketchIconButton(
                                    icon: sketchGlyph(context, RawGlyph.close),
                                    semanticLabel: words.closeButtonLabel,
                                    onPressed: onClose,
                                  ),
                              ],
                            ),
                          ),
                        ),
                        Flexible(
                          child: SingleChildScrollView(
                            controller: _SheetScroll.of(context),
                            padding:
                                layered.padding(Directionality.of(context)) ??
                                const EdgeInsets.fromLTRB(
                                  SketchSpacing.large,
                                  SketchSpacing.small,
                                  SketchSpacing.large,
                                  SketchSpacing.large,
                                ),
                            child: child,
                          ),
                        ),
                        if (footer.isNotEmpty)
                          Padding(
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
                      ],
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
// is false), Escape or a drag down closes it.
Future<T?> _showSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  String? semanticLabel,
}) {
  final theme = SketchTheme.of(context);
  final spring =
      sketchSpring(RawStyleOf([theme.sheetStyle], const {})) ??
      SketchMotion.of(context).sheetSpring;
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawBottomSheetRoute<T>(
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      barrierColor: theme.colors.scrim,
      barrierDismissible: barrierDismissible,
      semanticLabel: semanticLabel,
      builder: (context, details) => SketchTheme(
        data: theme,
        child: _SheetScroll(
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

/// The width from which a window is a desk: there a bottom sheet shows as
/// a dialog, and a scaffold's places stand in a side column.
///
/// {@category Overlays}
const double sketchDeskWidth = 1024;

/// A [SketchSheet] round [builder]'s content, named [title], with a close
/// key and [footer] keys, sliding up from the screen's foot on the app's
/// root navigator: the page dims; a tap on the dim (unless
/// [barrierDismissible] is false), Escape or a drag down closes it. On a
/// desk (from [sketchDeskWidth]) the same content shows as a
/// [SketchDialog] in the window's middle instead, [footer] its keys (or
/// a close key); with [dialogOnDesk] false it stays a sheet there too.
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
  bool dialogOnDesk = true,
}) {
  if (dialogOnDesk && MediaQuery.widthOf(context) >= sketchDeskWidth) {
    return showSketchDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (context) => SketchDialog(
        title: title,
        content: Builder(builder: builder),
        actions: footer.isNotEmpty
            ? footer
            : [
                SketchButton.text(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: Text(
                    RawWidgetsLocalizations.of(context).closeButtonLabel,
                  ),
                ),
              ],
      ),
    );
  }
  return _showSheet<T>(
    context: context,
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

/// Which edge of the window a side sheet slides in from.
///
/// {@category Overlays}
typedef SketchSheetEdge = RawSheetEdge;

/// Slides a tall sheet of paper in from the window's [edge] (its end by
/// default), a pencil line down its inner edge, its [title] in the hand
/// and a close key at its top, [builder]'s content under them and
/// [footer] keys at its foot. A tap beside it, a drag toward its edge,
/// Escape and Android's back close it.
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
      builder: (context, details) => SketchTheme(
        data: theme,
        child: _SidePanel(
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 12, 12),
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
                Expanded(
                  child: SingleChildScrollView(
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
                if (footer.isNotEmpty) ...[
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One choice of [showSketchActionSheet].
///
/// {@category Overlays}
@immutable
class SketchSheetAction<T> {
  /// A choice named [label] that gives [value].
  const SketchSheetAction({
    required this.label,
    required this.value,
    this.icon,
    this.isDestructiveAction = false,
    this.enabled = true,
  });

  /// Its text.
  final String label;

  /// What choosing it gives back.
  final T value;

  /// Its glyph, before the text (an [Icon] is redrawn in pencil).
  final Widget? icon;

  /// Whether it destroys something: its key in the danger colour.
  final bool isDestructiveAction;

  /// Whether it can be chosen.
  final bool enabled;
}

/// Shows an action sheet: a sheet from the screen's foot with its [title]
/// in the hand, its [message], a key for each action and Cancel under a
/// pencil line. Gives back the chosen action's value, or null. [style]
/// overrides, over [SketchThemeData.actionSheetStyle], what
/// [SketchSheet.style] reads, and the title's text ([RawStyle.foregroundColor],
/// [RawStyle.textStyle]).
///
/// ```dart
/// showSketchActionSheet<String>(context: context, title: const Text('Middlemarch'), actions: const [SketchSheetAction(label: 'Move to shelf', value: 'move')])
/// ```
///
/// {@category Overlays}
///
/// [style] reads only `fill`, `foreground`, `edge`, `side`, `shape`,
/// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
/// `fixedSize`, `textStyle`, `shadows`, `backgroundBuilder` and
/// `foregroundBuilder`.
Future<T?> showSketchActionSheet<T>({
  required BuildContext context,
  required List<SketchSheetAction<T>> actions,
  Widget? title,
  Widget? message,
  String? cancelLabel,
  SketchStyle? style,
}) {
  final words = RawWidgetsLocalizations.of(context);
  return _showSheet<T>(
    context: context,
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

/// Shows [showSketchToast]'s toasts over [child]: install it once, under
/// [SketchTheme] (`SketchHost` does).
///
/// ```dart
/// SketchToaster(child: app)
/// ```
///
/// {@category Overlays}
class SketchToaster extends StatelessWidget {
  /// A toaster over [child].
  const SketchToaster({super.key, required this.child, this.style});

  /// The app.
  final Widget child;

  /// Overrides, over [SketchThemeData.toastStyle], for each note: its
  /// paper ([RawStyle.backgroundColor]), its line ([RawStyle.side], else
  /// [RawStyle.sideColor]), its outline ([RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners], each corner's step),
  /// [RawStyle.shadows], its text ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]), its close glyph ([RawStyle.iconColor],
  /// [RawStyle.iconSize]), the space inside ([RawStyle.padding]), its size
  /// ([RawStyle.minimumSize], [RawStyle.maximumSize], [RawStyle.fixedSize];
  /// 440 wide at most of its own), the spring it comes and goes on
  /// ([RawStyle.motion]) and what stands under and over it
  /// ([RawStyle.backgroundBuilder], [RawStyle.foregroundBuilder]).
  /// `overlay` doesn't apply: the note is not a key (its keys overlay on
  /// their own).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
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
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: SketchSpacing.small,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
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
                        if (t.actionLabel != null && details.runAction != null)
                          SketchButton.text(
                            onPressed: details.runAction!,
                            style: RawStyle(
                              foregroundColor: WidgetStatePropertyAll(action),
                            ),
                            child: Text(t.actionLabel!),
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

/// Shows a toast at the foot of the screen: [message] (and a [title]),
/// with an [actionLabel] key calling [onAction]. It leaves after
/// [duration]; null keeps it until it is closed. A toast with an action
/// stays at least 10 s, long enough to reach its key.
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

/// The least a toast with an action stays.
const Duration _withAction = Duration(seconds: 10);
