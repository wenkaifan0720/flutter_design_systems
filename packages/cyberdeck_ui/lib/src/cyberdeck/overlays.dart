/// Cyberdeck's overlays: [CyberdeckDialog], a cut panel with a band of
/// hazard stripes at its top (in the danger text colour when it confirms a loss);
/// [CyberdeckSheet], a panel from the foot with its top corners cut; and a
/// toast ([showCyberdeckToast]) with a bar of the fill text colour at its start.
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
import 'label.dart';
import 'lists.dart' show CyberdeckHazard;

export 'package:ui_core/ui_core.dart' show RawMenuEntry;

import 'theme.dart';

/// A dialog: a panel cut 18 on a line of the fill text colour, a 10 px band of
/// hazard stripes across its top, its [title] in condensed capitals, its
/// [content], and its [actions] at its foot (the main one last). An [icon]
/// stands in for the diamond before the title. With
/// [isDestructiveAction] the band and the line take the danger text colour: kept for a
/// dialog that confirms a loss. Reads [CyberdeckThemeData.dialogStyle]
/// (`fill`, `edge`, `shape`).
///
/// ```dart
/// showCyberdeckDialog(context: context, builder: (context) => CyberdeckDialog(title: const Text('Delete book?'), isDestructiveAction: true, actions: [CyberdeckButton(onPressed: keep, child: const Text('Keep')), CyberdeckButton.primary(isDestructiveAction: true, onPressed: delete, child: const Text('Delete'))]))
/// ```
class CyberdeckDialog extends StatelessWidget {
  /// A dialog reading [title].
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

  /// What the dialog asks or says: a [Text] is set in condensed capitals,
  /// Cyberdeck's lettering ([capitals]); any other widget is laid out as
  /// given.
  final Widget title;

  /// Whether a [Text] title is set in capitals, as the theme's lettering
  /// sets them. Pass false to show the title as written, for names such as
  /// file names.
  final bool capitals;

  /// What a screen reader calls the dialog: [title]'s words when null.
  final String? semanticLabel;

  /// Before the title in place of the diamond, any widget, sized 20 and
  /// coloured as the diamond (the danger text colour with [isDestructiveAction]).
  final Widget? icon;

  /// More: a sentence, a field.
  ///
  /// It shrinks to the space the dialog has under its title and over its
  /// actions; content that may run longer goes in a scroll view
  /// (`SingleChildScrollView`, a `ListView`), which then scrolls there.
  final Widget? content;

  /// Its buttons, the main one last.
  final List<Widget> actions;

  /// Whether it confirms a loss: the hazard band and the line in the danger
  /// text colour.
  final bool isDestructiveAction;

