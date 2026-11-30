/// Cyberdeck's overlays: [CyberdeckDialog], a cut panel with a band of
/// hazard stripes at its top (in the danger ink when it confirms a loss);
/// [CyberdeckSheet], a panel from the foot with its top corners cut; and a
/// toast ([showCyberdeckToast]) with a bar of the fill ink at its start.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'button.dart';
import 'cut.dart';
import 'label.dart';
import 'lists.dart' show CyberdeckHazard;
import 'theme.dart';

/// A dialog: a panel cut 18 on a line of the fill ink, a 10 px band of
/// hazard stripes across its top, its [title] in condensed capitals, its
/// [content], and its [actions] at its foot (the main one last). An [icon]
/// stands in for the diamond before the title. With
/// [isDestructiveAction] the band and the line take the danger ink: kept for a
/// dialog that confirms a loss. Reads [CyberdeckThemeData.dialogStyle]
/// (`fill`, `edge`, `shape`).
///
/// ```dart
/// showCyberdeckDialog(context: context, builder: (context) => CyberdeckDialog(title: 'Delete book?', isDestructiveAction: true, actions: [CyberdeckButton(onPressed: keep, child: const Text('Keep')), CyberdeckButton.primary(isDestructiveAction: true, onPressed: delete, child: const Text('Delete'))]))
/// ```
class CyberdeckDialog extends StatelessWidget {
  /// A dialog reading [title].
  const CyberdeckDialog({
    super.key,
    required this.title,
    this.icon,
    this.content,
    this.actions = const [],
    this.isDestructiveAction = false,
    this.style,
  });

  /// What the dialog asks or says, set in condensed capitals: Cyberdeck's
  /// lettering, so a String.
  final String title;

  /// Before the title in place of the diamond, any widget, sized 20 and
  /// inked as the diamond (the danger ink with [isDestructiveAction]).
  final Widget? icon;

  /// More: a sentence, a field.
  ///
  /// It shrinks to the room the dialog has under its title and over its
  /// actions; content that may run longer goes in a scroll view
  /// (`SingleChildScrollView`, a `ListView`), which then scrolls there.
  final Widget? content;

  /// Its buttons, the main one last.
  final List<Widget> actions;

  /// Whether it confirms a loss: the hazard band and the line in the danger
  /// ink.
  final bool isDestructiveAction;

