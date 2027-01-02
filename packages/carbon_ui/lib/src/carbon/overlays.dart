/// What opens over a page: dialogs, sheets, action sheets and toasts.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'icons.dart';
import 'parts/styled.dart';
import 'parts/words.dart';
import 'layer.dart';
import 'feedback.dart' show CarbonTone;
import 'parts/field_room.dart';
import 'parts/notification.dart';
import 'route_theme.dart';
import 'theme.dart';

/// How wide a [CarbonDialog] is, from the width of the window. In a window
/// narrower than 672 every dialog fills the screen.
///
/// {@category Overlays}
enum CarbonModalSize {
  /// 48 % of the window from 672, 32 % from 1056 and 24 % from 1312.
  xs,

  /// 60 % of the window from 672, 42 % from 1056 and 36 % from 1312.
  sm,

  /// 84 % of the window from 672, 60 % from 1056 and 48 % from 1312; the
  /// default.
  md,

  /// 96 % of the window from 672, 84 % from 1056 and 72 % from 1312.
  lg,
}

/// A window over the page that asks something or holds a short form. Show it
/// with [showCarbonDialog]; in a narrow window it fills the screen.
///
/// ```dart
/// CarbonDialog(title: const Text('Remove this book?'), content: const Text('Its notes go with it.'), actions: [CarbonButton(onPressed: cancel, child: const Text('Keep')), CarbonButton.primary(isDestructiveAction: true, onPressed: remove, child: const Text('Remove'))])
/// ```
///
/// {@category Overlays}
class CarbonDialog extends StatelessWidget {
  /// A dialog with a [title], a [content] and [actions].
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

  /// The title, usually a [Text].
  final Widget? title;

  /// A small text above the title, such as the name of the item.
  final Widget? label;

  /// The content; it scrolls when it is too high.
  final Widget? content;

  /// The buttons at the bottom, the main action last.
  final List<Widget> actions;

  /// How wide it is.
  final CarbonModalSize size;

  /// Called by the close button; null closes the dialog.
  final VoidCallback? onClose;

  /// Whether it has a close button.
  final bool showClose;

  /// Its style, over [CarbonThemeData.dialogStyle]. `foregroundColor` and
  /// `textStyle` are the title's, and only the width of `fixedSize` counts.
  ///
  /// Doesn't use `iconColor`, `padding`, `minimumSize`, `maximumSize`,
  /// `iconSize` and `overlayColor`. Also uses `backgroundBuilder` and
  /// `foregroundBuilder`.
  final CarbonStyle? style;

  /// The width of a dialog of [size] in a window [window] wide.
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

  /// The greatest height of a dialog of [size] in [window].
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
        ? const SizedBox.shrink()
        : Padding(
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
    final column = RawScrollingBody(
      expand: phone,
      minChildHeight: carbonFieldRoom(context),
      top: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          heading,
          const SizedBox(height: CarbonSpacing.spacing03),
        ],
      ),
      bottom: actions.isEmpty ? null : _ModalFoot(actions: actions),
      child: body,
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
// Where a share would break a word they stand one under the other.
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
      child: _ButtonSet(
        separator: theme.colors.buttonSeparator,
        children: actions,
      ),
    );
  }
}

// The keys side by side, equally wide and as tall as the tallest, [separator]
// over the last pixel of each but the last. Where a share is narrower than a
// key's longest word they take the whole width, one under the other, the last
// (the confirming one) on top, as [RawActionBar] stacks them.
class _ButtonSet extends MultiChildRenderObjectWidget {
  const _ButtonSet({required this.separator, required super.children});

  final Color separator;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderButtonSet(separator, Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderButtonSet renderObject,
  ) => renderObject
    ..separator = separator
    ..textDirection = Directionality.of(context);
}

class _ButtonSetParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderButtonSet extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ButtonSetParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ButtonSetParentData> {
  _RenderButtonSet(this._separator, this._textDirection);

  static const double _least = 64;

