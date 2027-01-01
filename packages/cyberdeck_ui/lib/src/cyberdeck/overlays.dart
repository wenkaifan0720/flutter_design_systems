/// What is shown above a page: [CyberdeckDialog], [CyberdeckSheet],
/// [CyberdeckMenu], [showCyberdeckToast] and more.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'cut.dart';
import 'field_room.dart';
import 'label.dart';
import 'lists.dart' show CyberdeckHazard;

export 'package:ui_core/ui_core.dart' show RawMenuEntry;

import 'route_theme.dart';
import 'theme.dart';

/// A dialog with a title, a text and buttons. Show it with
/// [showCyberdeckDialog].
///
/// ```dart
/// showCyberdeckDialog(context: context, builder: (context) => CyberdeckDialog(title: const Text('Delete book?'), isDestructiveAction: true, actions: [CyberdeckButton(onPressed: keep, child: const Text('Keep')), CyberdeckButton.primary(isDestructiveAction: true, onPressed: delete, child: const Text('Delete'))]))
/// ```
class CyberdeckDialog extends StatelessWidget {
  /// A dialog with [title].
  const CyberdeckDialog({
    super.key,
    required this.title,
    this.semanticLabel,
    this.icon,
    this.content,
    this.actions = const [],
    this.isDestructiveAction = false,
    this.capitals = true,
    this.style,
  });

  /// The question or the message. A [Text] is written in capitals, unless
  /// [capitals] is false.
  final Widget title;

  /// Whether the title is in capitals. Set it to false for the name of a file.
  final bool capitals;

  /// The name for a screen reader; null reads the [title].
  final String? semanticLabel;

  /// The icon before the title; null shows a diamond.
  final Widget? icon;

  /// A text, a field or anything else below the title. Put a long one into a
  /// `SingleChildScrollView`.
  final Widget? content;

  /// The buttons, the main one last.
  final List<Widget> actions;

  /// Whether it is about deleting something: it is red.
  final bool isDestructiveAction;