  /// Overrides, over [CyberdeckThemeData.dialogStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final fx = theme.effects;
    final layered = RawStyleOf([style, theme.dialogStyle], const {});
    final dir = Directionality.of(context);
    final border = cyberdeckBorder(
      theme,
      RawCorner.extraLarge,
      corners: layered.corners,
      shape: layered.shape,
    );
    final ink = isDestructiveAction ? c.danger : (layered.edge ?? c.fillEdge);
    final narrow = MediaQuery.sizeOf(context).width < 400;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: title,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: layered.fill ?? c.raised,
            shape: border.copyWith(
              side: BorderSide(color: ink, width: theme.stroke * 1.5),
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
                      padding: const EdgeInsets.fromLTRB(
                        CyberdeckSpacing.large,
                        CyberdeckSpacing.large,
                        CyberdeckSpacing.large,
                        CyberdeckSpacing.regular,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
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
                                                      title,
                                                      cyberdeckLabelStyle(
                                                        context,
                                                        theme
                                                            .textTheme
                                                            .headline,
                                                      ),
                                                    ) -
                                                    (icon == null ? 10 : 20)) /
                                                2)
                                            .clamp(0.0, double.infinity),
                                  ),
                                  child: switch (icon) {
                                    final glyph? => IconTheme.merge(
                                      data: IconThemeData(
                                        size: 20,
                                        color: isDestructiveAction
                                            ? c.danger
                                            : c.fillEdge,
                                      ),
                                      child: SizedBox.square(
                                        dimension: 20,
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
                                child: DefaultTextStyle(
                                  style: cyberdeckLabelStyle(
                                    context,
                                    theme.textTheme.headline,
                                  ),
                                  child: Semantics(
                                    header: true,
                                    child: cyberdeckCaps(context, Text(title)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (content != null) ...[
                            const SizedBox(height: CyberdeckSpacing.small),
                            Flexible(
                              child: DefaultTextStyle(
                                style: theme.textTheme.body.copyWith(
                                  color: c.inkMuted,
                                ),
                                child: content!,
                              ),
                            ),
                          ],
                          if (actions.isNotEmpty) ...[
                            const SizedBox(height: CyberdeckSpacing.regular),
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
                            const SizedBox(height: CyberdeckSpacing.medium),
                            if (narrow && actions.length > 1)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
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
    );
  }
}

/// Shows [builder]'s dialog over a veil, cut in over 140 ms (a fade under
/// Reduce Motion). Escape, back or a tap on the veil closes it unless
/// [barrierDismissible] is false.
///
/// ```dart
/// showCyberdeckDialog<bool>(context: context, builder: (context) => const CyberdeckDialog(title: 'Delete book?'))
/// ```
Future<T?> showCyberdeckDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool? barrierDismissible,
  bool isAlert = false,
}) {
  final theme = CyberdeckTheme.of(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawModalDialogRoute<T>(
      isAlert: isAlert,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      stiffness: 1400,
      builder: (context, details) => CyberdeckTheme(
        data: theme,
        child: _ClearOfKeyboard(
          child: SafeArea(
            child: Center(
              child: Padding(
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

// A panel cut in from its top: revealed downward as the route runs, solid
// from the start, no scale or fade.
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
      if (t >= 1) return child!;
      return ClipRect(
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: t,
          child: Transform.translate(
            offset: Offset(0, -8 * (1 - t)),
            child: child,
          ),
        ),
      );
    },
  );
}

/// A sheet's panel: its top corners cut 18 on a line of the fill ink, its
/// [title], a close button, its [child] and [footer] buttons. Reads
/// [CyberdeckThemeData.sheetStyle].
///
/// ```dart
/// CyberdeckSheet(title: 'Sort by', onClose: close, child: options)
/// ```
class CyberdeckSheet extends StatelessWidget {
  /// A sheet holding [child].
  const CyberdeckSheet({
    super.key,
    required this.child,
    this.title,
    this.onClose,
    this.footer = const [],
    this.style,
  });

  /// What it holds.
  final Widget child;

  /// Its name.
  final String? title;

  /// Called by its close button; null for none.
  final VoidCallback? onClose;

  /// Buttons at its foot.
  final List<Widget> footer;

  /// Overrides, over [CyberdeckThemeData.sheetStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.sheetStyle], const {});
    final cut = theme.shapeScheme.corners.radius(RawCorner.extraLarge);
    final words = RawWidgetsLocalizations.of(context);
    final media = MediaQuery.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: 640,
        maxHeight: media.size.height * 0.9,
      ),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: layered.fill ?? c.raised,
          shape: RawCornerBorder(
            style: RawCornerStyle.bevel,
            borderRadius: BorderRadius.vertical(top: Radius.circular(cut)),
            side: BorderSide(
              color: layered.edge ?? c.fillEdge,
              width: theme.stroke * 1.5,
            ),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            CyberdeckSpacing.large,
            CyberdeckSpacing.regular,
            CyberdeckSpacing.large,
            CyberdeckSpacing.regular + media.padding.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: Container(width: 56, height: 4, color: c.edge)),
              if (title != null || onClose != null)
                Row(
                  children: [
                    Expanded(
                      child: title == null
                          ? const SizedBox.shrink()
                          : DefaultTextStyle(
                              style: cyberdeckLabelStyle(
                                context,
                                theme.textTheme.headline,
                              ),
                              child: Semantics(
                                header: true,
                                child: cyberdeckCaps(context, Text(title!)),
                              ),
                            ),
                    ),
                    if (onClose != null)
                      CyberdeckIconButton(
                        icon: const Icon(LucideIcons.x),
                        semanticLabel: words.closeButtonLabel,
                        onPressed: onClose,
                      ),
                  ],
                ),
              const SizedBox(height: CyberdeckSpacing.small),
              Flexible(child: child),
              if (footer.isNotEmpty) ...[
                const SizedBox(height: CyberdeckSpacing.regular),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: CyberdeckSpacing.small,
                  runSpacing: CyberdeckSpacing.small,
                  children: footer,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows [builder]'s content in a [CyberdeckSheet] standing on the shell's
/// navigation bar only on phones (`< 600 px`)—covering any page footer below
/// it, while toasts still keep clear of both—or as a centered [CyberdeckDialog]
/// at tablet and desktop widths. On a pushed page with the bar hidden, or
/// outside a shell, the sheet stands on the screen's foot. A swipe down,
/// Escape, back, or a tap on the barrier (including over the bottom bar) closes
/// it unless [barrierDismissible] is false.
///
/// ```dart
/// showCyberdeckBottomSheet(context: context, title: 'Sort by', builder: (context) => options)
/// ```
Future<T?> showCyberdeckBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String? title,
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
            title ?? RawWidgetsLocalizations.of(dialogContext).bottomSheetLabel,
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
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawBottomSheetRoute<T>(
      barrierColor: theme.colors.scrim,
      barrierDismissible: barrierDismissible,
      semanticLabel: title,
      snapSizes: snapSizes,
      initialSize: initialSize,
      sheetController: sheetController,
      enableDrag: enableDrag,
      stiffness: 1000,
      builder: (context, details) => CyberdeckTheme(
        data: theme,
        child: PrimaryScrollController(
          controller: details.scrollController,
          child: CyberdeckSheet(
            title: title,
            footer: footer,
            onClose: details.close,
            child: Builder(builder: builder),
          ),
        ),
      ),
    ),
  );
}

/// Shows [showCyberdeckToast]'s toasts over [child]: install it once, under
/// [CyberdeckTheme] (`CyberdeckHost` does).
///
/// ```dart
/// CyberdeckToaster(child: app)
/// ```
class CyberdeckToaster extends StatelessWidget {
  /// A toaster over [child].
  const CyberdeckToaster({super.key, required this.child, this.style});

  /// The app.
  final Widget child;

  /// Overrides, over [CyberdeckThemeData.toastStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) => RawToaster(
    stiffness: 1400,
    constraints: const BoxConstraints(maxWidth: 440),
    toastBuilder: (context, details) => _Toast(details, style),
    child: child,
  );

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
    );
    final opacity = details.animation.drive(
      Animatable<double>.fromCallback((v) => v.clamp(0.0, 1.0)),
    );
    final action = t.actionLabel;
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
              color: layered.fill ?? c.raised,
              shape: border.copyWith(
                side: BorderSide(color: layered.edge ?? c.edge),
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
                        padding: const EdgeInsetsDirectional.fromSTEB(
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
                                  if (t.title != null)
                                    Text(
                                      t.title!,
                                      style: theme.textTheme.bodyStrong,
                                    ),
                                  Text(
                                    t.message,
                                    style: theme.textTheme.body
                                        .copyWith(
                                          color: layered.foreground ?? c.ink,
                                        )
                                        .merge(layered.textStyle),
                                  ),
                                ],
                              ),
                            ),
                            if (action != null && run != null)
                              CyberdeckButton.text(
                                onPressed: run,
                                child: Text(action),
                              ),
                            CyberdeckIconButton(
                              icon: const Icon(LucideIcons.x),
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

/// Shows a toast at the foot of the screen: [message] (and a [title]), with
/// an [actionLabel] button calling [onAction]. It leaves after [duration],
/// never under 4 s, or under 10 s with an action, so it can be read and
/// reached; null keeps it until it is closed.
///
/// ```dart
/// showCyberdeckToast(context, 'Book deleted', actionLabel: 'Undo', onAction: undo)
/// ```
RawToastController showCyberdeckToast(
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
    duration: switch (duration) {
      null => null,
      final d when actionLabel != null && d < _toastWithAction =>
        _toastWithAction,
      final d when d < _toastLeast => _toastLeast,
      final d => d,
    },
  ),
);

// The least a toast stays: one to read, one with an action to reach.
const Duration _toastLeast = Duration(seconds: 4);
const Duration _toastWithAction = Duration(seconds: 10);

// The height of one line of a dialog's [title], set as the title is (in
// capitals, in [style], at the app's text scale and weight).
double _titleLineHeight(BuildContext context, String title, TextStyle style) {
  var resolved = style;
  if (MediaQuery.boldTextOf(context)) {
    resolved = resolved.merge(const TextStyle(fontWeight: FontWeight.bold));
  }
  final painter = TextPainter(
    text: TextSpan(text: title.toUpperCase(), style: resolved),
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
    drawDeckDiamond(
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
    drawDeckDiamond(canvas, Offset(3, cy), 2.8, node);
    drawDeckDiamond(canvas, Offset(size.width - 3, cy), 2.8, node);
  }

  @override
  bool shouldRepaint(_DialogDividerPainter old) =>
      old.ruleColor != ruleColor ||
      old.nodeColor != nodeColor ||
      old.showNodes != showNodes;
}

/// A side panel sliding in from the reading end or start on ui_core's
/// [RawSideSheetRoute]. Runs down to the shell's navigation bar only when
/// present, covering any page footer below it (and running to the screen's foot
/// when the bar is absent). Reads [CyberdeckThemeData.sheetStyle].
///
/// ```dart
/// CyberdeckSideSheet(title: 'Inspector', onClose: () {}, child: const Text('Details'))
/// ```
class CyberdeckSideSheet extends StatelessWidget {
  /// A side sheet holding [child].
  const CyberdeckSideSheet({
    super.key,
    required this.child,
    this.title,
    this.onClose,
    this.footer = const [],
    this.style,
  });

  /// Main body content.
  final Widget child;

  /// Optional uppercase header title.
  final String? title;

  /// Called by the header close button; null omits the button.
  final VoidCallback? onClose;

  /// Optional footer action controls.
  final List<Widget> footer;

  /// Overrides, over [CyberdeckThemeData.sheetStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.sheetStyle], const {});
    final words = RawWidgetsLocalizations.of(context);
    final media = MediaQuery.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: layered.fill ?? c.raised,
        border: BorderDirectional(
          start: BorderSide(
            color: layered.edge ?? c.fillEdge,
            width: theme.stroke * 1.5,
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          CyberdeckSpacing.large,
          CyberdeckSpacing.regular + media.padding.top,
          CyberdeckSpacing.large,
          CyberdeckSpacing.regular + media.padding.bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null || onClose != null)
              Row(
                children: [
                  Expanded(
                    child: title == null
                        ? const SizedBox.shrink()
                        : DefaultTextStyle(
                            style: cyberdeckLabelStyle(
                              context,
                              theme.textTheme.headline,
                            ),
                            child: Semantics(
                              header: true,
                              child: cyberdeckCaps(context, Text(title!)),
                            ),
                          ),
                  ),
                  if (onClose != null)
                    CyberdeckIconButton(
                      icon: const Icon(LucideIcons.x),
                      semanticLabel: words.closeButtonLabel,
                      onPressed: onClose,
                    ),
                ],
              ),
            const SizedBox(height: CyberdeckSpacing.small),
            Expanded(child: child),
            if (footer.isNotEmpty) ...[
              const SizedBox(height: CyberdeckSpacing.regular),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: CyberdeckSpacing.small,
                runSpacing: CyberdeckSpacing.small,
                children: footer,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Shows a modal [CyberdeckSideSheet] on ui_core's [RawSideSheetRoute],
/// running down to the shell's navigation bar only and covering any page footer
/// below it.
///
/// ```dart
/// showCyberdeckSideSheet(context: context, title: 'Filters', builder: (context) => const Text('Options'))
/// ```
Future<T?> showCyberdeckSideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String? title,
  List<Widget> footer = const [],
  RawSheetEdge edge = RawSheetEdge.end,
  double width = 360,
  bool barrierDismissible = true,
}) {
  final theme = CyberdeckTheme.of(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawSideSheetRoute<T>(
      edge: edge,
      width: width,
      barrierColor: theme.colors.scrim,
      barrierDismissible: barrierDismissible,
      semanticLabel: title,
      stiffness: 1000,
      builder: (context, details) => CyberdeckTheme(
        data: theme,
        child: CyberdeckSideSheet(
          title: title,
          footer: footer,
          onClose: details.close,
          child: Builder(builder: builder),
        ),
      ),
    ),
  );
}

/// One choice inside a [CyberdeckActionSheet].
@immutable
class CyberdeckActionSheetItem {
  /// An action labeled [label] calling [onPressed].
  const CyberdeckActionSheetItem({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
  });

  /// Visible label.
  final String label;

  /// Callback invoked when selected.
  final VoidCallback onPressed;

  /// A leading icon, any widget, sized and inked by the row's `IconTheme`.
  final Widget? icon;

  /// Whether the action confirms a destructive change.
  final bool isDestructiveAction;
}

/// A list of cut action buttons shown inside [showCyberdeckActionSheet].
///
/// ```dart
/// CyberdeckActionSheet(actions: [CyberdeckActionSheetItem(label: 'Rename', onPressed: () {})])
/// ```
class CyberdeckActionSheet extends StatelessWidget {
  /// An action sheet listing [actions].
  const CyberdeckActionSheet({super.key, required this.actions});

  /// Action items rendered as full-width buttons.
  final List<CyberdeckActionSheetItem> actions;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, item) in actions.indexed) ...[
        if (i > 0) const SizedBox(height: CyberdeckSpacing.small),
        CyberdeckButton(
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
          child: Text(item.label),
        ),
      ],
    ],
  );
}

/// Shows a [CyberdeckActionSheet] standing on the shell's navigation bar only
/// on phones (covering any page footer below it) or as a centered dialog on
/// desks.
///
/// ```dart
/// showCyberdeckActionSheet(context: context, title: 'Book actions', actions: [CyberdeckActionSheetItem(label: 'Share', onPressed: () {})])
/// ```
Future<void> showCyberdeckActionSheet({
  required BuildContext context,
  String? title,
  required List<CyberdeckActionSheetItem> actions,
}) => showCyberdeckBottomSheet<void>(
  context: context,
  title: title,
  builder: (context) => CyberdeckActionSheet(actions: actions),
);

/// An anchored popover panel on ui_core's [RawPopover]. Renders a cut raised
/// panel with keyboard focus and Escape/outside-tap dismissal.
///
/// ```dart
/// CyberdeckPopover(anchorBuilder: (context, anchor) => CyberdeckButton(onPressed: anchor.toggle, child: const Text('Info')), overlayBuilder: (context, info) => const Text('Details'))
/// ```
class CyberdeckPopover extends StatelessWidget {
  /// A popover pairing [anchorBuilder] with [overlayBuilder].
  const CyberdeckPopover({
    super.key,
    required this.anchorBuilder,
    required this.overlayBuilder,
    this.controller,
    this.placement = const RawPopoverPlacement(matchAnchorWidth: false),
    this.semanticLabel,
    this.style,
  });

  /// Builds the anchor widget that opens the popover.
  final RawOverlayAnchorBuilder anchorBuilder;

  /// Builds the content inside the cut popover panel.
  final RawPopoverOverlayBuilder overlayBuilder;

  /// Optional controller to open or close programmatically.
  final MenuController? controller;

  /// Placement relative to the anchor.
  final RawPopoverPlacement placement;

  /// Semantic name for the popover surface.
  final String? semanticLabel;

  /// Overrides, over [CyberdeckThemeData.menuStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final layered = RawStyleOf([style, theme.menuStyle], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
    );
    return RawPopover(
      controller: controller,
      placement: placement,
      semanticLabel: semanticLabel,
      anchorBuilder: (context, anchor) => _DeckAnchorOpen(
        open: anchor.isOpen,
        child: anchorBuilder(context, anchor),
      ),
      overlayBuilder: (context, info) => CyberdeckTheme(
        data: theme,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: info.maxSize.width.clamp(120, placement.maxWidth),
            maxHeight: info.maxSize.height,
          ),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: layered.fill ?? c.raised,
              shape: border.copyWith(
                side: BorderSide(
                  color: layered.edge ?? c.fillEdge,
                  width: theme.stroke * 1.5,
                ),
              ),
            ),
            child: ClipPath(
              clipper: ShapeBorderClipper(shape: border, textDirection: dir),
              child: Padding(
                padding: const EdgeInsets.all(CyberdeckSpacing.regular),
                child: overlayBuilder(context, info),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A hover- and focus-triggered preview card built on ui_core's [RawPopover].
///
/// ```dart
/// CyberdeckHoverCard(content: const Text('Ursula K. Le Guin'), child: const Text('Author'))
/// ```
class CyberdeckHoverCard extends StatelessWidget {
  /// A hover card wrapping [child] and revealing [content].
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
  });

  /// The trigger widget.
  final Widget child;

  /// Preview content shown inside the cut hover panel.
  final Widget content;

  /// Placement relative to [child].
  final RawPopoverPlacement placement;

  /// Overrides, over [CyberdeckThemeData.menuStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final layered = RawStyleOf([style, theme.menuStyle], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
    );
    return RawPopover(
      trigger: RawPopoverTrigger.hover,
      focusOnOpen: false,
      placement: placement,
      anchorBuilder: (context, _) => child,
      overlayBuilder: (context, info) => CyberdeckTheme(
        data: theme,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: info.maxSize.width.clamp(120, placement.maxWidth),
            maxHeight: info.maxSize.height,
          ),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: layered.fill ?? c.raised,
              shape: border.copyWith(
                side: BorderSide(
                  color: layered.edge ?? c.edge,
                  width: theme.stroke * 1.5,
                ),
              ),
            ),
            child: ClipPath(
              clipper: ShapeBorderClipper(shape: border, textDirection: dir),
              child: Padding(
                padding: const EdgeInsets.all(CyberdeckSpacing.medium),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A high-contrast 45° cut tooltip plate built on Flutter's [RawTooltip] with
/// ui_core's [RawTooltipPlacement] and [RawTooltipFocusTrigger].
///
/// As Material's tooltip, it hides when its control takes a press (a click,
/// or Enter or Space on the focused control) and stays hidden until the
/// pointer or the focus leaves the control; and it never stands over the
/// surface its control opened: a [CyberdeckMenu]'s or a [CyberdeckPopover]'s
/// key keeps its tip hidden while the surface is open.
///
/// ```dart
/// CyberdeckTooltip(message: 'Sync shelf', child: CyberdeckIconButton(icon: const Icon(LucideIcons.refreshCw), semanticLabel: 'Sync', onPressed: () {}))
/// ```
class CyberdeckTooltip extends StatelessWidget {
  /// A tooltip displaying [message] over [child].
  const CyberdeckTooltip({
    super.key,
    required this.message,
    required this.child,
    this.style,
  });

  /// Tooltip copy.
  final String message;

  /// Target widget.
  final Widget child;

  /// Overrides, over [CyberdeckThemeData.tagStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tagStyle], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.extraSmall,
      corners: layered.corners,
      shape: layered.shape,
    );
    return MergeSemantics(
      child: _DeckTipGuard(
        builder: (context, hidden) => RawTooltipFocusTrigger(
          child: RawTooltipPlacement(
            builder: (context, positionDelegate) => RawTooltip(
              semanticsTooltip: message,
              hoverDelay: const Duration(milliseconds: 450),
              positionDelegate: positionDelegate,
              tooltipBuilder: (context, animation) => hidden
                  ? const SizedBox.shrink()
                  : FadeTransition(
                      opacity: animation,
                      child: ExcludeSemantics(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 240),
                          child: DecoratedBox(
                            decoration: ShapeDecoration(
                              color: layered.fill ?? c.ink,
                              shape: border.copyWith(
                                side: BorderSide(
                                  color: layered.edge ?? c.fillEdge,
                                  width: theme.stroke,
                                ),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: CyberdeckSpacing.small,
                                vertical: CyberdeckSpacing.tight,
                              ),
                              child: Text(
                                message,
                                style: theme.textTheme.caption.copyWith(
                                  color: layered.foreground ?? c.ground,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('message', message));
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
        opaque: false,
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

/// One command row inside a [CyberdeckMenu].
@immutable
class CyberdeckMenuItem {
  /// A menu item labeled [label].
  const CyberdeckMenuItem({
    required this.label,
    this.onPressed,
    this.icon,
    this.shortcut,
    this.isDestructiveAction = false,
  });

  /// Visible label.
  final String label;

  /// Action invoked when selected; null disables the item.
  final VoidCallback? onPressed;

  /// A leading icon, any widget, sized and inked by the row's `IconTheme`.
  final Widget? icon;

  /// Optional keyboard shortcut hint (e.g. `Ctrl+D`).
  final String? shortcut;

  /// Whether the item represents a destructive action.
  final bool isDestructiveAction;
}

/// A flat cut dropdown menu panel triggered by [anchorBuilder]. Uses
/// [RawPopover] with keyboard arrow navigation and inverted fill-ink active
/// rows. Reads [CyberdeckThemeData.menuStyle].
///
/// ```dart
/// CyberdeckMenu(items: [CyberdeckMenuItem(label: 'Rename', onPressed: () {})], anchorBuilder: (context, anchor) => CyberdeckButton(onPressed: anchor.toggle, child: const Text('Menu')))
/// ```
class CyberdeckMenu extends StatelessWidget {
  /// A dropdown menu with [items] opened by [anchorBuilder].
  const CyberdeckMenu({
    super.key,
    required this.items,
    required this.anchorBuilder,
    this.controller,
    this.placement = const RawPopoverPlacement(matchAnchorWidth: false),
    this.semanticLabel,
    this.style,
  });

  /// Menu entries.
  final List<CyberdeckMenuItem> items;

  /// Builds the button or widget that toggles the menu.
  final RawOverlayAnchorBuilder anchorBuilder;

  /// Optional controller.
  final MenuController? controller;

  /// Placement relative to the anchor.
  final RawPopoverPlacement placement;

  /// Semantic label for the popup menu.
  final String? semanticLabel;

  /// Overrides, over [CyberdeckThemeData.menuStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final layered = RawStyleOf([style, theme.menuStyle], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
    );
    return RawPopover(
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
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: 180,
            maxWidth: info.maxSize.width.clamp(180, placement.maxWidth),
            maxHeight: info.maxSize.height,
          ),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: layered.fill ?? c.raised,
              shape: border.copyWith(
                side: BorderSide(
                  color: layered.edge ?? c.fillEdge,
                  width: theme.stroke * 1.5,
                ),
              ),
            ),
            child: ClipPath(
              clipper: ShapeBorderClipper(shape: border, textDirection: dir),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  vertical: CyberdeckSpacing.tight,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final item in items)
                      _DeckMenuRow(
                        item: item,
                        onSelected: () {
                          info.close();
                          item.onPressed?.call();
                        },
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

class _DeckMenuRow extends StatelessWidget {
  const _DeckMenuRow({required this.item, required this.onSelected});

  final CyberdeckMenuItem item;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: item.onPressed == null ? null : onSelected,
      semanticLabel: item.label,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final active =
            !off &&
            (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused) ||
                states.contains(WidgetState.pressed));
        final fill = active
            ? (item.isDestructiveAction ? c.danger : c.fill)
            : c.raised;
        final ink = off
            ? c.inkFaint
            : active
            ? (item.isDestructiveAction ? c.onDanger : c.onFill)
            : (item.isDestructiveAction ? c.danger : c.ink);
        return RawTapTargetPadding(
          child: ColoredBox(
            color: fill,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CyberdeckSpacing.regular,
                vertical: CyberdeckSpacing.small,
              ),
              child: Row(
                children: [
                  if (item.icon != null) ...[
                    IconTheme.merge(
                      data: IconThemeData(size: 16, color: ink),
                      child: item.icon!,
                    ),
                    const SizedBox(width: CyberdeckSpacing.small),
                  ],
                  Expanded(
                    child: Text(
                      item.label,
                      style: theme.textTheme.body.copyWith(color: ink),
                    ),
                  ),
                  if (item.shortcut != null) ...[
                    const SizedBox(width: CyberdeckSpacing.medium),
                    Text(
                      item.shortcut!,
                      style: theme.textTheme.mono.copyWith(
                        fontSize: 11,
                        color: active ? ink : c.inkMuted,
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

/// A secondary-click / long-press context menu built on ui_core's
/// [RawContextMenu].
///
/// ```dart
/// CyberdeckContextMenu(entries: [RawMenuEntry(label: 'Copy', onPressed: () {})], child: const Text('Right-click me'))
/// ```
class CyberdeckContextMenu extends StatelessWidget {
  /// A context menu presenting [entries] around [child].
  const CyberdeckContextMenu({
    super.key,
    required this.entries,
    required this.child,
    this.controller,
    this.semanticLabel,
    this.style,
  });

  /// Menu entries.
  final List<RawMenuEntry> entries;

  /// Target region that opens the context menu on secondary click or long press.
  final Widget child;

  /// Optional menu controller.
  final MenuController? controller;

  /// Semantic menu name.
  final String? semanticLabel;

  /// Overrides, over [CyberdeckThemeData.menuStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final layered = RawStyleOf([style, theme.menuStyle], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
    );
    return RawContextMenu(
      menuChildren: entries,
      controller: controller,
      semanticLabel: semanticLabel,
      dividerBuilder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: CyberdeckSpacing.tight),
        child: SizedBox(height: 1, child: ColoredBox(color: c.rule)),
      ),
      surfaceBuilder: (context, info, items) => CyberdeckTheme(
        data: theme,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: 180,
            maxWidth: info.maxSize.width.clamp(180, 300),
            maxHeight: info.maxSize.height,
          ),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: layered.fill ?? c.raised,
              shape: border.copyWith(
                side: BorderSide(
                  color: layered.edge ?? c.fillEdge,
                  width: theme.stroke * 1.5,
                ),
              ),
            ),
            child: ClipPath(
              clipper: ShapeBorderClipper(shape: border, textDirection: dir),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  vertical: CyberdeckSpacing.tight,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: items,
                ),
              ),
            ),
          ),
        ),
      ),
      itemBuilder: (context, entry, level, states) {
        final off = states.contains(WidgetState.disabled);
        final active =
            !off &&
            (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused) ||
                states.contains(WidgetState.pressed));
        final fill = active
            ? (entry.isDestructiveAction ? c.danger : c.fill)
            : c.raised;
        final ink = off
            ? c.inkFaint
            : active
            ? (entry.isDestructiveAction ? c.onDanger : c.onFill)
            : (entry.isDestructiveAction ? c.danger : c.ink);
        return ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: ColoredBox(
            color: fill,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CyberdeckSpacing.regular,
                vertical: CyberdeckSpacing.small,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      entry.label,
                      style: theme.textTheme.body.copyWith(color: ink),
                    ),
                  ),
                  if (entry.shortcut != null) ...[
                    const SizedBox(width: CyberdeckSpacing.medium),
                    Text(
                      entry.shortcut!,
                      style: theme.textTheme.mono.copyWith(
                        fontSize: 11,
                        color: active ? ink : c.inkMuted,
                      ),
                    ),
                  ],
                  if (entry.isSubmenu)
                    Icon(
                      dir == TextDirection.rtl
                          ? LucideIcons.chevronLeft
                          : LucideIcons.chevronRight,
                      size: 14,
                      color: ink,
                    ),
                ],
              ),
            ),
          ),
        );
      },
      child: child,
    );
  }
}