  /// Overrides, over [CyberdeckThemeData.dialogStyle]: `fill`, `edge` or
  /// `side`, `shape`, `corners`, `padding`, `minimumSize` (its width
  /// widens the 480 the dialog stands at most), `foreground` and
  /// `textStyle` for the title, `iconSize`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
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
                      padding:
                          layered.padding(dir) ??
                          const EdgeInsets.fromLTRB(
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
                          if (content != null) ...[
                            const SizedBox(height: CyberdeckSpacing.small),
                            Flexible(
                              child: DefaultTextStyle(
                                style: theme.textTheme.body.copyWith(
                                  color: c.textMuted,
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
/// showCyberdeckDialog<bool>(context: context, builder: (context) => const CyberdeckDialog(title: Text('Delete book?')))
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
      motion: const RawMotion.spring(dampingRatio: 1, stiffness: 1400),
      isAlert: isAlert,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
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

/// A sheet's panel: its top corners cut 18 on a line of the fill text colour, its
/// [title], a close button, its [child] and [footer] buttons. Reads
/// [CyberdeckThemeData.sheetStyle]: `fill`, `edge` or `side`,
/// `padding`, `minimumSize` (its width widens the 640 the sheet stands at
/// most), `foreground` and `textStyle` for the title, `corners` for the
/// top cut.
///
/// ```dart
/// CyberdeckSheet(title: const Text('Sort by'), onClose: close, child: options)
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

  /// Its name: a [Text] is set in condensed capitals; any other widget is
  /// laid out as given.
  final Widget? title;

  /// Called by its close button; null for none.
  final VoidCallback? onClose;

  /// Buttons at its foot.
  final List<Widget> footer;

  /// Overrides, over [CyberdeckThemeData.sheetStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.sheetStyle], const {});
    final cut = theme.shapeScheme.corners.radius(
      layered.corners?.topStart ?? RawCorner.extraLarge,
    );
    final words = RawWidgetsLocalizations.of(context);
    final media = MediaQuery.of(context);
    final least = layered.minimumSize;
    return ConstrainedBox(
      constraints: cyberdeckConstraints(
        layered,
        maxWidth: math.max(640, least?.width ?? 0),
        maxHeight: media.size.height * 0.9,
      ),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: layered.backgroundColor ?? c.raised,
          shape: cyberdeckShapeOr(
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
          ),
        ),
        child: Padding(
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
          child: Column(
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
/// [style] reads only `fill`, `foreground`, `edge`, `side`, `shape`,
/// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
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
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawBottomSheetRoute<T>(
      motion: const RawMotion.spring(dampingRatio: 1, stiffness: 1000),
      barrierColor: theme.colors.scrim,
      barrierDismissible: barrierDismissible,
      semanticLabel: semanticLabel ?? cyberdeckSemanticLabelOf(title),
      snapSizes: snapSizes,
      initialSize: initialSize,
      sheetController: sheetController,
      enableDrag: enableDrag,
      builder: (context, details) => CyberdeckTheme(
        data: theme,
        child: PrimaryScrollController(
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

  /// Overrides, over [CyberdeckThemeData.toastStyle]: `fill`, `edge` or
  /// `side`, `shape`, `corners`, `padding`, `foreground` and `textStyle`
  /// for the message, `iconSize`, `minimumSize` (its width widens the 440 a
  /// toast stands at most).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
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

/// Shows a toast at the foot of the screen: [message] (and a [title]), with
/// an [actionLabel] button calling [onAction]. It leaves after [duration],
/// unless given 4 s, or 10 s with an action, time to reach its key;
/// [persist] keeps it until it is closed. A screen reader hears
/// [semanticLabel], or the [Text]s' words.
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

/// A side panel sliding in from the reading end or start on ui_core's
/// [RawSideSheetRoute]. Runs down to the shell's navigation bar only when
/// present, covering any page footer below it (and running to the screen's foot
/// when the bar is absent). Reads [CyberdeckThemeData.sheetStyle].
///
/// ```dart
/// CyberdeckSideSheet(title: const Text('Inspector'), onClose: () {}, child: const Text('Details'))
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

  /// Its name: a [Text] is set in condensed capitals; any other widget is
  /// laid out as given.
  final Widget? title;

  /// Called by the header close button; null omits the button.
  final VoidCallback? onClose;

  /// Optional footer action controls.
  final List<Widget> footer;

  /// Overrides, over [CyberdeckThemeData.sheetStyle].
  ///
  /// `shape`, `borderRadius` and `corners` don't apply: a side sheet stands
  /// flush to the window's side, square.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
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
          child: Column(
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
      ),
    );
  }
}

/// Shows a modal [CyberdeckSideSheet] on ui_core's [RawSideSheetRoute],
/// running down to the shell's navigation bar only and covering any page footer
/// below it.
///
/// [style] reads only `fill`, `foreground`, `edge`, `side`, `padding`,
/// `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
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
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawSideSheetRoute<T>(
      motion: const RawMotion.spring(dampingRatio: 1, stiffness: 1000),
      edge: edge,
      width: width,
      barrierColor: theme.colors.scrim,
      barrierDismissible: barrierDismissible,
      semanticLabel: semanticLabel ?? cyberdeckSemanticLabelOf(title),
      builder: (context, details) => CyberdeckTheme(
        data: theme,
        child: CyberdeckSideSheet(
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

  /// What it does: a [Text] is set in the button's lettering; any other
  /// widget is laid out as given.
  final Widget label;

  /// Callback invoked when selected.
  final VoidCallback onPressed;

  /// A leading icon, any widget, sized and coloured by the row's `IconTheme`.
  final Widget? icon;

  /// Whether the action confirms a destructive change.
  final bool isDestructiveAction;
}

/// A list of cut action buttons shown inside [showCyberdeckActionSheet].
///
/// ```dart
/// CyberdeckActionSheet(actions: [CyberdeckActionSheetItem(label: Text('Rename'), onPressed: () {})])
/// ```
class CyberdeckActionSheet extends StatelessWidget {
  /// An action sheet listing [actions].
  const CyberdeckActionSheet({super.key, required this.actions, this.style});

  /// Action items rendered as full-width buttons.
  final List<CyberdeckActionSheetItem> actions;

  /// Overrides for every button, over [CyberdeckThemeData.actionSheetStyle]
  /// and the buttons' own theme: any of a button's slots.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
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

/// Shows a [CyberdeckActionSheet] standing on the shell's navigation bar only
/// on phones (covering any page footer below it) or as a centered dialog on
/// desks.
///
/// [style] reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`,
/// `side`, `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
/// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
/// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
/// `backgroundBuilder` and `foregroundBuilder`.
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

  /// Overrides, over [CyberdeckThemeData.popoverStyle] and
  /// [CyberdeckThemeData.menuStyle]: `fill`, `edge` or `side`, `shape`,
  /// `corners`, `padding`, `minimumSize` (its width is the narrowest the
  /// panel stands, 120 by default).
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize` and `fixedSize`.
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
    final border = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final least = layered.minimumSize?.width ?? 120;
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
                  padding:
                      layered.padding(dir) ??
                      const EdgeInsets.all(CyberdeckSpacing.regular),
                  child: overlayBuilder(context, info),
                ),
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

  /// Overrides, over [CyberdeckThemeData.popoverStyle] and
  /// [CyberdeckThemeData.menuStyle], as [CyberdeckPopover.style].
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize` and `fixedSize`.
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
    final border = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final least = layered.minimumSize?.width ?? 120;
    return RawPopover(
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
  /// A tooltip displaying [message] (or [richMessage]) over [child].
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

  /// Tooltip copy.
  final String? message;

  /// Tooltip copy with spans of its own styles, in place of [message]; a
  /// screen reader hears its plain text.
  final InlineSpan? richMessage;

  /// Target widget.
  final Widget child;

  /// Overrides, over [CyberdeckThemeData.tooltipStyle]: `fill`, `edge` or
  /// `side`, `shape`, `corners`, `padding`, `foreground`, `textStyle`,
  /// `minimumSize` (its width widens the 240 a tip stands at most).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tooltipStyle], const {});
    final words = message ?? richMessage!.toPlainText();
    final least = layered.minimumSize;
    final border = cyberdeckBorder(
      theme,
      RawCorner.extraSmall,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    return MergeSemantics(
      child: _DeckTipGuard(
        builder: (context, hidden) => RawTooltipFocusTrigger(
          child: RawTooltipPlacement(
            builder: (context, positionDelegate) => RawTooltip(
              semanticsTooltip: words,
              hoverDelay: const Duration(milliseconds: 450),
              positionDelegate: positionDelegate,
              tooltipBuilder: (context, animation) => hidden
                  ? const SizedBox.shrink()
                  : FadeTransition(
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
    this.semanticLabel,
    this.onPressed,
    this.icon,
    this.shortcut,
    this.isDestructiveAction = false,
  });

  /// What it does: any widget, set in the menu's body style.
  final Widget label;

  /// What a screen reader calls it: [label]'s words when null.
  final String? semanticLabel;

  /// Action invoked when selected; null disables the item.
  final VoidCallback? onPressed;

  /// A leading icon, any widget, sized and coloured by the row's `IconTheme`.
  final Widget? icon;

  /// Optional keyboard shortcut hint (e.g. `Text('Ctrl+D')`), in the
  /// read-out surface.
  final Widget? shortcut;

  /// Whether the item represents a destructive action.
  final bool isDestructiveAction;
}

/// A flat cut dropdown menu panel triggered by [anchorBuilder]. Uses
/// [RawPopover] with keyboard arrow navigation and inverted fill-text colour active
/// rows. Reads [CyberdeckThemeData.menuStyle].
///
/// ```dart
/// CyberdeckMenu(items: [CyberdeckMenuItem(label: const Text('Rename'), onPressed: () {})], anchorBuilder: (context, anchor) => CyberdeckButton(onPressed: anchor.toggle, child: const Text('Menu')))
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

  /// Overrides, over [CyberdeckThemeData.menuStyle]: the panel's `fill`,
  /// `edge` or `side`, `shape` and `corners`, `minimumSize` (its width is
  /// the narrowest the panel stands, 180 by default); the rows' `overlay` by
  /// state, `padding`, `foreground`, `textStyle` and `iconSize`.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize` and `mouseCursor`.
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
      borderRadius: layered.borderRadius,
    );
    final least = layered.minimumSize?.width ?? 180;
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
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: layered.backgroundColor ?? c.raised,
                shape: border.copyWith(side: cyberdeckMenuSide(theme, layered)),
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
                          style: style,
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
      ),
    );
  }
}

/// A menu panel's outline: the style's `side`, else its `edge` colour at
/// the look's stroke and a half.
BorderSide cyberdeckMenuSide(CyberdeckThemeData theme, RawStyleOf layered) =>
    layered.side ??
    BorderSide(
      color: layered.sideColor ?? theme.colors.fillEdge,
      width: theme.stroke * 1.5,
    );

/// A menu row's fill and text colour in [states]: the fill colour (the
/// danger colour for a loss) under the pointer, the focus and a press, the
/// style's `overlay` over the panel's background where one is given.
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

class _DeckMenuRow extends StatelessWidget {
  const _DeckMenuRow({
    required this.item,
    required this.onSelected,
    this.style,
  });

  final CyberdeckMenuItem item;
  final VoidCallback onSelected;
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    return RawButton(
      mouseCursor: cyberdeckCursor([style, theme.menuStyle]),
      onPressed: item.onPressed == null ? null : onSelected,
      semanticLabel: item.semanticLabel ?? cyberdeckSemanticLabelOf(item.label),
      builder: (context, states, _) {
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
                  if (item.icon != null) ...[
                    IconTheme.merge(
                      data: IconThemeData(
                        size: layered.iconSize ?? 16,
                        color: layered.iconColor ?? ink,
                      ),
                      child: item.icon!,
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

  /// Overrides, over [CyberdeckThemeData.menuStyle], as [CyberdeckMenu.style];
  /// the panel stands 180 to 300 wide unless `minimumSize` widens it.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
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
      borderRadius: layered.borderRadius,
    );
    final least = layered.minimumSize?.width ?? 180;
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
        child: cyberdeckSized(
          layered,
          ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: least,
              maxWidth: info.maxSize.width.clamp(least, math.max(least, 300)),
              maxHeight: info.maxSize.height,
            ),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: layered.backgroundColor ?? c.raised,
                shape: border.copyWith(side: cyberdeckMenuSide(theme, layered)),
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
      ),
      itemBuilder: (context, entry, level, states) {
        final row = RawStyleOf([style, theme.menuStyle], states);
        final (:fill, :ink, :active) = cyberdeckMenuRowColors(
          theme,
          row,
          states,
          loss: entry.isDestructiveAction,
        );
        return ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: ColoredBox(
            color: fill,
            child: Padding(
              padding:
                  row.padding(dir) ??
                  const EdgeInsets.symmetric(
                    horizontal: CyberdeckSpacing.regular,
                    vertical: CyberdeckSpacing.small,
                  ),
              child: Row(
                children: [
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
                  if (entry.isSubmenu)
                    cyberdeckGlyph(
                      context,
                      RawGlyph.chevronEnd,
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

// ---------------------------------------------------------------------------
// Tour
// ---------------------------------------------------------------------------

/// One step of a [CyberdeckTour]: the part it points at and what its card says.
@immutable
class CyberdeckTourStep {
  /// A step pointing at [target]; with none its card stands in the middle of
  /// the screen (a welcome, a last word).
  const CyberdeckTourStep({
    this.target,
    required this.title,
    required this.body,
    this.media,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of the part the step points at; null: no part.
  final GlobalKey? target;

  /// What the step is about: its card's title, and the name a screen reader
  /// hears with the step's place ("Search, Step 1 of 3").
  final String title;

  /// What the card says.
  final String body;

  /// A picture over the title; null: none.
  final Widget? media;

  /// The side of the target the card stands on; it flips to the other side
  /// when that one lacks room.
  final RawPopoverSide side;

  /// Whether the target takes pointers through the spotlight.
  final bool targetInteractive;
}

/// A tour: walks a person through a screen a step at a time, each part it points at cut out of the dim
/// in a spotlight with a panel's cut corners, edged as a panel is, and the
/// popover's cut panel beside it with the step's place, its title and words,
/// and Skip, Back and Next as Cyberdeck's text button, button and primary
/// button.
///
/// [step] is the step shown, null for none: the page holds it, as a tab
/// bar's index. Next moves on and finishes on the last step ([onFinish]),
/// Back returns a step, Skip or Escape ends the tour early ([onSkip]); each
/// calls [onStepChanged] with the step to show, null when it ends. The
/// target is scrolled into view and followed through scrolls and resizes;
/// the card stands beside it on [CyberdeckTourStep.side], flipping when that
/// side lacks room, mirrored right to left. Focus moves into the card on
/// Next, Tab stays inside it, and returns to where it was when the tour
/// ends; each step is announced with its title and its place, and the
/// screen behind is hidden from a screen reader.
///
/// ```dart
/// CyberdeckTour(steps: [CyberdeckTourStep(target: searchKey, title: 'Search', body: 'Find any task by its words.')], step: step, onStepChanged: (s) => setState(() => step = s), child: page)
/// ```
class CyberdeckTour extends StatelessWidget {
  /// A tour of [child] through [steps], at [step].
  const CyberdeckTour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    required this.child,
    this.onFinish,
    this.onSkip,
  });

  /// The steps, in order.
  final List<CyberdeckTourStep> steps;

  /// The step shown; null: no tour.
  final int? step;

  /// Called with the step to show next; null when the tour ends.
  final ValueChanged<int?> onStepChanged;

  /// Called when Done ends the tour on its last step.
  final VoidCallback? onFinish;

  /// Called when Skip or Escape ends the tour early.
  final VoidCallback? onSkip;

  /// The screen the tour walks.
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