  /// Its style, over [CyberdeckThemeData.dialogStyle]. `foregroundColor` and
  /// `textStyle` are for the title; the width of `minimumSize` makes it wider
  /// than 480. Also uses `iconSize`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final fx = theme.effects;
    final layered = RawStyleOf([style, theme.dialogStyle], const {});
    final titleStyle = cyberdeckTextOf(
      cyberdeckLabelStyle(
        context,
        layered.foregroundColor == null
            ? theme.textTheme.headline
            : theme.textTheme.headline.copyWith(color: layered.foregroundColor),
      ),
      layered.textStyle,
    );
    final glyphSize = layered.iconSize ?? 20;
    final dir = Directionality.of(context);
    final border = cyberdeckBorder(
      theme,
      RawCorner.extraLarge,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final ink = isDestructiveAction
        ? c.danger
        : (layered.side?.color ?? layered.sideColor ?? c.fillEdge);
    final narrow = MediaQuery.sizeOf(context).width < 400;
    final room =
        layered.padding(dir) ??
        const EdgeInsets.fromLTRB(
          CyberdeckSpacing.large,
          CyberdeckSpacing.large,
          CyberdeckSpacing.large,
          CyberdeckSpacing.regular,
        );
    // The frame's lines: what scrolls stays off them.
    final edge = EdgeInsets.only(
      top: math.min(2, room.top),
      bottom: math.min(2, room.bottom),
    );
    final least = layered.minimumSize;
    return ConstrainedBox(
      constraints: cyberdeckConstraints(
        layered,
        maxWidth: math.max(480, least?.width ?? 0),
      ),
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: semanticLabel ?? cyberdeckSemanticLabelOf(title),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: layered.backgroundColor ?? c.raised,
            shape: border.copyWith(
              side: BorderSide(
                color: ink,
                width: layered.side?.width ?? theme.stroke * 1.5,
              ),
            ),
          ),
          child: CustomPaint(
            foregroundPainter: fx.frameBrackets
                ? CyberdeckCornerClampsPainter(
                    border: border,
                    color: ink,
                    direction: dir,
                    strokeWidth: 3.0,
                    wing: 14,
                    inset: 1.25,
                  )
                : null,
            child: ClipPath(
              clipper: ShapeBorderClipper(shape: border, textDirection: dir),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (fx.hazardStripes)
                    DecoratedBox(
                      position: DecorationPosition.foreground,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: ink.withValues(alpha: 0.65),
                            width: theme.stroke * 1.5,
                          ),
                        ),
                      ),
                      child: SizedBox(
                        height: CyberdeckSpacing.medium,
                        child: CyberdeckHazard(
                          color: isDestructiveAction ? c.danger : null,
                        ),
                      ),
                    ),
                  Flexible(
                    child: Padding(
                      padding: edge,
                      child: RawScrollingBody(
                        padding: room - edge,
                        childMayScroll: true,
                        minChildHeight: cyberdeckFieldRoom(context),
                        top: Padding(
                          padding: EdgeInsets.only(
                            bottom: content == null
                                ? 0
                                : CyberdeckSpacing.small,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // The diamond centres on the title's first line,
                              // however many lines the title takes.
                              Builder(
                                builder: (context) => Padding(
                                  padding: EdgeInsets.only(
                                    top:
                                        ((_titleLineHeight(
                                                      context,
                                                      cyberdeckSemanticLabelOf(
                                                            title,
                                                          ) ??
                                                          '',
                                                      titleStyle,
                                                    ) -
                                                    (icon == null
                                                        ? 10
                                                        : glyphSize)) /
                                                2)
                                            .clamp(0.0, double.infinity),
                                  ),
                                  child: switch (icon) {
                                    final glyph? => IconTheme.merge(
                                      data: IconThemeData(
                                        size: glyphSize,
                                        color: isDestructiveAction
                                            ? c.danger
                                            : c.fillEdge,
                                      ),
                                      child: SizedBox.square(
                                        dimension: glyphSize,
                                        child: Center(child: glyph),
                                      ),
                                    ),
                                    null => ExcludeSemantics(
                                      child: CustomPaint(
                                        size: const Size.square(10),
                                        painter: _DialogDiamondPainter(
                                          isDestructiveAction
                                              ? c.danger
                                              : c.fillEdge,
                                        ),
                                      ),
                                    ),
                                  },
                                ),
                              ),
                              const SizedBox(width: CyberdeckSpacing.small),
                              Expanded(
                                child: Semantics(
                                  header: true,
                                  child: cyberdeckText(
                                    context,
                                    title,
                                    caps: capitals,
                                    inherit: false,
                                    style: titleStyle,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        bottom: actions.isEmpty
                            ? null
                            : Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const SizedBox(
                                    height: CyberdeckSpacing.regular,
                                  ),
                                  ExcludeSemantics(
                                    child: SizedBox(
                                      height: 8,
                                      child: CustomPaint(
                                        painter: _DialogDividerPainter(
                                          ruleColor: c.rule,
                                          nodeColor: ink,
                                          showNodes: fx.connectors,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(
                                    height: CyberdeckSpacing.medium,
                                  ),
                                  if (narrow && actions.length > 1)
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        for (final (i, a)
                                            in (isDestructiveAction
                                                    ? actions
                                                    : actions.reversed)
                                                .indexed) ...[
                                          if (i > 0)
                                            const SizedBox(
                                              height: CyberdeckSpacing.small,
                                            ),
                                          a,
                                        ],
                                      ],
                                    )
                                  else
                                    Wrap(
                                      alignment: WrapAlignment.end,
                                      spacing: CyberdeckSpacing.small,
                                      runSpacing: CyberdeckSpacing.small,
                                      children: actions,
                                    ),
                                ],
                              ),
                        child: DefaultTextStyle(
                          style: theme.textTheme.body.copyWith(
                            color: c.textMuted,
                          ),
                          child: content ?? const SizedBox.shrink(),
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
    );
  }
}

/// Shows a [CyberdeckDialog]. Escape, back and a press beside it close it,
/// unless [barrierDismissible] is false.
///
/// ```dart
/// showCyberdeckDialog<bool>(context: context, builder: (context) => const CyberdeckDialog(title: Text('Delete book?')))
/// ```
Future<T?> showCyberdeckDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool? barrierDismissible,
  bool isAlert = false,
}) => cyberdeckRaise<T>(
  context: context,
  builder: builder,
  barrierDismissible: barrierDismissible,
  isAlert: isAlert,
);

/// Shows a dialog, whose top stays where it is with [steady] when its height
/// changes, as for the command palette.
Future<T?> cyberdeckRaise<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool? barrierDismissible,
  bool isAlert = false,
  bool steady = false,
}) {
  final theme = CyberdeckTheme.of(context);
  Widget place(Widget panel) =>
      steady ? RawSteadyAlign(child: panel) : Center(child: panel);
  final dressed = cyberdeckRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawModalDialogRoute<T>(
      motion: const RawMotion.spring(dampingRatio: 1, stiffness: 1400),
      isAlert: isAlert,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      builder: (context, details) => dressed(
        RawAboveKeyboard(
          child: SafeArea(
            child: place(
              Padding(
                padding: const EdgeInsets.all(CyberdeckSpacing.regular),
                child: _CutDown(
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

// A panel cut in from its middle: its strip grows up and down as the route
// runs, its top showing first, solid from the start, no scale or fade. Its
// room is its whole height all along.
class _CutDown extends StatelessWidget {
  const _CutDown({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    child: child,
    builder: (context, child) {
      final t = animation.value.clamp(0.0, 1.0);
      // The same boxes while it opens and once it is open, so what the panel
      // holds keeps its state; open, they clip nothing.
      return FractionalTranslation(
        translation: Offset(0, (1 - t) / 2),
        child: ClipRect(
          clipBehavior: t < 1 ? Clip.hardEdge : Clip.none,
          clipper: _CutTo(t),
          child: Transform.translate(
            offset: Offset(0, -8 * (1 - t)),
            child: child,
          ),
        ),
      );
    },
  );
}

// The top [share] of a panel.
class _CutTo extends CustomClipper<Rect> {
  const _CutTo(this.share);

  final double share;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width, size.height * share);

  @override
  bool shouldReclip(_CutTo old) => old.share != share;
}

/// A panel at the bottom with a title, a close button and buttons. Show it with
/// [showCyberdeckBottomSheet].
///
/// ```dart
/// CyberdeckSheet(title: const Text('Sort by'), onClose: close, child: options)
/// ```
class CyberdeckSheet extends StatelessWidget {
  /// A sheet with [child].
  const CyberdeckSheet({
    super.key,
    required this.child,
    this.title,
    this.onClose,
    this.footer = const [],
    this.style,
  });

  /// The content.
  final Widget child;

  /// The title. A [Text] is written in capitals.
  final Widget? title;

  /// Called when the close button is pressed; null shows none.
  final VoidCallback? onClose;

  /// The buttons at the bottom.
  final List<Widget> footer;

  /// Its style, over [CyberdeckThemeData.sheetStyle]. `foregroundColor` and
  /// `textStyle` are for the title; the width of `minimumSize` makes it wider
  /// than 640.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.sheetStyle], const {});
    final scale = theme.shapeScheme.corners;
    final step = layered.corners?.topStart ?? RawCorner.extraLarge;
    final cut = step == RawCorner.full
        ? scale.fullMaxRadius ?? double.infinity
        : scale.radius(step);
    final words = RawWidgetsLocalizations.of(context);
    final media = MediaQuery.of(context);
    final least = layered.minimumSize;
    final fill = layered.backgroundColor ?? c.raised;
    final outline = cyberdeckShapeOr(
      layered.shape,
      RawCornerBorder(
        style: theme.shapeScheme.corners.style,
        borderRadius:
            layered.borderRadius ??
            BorderRadius.vertical(top: Radius.circular(cut)),
        side: BorderSide(
          color: layered.side?.color ?? layered.sideColor ?? c.fillEdge,
          width: layered.side?.width ?? theme.stroke * 1.5,
        ),
      ),
    );
    return ConstrainedBox(
      constraints: cyberdeckConstraints(
        layered,
        maxWidth: math.max(640, least?.width ?? 0),
        maxHeight: media.size.height * 0.9,
      ),
      child: DecoratedBox(
        decoration: ModalRoute.of(context) is RawBottomSheetRoute
            ? _AtBottom(color: fill, shape: outline)
            : ShapeDecoration(color: fill, shape: outline),
        child: RawScrollingBody(
          padding:
              layered
                  .padding(Directionality.of(context))
                  ?.add(EdgeInsets.only(bottom: media.padding.bottom)) ??
              EdgeInsets.fromLTRB(
                CyberdeckSpacing.large,
                CyberdeckSpacing.regular,
                CyberdeckSpacing.large,
                CyberdeckSpacing.regular + media.padding.bottom,
              ),
          childMayScroll: true,
          minChildHeight: cyberdeckFieldRoom(context),
          top: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: Container(width: 56, height: 4, color: c.edge)),
              if (title != null || onClose != null)
                Row(
                  children: [
                    Expanded(
                      child: switch (title) {
                        null => const SizedBox.shrink(),
                        final words => Semantics(
                          header: true,
                          child: cyberdeckText(
                            context,
                            words,
                            caps: true,
                            inherit: false,
                            style: _overlayTitle(context, theme, layered),
                          ),
                        ),
                      },
                    ),
                    if (onClose != null)
                      CyberdeckIconButton(
                        icon: cyberdeckGlyph(context, RawGlyph.close),
                        semanticLabel: words.closeButtonLabel,
                        onPressed: onClose,
                      ),
                  ],
                ),
              const SizedBox(height: CyberdeckSpacing.small),
            ],
          ),
          bottom: footer.isEmpty
              ? null
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: CyberdeckSpacing.regular),
                    Wrap(
                      alignment: WrapAlignment.end,
                      spacing: CyberdeckSpacing.small,
                      runSpacing: CyberdeckSpacing.small,
                      children: footer,
                    ),
                  ],
                ),
          child: child,
        ),
      ),
    );
  }
}

// A panel on the screen's bottom, painted on past it: its line and its corners
// there are out of sight.
class _AtBottom extends ShapeDecoration {
  const _AtBottom({super.color, required super.shape});

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _AtBottomPainter(super.createBoxPainter(onChanged));
}

class _AtBottomPainter extends BoxPainter {
  _AtBottomPainter(this._panel);

  final BoxPainter _panel;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final box = configuration.size!;
    _panel.paint(
      canvas,
      offset,
      configuration.copyWith(size: Size(box.width, box.height + 48)),
    );
  }

  @override
  void dispose() {
    _panel.dispose();
    super.dispose();
  }
}

/// Shows [builder]'s content in a [CyberdeckSheet] standing on the screen's
/// bottom on phones (`< 600 px`), over the shell's navigation bar and any page
/// footer, or as a centered [CyberdeckDialog] at tablet and desktop widths. A
/// swipe down, Escape, back, or a tap on the barrier closes it unless
/// [barrierDismissible] is false.
///
/// [style] uses only `backgroundColor`, `foregroundColor`, `sideColor`, `side`,
/// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
/// `fixedSize` and `textStyle`.
///
/// ```dart
/// showCyberdeckBottomSheet(context: context, title: const Text('Sort by'), builder: (context) => options)
/// ```
Future<T?> showCyberdeckBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  String? semanticLabel,
  CyberdeckStyle? style,
  List<Widget> footer = const [],
  bool barrierDismissible = true,
  List<double>? snapSizes,
  double? initialSize,
  RawBottomSheetController? sheetController,
  bool enableDrag = true,
}) {
  final theme = CyberdeckTheme.of(context);
  final wide = MediaQuery.sizeOf(context).width >= CyberdeckMetrics.tabletWidth;
  if (wide) {
    return showCyberdeckDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (dialogContext) => CyberdeckDialog(
        title:
            title ??
            Text(RawWidgetsLocalizations.of(dialogContext).bottomSheetLabel),
        semanticLabel: semanticLabel,
        content: Builder(builder: builder),
        actions: footer.isNotEmpty
            ? footer
            : [
                CyberdeckButton(
                  onPressed: () => Navigator.of(dialogContext).maybePop(),
                  child: Text(
                    RawWidgetsLocalizations.of(dialogContext).closeButtonLabel,
                  ),
                ),
              ],
      ),
    );
  }
  final dressed = cyberdeckRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawBottomSheetRoute<T>(
      // Clear of a phone's status bar, and over its navigation bar.
      useSafeArea: true,
      coversNavigationBar: true,
      motion: const RawMotion.spring(dampingRatio: 1, stiffness: 1000),
      barrierColor: theme.colors.scrim,
      barrierDismissible: barrierDismissible,
      semanticLabel: semanticLabel ?? cyberdeckSemanticLabelOf(title),
      snapSizes: snapSizes,
      initialSize: initialSize,
      sheetController: sheetController,
      enableDrag: enableDrag,
      builder: (context, details) => dressed(
        PrimaryScrollController(
          controller: details.scrollController,
          child: CyberdeckSheet(
            title: title,
            footer: footer,
            style: style,
            onClose: details.close,
            child: Builder(builder: builder),
          ),
        ),
      ),
    ),
  );
}