  Color _separator;
  set separator(Color value) {
    if (value == _separator) return;
    _separator = value;
    markNeedsPaint();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ButtonSetParentData) {
      child.parentData = _ButtonSetParentData();
    }
  }

  double get _widestWord => getChildrenAsList().fold(
    0,
    (width, key) => math.max(width, key.getMinIntrinsicWidth(double.infinity)),
  );

  // One key alone takes half.
  int get _shares => math.max(2, childCount);

  bool _stacks(double width) =>
      _widestWord > width / _shares + precisionErrorTolerance;

  double _heightOf(RenderBox key, double width) =>
      math.max(_least, key.getMaxIntrinsicHeight(width));

  double _heightAt(double width) {
    final keys = getChildrenAsList();
    return _stacks(width)
        ? keys.fold(0, (height, key) => height + _heightOf(key, width))
        : keys.fold(
            _least,
            (height, key) => math.max(height, _heightOf(key, width / _shares)),
          );
  }

  @override
  double computeMinIntrinsicWidth(double height) => _widestWord;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _shares *
      getChildrenAsList().fold(
        0,
        (width, key) =>
            math.max(width, key.getMaxIntrinsicWidth(double.infinity)),
      );

  @override
  double computeMinIntrinsicHeight(double width) => _heightAt(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _heightAt(width);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    Size(constraints.maxWidth, _heightAt(constraints.maxWidth)),
  );

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    size = computeDryLayout(constraints);
    final keys = getChildrenAsList();
    if (_stacks(width)) {
      var y = 0.0;
      for (final key in keys.reversed) {
        final height = _heightOf(key, width);
        key.layout(BoxConstraints.tightFor(width: width, height: height));
        _place(key, Offset(0, y));
        y += height;
      }
      return;
    }
    final share = width / _shares;
    // From the end edge back, so that one key alone stands at the end.
    for (final (i, key) in keys.reversed.indexed) {
      key.layout(BoxConstraints.tightFor(width: share, height: size.height));
      _place(
        key,
        Offset(
          _textDirection == TextDirection.rtl
              ? share * i
              : width - share * (i + 1),
          0,
        ),
      );
    }
  }

  void _place(RenderBox key, Offset at) =>
      (key.parentData! as _ButtonSetParentData).offset = at;

  @override
  void paint(PaintingContext context, Offset offset) {
    defaultPaint(context, offset);
    if (childCount < 2) return;
    final line = Paint()..color = _separator;
    final stacked = _stacks(size.width);
    for (final key in getChildrenAsList()) {
      final at = (key.parentData! as _ButtonSetParentData).offset;
      final box = at & key.size;
      final Rect edge;
      if (stacked) {
        if (key == firstChild) continue;
        edge = Rect.fromLTWH(0, box.bottom - 1, box.width, 1);
      } else {
        if (key == lastChild) continue;
        edge = _textDirection == TextDirection.rtl
            ? Rect.fromLTWH(box.left, 0, 1, box.height)
            : Rect.fromLTWH(box.right - 1, 0, 1, box.height);
      }
      context.canvas.drawRect(edge.shift(offset), line);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// Shows the dialog that [builder] returns, usually a [CarbonDialog]. Returns
/// what it is closed with, by `Navigator.pop`.
///
/// Escape, or a press beside it, closes it unless [barrierDismissible] is
/// false. Set [isAlert] for a warning, so that a screen reader reads it as one.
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
  final dressed = carbonRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawModalDialogRoute<T>(
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      isAlert: isAlert,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.overlay,
      builder: (context, details) => dressed(
        RawAboveKeyboard(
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
  const _SheetScroll({
    required this.controller,
    required this.childMayScroll,
    required super.child,
  });

  final ScrollController controller;

  // Whether the sheet has a list that scrolls itself, in the room over the
  // keyboard.
  final bool childMayScroll;

  static _SheetScroll? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SheetScroll>();

  @override
  bool updateShouldNotify(_SheetScroll old) =>
      controller != old.controller || childMayScroll != old.childMayScroll;
}

/// A panel that comes up from the bottom of the screen. Usually show one with
/// [showCarbonBottomSheet]; use it by itself for a sheet that stays on the
/// page.
///
/// ```dart
/// CarbonSheet(title: const Text('Sort by'), onClose: close, child: choices)
/// ```
///
/// {@category Overlays}
class CarbonSheet extends StatelessWidget {
  /// A sheet with [child].
  const CarbonSheet({
    super.key,
    required this.child,
    this.title,
    this.onClose,
    this.footer = const [],
    this.style,
  });

  /// The content; it scrolls when it is too high.
  final Widget child;

  /// The title, usually a [Text], on one line.
  final Widget? title;

  /// Called by the close button; null for a sheet without one.
  final VoidCallback? onClose;

  /// The buttons at the bottom, side by side.
  final List<Widget> footer;

  /// Its style, over [CarbonThemeData.sheetStyle] and
  /// [CarbonThemeData.dialogStyle]. `foregroundColor` and `textStyle` are the
  /// title's.
  ///
  /// Doesn't use `iconColor`, `iconSize` and `overlayColor`. Also uses
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CarbonStyle? style;

  /// The greatest width of a sheet.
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
    final dialog = RawBottomSheetRoute.isDialogOf(context);
    final scroll = _SheetScroll.of(context);
    final foot = dialog ? RawCorner.large : RawCorner.none;
    final corners = RawCorners(
      topStart: RawCorner.large,
      topEnd: RawCorner.large,
      bottomStart: foot,
      bottomEnd: foot,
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
                    RawScrollingBody(
                      controller: scroll?.controller,
                      childMayScroll: scroll?.childMayScroll ?? false,
                      minChildHeight: carbonFieldRoom(context),
                      top: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Room for the grip.
                          if (!dialog)
                            const SizedBox(height: CarbonSpacing.spacing05),
                          if (title != null || onClose != null)
                            Padding(
                              padding: EdgeInsetsDirectional.fromSTEB(
                                CarbonSpacing.spacing06,
                                dialog
                                    ? CarbonSpacing.spacing05
                                    : CarbonSpacing.spacing03,
                                CarbonSpacing.spacing05,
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
                                              child: carbonText(
                                                title!,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: theme.textTheme.heading03
                                                    .merge(layered.textStyle)
                                                    .copyWith(
                                                      color: layered
                                                          .foregroundColor,
                                                    ),
                                              ),
                                            ),
                                    ),
                                    if (onClose != null)
                                      CarbonIconButton(
                                        icon: carbonGlyph(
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
                      bottom: footer.isNotEmpty
                          ? Padding(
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
                            )
                          : null,
                      child: Padding(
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
// is false), Escape or a drag down closes it. In a window [dialogFrom] wide it
// stands in the middle.
Future<T?> _showSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  required double? dialogFrom,
  bool barrierDismissible = true,
  String? semanticLabel,
}) => Navigator.of(context, rootNavigator: true).push<T>(
  carbonSheetRoute<T>(
    context: context,
    builder: builder,
    dialogFrom: dialogFrom,
    barrierDismissible: barrierDismissible,
    semanticLabel: semanticLabel,
  ),
);

/// The route of a bottom sheet with what [builder] returns, for the app's root
/// navigator.
///
/// {@category Overlays}
RawBottomSheetRoute<T> carbonSheetRoute<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  double? dialogFrom,
  bool barrierDismissible = true,
  bool childMayScroll = false,
  String? semanticLabel,
}) {
  final theme = CarbonTheme.of(context);
  final spring =
      carbonSpring(RawStyleOf([theme.sheetStyle], const {})) ??
      CarbonMotion.of(context).sheetSpring;
  final dressed = carbonRouteTheme(context);
  return RawBottomSheetRoute<T>(
    // Clear of a phone's status bar, and over its navigation bar.
    useSafeArea: true,
    coversNavigationBar: true,
    // No wider than what it shows: a press beside it is one on the page.
    constraints: const BoxConstraints(),
    dialogFrom: dialogFrom,
    motion: RawMotion.spring(
      dampingRatio: spring.dampingRatio,
      stiffness: spring.stiffness,
    ),
    barrierColor: theme.colors.overlay,
    barrierDismissible: barrierDismissible,
    semanticLabel: semanticLabel,
    builder: (context, details) => dressed(
      _SheetScroll(
        controller: details.scrollController,
        childMayScroll: childMayScroll,
        // A press between its parts is none beside it.
        child: Listener(
          behavior: HitTestBehavior.opaque,
          child: Builder(builder: builder),
        ),
      ),
    ),
  );
}

/// The width from which a window is a desktop's, where a [CarbonScaffold] shows
/// its sidebar.
///
/// {@category Overlays}
const double carbonDeskWidth = 1024;

/// Shows a sheet at the bottom of the screen with what [builder] returns, a
/// [title] and [footer] buttons. Returns what it is closed with, by
/// `Navigator.pop`.
///
/// Escape, dragging it down or a press beside it closes it; the press doesn't
/// when [barrierDismissible] is false. In a window at least [dialogFrom] wide
/// it is a dialog in the middle; null keeps it at the bottom.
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
  double? dialogFrom = 600,
  @Deprecated('Use dialogFrom: null.') bool dialogOnDesk = true,
}) {
  return _showSheet<T>(
    context: context,
    dialogFrom: dialogOnDesk ? dialogFrom : null,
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

/// The side of the window that a side sheet comes from.
///
/// {@category Overlays}
typedef CarbonSheetEdge = RawSheetEdge;

/// Shows a panel as high as the window at its [edge], with a [title], a close
/// button and [footer] buttons, such as for filters or details. Returns what it
/// is closed with, by `Navigator.pop`.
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
  final dressed = carbonRouteTheme(context);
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
            child: RawScrollingBody(
              minChildHeight: carbonFieldRoom(context),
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
                ],
              ),
              bottom: footer.isEmpty
                  ? null
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CarbonRule(
                          color: c.borderSubtle01,
                          child: const SizedBox(height: 1),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(
                            CarbonSpacing.spacing05,
                          ),
                          child: Wrap(
                            alignment: WrapAlignment.end,
                            spacing: CarbonSpacing.spacing03,
                            runSpacing: CarbonSpacing.spacing03,
                            children: footer,
                          ),
                        ),
                      ],
                    ),
              child: Padding(
                padding: carbonPadding(
                  layered,
                  context,
                  const EdgeInsets.all(CarbonSpacing.spacing06),
                ),
                child: DefaultTextStyle(
                  style: theme.textTheme.body01.copyWith(color: c.textPrimary),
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

/// One of the actions in [showCarbonActionSheet].
///
/// {@category Overlays}
@immutable
class CarbonSheetAction<T> {
  /// An action labelled [label] that returns [value].
  const CarbonSheetAction({
    required this.label,
    required this.value,
    this.icon,
    this.isDestructiveAction = false,
    this.enabled = true,
  });

  /// Its label.
  final String label;

  /// What [showCarbonActionSheet] returns when it is chosen.
  final T value;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it deletes something: it is red.
  final bool isDestructiveAction;

  /// Whether it can be chosen.
  final bool enabled;
}

/// Shows a few actions to choose from at the bottom of the screen, with a
/// "Cancel" button. Returns the value of the chosen action, or null.
///
/// In a window at least [dialogFrom] wide it is a dialog in the middle. [style]
/// is over [CarbonThemeData.actionSheetStyle], as [CarbonSheet.style].
///
/// ```dart
/// showCarbonActionSheet<String>(context: context, title: const Text('Middlemarch'), actions: const [CarbonSheetAction(label: 'Move to shelf', value: 'move')])
/// ```
///
/// {@category Overlays}
Future<T?> showCarbonActionSheet<T>({
  required BuildContext context,
  required List<CarbonSheetAction<T>> actions,
  Widget? title,
  Widget? message,
  String? cancelLabel,
  CarbonStyle? style,
  double? dialogFrom = 600,
}) {
  final words = RawWidgetsLocalizations.of(context);
  return _showSheet<T>(
    context: context,
    dialogFrom: dialogFrom,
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

/// The place where [showCarbonToast] shows its toasts, above [child].
/// [CarbonApp] has one already.
///
/// ```dart
/// CarbonToaster(child: app)
/// ```
///
/// {@category Overlays}
class CarbonToaster extends StatelessWidget {
  /// A place for toasts above [child].
  const CarbonToaster({super.key, required this.child, this.style});

  /// Your app.
  final Widget child;

  /// The style of a toast, over [CarbonThemeData.toastStyle]. Only the width of
  /// its sizes counts.
  ///
  /// Doesn't use `padding`, `minimumSize` and `overlayColor`. Also uses
  /// `motion`, `backgroundBuilder` and `foregroundBuilder`.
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
      gap: CarbonSpacing.spacing03,
      toastBuilder: (context, details) => _Toast(details, style),
      child: child,
    );
  }
}

/// How a [CarbonToaster] draws a [RawToast] that has this as its [RawToast.data].
///
/// {@category Feedback}
class CarbonToastLook {
  /// A toast in the colours of [tone], with a [caption] under its text.
  const CarbonToastLook(this.tone, this.caption, this.lowContrast);

  /// Its tone: the icon and the line at its start.
  final CarbonTone tone;

  /// A small text under the message; null for none.
  final String? caption;

  /// Whether it has a light tint of its [tone], and not the page's opposite.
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
    final look = data is CarbonToastLook
        ? data
        : const CarbonToastLook(CarbonTone.info, null, false);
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

/// Shows a short message at the bottom of the screen that goes away by itself
/// after [duration]; null keeps it until it is closed.
///
/// [actionLabel] adds a button that calls [onAction], such as "Undo"; the toast
/// then stays for at least 10 seconds. It is dark in light mode and light in
/// dark mode, unless [lowContrast] gives it a light tint of its [tone].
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
    data: CarbonToastLook(tone, caption, lowContrast),
  ),
);

/// How long a toast with a button stays at least.
const Duration _withAction = Duration(seconds: 10);
