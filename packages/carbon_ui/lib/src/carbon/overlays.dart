/// What Carbon lays over a page: a dialog (a plane on the one shadow, the
/// page dimmed under it), a sheet (a plane sliding up from the foot) and a
/// toast (a note at the foot).
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'icons.dart';
import 'parts/styled.dart';
import 'parts/words.dart';
import 'layer.dart';
import 'feedback.dart' show CarbonTone;
import 'parts/notification.dart';
import 'theme.dart';

/// Carbon's modal sizes (`Modal`'s `size`).
///
/// {@category Overlays}
enum CarbonModalSize {
  /// 48 % of the window at `md`, 32 % at `lg`, 24 % at `xlg`.
  xs,

  /// 60 %, 42 %, 36 %.
  sm,

  /// Carbon's default: 84 %, 60 %, 48 %.
  md,

  /// 96 %, 84 %, 72 %.
  lg,
}

/// Carbon's modal (`Modal`): a `layer-01` plane framed 1 px in
/// `border-subtle-01`, as wide as Carbon's [size] makes it at the window's
/// breakpoint (the whole screen below `md`, 672), at most 90 % of the
/// window high (84 % from `lg` for `md`). An optional [label] in
/// `label-01` over the [title] in `heading-03`, 16 in, Carbon's 48 close
/// key at the top end, the [content] in `body-01` (words kept off the last
/// fifth), scrolling, and the [actions] sharing a 64-high foot, each a
/// 64-high button with its text at the top start, the main one last.
/// Fields inside stand on `layer-01`.
///
/// ```dart
/// CarbonDialog(title: const Text('Remove this book?'), content: const Text('Its notes go with it.'), actions: [CarbonButton(onPressed: cancel, child: const Text('Keep')), CarbonButton.primary(isDestructiveAction: true, onPressed: remove, child: const Text('Remove'))])
/// ```
///
/// {@category Overlays}
class CarbonDialog extends StatelessWidget {
  /// A modal.
  const CarbonDialog({
    super.key,
    this.title,
    this.label,
    this.content,
    this.actions = const [],
    this.size = CarbonModalSize.md,
    this.onClose,
    this.showClose = true,
    this.style,
  });

  /// The modal's heading (Carbon's `modalHeading`), in `heading-03`.
  final Widget? title;

  /// Carbon's `modalLabel`: a few words over the heading in `label-01`.
  final Widget? label;

  /// What it says; longer than the modal, it scrolls between the heading
  /// and the foot. A [Text] keeps off the last fifth, as Carbon's words do.
  final Widget? content;

  /// Its keys, the main one last; they share the 64-high foot.
  final List<Widget> actions;

  /// Carbon's size.
  final CarbonModalSize size;

  /// Called by the close key; null: the key closes the route.
  final VoidCallback? onClose;

  /// Whether the close key shows.
  final bool showClose;