/// Shows the messages of [showCyberdeckToast]. A `CyberdeckHost` has it
/// already.
///
/// ```dart
/// CyberdeckToaster(child: app)
/// ```
class CyberdeckToaster extends StatelessWidget {
  /// Messages over [child].
  const CyberdeckToaster({super.key, required this.child, this.style});

  /// The app.
  final Widget child;

  /// The style of the messages, over [CyberdeckThemeData.toastStyle]. The width
  /// of `minimumSize` makes them wider than 440. Also uses `iconSize`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final toast = RawStyleOf([
      style,
      CyberdeckTheme.of(context).toastStyle,
    ], const {});
    final least = toast.minimumSize;
    return RawToaster(
      motion: const RawMotion.spring(dampingRatio: 1, stiffness: 1400),
      constraints: cyberdeckConstraints(
        toast,
        maxWidth: math.max(440, least?.width ?? 0),
      ),
      gap: CyberdeckSpacing.small,
      toastBuilder: (context, details) => _Toast(details, style),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<CyberdeckStyle>('style', style, defaultValue: null),
    );
  }
}

class _Toast extends StatelessWidget {
  const _Toast(this.details, this.style);

  final RawToastDetails details;
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final t = details.toast;
    final layered = RawStyleOf([style, theme.toastStyle], const {});
    final words = RawWidgetsLocalizations.of(context);
    final dir = Directionality.of(context);
    final (:border, :defaultCut) = cyberdeckCut(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final opacity = details.animation.drive(
      Animatable<double>.fromCallback((v) => v.clamp(0.0, 1.0)),
    );
    // The toast's own widgets (ui_core 2.0's), else its words.
    final shown = (
      message: t.messageWidget ?? Text(t.message),
      title:
          t.titleWidget ??
          switch (t.title) {
            final words? => Text(words),
            null => null,
          },
      action:
          t.actionWidget ??
          switch (t.actionLabel) {
            final words? => Text(words),
            null => null,
          },
    );
    final action = shown.action;
    final run = details.runAction;
    return FadeTransition(
      opacity: opacity,
      child: Semantics(
        liveRegion: true,
        container: true,
        child: CyberdeckPips(
          shown: details.focused,
          color: c.focus,
          border: border,
          spec: CyberdeckPipSpec.cut(defaultCut),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: layered.backgroundColor ?? c.raised,
              shape: border.copyWith(
                side:
                    layered.side ??
                    BorderSide(color: layered.sideColor ?? c.edge),
              ),
            ),
            child: ClipPath(
              clipper: ShapeBorderClipper(shape: border, textDirection: dir),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ColoredBox(
                      color: c.fill,
                      child: const SizedBox(width: CyberdeckMetrics.toastBar),
                    ),
                    Expanded(
                      child: Padding(
                        padding:
                            layered.padding(dir) ??
                            const EdgeInsetsDirectional.fromSTEB(
                              CyberdeckSpacing.regular,
                              CyberdeckSpacing.small,
                              CyberdeckSpacing.tight,
                              CyberdeckSpacing.small,
                            ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (shown.title case final title?)
                                    cyberdeckText(
                                      context,
                                      title,
                                      style: theme.textTheme.bodyStrong,
                                    ),
                                  cyberdeckText(
                                    context,
                                    shown.message,
                                    style: theme.textTheme.body
                                        .copyWith(
                                          color:
                                              layered.foregroundColor ?? c.text,
                                        )
                                        .merge(layered.textStyle),
                                  ),
                                ],
                              ),
                            ),
                            if (action != null && run != null)
                              CyberdeckButton.text(
                                onPressed: run,
                                child: action,
                              ),
                            CyberdeckIconButton(
                              style: layered.iconSize == null
                                  ? null
                                  : CyberdeckStyle(
                                      iconSize: WidgetStatePropertyAll(
                                        layered.iconSize,
                                      ),
                                    ),
                              icon: cyberdeckGlyph(context, RawGlyph.close),
                              semanticLabel: words.closeButtonLabel,
                              onPressed: details.dismiss,
                            ),
                          ],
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

/// Shows a short message at the bottom of the window, with a button if there is
/// an [actionLabel].
///
/// It disappears after [duration]; null is 4 seconds, or 10 with a button. With
/// [persist] it stays until it is closed. A screen reader reads
/// [semanticLabel], or the texts.
///
/// ```dart
/// showCyberdeckToast(context, const Text('Book deleted'), actionLabel: const Text('Undo'), onAction: undo)
/// ```
RawToastController showCyberdeckToast(
  BuildContext context,
  Widget message, {
  Widget? title,
  Widget? actionLabel,
  String? semanticLabel,
  VoidCallback? onAction,
  Duration? duration,
  bool persist = false,
}) => RawToaster.of(context).show(
  RawToast(
    message: semanticLabel ?? cyberdeckSemanticLabelOf(message) ?? '',
    title: cyberdeckSemanticLabelOf(title),
    actionLabel: actionLabel == null
        ? null
        : cyberdeckSemanticLabelOf(actionLabel) ?? '',
    onAction: onAction,
    duration: persist
        ? null
        : duration ?? Duration(seconds: actionLabel == null ? 4 : 10),
    messageWidget: message,
    titleWidget: title,
    actionWidget: actionLabel,
  ),
);

// A sheet's or side sheet's title style: the headline in Cyberdeck's
// lettering, with the style's `foreground` and `textStyle` over it.
TextStyle _overlayTitle(
  BuildContext context,
  CyberdeckThemeData theme,
  RawStyleOf layered,
) => cyberdeckTextOf(
  cyberdeckLabelStyle(
    context,
    layered.foregroundColor == null
        ? theme.textTheme.headline
        : theme.textTheme.headline.copyWith(color: layered.foregroundColor),
  ),
  layered.textStyle,
);

// The height of one line of a dialog's [title], set as the title is (in
// capitals, in [style], at the app's text scale and weight).
double _titleLineHeight(BuildContext context, String title, TextStyle style) {
  var resolved = style;
  if (MediaQuery.boldTextOf(context)) {
    resolved = resolved.merge(const TextStyle(fontWeight: FontWeight.bold));
  }
  final painter = TextPainter(
    text: TextSpan(
      text: upperCaseFor(title, Localizations.maybeLocaleOf(context)),
      style: resolved,
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    textHeightBehavior: DefaultTextHeightBehavior.maybeOf(context),
    locale: Localizations.maybeLocaleOf(context),
    maxLines: 1,
  )..layout();
  final height = painter.height;
  painter.dispose();
  return height;
}

class _DialogDiamondPainter extends CustomPainter {
  const _DialogDiamondPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    paintCyberdeckDiamond(
      canvas,
      Offset(size.width / 2, size.height / 2),
      size.width / 2,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_DialogDiamondPainter old) => old.color != color;
}

class _DialogDividerPainter extends CustomPainter {
  const _DialogDividerPainter({
    required this.ruleColor,
    required this.nodeColor,
    this.showNodes = true,
  });

  final Color ruleColor;
  final Color nodeColor;
  final bool showNodes;

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height / 2;
    final inset = showNodes ? 6.0 : 0.0;
    canvas.drawLine(
      Offset(inset, cy),
      Offset(size.width - inset, cy),
      Paint()
        ..color = ruleColor
        ..strokeWidth = 1,
    );
    if (!showNodes) return;
    final node = Paint()..color = nodeColor;
    paintCyberdeckDiamond(canvas, Offset(3, cy), 2.8, node);
    paintCyberdeckDiamond(canvas, Offset(size.width - 3, cy), 2.8, node);
  }

  @override
  bool shouldRepaint(_DialogDividerPainter old) =>
      old.ruleColor != ruleColor ||
      old.nodeColor != nodeColor ||
      old.showNodes != showNodes;
}

/// A panel at the side of the window. Show it with [showCyberdeckSideSheet].
///
/// ```dart
/// CyberdeckSideSheet(title: const Text('Inspector'), onClose: () {}, child: const Text('Details'))
/// ```
class CyberdeckSideSheet extends StatelessWidget {
  /// A side panel with [child].
  const CyberdeckSideSheet({
    super.key,
    required this.child,
    this.title,
    this.onClose,
    this.footer = const [],
    this.style,
  });

  /// The content.
  final Widget child;

  /// The title. A [Text] is written in capitals.
  final Widget? title;

  /// Called when the close button is pressed; null shows none.
  final VoidCallback? onClose;

  /// The buttons at the bottom.
  final List<Widget> footer;

  /// Its style, over [CyberdeckThemeData.sheetStyle]. Doesn't use `shape`,
  /// `borderRadius` and `corners`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.sheetStyle], const {});
    final words = RawWidgetsLocalizations.of(context);
    final media = MediaQuery.of(context);
    return cyberdeckSized(
      layered,
      DecoratedBox(
        decoration: BoxDecoration(
          color: layered.backgroundColor ?? c.raised,
          border: BorderDirectional(
            start: BorderSide(
              color: layered.side?.color ?? layered.sideColor ?? c.fillEdge,
              width: layered.side?.width ?? theme.stroke * 1.5,
            ),
          ),
        ),
        child: Padding(
          padding:
              layered
                  .padding(Directionality.of(context))
                  ?.add(
                    EdgeInsets.only(
                      top: media.padding.top,
                      bottom: media.padding.bottom,
                    ),
                  ) ??
              EdgeInsets.fromLTRB(
                CyberdeckSpacing.large,
                CyberdeckSpacing.regular + media.padding.top,
                CyberdeckSpacing.large,
                CyberdeckSpacing.regular + media.padding.bottom,
              ),
          child: RawScrollingBody(
            minChildHeight: cyberdeckFieldRoom(context),
            childMayScroll: true,
            expand: true,
            top: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (title != null || onClose != null)
                  Row(
                    children: [
                      Expanded(
                        child: switch (title) {
                          null => const SizedBox.shrink(),
                          final words => Semantics(
                            header: true,
                            child: cyberdeckText(
                              context,
                              words,
                              caps: true,
                              inherit: false,
                              style: _overlayTitle(context, theme, layered),
                            ),
                          ),
                        },
                      ),
                      if (onClose != null)
                        CyberdeckIconButton(
                          icon: cyberdeckGlyph(context, RawGlyph.close),
                          semanticLabel: words.closeButtonLabel,
                          onPressed: onClose,
                        ),
                    ],
                  ),
                const SizedBox(height: CyberdeckSpacing.small),
              ],
            ),
            bottom: footer.isEmpty
                ? null
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: CyberdeckSpacing.regular),
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: CyberdeckSpacing.small,
                        runSpacing: CyberdeckSpacing.small,
                        children: footer,
                      ),
                    ],
                  ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Shows a [CyberdeckSideSheet]. The page behind it can't be used while it is
/// open.
///
/// [style] uses only `backgroundColor`, `foregroundColor`, `sideColor`, `side`,
/// `padding`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
///
/// ```dart
/// showCyberdeckSideSheet(context: context, title: const Text('Filters'), builder: (context) => const Text('Options'))
/// ```
Future<T?> showCyberdeckSideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  String? semanticLabel,
  CyberdeckStyle? style,
  List<Widget> footer = const [],
  RawSheetEdge edge = RawSheetEdge.end,
  double width = 360,
  bool barrierDismissible = true,
}) {
  final theme = CyberdeckTheme.of(context);
  final dressed = cyberdeckRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawSideSheetRoute<T>(
      motion: const RawMotion.spring(dampingRatio: 1, stiffness: 1000),
      edge: edge,
      width: width,
      barrierColor: theme.colors.scrim,
      barrierDismissible: barrierDismissible,
      semanticLabel: semanticLabel ?? cyberdeckSemanticLabelOf(title),
      builder: (context, details) => dressed(
        CyberdeckSideSheet(
          title: title,
          footer: footer,
          style: style,
          onClose: details.close,
          child: Builder(builder: builder),
        ),
      ),
    ),
  );
}

/// An action of a [CyberdeckActionSheet].
@immutable
class CyberdeckActionSheetItem {
  /// The action [label].
  const CyberdeckActionSheetItem({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
  });

  /// The label. A [Text] is written in capitals.
  final Widget label;

  /// Called when it is chosen.
  final VoidCallback onPressed;

  /// The icon before the label.
  final Widget? icon;

  /// Whether it deletes something: it is red.
  final bool isDestructiveAction;
}

/// A few actions as buttons below each other. Show it with
/// [showCyberdeckActionSheet].
///
/// ```dart
/// CyberdeckActionSheet(actions: [CyberdeckActionSheetItem(label: Text('Rename'), onPressed: () {})])
/// ```
class CyberdeckActionSheet extends StatelessWidget {
  /// The actions [actions].
  const CyberdeckActionSheet({super.key, required this.actions, this.style});

  /// The actions in their order.
  final List<CyberdeckActionSheetItem> actions;

  /// The style of the buttons, over [CyberdeckThemeData.actionSheetStyle]. Also
  /// uses `iconColor`, `overlayColor`, `alignment`, `iconSize`, `mouseCursor`,
  /// `depth`, `shadows`, `tapTargetSize`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final own = CyberdeckTheme.of(context).actionSheetStyle;
    final layered = style?.merge(own) ?? own;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, item) in actions.indexed) ...[
          if (i > 0) const SizedBox(height: CyberdeckSpacing.small),
          CyberdeckButton(
            style: layered,
            icon: item.icon == null
                ? null
                : IconTheme.merge(
                    data: const IconThemeData(size: 18),
                    child: item.icon!,
                  ),
            isDestructiveAction: item.isDestructiveAction,
            onPressed: () {
              Navigator.of(context).pop();
              item.onPressed();
            },
            child: item.label,
          ),
        ],
      ],
    );
  }
}

/// Shows a [CyberdeckActionSheet]: at the bottom on a phone, and as a dialog on
/// a wider window.
///
/// [style] uses only `backgroundColor`, `foregroundColor`, `iconColor`,
/// `sideColor`, `overlayColor`, `side`, `shape`, `borderRadius`, `corners`,
/// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `alignment`,
/// `textStyle`, `iconSize`, `mouseCursor`, `depth`, `shadows`, `tapTargetSize`,
/// `motion`, `backgroundBuilder` and `foregroundBuilder`.
///
/// ```dart
/// showCyberdeckActionSheet(context: context, title: const Text('Book actions'), actions: [CyberdeckActionSheetItem(label: const Text('Share'), onPressed: () {})])
/// ```
Future<void> showCyberdeckActionSheet({
  required BuildContext context,
  Widget? title,
  String? semanticLabel,
  required List<CyberdeckActionSheetItem> actions,
  CyberdeckStyle? style,
}) => showCyberdeckBottomSheet<void>(
  context: context,
  title: title,
  semanticLabel: semanticLabel,
  builder: (context) => CyberdeckActionSheet(actions: actions, style: style),
);