  /// Overrides, over [CarbonThemeData.dialogStyle]: its fill
  /// ([RawStyle.backgroundColor]), its frame ([RawStyle.side], else [RawStyle.sideColor]),
  /// its outline ([RawStyle.shape], [RawStyle.borderRadius] or
  /// [RawStyle.corners]), [RawStyle.shadows], the heading's words
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]), its size
  /// ([RawStyle.minimumSize], [RawStyle.maximumSize], [RawStyle.fixedSize])
  /// and what stands under and over it ([RawStyle.backgroundBuilder],
  /// [RawStyle.foregroundBuilder]); the theme's [RawStyle.motion] is the
  /// spring [showCarbonDialog] lays it down on.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final CarbonStyle? style;

  /// Carbon's width for [size] in a window [window] wide.
  static double widthFor(CarbonModalSize size, double window) {
    if (window < 672) return window;
    final share = window >= 1312
        ? switch (size) {
            CarbonModalSize.xs => 0.24,
            CarbonModalSize.sm => 0.36,
            CarbonModalSize.md => 0.48,
            CarbonModalSize.lg => 0.72,
          }
        : window >= 1056
        ? switch (size) {
            CarbonModalSize.xs => 0.32,
            CarbonModalSize.sm => 0.42,
            CarbonModalSize.md => 0.60,
            CarbonModalSize.lg => 0.84,
          }
        : switch (size) {
            CarbonModalSize.xs => 0.48,
            CarbonModalSize.sm => 0.60,
            CarbonModalSize.md => 0.84,
            CarbonModalSize.lg => 0.96,
          };
    return window * share;
  }

  /// Carbon's greatest height for [size] in a window of [window].
  static double heightFor(CarbonModalSize size, Size window) {
    if (window.width < 672) return window.height;
    if (window.width < 1056) return window.height * 0.9;
    return window.height *
        switch (size) {
          CarbonModalSize.xs => 0.48,
          CarbonModalSize.sm => 0.72,
          CarbonModalSize.md => 0.84,
          CarbonModalSize.lg => 0.96,
        };
  }

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.dialogStyle], const {});
    final window = MediaQuery.sizeOf(context);
    final phone = window.width < 672;
    final width = widthFor(size, window.width);
    final most = heightFor(size, window);
    final text = theme.textTheme;
    final words = content;
    final heading = Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        CarbonSpacing.spacing05,
        CarbonSpacing.spacing05,
        CarbonSpacing.spacing09,
        0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null) ...[
            DefaultTextStyle.merge(
              style: text.label01.copyWith(color: c.textSecondary),
              child: label!,
            ),
            const SizedBox(height: CarbonSpacing.spacing02),
          ],
          if (title != null)
            Semantics(
              header: true,
              namesRoute: true,
              child: carbonText(
                title!,
                style: text.heading03
                    .merge(layered.textStyle)
                    .copyWith(color: layered.foregroundColor ?? c.textPrimary),
              ),
            ),
        ],
      ),
    );
    final body = words == null
        ? null
        : SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(
              CarbonSpacing.spacing05,
              CarbonSpacing.spacing03,
              CarbonSpacing.spacing05,
              CarbonSpacing.spacing09,
            ),
            child: DefaultTextStyle.merge(
              style: text.body01.copyWith(color: c.textPrimary),
              child: words is Text || words is RichText
                  ? LayoutBuilder(
                      builder: (context, box) => Padding(
                        // Carbon's `calc(20% - spacing-07)` after words.
                        padding: EdgeInsetsDirectional.only(
                          end: math.max(0, box.maxWidth * 0.2 - 32),
                        ),
                        child: words,
                      ),
                    )
                  : words,
            ),
          );
    final column = Column(
      mainAxisSize: phone ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heading,
        const SizedBox(height: CarbonSpacing.spacing03),
        if (body != null)
          phone ? Expanded(child: body) : Flexible(child: body)
        else if (phone)
          const Spacer(),
        if (actions.isNotEmpty) _ModalFoot(actions: actions),
      ],
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      namesRoute: title == null ? true : null,
      label: title == null
          ? RawWidgetsLocalizations.of(context).dialogLabel
          : null,
      child: SizedBox(
        width: layered.fixedSize?.width ?? width,
        height: phone ? window.height : null,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: most),
          child: carbonLayers(
            layered,
            const {},
            CarbonFrame(
              decoration: carbonStyledDecoration(
                theme,
                layered,
                CarbonDecoration(fill: c.layer01, edge: c.borderSubtle01),
                corners: const RawCorners.all(RawCorner.none),
                size: Size(width, 240),
              ),
              // Carbon's frame stands outside what it holds (border-box).
              child: CarbonLayer(
                level: 1,
                child: Stack(
                  children: [
                    Padding(padding: const EdgeInsets.all(1), child: column),
                    if (showClose)
                      PositionedDirectional(
                        top: 1,
                        end: 1,
                        child: _ModalClose(onPressed: onClose),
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<CarbonModalSize>('size', size));
  }
}

// Carbon's `.cds--modal-close`: 48 square, the 20 close glyph in
// `icon-primary`, `layer-hover` under a pointer, a 2 px `focus` frame on the
// keyboard.
class _ModalClose extends StatelessWidget {
  const _ModalClose({this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = CarbonTheme.of(context).colors;
    return RawButton(
      onPressed: onPressed ?? () => Navigator.maybePop(context),
      semanticLabel: RawWidgetsLocalizations.of(context).closeButtonLabel,
      excludeSemantics: true,
      builder: (context, states, _) => RawTapTargetPadding(
        child: CarbonFocusBorder(
          shown: states.contains(WidgetState.focused),
          child: ColoredBox(
            color:
                states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.pressed)
                ? c.layerHoverAt(1)
                : const Color(0x00000000),
            child: SizedBox.square(
              dimension: 48,
              child: Center(
                child: CarbonIcon(
                  CarbonIcons.close,
                  size: 20,
                  color: c.iconPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Carbon's modal foot (`.cds--modal-footer.cds--btn-set`): 64 high, the
// keys sharing it (one alone takes the end half), each 64 high with its
// words 15 down from the top and 16 in, a 1 px `button-separator` between.
class _ModalFoot extends StatelessWidget {
  const _ModalFoot({required this.actions});

  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    const foot = RawStyle(
      minimumSize: WidgetStatePropertyAll(Size(0, 64)),
      // Carbon's 14 / 32 inside a 1 px border, the words' line 18 high: at
      // 1x the 64 holds them 15 down; larger text grows the foot, 15 below.
      padding: WidgetStatePropertyAll(
        EdgeInsetsDirectional.fromSTEB(16, 15, 64, 15),
      ),
      alignment: AlignmentDirectional.topStart,
    );
    RawStyle over(RawStyle? slot) => (slot ?? const RawStyle()).merge(foot);
    return CarbonTheme(
      data: theme.copyWith(
        buttonStyle: over(theme.buttonStyle),
        primaryButtonStyle: over(theme.primaryButtonStyle),
        textButtonStyle: over(theme.textButtonStyle),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: IntrinsicHeight(
          child: CustomPaint(
            foregroundPainter: _SeparatorPainter(
              theme.colors.buttonSeparator,
              actions.length < 2 ? 0 : actions.length,
              Directionality.of(context),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (actions.length == 1) const Spacer(),
                for (final a in actions) Expanded(child: a),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SeparatorPainter extends CustomPainter {
  const _SeparatorPainter(this.color, this.count, this.textDirection);

  final Color color;
  final int count;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (count < 2) return;
    final p = Paint()..color = color;
    for (var i = 1; i < count; i++) {
      final x = size.width * i / count;
      final at = textDirection == TextDirection.rtl ? x : x - 1;
      canvas.drawRect(Rect.fromLTWH(at, 0, 1, size.height), p);
    }
  }

  @override
  bool shouldRepaint(_SeparatorPainter old) =>
      old.color != color ||
      old.count != count ||
      old.textDirection != textDirection;
}

/// Lays [builder]'s dialog over the page on the app's root navigator: the
/// page dims, the dialog settles onto it, and Escape or a tap on the dim
/// (unless [barrierDismissible] is false) closes it. [isAlert] marks it an
/// alert for a screen reader.
///
/// ```dart
/// showCarbonDialog<bool>(context: context, builder: (context) => const CarbonDialog(title: Text('Remove this book?')))
/// ```
///
/// {@category Overlays}
Future<T?> showCarbonDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool? barrierDismissible,
  bool isAlert = false,
}) {
  final theme = CarbonTheme.of(context);
  final spring =
      carbonSpring(RawStyleOf([theme.dialogStyle], const {})) ??
      CarbonMotion.of(context).panelSpring;
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawModalDialogRoute<T>(
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      isAlert: isAlert,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.overlay,
      builder: (context, details) => CarbonTheme(
        data: theme,
        child: _ClearOfKeyboard(
          child: SafeArea(
            child: Center(
              child: _LaidDown(
                animation: details.animation,
                child: Builder(builder: builder),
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

// A plane laid on the page on the route's curve: down from 8 px above,
// opaque within the first third. Under Reduce Motion the route fades it.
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
      return Opacity(
        opacity: (t / 0.3).clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, -8 * (1 - t)),
          child: child,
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

/// A sheet: a plane sliding up from the foot, a 32 by 4 grip at its top
/// (pressed, or Down on it, closes it), a [title], a close key, its
/// [child] scrolling, and [footer] keys sharing its foot. Its top corners
/// take the theme's large step (square in Carbon's own), its foot square on
/// the screen's edge.
///
/// [showCarbonBottomSheet] shows one round its content; a page that keeps a
/// sheet standing builds one itself.
///
/// ```dart
/// CarbonSheet(title: const Text('Sort by'), onClose: close, child: choices)
/// ```
///
/// {@category Overlays}
class CarbonSheet extends StatelessWidget {
  /// A sheet.
  const CarbonSheet({
    super.key,
    required this.child,
    this.title,
    this.onClose,
    this.footer = const [],
    this.style,
  });

  /// What the sheet holds.
  final Widget child;

  /// Its name, on one line (a [Text] takes the title style).
  final Widget? title;

  /// Called by its close key; shows one when given.
  final VoidCallback? onClose;

  /// Keys at its foot, sharing the row.
  final List<Widget> footer;

  /// Overrides, over [CarbonThemeData.sheetStyle] (then
  /// [CarbonThemeData.dialogStyle]): its fill ([RawStyle.backgroundColor]), its line
  /// ([RawStyle.side], else [RawStyle.sideColor]), its outline ([RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners] over its own, the top two
  /// large and the foot square), [RawStyle.shadows], the space round what it
  /// holds ([RawStyle.padding]), the title's words ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]), its size ([RawStyle.minimumSize],
  /// [RawStyle.maximumSize], [RawStyle.fixedSize]; [maxWidth] wide and nine
  /// tenths of the screen high at most of its own) and what stands under
  /// and over it ([RawStyle.backgroundBuilder],
  /// [RawStyle.foregroundBuilder]); the theme's [RawStyle.motion] is the
  /// spring it slides up on. `overlay`, `iconColor` and `iconSize` don't
  /// apply: the plane is not a key and holds no glyph of its own.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final CarbonStyle? style;

  /// The widest a sheet stands.
  static const double maxWidth = 560;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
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
      constraints: carbonConstraints(
        layered,
        maxWidth: maxWidth,
        maxHeight: media.size.height * 0.9,
      ),
      child: Semantics(
        explicitChildNodes: true,
        // The frame stands a hair under the sheet's top, so its shadow is
        // drawn whole as it slides up.
        child: Padding(
          padding: const EdgeInsets.only(top: 3),
          child: carbonLayers(
            layered,
            const {},
            CarbonFrame(
              decoration: carbonStyledDecoration(
                theme,
                layered,
                CarbonDecoration(
                  fill: c.layer02,
                  shadows: c.dropShadow,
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
                        const SizedBox(height: CarbonSpacing.spacing05),
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            CarbonSpacing.spacing06,
                            CarbonSpacing.spacing03,
                            CarbonSpacing.spacing05,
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
                                          child: carbonText(
                                            title!,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.heading03
                                                .merge(layered.textStyle)
                                                .copyWith(
                                                  color:
                                                      layered.foregroundColor,
                                                ),
                                          ),
                                        ),
                                ),
                                if (onClose != null)
                                  CarbonIconButton(
                                    icon: carbonGlyph(context, RawGlyph.close),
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
                                  CarbonSpacing.spacing06,
                                  CarbonSpacing.spacing03,
                                  CarbonSpacing.spacing06,
                                  CarbonSpacing.spacing06,
                                ),
                            child: child,
                          ),
                        ),
                        if (footer.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              CarbonSpacing.spacing06,
                              0,
                              CarbonSpacing.spacing06,
                              CarbonSpacing.spacing06,
                            ),
                            child: RawActionBar(
                              spacing: CarbonSpacing.spacing03,
                              overflowSpacing: CarbonSpacing.spacing03,
                              expanded: true,
                              children: footer,
                            ),
                          ),
                      ],
                    ),
                    // The grip: a short bar in the rule's grey; after a key,
                    // the focus rule under it.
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
                                  child: CarbonFocusBorder(
                                    shown: states.contains(WidgetState.focused),
                                    child: SizedBox(
                                      width: 36,
                                      height: 5,
                                      child: CustomPaint(
                                        painter: _GripPainter(
                                          color: c.textSecondary,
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

// The grip: a short bar, square-ended.
class _GripPainter extends CustomPainter {
  const _GripPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    Rect.fromCenter(
      center: size.center(Offset.zero),
      width: size.width,
      height: 4,
    ),
    Paint()..color = color,
  );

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
  final theme = CarbonTheme.of(context);
  final spring =
      carbonSpring(RawStyleOf([theme.sheetStyle], const {})) ??
      CarbonMotion.of(context).sheetSpring;
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawBottomSheetRoute<T>(
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      barrierColor: theme.colors.overlay,
      barrierDismissible: barrierDismissible,
      semanticLabel: semanticLabel,
      builder: (context, details) => CarbonTheme(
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
const double carbonDeskWidth = 1024;

/// A [CarbonSheet] round [builder]'s content, named [title], with a close
/// key and [footer] keys, sliding up from the screen's foot on the app's
/// root navigator: the page dims; a tap on the dim (unless
/// [barrierDismissible] is false), Escape or a drag down closes it. On a
/// desk (from [carbonDeskWidth]) the same content shows as a
/// [CarbonDialog] in the window's middle instead, [footer] its keys (or
/// a close key); with [dialogOnDesk] false it stays a sheet there too.
///
/// ```dart
/// showCarbonBottomSheet(context: context, title: const Text('Sort by'), builder: (context) => choices)
/// ```
///
/// {@category Overlays}
Future<T?> showCarbonBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> footer = const [],
  bool barrierDismissible = true,
  bool dialogOnDesk = true,
}) {
  if (dialogOnDesk && MediaQuery.sizeOf(context).width >= carbonDeskWidth) {
    return showCarbonDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (context) => CarbonDialog(
        title: title,
        content: Builder(builder: builder),
        actions: footer.isNotEmpty
            ? footer
            : [
                CarbonButton.text(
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
    semanticLabel: carbonTextOf(title),
    builder: (context) => CarbonSheet(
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
typedef CarbonSheetEdge = RawSheetEdge;

/// Slides a tall plane in from the window's [edge] (its end by
/// default), a rule down its inner edge, its [title]
/// and a close key at its top, [builder]'s content under them and
/// [footer] keys at its foot. A tap beside it, a drag toward its edge,
/// Escape and Android's back close it.
///
/// ```dart
/// showCarbonSideSheet<void>(context: context, title: const Text('Filters'), builder: (context) => filters)
/// ```
///
/// {@category Overlays}
Future<T?> showCarbonSideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> footer = const [],
  CarbonSheetEdge edge = CarbonSheetEdge.end,
  double width = 400,
}) {
  final theme = CarbonTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  final spring =
      carbonSpring(RawStyleOf([theme.sheetStyle], const {})) ??
      CarbonMotion.of(context).sheetSpring;
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawSideSheetRoute<T>(
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      edge: edge,
      width: width,
      barrierColor: theme.colors.overlay,
      barrierLabel: words.modalBarrierDismissLabel,
      semanticLabel: carbonTextOf(title),
      builder: (context, details) => CarbonTheme(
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
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final pad = MediaQuery.paddingOf(context);
    // The theme's sheet style: its fill, the line down its inner edge, the
    // room round its content and its title's words.
    final layered = RawStyleOf([theme.sheetStyle], const {});
    final pen = layered.side;
    return Semantics(
      explicitChildNodes: true,
      child: ColoredBox(
        color: layered.backgroundColor ?? c.layer02,
        child: CarbonRule(
          color: pen?.style == BorderStyle.none
              ? const Color(0x00000000)
              : pen?.color ?? layered.sideColor ?? c.textSecondary,
          width: pen?.width ?? theme.stroke,
          // The rule stands on the panel's inner edge: the right of a panel
          // on the left, in either reading direction.
          side:
              (details.side == AxisDirection.left) !=
                  (Directionality.of(context) == TextDirection.rtl)
              ? CarbonSide.end
              : CarbonSide.start,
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
                                child: carbonText(
                                  title!,
                                  style: theme.textTheme.heading03
                                      .merge(layered.textStyle)
                                      .copyWith(
                                        color:
                                            layered.foregroundColor ??
                                            c.textPrimary,
                                      ),
                                ),
                              ),
                      ),
                      CarbonIconButton(
                        onPressed: details.close,
                        semanticLabel: words.closeButtonLabel,
                        icon: carbonGlyph(context, RawGlyph.close),
                      ),
                    ],
                  ),
                ),
                CarbonRule(
                  color: c.borderSubtle01,
                  child: const SizedBox(height: 1),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: carbonPadding(
                      layered,
                      context,
                      const EdgeInsets.all(CarbonSpacing.spacing06),
                    ),
                    child: DefaultTextStyle(
                      style: theme.textTheme.body01.copyWith(
                        color: c.textPrimary,
                      ),
                      child: Builder(builder: builder),
                    ),
                  ),
                ),
                if (footer.isNotEmpty) ...[
                  CarbonRule(
                    color: c.borderSubtle01,
                    child: const SizedBox(height: 1),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(CarbonSpacing.spacing05),
                    child: Wrap(
                      alignment: WrapAlignment.end,
                      spacing: CarbonSpacing.spacing03,
                      runSpacing: CarbonSpacing.spacing03,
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

/// One choice of [showCarbonActionSheet].
///
/// {@category Overlays}
@immutable
class CarbonSheetAction<T> {
  /// A choice named [label] that gives [value].
  const CarbonSheetAction({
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

  /// Its glyph, before the text (an [Icon] is redrawn with square caps).
  final Widget? icon;

  /// Whether it destroys something: its key in the danger text colour.
  final bool isDestructiveAction;

  /// Whether it can be chosen.
  final bool enabled;
}

/// Shows an action sheet: a sheet from the screen's foot with its [title]
///, its [message], a key for each action and Cancel under a
/// rule. Gives back the chosen action's value, or null. [style]
/// overrides, over [CarbonThemeData.actionSheetStyle], what
/// [CarbonSheet.style] reads, and the title's words ([RawStyle.foregroundColor],
/// [RawStyle.textStyle]).
///
/// ```dart
/// showCarbonActionSheet<String>(context: context, title: const Text('Middlemarch'), actions: const [CarbonSheetAction(label: 'Move to shelf', value: 'move')])
/// ```
///
/// {@category Overlays}
///
/// [style] reads only `fill`, `foreground`, `edge`, `side`, `shape`,
/// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
/// `fixedSize`, `textStyle`, `shadows`, `backgroundBuilder` and
/// `foregroundBuilder`.
Future<T?> showCarbonActionSheet<T>({
  required BuildContext context,
  required List<CarbonSheetAction<T>> actions,
  Widget? title,
  Widget? message,
  String? cancelLabel,
  CarbonStyle? style,
}) {
  final words = RawWidgetsLocalizations.of(context);
  return _showSheet<T>(
    context: context,
    semanticLabel: carbonTextOf(title),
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
  final List<CarbonSheetAction<T>> actions;
  final String cancelLabel;
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final navigator = Navigator.of(context);
    final own = style?.merge(theme.actionSheetStyle) ?? theme.actionSheetStyle;
    final layered = RawStyleOf([own], const {});
    return CarbonSheet(
      style: own,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Semantics(
              header: true,
              child: carbonText(
                title!,
                textAlign: TextAlign.center,
                style: theme.textTheme.heading03
                    .merge(layered.textStyle)
                    .copyWith(color: layered.foregroundColor ?? c.textPrimary),
              ),
            ),
          if (message != null) ...[
            const SizedBox(height: CarbonSpacing.spacing03),
            carbonText(
              message!,
              textAlign: TextAlign.center,
              style: theme.textTheme.helperText01.copyWith(
                color: c.textSecondary,
              ),
            ),
          ],
          if (title != null || message != null)
            const SizedBox(height: CarbonSpacing.spacing06),
          for (final (i, a) in actions.indexed) ...[
            if (i > 0) const SizedBox(height: CarbonSpacing.spacing03),
            CarbonButton(
              expand: true,
              icon: a.icon,
              isDestructiveAction: a.isDestructiveAction,
              onPressed: a.enabled ? () => navigator.pop<T>(a.value) : null,
              child: Text(a.label),
            ),
          ],
          const SizedBox(height: CarbonSpacing.spacing05),
          CarbonRule(color: c.borderSubtle01, child: const SizedBox(height: 1)),
          const SizedBox(height: CarbonSpacing.spacing03),
          CarbonButton.text(
            expand: true,
            onPressed: () => navigator.pop(),
            child: Text(cancelLabel),
          ),
        ],
      ),
    );
  }
}

/// Shows [showCarbonToast]'s toasts over [child]: install it once, under
/// [CarbonTheme] (`CarbonHost` does).
///
/// ```dart
/// CarbonToaster(child: app)
/// ```
///
/// {@category Overlays}
class CarbonToaster extends StatelessWidget {
  /// A toaster over [child].
  const CarbonToaster({super.key, required this.child, this.style});

  /// The app.
  final Widget child;

  /// Overrides, over [CarbonThemeData.toastStyle], for each note: its
  /// fill ([RawStyle.backgroundColor]), its line ([RawStyle.side], else
  /// [RawStyle.sideColor]), its outline ([RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners], each corner's step),
  /// [RawStyle.shadows], its text ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]), its close glyph ([RawStyle.iconColor],
  /// [RawStyle.iconSize]), the space inside ([RawStyle.padding]), its size
  /// ([RawStyle.minimumSize], [RawStyle.maximumSize], [RawStyle.fixedSize];
  /// Carbon's 288, 352 at `max`), the spring it comes and goes on
  /// ([RawStyle.motion]) and what stands under and over it
  /// ([RawStyle.backgroundBuilder], [RawStyle.foregroundBuilder]).
  /// `overlay` doesn't apply: the note is not a key (its keys tint on
  /// their own).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final layered = RawStyleOf([
      style,
      CarbonTheme.of(context).toastStyle,
    ], const {});
    final spring =
        carbonSpring(layered) ?? CarbonMotion.of(context).panelSpring;
    return RawToaster(
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      constraints: BoxConstraints(
        maxWidth: layered.fixedSize?.width ?? layered.maximumSize?.width ?? 352,
      ),
      toastBuilder: (context, details) => _Toast(details, style),
      child: child,
    );
  }
}

// What showCarbonToast asks of a toast's look, carried in [RawToast.data].
class _ToastLook {
  const _ToastLook(this.tone, this.caption, this.lowContrast);

  final CarbonTone tone;
  final String? caption;
  final bool lowContrast;
}

// A toast's keys on its high-contrast plane: Carbon's tertiary key in the
// plane's `text-inverse` (its edge and words, its fill under a pointer, the
// words then `text-primary`), and the inverse focus. On the low-contrast
// plane the keys stand as on the page.
Widget _inverseKeys(
  CarbonThemeData theme, {
  required bool inverse,
  required Widget child,
}) {
  if (!inverse) return child;
  final c = theme.colors;
  return CarbonTheme(
    data: theme.copyWith(
      colors: c.copyWith(
        buttonTertiary: c.textInverse,
        buttonTertiaryHover: c.textInverse,
        buttonTertiaryActive: c.textInverse,
        textInverse: c.textPrimary,
        iconInverse: c.iconPrimary,
        focus: c.focusInverse,
      ),
    ),
    child: child,
  );
}

// Carbon's toast notification (`ToastNotification`): 288 wide (352 at
// `max`), Carbon's 0 2 6 shadow at 20 %, a 3 px start rule and the 20
// status icon in the tone's `support` colour, the title in
// `heading-compact-01` 16 down, the words in `body-compact-01` with 16
// under them, a caption 8 further, and the 48 close key at the top end.
class _Toast extends StatelessWidget {
  const _Toast(this.details, this.style);

  final RawToastDetails details;
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final t = details.toast;
    final data = t.data;
    final look = data is _ToastLook
        ? data
        : const _ToastLook(CarbonTone.info, null, false);
    final ink = carbonNotificationColors(
      c,
      look.tone,
      lowContrast: look.lowContrast,
    );
    final layered = RawStyleOf([style, theme.toastStyle], const {});
    final words = layered.foregroundColor ?? ink.text;
    final width = MediaQuery.sizeOf(context).width >= 1584 ? 352.0 : 288.0;
    final opacity = details.animation.drive(
      Animatable<double>.fromCallback((v) => v.clamp(0.0, 1.0)),
    );
    final text = theme.textTheme;
    final title = t.titleWidget ?? (t.title == null ? null : Text(t.title!));
    final message = t.messageWidget ?? Text(t.message);
    final caption = look.caption;
    return FadeTransition(
      opacity: opacity,
      child: Semantics(
        liveRegion: true,
        container: true,
        child: CarbonFocusBorder(
          // The toast region reached by F6.
          shown: details.focused,
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            widthFactor: 1,
            heightFactor: 1,
            child: SizedBox(
              width: layered.fixedSize?.width ?? width,
              child: carbonLayers(
                layered,
                const {},
                CarbonFrame(
                  decoration: carbonStyledDecoration(
                    theme,
                    layered,
                    CarbonDecoration(
                      fill: ink.fill,
                      shadows: const [
                        BoxShadow(
                          color: Color(0x33000000),
                          offset: Offset(0, 2),
                          blurRadius: 6,
                        ),
                      ],
                      rules: [
                        CarbonLine(
                          side: CarbonSide.start,
                          color: ink.rule,
                          width: 3,
                        ),
                      ],
                    ),
                    corners: const RawCorners.all(RawCorner.none),
                    size: Size(width, 80),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(width: 16),
                      Padding(
                        padding: const EdgeInsets.only(
                          top: CarbonSpacing.spacing05,
                        ),
                        child: carbonNotificationGlyph(
                          look.tone,
                          layered.iconColor ?? ink.icon,
                          size: layered.iconSize ?? 20,
                        ),
                      ),
                      const SizedBox(width: CarbonSpacing.spacing05),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: CarbonSpacing.spacing05,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (title != null)
                                DefaultTextStyle.merge(
                                  style: text.headingCompact01
                                      .merge(layered.textStyle)
                                      .copyWith(color: words),
                                  child: title,
                                ),
                              DefaultTextStyle.merge(
                                style: text.bodyCompact01.copyWith(
                                  color: words,
                                ),
                                child: message,
                              ),
                              if (caption != null)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top:
                                        CarbonSpacing.spacing05 +
                                        CarbonSpacing.spacing03,
                                  ),
                                  child: Text(
                                    caption,
                                    style: text.bodyCompact01.copyWith(
                                      color: words,
                                    ),
                                  ),
                                ),
                              if (t.actionLabel != null &&
                                  details.runAction != null)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: CarbonSpacing.spacing05,
                                  ),
                                  // On the high-contrast (inverse) plane the
                                  // action takes the plane's ink: its words
                                  // and edge in `text-inverse`, filled with
                                  // it under a pointer, the words then the
                                  // page's, and the inverse focus.
                                  child: _inverseKeys(
                                    theme,
                                    inverse: !look.lowContrast,
                                    child: CarbonButton.tertiary(
                                      small: true,
                                      onPressed: details.runAction!,
                                      child:
                                          t.actionWidget ??
                                          Text(t.actionLabel!),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      CarbonNotificationClose(
                        color: layered.iconColor ?? ink.close,
                        focus: ink.focus,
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
    );
  }
}

/// Shows a toast at the foot of the screen: [message] (and a [title]),
/// with an [actionLabel] key calling [onAction]. It leaves after
/// [duration]; null keeps it until it is closed. A toast with an action
/// stays at least 10 s, long enough to reach its key.
///
/// ```dart
/// showCarbonToast(context, 'Added to your shelf', actionLabel: 'Undo', onAction: undo)
/// ```
///
/// {@category Feedback}
RawToastController showCarbonToast(
  BuildContext context,
  String message, {
  String? title,
  String? caption,
  CarbonTone tone = CarbonTone.info,
  bool lowContrast = false,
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
    data: _ToastLook(tone, caption, lowContrast),
  ),
);

/// The least a toast with an action stays.
const Duration _withAction = Duration(seconds: 10);