/// A panel beside a button, for a few settings or details. Escape and a press
/// outside close it.
///
/// ```dart
/// CyberdeckPopover(anchorBuilder: (context, anchor) => CyberdeckButton(onPressed: anchor.toggle, child: const Text('Info')), overlayBuilder: (context, info) => const Text('Details'))
/// ```
class CyberdeckPopover extends StatelessWidget {
  /// A popover that [anchorBuilder] opens.
  const CyberdeckPopover({
    super.key,
    required this.anchorBuilder,
    required this.overlayBuilder,
    this.controller,
    this.placement = const RawPopoverPlacement(matchAnchorWidth: false),
    this.semanticLabel,
    this.style,
  });

  /// Builds the button that opens it.
  final RawOverlayAnchorBuilder anchorBuilder;

  /// Builds what is in the panel.
  final RawPopoverOverlayBuilder overlayBuilder;

  /// Opens and closes it from outside.
  final MenuController? controller;

  /// Where it is beside the button.
  final RawPopoverPlacement placement;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [CyberdeckThemeData.popoverStyle] and
  /// [CyberdeckThemeData.menuStyle]. The width of `minimumSize` is 120 by
  /// default. Doesn't use `foregroundColor` and `textStyle`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final layered = RawStyleOf([
      style,
      theme.popoverStyle,
      theme.menuStyle,
    ], const {});
    final border = cyberdeckWholeEdge(
      theme,
      cyberdeckBorder(
        theme,
        RawCorner.medium,
        corners: layered.corners,
        shape: layered.shape,
        borderRadius: layered.borderRadius,
      ),
    );
    final room =
        layered.padding(dir) ?? const EdgeInsets.all(CyberdeckSpacing.regular);
    // The frame's lines: what scrolls stays off them.
    final edge = EdgeInsets.only(
      top: math.min(2, room.top),
      bottom: math.min(2, room.bottom),
    );
    final least = layered.minimumSize?.width ?? 120;
    return RawPopover(
      motion: RawMotion.none,
      controller: controller,
      placement: placement,
      semanticLabel: semanticLabel,
      anchorBuilder: (context, anchor) => _DeckAnchorOpen(
        open: anchor.isOpen,
        child: anchorBuilder(context, anchor),
      ),
      overlayBuilder: (context, info) => CyberdeckTheme(
        data: theme,
        child: cyberdeckSized(
          layered,
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: info.maxSize.width.clamp(
                least,
                math.max(least, placement.maxWidth),
              ),
              maxHeight: info.maxSize.height,
            ),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: layered.backgroundColor ?? c.raised,
                shape: border.copyWith(
                  side: BorderSide(
                    color:
                        layered.side?.color ?? layered.sideColor ?? c.fillEdge,
                    width: layered.side?.width ?? theme.stroke * 1.5,
                  ),
                ),
              ),
              child: ClipPath(
                clipper: ShapeBorderClipper(shape: border, textDirection: dir),
                child: Padding(
                  padding: edge,
                  child: RawScrollingBody(
                    childMayScroll: true,
                    minChildHeight: cyberdeckFieldRoom(context),
                    padding: room - edge,
                    child: overlayBuilder(context, info),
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

/// A small card that opens when the pointer or the keyboard focus is on
/// something, such as details about a person.
///
/// ```dart
/// CyberdeckHoverCard(content: const Text('Ursula K. Le Guin'), child: const Text('Author'))
/// ```
class CyberdeckHoverCard extends StatelessWidget {
  /// A card with [content] for [child].
  const CyberdeckHoverCard({
    super.key,
    required this.child,
    required this.content,
    this.placement = const RawPopoverPlacement(
      side: RawPopoverSide.above,
      matchAnchorWidth: false,
      maxWidth: 280,
    ),
    this.style,
    this.controller,
  });

  /// What opens it.
  final Widget child;

  /// What is on the card.
  final Widget content;

  /// Where it is beside [child].
  final RawPopoverPlacement placement;

  /// Its style, over [CyberdeckThemeData.popoverStyle] and
  /// [CyberdeckThemeData.menuStyle], as [CyberdeckPopover.style]. Doesn't use
  /// `foregroundColor` and `textStyle`.
  final CyberdeckStyle? style;

  /// Opens and closes it from outside, such as with a tap on a phone; null
  /// creates one.
  final MenuController? controller;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final layered = RawStyleOf([
      style,
      theme.popoverStyle,
      theme.menuStyle,
    ], const {});
    final border = cyberdeckWholeEdge(
      theme,
      cyberdeckBorder(
        theme,
        RawCorner.medium,
        corners: layered.corners,
        shape: layered.shape,
        borderRadius: layered.borderRadius,
      ),
    );
    final least = layered.minimumSize?.width ?? 120;
    return RawPopover(
      motion: RawMotion.none,
      controller: controller,
      trigger: RawPopoverTrigger.hover,
      focusOnOpen: false,
      placement: placement,
      anchorBuilder: (context, _) => child,
      overlayBuilder: (context, info) => CyberdeckTheme(
        data: theme,
        child: cyberdeckSized(
          layered,
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: info.maxSize.width.clamp(
                least,
                math.max(least, placement.maxWidth),
              ),
              maxHeight: info.maxSize.height,
            ),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: layered.backgroundColor ?? c.raised,
                shape: border.copyWith(
                  side: BorderSide(
                    color: layered.side?.color ?? layered.sideColor ?? c.edge,
                    width: layered.side?.width ?? theme.stroke * 1.5,
                  ),
                ),
              ),
              child: ClipPath(
                clipper: ShapeBorderClipper(shape: border, textDirection: dir),
                child: Padding(
                  padding:
                      layered.padding(dir) ??
                      const EdgeInsets.all(CyberdeckSpacing.medium),
                  child: content,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A short text that appears when the pointer or the keyboard focus is on
/// something. It disappears when that is pressed.
///
/// ```dart
/// CyberdeckTooltip(message: 'Sync shelf', child: CyberdeckIconButton(icon: const Icon(LucideIcons.refreshCw), semanticLabel: 'Sync', onPressed: () {}))
/// ```
class CyberdeckTooltip extends StatelessWidget {
  /// The text [message] for [child].
  const CyberdeckTooltip({
    super.key,
    this.message,
    this.richMessage,
    required this.child,
    this.style,
  }) : assert(
         (message == null) != (richMessage == null),
         'Give a message or a richMessage, not both.',
       );

  /// The text.
  final String? message;

  /// The text with its own styles, in place of [message].
  final InlineSpan? richMessage;

  /// What it explains.
  final Widget child;

  /// Its style, over [CyberdeckThemeData.tooltipStyle]. The width of
  /// `minimumSize` makes it wider than 240.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tooltipStyle], const {});
    final words = message ?? richMessage!.toPlainText();
    final least = layered.minimumSize;
    final border = cyberdeckWholeEdge(
      theme,
      cyberdeckBorder(
        theme,
        RawCorner.extraSmall,
        corners: layered.corners,
        shape: layered.shape,
        borderRadius: layered.borderRadius,
      ),
    );
    return RawTooltipSemantics(
      child: _DeckTipGuard(
        builder: (context, hidden) => RawTooltipPlacement(
          builder: (context, positionDelegate) => RawTooltip(
            semanticsTooltip: words,
            hoverDelay: const Duration(milliseconds: 450),
            positionDelegate: positionDelegate,
            ignorePointer: richMessage == null,
            tooltipBuilder: (context, animation) => hidden
                ? const SizedBox.shrink()
                : RawTooltipContent(
                    animation: animation,
                    child: FadeTransition(
                      opacity: animation,
                      child: ExcludeSemantics(
                        child: ConstrainedBox(
                          constraints: cyberdeckConstraints(
                            layered,
                            maxWidth: math.max(240, least?.width ?? 0),
                          ),
                          child: DecoratedBox(
                            decoration: ShapeDecoration(
                              color: layered.backgroundColor ?? c.text,
                              shape: border.copyWith(
                                side:
                                    layered.side ??
                                    BorderSide(
                                      color: layered.sideColor ?? c.fillEdge,
                                      width: theme.stroke,
                                    ),
                              ),
                            ),
                            child: Padding(
                              padding:
                                  layered.padding(Directionality.of(context)) ??
                                  const EdgeInsets.symmetric(
                                    horizontal: CyberdeckSpacing.small,
                                    vertical: CyberdeckSpacing.tight,
                                  ),
                              child: Text.rich(
                                richMessage ?? TextSpan(text: message),
                                style: cyberdeckTextOf(
                                  theme.textTheme.caption.copyWith(
                                    color:
                                        layered.foregroundColor ?? c.background,
                                  ),
                                  layered.textStyle,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
            child: RawTooltipFocusTrigger(child: child),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('message', message, defaultValue: null))
      ..add(
        DiagnosticsProperty<InlineSpan>(
          'richMessage',
          richMessage,
          defaultValue: null,
        ),
      );
  }
}

// Whether the surface a menu's or a popover's key opened is open, for a
// tooltip round the key: its tip stays hidden while it is.
class _DeckAnchorOpen extends InheritedWidget {
  const _DeckAnchorOpen({required this.open, required super.child});

  final bool open;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_DeckAnchorOpen>()?.open ??
      false;

  @override
  bool updateShouldNotify(_DeckAnchorOpen oldWidget) => open != oldWidget.open;
}

// Hides a tooltip whose control took a press, until the pointer or the focus
// leaves it, and while the surface its control opened is open: a hover that
// comes back over the key (a menu's opening moves what lies under a resting
// pointer) shows no tip over the menu.
class _DeckTipGuard extends StatefulWidget {
  const _DeckTipGuard({required this.builder});

  final Widget Function(BuildContext context, bool hidden) builder;

  @override
  State<_DeckTipGuard> createState() => _DeckTipGuardState();
}

class _DeckTipGuardState extends State<_DeckTipGuard> {
  // A press since the pointer or the focus came.
  bool _pressed = false;
  bool _hidden = false;
  bool _listening = false;

  void _press() {
    if (_pressed) return;
    setState(() => _pressed = true);
  }

  void _release() {
    if (!_pressed) return;
    setState(() => _pressed = false);
  }

  bool _onKey(KeyEvent event) {
    if (event is KeyDownEvent &&
        (event.logicalKey == LogicalKeyboardKey.enter ||
            event.logicalKey == LogicalKeyboardKey.numpadEnter ||
            event.logicalKey == LogicalKeyboardKey.space)) {
      _press();
    }
    return false;
  }

  KeyEventResult _earlyKey(KeyEvent event) {
    _onKey(event);
    return KeyEventResult.ignored;
  }

  void _focusChanged(bool focused) {
    if (focused && !_listening) {
      _listening = true;
      FocusManager.instance.addEarlyKeyEventHandler(_earlyKey);
    } else if (!focused) {
      _stopListening();
      _release();
    }
  }

  void _stopListening() {
    if (!_listening) return;
    _listening = false;
    FocusManager.instance.removeEarlyKeyEventHandler(_earlyKey);
  }

  @override
  void dispose() {
    _stopListening();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hidden = _pressed || _DeckAnchorOpen.of(context);
    if (hidden && !_hidden) {
      // A tip already up goes as the press lands or the surface opens.
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted && _hidden) RawTooltip.dismissAllToolTips();
      });
    }
    _hidden = hidden;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: _focusChanged,
      child: MouseRegion(
        // Hit where its child is, so a press goes no further than the button.
        hitTestBehavior: HitTestBehavior.deferToChild,
        onExit: (_) => _release(),
        child: Listener(
          onPointerDown: (event) {
            if (event.kind == PointerDeviceKind.mouse) _press();
          },
          child: widget.builder(context, hidden),
        ),
      ),
    );
  }
}

/// A row of a [CyberdeckMenu].
@immutable
class CyberdeckMenuItem {
  /// The row [label].
  const CyberdeckMenuItem({
    required this.label,
    this.semanticLabel,
    this.onPressed,
    this.icon,
    this.checked,
    this.shortcut,
    this.isDestructiveAction = false,
  });

  /// The label.
  final Widget label;

  /// The name for a screen reader; null reads the [label].
  final String? semanticLabel;

  /// Called when it is chosen; null disables it.
  final VoidCallback? onPressed;

  /// The icon before the label.
  final Widget? icon;

  /// Whether it is the current choice, which has a check; null for a row that
  /// isn't a choice.
  final bool? checked;

  /// The keys that do the same, such as `Text('Ctrl+D')`.
  final Widget? shortcut;

  /// Whether it deletes something: it is red.
  final bool isDestructiveAction;
}

/// A button that opens a list of actions. With a keyboard, the arrow keys move
/// in it.
///
/// ```dart
/// CyberdeckMenu(items: [CyberdeckMenuItem(label: const Text('Rename'), onPressed: () {})], anchorBuilder: (context, anchor) => CyberdeckButton(onPressed: anchor.toggle, child: const Text('Menu')))
/// ```
class CyberdeckMenu extends StatelessWidget {
  /// A menu with [items].
  const CyberdeckMenu({
    super.key,
    required this.items,
    required this.anchorBuilder,
    this.controller,
    this.placement = const RawPopoverPlacement(matchAnchorWidth: false),
    this.semanticLabel,
    this.style,
  });

  /// The rows in their order.
  final List<CyberdeckMenuItem> items;

  /// Builds the button that opens it.
  final RawOverlayAnchorBuilder anchorBuilder;

  /// Opens and closes it from outside.
  final MenuController? controller;

  /// Where it is beside the button.
  final RawPopoverPlacement placement;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [CyberdeckThemeData.menuStyle]. The width of `minimumSize`
  /// is 180 by default; `padding`, `foregroundColor`, `overlayColor`,
  /// `textStyle` and `iconSize` are for the rows. Also uses `iconColor`,
  /// `overlayColor`, `iconSize` and `mouseCursor`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.menuStyle], const {});
    final border = cyberdeckWholeEdge(
      theme,
      cyberdeckBorder(
        theme,
        RawCorner.medium,
        corners: layered.corners,
        shape: layered.shape,
        borderRadius: layered.borderRadius,
      ),
    );
    final least = layered.minimumSize?.width ?? 180;
    return RawPopover(
      motion: RawMotion.none,
      controller: controller,
      placement: placement,
      arrowKeyNavigation: true,
      semanticLabel: semanticLabel,
      anchorBuilder: (context, anchor) => _DeckAnchorOpen(
        open: anchor.isOpen,
        child: anchorBuilder(context, anchor),
      ),
      overlayBuilder: (context, info) => CyberdeckTheme(
        data: theme,
        child: cyberdeckSized(
          layered,
          ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: least,
              maxWidth: info.maxSize.width.clamp(
                least,
                math.max(least, placement.maxWidth),
              ),
              maxHeight: info.maxSize.height,
            ),
            child: cyberdeckRowsPanel(
              context,
              color: layered.backgroundColor ?? c.raised,
              shape: border.copyWith(side: cyberdeckMenuSide(theme, layered)),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  vertical: CyberdeckSpacing.tight,
                ),
                child: _menuRows([
                  for (final item in items)
                    _DeckMenuRow(
                      style: style,
                      item: item,
                      icon: cyberdeckIconColumn(item.icon, [
                        for (final other in items) other.icon,
                      ]),
                      onSelected: () {
                        info.close();
                        item.onPressed?.call();
                      },
                    ),
                ], words: _onlyWords([for (final item in items) item.label])),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The border of a menu: the `side` of the style, or its `sideColor`.
BorderSide cyberdeckMenuSide(CyberdeckThemeData theme, RawStyleOf layered) =>
    layered.side ??
    BorderSide(
      color: layered.sideColor ?? theme.colors.fillEdge,
      width: theme.stroke * 1.5,
    );

/// The background and the text colour of a menu's row in [states], and whether
/// it is highlighted. With [loss] they are red.
({Color fill, Color ink, bool active}) cyberdeckMenuRowColors(
  CyberdeckThemeData theme,
  RawStyleOf layered,
  Set<WidgetState> states, {
  required bool loss,
}) {
  final c = theme.colors;
  final off = states.contains(WidgetState.disabled);
  final active =
      !off &&
      (states.contains(WidgetState.hovered) ||
          states.contains(WidgetState.focused) ||
          states.contains(WidgetState.pressed));
  final rest = layered.backgroundColor ?? c.raised;
  final fill = cyberdeckStateFill(
    layered,
    states,
    rest: rest,
    stated: active ? (loss ? c.danger : c.fill) : rest,
  );
  final overlaid = layered.overlayColor?.resolve(states) != null;
  final ink = off
      ? c.textFaint
      : active && !overlaid
      ? (loss ? c.onDanger : c.onFill)
      : (loss ? c.danger : layered.foregroundColor ?? c.text);
  return (fill: fill, ink: ink, active: active);
}

/// The [rows] of a menu below each other. With [words] the menu is as wide as
/// its text, else as wide as the panel allows.
Widget _menuRows(List<Widget> rows, {required bool words}) {
  final column = Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: rows,
  );
  return words ? IntrinsicWidth(child: column) : column;
}

/// Whether all of [labels] are a [Text] or null.
bool _onlyWords(Iterable<Widget?> labels) => labels.every(
  (label) => label == null || cyberdeckSemanticLabelOf(label) != null,
);

/// [_onlyWords] for [entries] and their submenus.
bool _entriesInWords(List<RawMenuEntry> entries) => entries.every(
  (entry) =>
      _onlyWords([entry.labelWidget]) &&
      _entriesInWords(entry.children ?? const []),
);

/// The entries of the menu that [entry] is in: [menu], or a submenu of it.
List<RawMenuEntry> _menuOf(RawMenuEntry entry, List<RawMenuEntry> menu) {
  if (menu.contains(entry)) return menu;
  for (final other in menu) {
    final found = _menuOf(entry, other.children ?? const []);
    if (found.isNotEmpty) return found;
  }
  return const [];
}

/// A row of a menu bar or a context menu: its icon, its label, a check, and at
/// the end its keys or the arrow of a submenu.
Widget cyberdeckMenuEntryRow(
  BuildContext context,
  RawMenuEntry entry,
  List<RawMenuEntry> menu,
  Set<WidgetState> states, {
  CyberdeckStyle? style,
}) {
  final theme = CyberdeckTheme.of(context);
  final c = theme.colors;
  final row = RawStyleOf([style, theme.menuStyle], states);
  final (:fill, :ink, :active) = cyberdeckMenuRowColors(theme, row, {
    ...states,
    // An open submenu's entry stays lit while the keys are in the submenu.
    if (states.contains(WidgetState.selected)) WidgetState.hovered,
  }, loss: entry.isDestructiveAction);
  return ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 40),
    child: ColoredBox(
      color: fill,
      child: Padding(
        padding:
            row.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(
              horizontal: CyberdeckSpacing.regular,
              vertical: CyberdeckSpacing.small,
            ),
        child: Row(
          children: [
            if (cyberdeckIconColumn(entry.leading, [
                  for (final other in _menuOf(entry, menu)) other.leading,
                ])
                case final leading?) ...[
              IconTheme.merge(
                data: IconThemeData(
                  size: row.iconSize ?? 16,
                  color: row.iconColor ?? ink,
                ),
                child: leading,
              ),
              const SizedBox(width: CyberdeckSpacing.small),
            ],
            Expanded(
              child: cyberdeckEntryLabel(
                entry.label,
                entry.labelWidget,
                style: cyberdeckTextOf(
                  theme.textTheme.body.copyWith(color: ink),
                  row.textStyle,
                ),
              ),
            ),
            if (entry.checked ?? false) ...[
              const SizedBox(width: CyberdeckSpacing.medium),
              cyberdeckGlyph(
                context,
                RawGlyph.check,
                size: row.iconSize ?? 16,
                color: ink,
              ),
            ],
            if (entry.shortcut != null) ...[
              const SizedBox(width: CyberdeckSpacing.medium),
              Text(
                entry.shortcut!,
                style: theme.textTheme.mono.copyWith(
                  fontSize: 11,
                  color: active ? ink : c.textMuted,
                ),
              ),
            ],
            if (entry.isSubmenu) ...[
              const SizedBox(width: CyberdeckSpacing.small),
              cyberdeckGlyph(
                context,
                RawGlyph.chevronEnd,
                size: 14,
                color: ink,
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class _DeckMenuRow extends StatelessWidget {
  const _DeckMenuRow({
    required this.item,
    required this.onSelected,
    this.icon,
    this.style,
  });

  final CyberdeckMenuItem item;
  // The item's own, or an empty place where another of the menu's has one.
  final Widget? icon;
  final VoidCallback onSelected;
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    return RawMenuRow(
      mouseCursor: cyberdeckCursor([style, theme.menuStyle]),
      onPressed: item.onPressed == null ? null : onSelected,
      semanticLabel:
          item.semanticLabel ?? cyberdeckSemanticLabelOf(item.label) ?? '',
      checked: item.checked,
      builder: (context, states) {
        final layered = RawStyleOf([style, theme.menuStyle], states);
        final (:fill, :ink, :active) = cyberdeckMenuRowColors(
          theme,
          layered,
          states,
          loss: item.isDestructiveAction,
        );
        return RawTapTargetPadding(
          child: ColoredBox(
            color: fill,
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  const EdgeInsets.symmetric(
                    horizontal: CyberdeckSpacing.regular,
                    vertical: CyberdeckSpacing.small,
                  ),
              child: Row(
                children: [
                  if (icon case final icon?) ...[
                    IconTheme.merge(
                      data: IconThemeData(
                        size: layered.iconSize ?? 16,
                        color: layered.iconColor ?? ink,
                      ),
                      child: icon,
                    ),
                    const SizedBox(width: CyberdeckSpacing.small),
                  ],
                  Expanded(
                    child: cyberdeckText(
                      context,
                      item.label,
                      style: cyberdeckTextOf(
                        theme.textTheme.body.copyWith(color: ink),
                        layered.textStyle,
                      ),
                    ),
                  ),
                  if (item.checked ?? false) ...[
                    const SizedBox(width: CyberdeckSpacing.medium),
                    cyberdeckGlyph(
                      context,
                      RawGlyph.check,
                      size: layered.iconSize ?? 16,
                      color: ink,
                    ),
                  ],
                  if (item.shortcut case final keys?) ...[
                    const SizedBox(width: CyberdeckSpacing.medium),
                    cyberdeckText(
                      context,
                      keys,
                      style: theme.textTheme.mono.copyWith(
                        fontSize: 11,
                        color: active ? ink : c.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A menu that opens on a right click or a long press.
///
/// ```dart
/// CyberdeckContextMenu(entries: [RawMenuEntry(label: 'Copy', onPressed: () {})], child: const Text('Right-click me'))
/// ```
class CyberdeckContextMenu extends StatelessWidget {
  /// A menu with [entries] for [child].
  const CyberdeckContextMenu({
    super.key,
    required this.entries,
    required this.child,
    this.controller,
    this.semanticLabel,
    this.style,
  });

  /// The rows in their order.
  final List<RawMenuEntry> entries;

  /// What has the menu.
  final Widget child;

  /// Opens and closes it from outside.
  final MenuController? controller;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [CyberdeckThemeData.menuStyle], as [CyberdeckMenu.style].
  /// It is 180 to 300 wide, unless `minimumSize` makes it wider. Also uses
  /// `overlayColor`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.menuStyle], const {});
    final border = cyberdeckWholeEdge(
      theme,
      cyberdeckBorder(
        theme,
        RawCorner.medium,
        corners: layered.corners,
        shape: layered.shape,
        borderRadius: layered.borderRadius,
      ),
    );
    final least = layered.minimumSize?.width ?? 180;
    return RawContextMenu(
      motion: RawMotion.none,
      menuChildren: entries,
      controller: controller,
      semanticLabel: semanticLabel,
      dividerBuilder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: CyberdeckSpacing.tight),
        child: SizedBox(height: 1, child: ColoredBox(color: c.rule)),
      ),
      surfaceBuilder: (context, info, items) => CyberdeckTheme(
        data: theme,
        child: cyberdeckSized(
          layered,
          ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: least,
              maxWidth: info.maxSize.width.clamp(least, math.max(least, 300)),
              maxHeight: info.maxSize.height,
            ),
            child: cyberdeckRowsPanel(
              context,
              color: layered.backgroundColor ?? c.raised,
              shape: border.copyWith(side: cyberdeckMenuSide(theme, layered)),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  vertical: CyberdeckSpacing.tight,
                ),
                child: _menuRows(items, words: _entriesInWords(entries)),
              ),
            ),
          ),
        ),
      ),
      itemBuilder: (context, entry, level, states) =>
          cyberdeckMenuEntryRow(context, entry, entries, states, style: style),
      child: child,
    );
  }
}

// ---------------------------------------------------------------------------
// Tour
// ---------------------------------------------------------------------------

/// A step of a [CyberdeckTour].
@immutable
class CyberdeckTourStep {
  /// A step about [target].
  const CyberdeckTourStep({
    this.target,
    required this.title,
    required this.body,
    this.media,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of what it explains; null is for none, and the card is then in the
  /// middle of the window.
  final GlobalKey? target;

  /// The title.
  final String title;

  /// The text.
  final String body;

  /// A picture above the title.
  final Widget? media;

  /// The side of [target] the card is on, if there is space.
  final RawPopoverSide side;

  /// Whether [target] can be used during the step.
  final bool targetInteractive;
}

/// Explains a page step by step, with a card beside each thing and the rest
/// darker.
///
/// You keep the current [step]: change it in [onStepChanged]. The card has
/// buttons for the next step, for the one before and to skip; Escape skips too.
/// The page scrolls to what is explained.
///
/// ```dart
/// CyberdeckTour(steps: [CyberdeckTourStep(target: searchKey, title: 'Search', body: 'Find any task by its words.')], step: step, onStepChanged: (s) => setState(() => step = s), child: page)
/// ```
class CyberdeckTour extends StatelessWidget {
  /// A tour of [child] with [steps].
  const CyberdeckTour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    required this.child,
    this.onFinish,
    this.onSkip,
  });

  /// The steps in their order.
  final List<CyberdeckTourStep> steps;

  /// The index of the current step; null shows no tour.
  final int? step;

  /// Called with the index of the new step, or with null at the end.
  final ValueChanged<int?> onStepChanged;

  /// Called when the last step is finished.
  final VoidCallback? onFinish;

  /// Called when somebody skips the tour.
  final VoidCallback? onSkip;

  /// The page that is explained.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.title,
            placement: RawPopoverPlacement(
              side: s.side,
              gap: CyberdeckSpacing.small,
              margin: CyberdeckSpacing.small,
            ),
            padding: const EdgeInsets.all(CyberdeckSpacing.small),
            radius: 0,
            targetInteractive: s.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      // There at once, and gone, as a popover is.
      motion: RawMotion.none,
      barrierBuilder: (context, hole, radius) => CustomPaint(
        size: Size.infinite,
        painter: _CutSpotlight(
          hole: hole,
          shape: cyberdeckBorder(theme, RawCorner.medium),
          dim: c.scrim,
          edge: c.edge,
          width: theme.stroke * 1.5,
          direction: Directionality.of(context),
        ),
      ),
      cardBuilder: (context, tour) =>
          _TourCard(step: steps[tour.step], tour: tour),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<CyberdeckTourStep>('steps', steps))
      ..add(IntProperty('step', step, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<int?>>.has(
          'onStepChanged',
          onStepChanged,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onFinish', onFinish))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onSkip', onSkip));
  }
}

// The widest a tour's card stands.
const double _tourWidth = 320;

// A step's card: the popover's cut panel, raised on its edge, holding the
// step's place, its title and words, and its buttons.
class _TourCard extends StatelessWidget {
  const _TourCard({required this.step, required this.tour});

  final CyberdeckTourStep step;
  final RawTourDetails tour;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final border = cyberdeckBorder(theme, RawCorner.medium);
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // In a short window the words scroll, the buttons stay in view.
        Flexible(
          child: SingleChildScrollView(
            // Each step starts at its top.
            key: ValueKey(tour.step),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  tour.stepLabel,
                  style: theme.textTheme.caption.copyWith(color: c.textMuted),
                ),
                const SizedBox(height: CyberdeckSpacing.tight),
                if (step.media case final media?) ...[
                  media,
                  const SizedBox(height: CyberdeckSpacing.small),
                ],
                Semantics(
                  header: true,
                  child: Text(
                    step.title,
                    style: theme.textTheme.heading.copyWith(color: c.text),
                  ),
                ),
                const SizedBox(height: CyberdeckSpacing.tight),
                Text(
                  step.body,
                  style: theme.textTheme.body.copyWith(color: c.textMuted),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: CyberdeckSpacing.regular),
        // Skip (not on the last step), Back (from the second), and Next or
        // Done, which takes the first focus. Keyed, so the focus stays on
        // Next as Back appears before it.
        Wrap(
          alignment: WrapAlignment.end,
          spacing: CyberdeckSpacing.small,
          runSpacing: CyberdeckSpacing.small,
          children: [
            if (!tour.isLast)
              CyberdeckButton.text(
                key: const ValueKey('skip'),
                onPressed: tour.skip,
                child: Text(words.tourSkipButtonLabel),
              ),
            if (tour.back case final back?)
              CyberdeckButton(
                key: const ValueKey('back'),
                onPressed: back,
                child: Text(words.backButtonTooltip),
              ),
            CyberdeckButton.primary(
              key: const ValueKey('next'),
              autofocus: true,
              onPressed: tour.next,
              child: Text(
                tour.isLast ? words.doneButtonLabel : words.tourNextButtonLabel,
              ),
            ),
          ],
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth < _tourWidth ? box.maxWidth : _tourWidth;
        return SizedBox(
          width: width,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: c.raised,
              shape: border.copyWith(
                side: BorderSide(color: c.edge, width: theme.stroke * 1.5),
              ),
            ),
            child: ClipPath(
              clipper: ShapeBorderClipper(
                shape: border,
                textDirection: Directionality.of(context),
              ),
              child: Padding(
                padding: const EdgeInsets.all(CyberdeckSpacing.medium),
                child: content,
              ),
            ),
          ),
        );
      },
    );
  }
}

// The dim over the screen with the spotlight cut to a panel's corners, the
// cut edged as a panel is.
class _CutSpotlight extends CustomPainter {
  _CutSpotlight({
    required this.hole,
    required this.shape,
    required this.dim,
    required this.edge,
    required this.width,
    required this.direction,
  });

  final Rect? hole;
  final ShapeBorder shape;
  final Color dim;
  final Color edge;
  final double width;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final screen = Path()..addRect(Offset.zero & size);
    final cut = hole;
    if (cut == null) {
      canvas.drawPath(screen, Paint()..color = dim);
      return;
    }
    final outline = shape.getOuterPath(cut, textDirection: direction);
    canvas
      ..drawPath(
        // The cut-out as a second contour of one even-odd path: a
        // Path.combine difference comes back uncut on the web.
        Path()
          ..fillType = PathFillType.evenOdd
          ..addPath(screen, Offset.zero)
          ..addPath(outline, Offset.zero),
        Paint()..color = dim,
      )
      ..drawPath(
        outline,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..color = edge,
      );
  }

  @override
  bool shouldRepaint(_CutSpotlight old) =>
      old.hole != hole ||
      old.shape != shape ||
      old.dim != dim ||
      old.edge != edge ||
      old.width != width ||
      old.direction != direction;
}
