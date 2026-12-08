// What a Frosted field shows while you edit in it, in place of Material's:
// the selection handles (a bead of the accent on a stem), the menu over a
// selection (a pane of frosted glass with a row of words on a phone, a column
// by a desktop's pointer) and the lens over a drag on a phone (the menu's
// glass). The field itself is ui_core's, and so are its gestures, autofill,
// IME and semantics.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'components/pressable/pressable.dart';
import 'parts/styled.dart';
import 'theme.dart';

/// Whether [platform] edits by touch: handles and a menu over the selection,
/// rather than a pointer's right-click menu.
bool frostedTouchEditing(TargetPlatform platform) => switch (platform) {
  TargetPlatform.android ||
  TargetPlatform.fuchsia ||
  TargetPlatform.iOS => true,
  TargetPlatform.macOS ||
  TargetPlatform.windows ||
  TargetPlatform.linux => false,
};

/// Frosted's selection handles: a bead of the accent on a hairline stem,
/// under the selection's ends. On a desktop there are none, as a pointer
/// selects by dragging.
///
/// ```dart
/// RawTextField(selectionControls: FrostedTextSelectionControls.of(defaultTargetPlatform))
/// ```
class FrostedTextSelectionControls extends TextSelectionControls
    with TextSelectionHandleControls {
  FrostedTextSelectionControls._(this._touch);

  /// The handles a phone or a tablet draws.
  static final FrostedTextSelectionControls touch =
      FrostedTextSelectionControls._(true);

  /// A desktop's: none.
  static final FrostedTextSelectionControls desktop =
      FrostedTextSelectionControls._(false);

  /// The controls for [platform].
  static FrostedTextSelectionControls of(TargetPlatform platform) =>
      frostedTouchEditing(platform) ? touch : desktop;

  final bool _touch;
  static const double _side = 22;

  @override
  Size getHandleSize(double textLineHeight) =>
      _touch ? const Size(_side, _side) : Size.zero;

  @override
  Offset getHandleAnchor(TextSelectionHandleType type, double textLineHeight) =>
      _touch ? const Offset(_side / 2, 0) : Offset.zero;

  @override
  Widget buildHandle(
    BuildContext context,
    TextSelectionHandleType type,
    double textLineHeight, [
    VoidCallback? onTap,
  ]) {
    if (!_touch) return const SizedBox.shrink();
    final t = FrostedTheme.of(context);
    // The overlay that stands it takes the drags and taps, as it does
    // Material's; the grab area keeps them from the field around it.
    return _GrabArea(
      child: SizedBox.square(
        dimension: _side,
        child: CustomPaint(
          painter: _HandlePainter(
            t.colorScheme.accent,
            t.colorScheme.surface,
            FrostedStrokes.regular,
          ),
        ),
      ),
    );
  }
}

// Takes every touch in the 48 px square centred on the handle's box, from the
// box's top down. Frosted's handle hangs inside the field's box, where the
// field takes a drag of its own; without this a drag that starts beside the
// handle would scroll the field rather than move the handle. The line the
// handle marks, above the box, stays the field's, as on TextField.
class _GrabArea extends SingleChildRenderObjectWidget {
  const _GrabArea({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderGrabArea();
}

// Material's least touch target (kMinInteractiveDimension).
const double _minGrab = 48;

class _RenderGrabArea extends RenderProxyBox {
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final square = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: math.max(size.width, _minGrab),
      height: math.max(size.height, _minGrab),
    );
    if (position.dy < 0 || !square.contains(position)) return false;
    hitTestChildren(result, position: position);
    result.add(BoxHitTestEntry(this, position));
    return true;
  }
}

class _HandlePainter extends CustomPainter {
  _HandlePainter(this.color, this.rim, this.stroke);

  final Color color;
  final Color rim;
  final double stroke;

  @override
  void paint(Canvas canvas, Size s) {
    final m = s.width / 2;
    final ink = Paint()
      ..color = color
      ..strokeWidth = stroke * 2
      ..isAntiAlias = true;
    canvas.drawLine(Offset(m, 0), Offset(m, 8), ink);
    canvas.drawCircle(Offset(m, 14), 7, Paint()..color = rim);
    canvas.drawCircle(Offset(m, 14), 6, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_HandlePainter o) =>
      o.color != color || o.rim != rim || o.stroke != stroke;
}

/// The menu over a selection: Cut, Copy, Paste, Select all and what else
/// the platform offers, on a pane of frosted glass: a row of words over the
/// selection on a phone, a column of rows by a desktop's pointer, in the
/// app's language.
///
/// ```dart
/// RawTextField(contextMenuBuilder: FrostedTextContextMenu.editable)
/// ```
class FrostedTextContextMenu extends StatelessWidget {
  /// A menu of [buttonItems] at [anchors].
  const FrostedTextContextMenu({
    super.key,
    required this.anchors,
    required this.buttonItems,
  });

  /// Where the selection is: the menu stands above it, or below when there
  /// is no space.
  final TextSelectionToolbarAnchors anchors;

  /// What the menu offers.
  final List<ContextMenuButtonItem> buttonItems;

  /// The menu for [state]'s selection: `EditableText.contextMenuBuilder`.
  static Widget editable(BuildContext context, EditableTextState state) =>
      FrostedTextContextMenu(
        anchors: state.contextMenuAnchors,
        buttonItems: state.contextMenuButtonItems,
      );

  /// The text for [item]: its own label, else its kind's word in the
  /// app's language (Cut, Copy, Paste, Select all...), ui_core's
  /// ([RawWidgetsLocalizations]).
  static String labelOf(BuildContext context, ContextMenuButtonItem item) =>
      RawTextSelectionMenu.labelOf(context, item);

  @override
  Widget build(BuildContext context) {
    if (buttonItems.isEmpty) return const SizedBox.shrink();
    final t = FrostedTheme.of(context);
    final touch = frostedTouchEditing(RawPlatformScope.of(context));
    // Each item stands at least the floor square: the box a tap reaches.
    final floor = FrostedBreakpoints.hitTargetOf(context);
    final items = [
      for (final item in buttonItems)
        FrostedPressable(
          onPressed: item.onPressed,
          semanticLabel: labelOf(context, item),
          radius: t.corner(RawCorner.medium, FrostedCorners.r12),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: floor, minWidth: floor),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: FrostedSpacing.s14,
              ),
              child: Align(
                alignment: touch
                    ? Alignment.center
                    : AlignmentDirectional.centerStart,
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  labelOf(context, item),
                  maxLines: 1,
                  style: t.textTheme.labelLarge.copyWith(
                    color: t.colorScheme.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
    ];
    // A control to the next or the previous page of a bar too wide for the
    // screen: an entry of the menu's own with a chevron for its words.
    Widget page(bool forward, VoidCallback onPressed) => FrostedPressable(
      onPressed: onPressed,
      semanticLabel: forward
          ? RawWidgetsLocalizations.of(context).nextPageTooltip
          : RawWidgetsLocalizations.of(context).previousPageTooltip,
      radius: t.corner(RawCorner.medium, FrostedCorners.r12),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: floor, minWidth: floor),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: FrostedSpacing.s14),
          child: Align(
            alignment: touch
                ? Alignment.center
                : AlignmentDirectional.centerStart,
            widthFactor: 1,
            heightFactor: 1,
            child: DefaultTextStyle(
              style: t.textTheme.labelLarge.copyWith(
                color: t.colorScheme.textPrimary,
              ),
              child: _PageChevron(forward: forward),
            ),
          ),
        ),
      ),
    );
    final pane = DecoratedBox(
      decoration: ShapeDecoration(
        color: t.glass.menu,
        shadows: t.shadows.menu,
        shape: FrostedStyleLayers.moved(t, FrostedCorners.medium).copyWith(
          side: BorderSide(
            color: t.glass.menuEdge,
            width: FrostedStrokes.hairline,
          ),
        ),
      ),
      child: touch
          ? RawTextSelectionMenuBar(
              previousBuilder: (context, onPressed) => page(false, onPressed),
              nextBuilder: (context, onPressed) => page(true, onPressed),
              children: items,
            )
          : IntrinsicWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: items,
              ),
            ),
    );
    final padding = MediaQuery.paddingOf(context);
    if (touch) {
      const gap = 8.0;
      final above = padding.top + gap;
      final shift = Offset(gap, above);
      return Padding(
        padding: EdgeInsets.fromLTRB(gap, above, gap, gap),
        child: CustomSingleChildLayout(
          delegate: TextSelectionToolbarLayoutDelegate(
            anchorAbove: anchors.primaryAnchor - shift - const Offset(0, gap),
            anchorBelow:
                (anchors.secondaryAnchor ?? anchors.primaryAnchor) -
                shift +
                const Offset(0, gap),
          ),
          child: pane,
        ),
      );
    }
    final shift = Offset(padding.left, padding.top);
    return Padding(
      padding: EdgeInsets.fromLTRB(padding.left, padding.top, 0, 0),
      child: CustomSingleChildLayout(
        delegate: DesktopTextSelectionToolbarLayoutDelegate(
          anchor: anchors.primaryAnchor - shift,
        ),
        child: pane,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<TextSelectionToolbarAnchors>('anchors', anchors),
      )
      ..add(
        IterableProperty<ContextMenuButtonItem>('buttonItems', buttonItems),
      );
  }
}

/// Frosted's lens over the text under a drag on Android and iOS: the menu's
/// pane of glass (its corners, hairline edge and shadow), placed and moved as
/// the platform's own.
///
/// ```dart
/// RawTextField(magnifierConfiguration: FrostedTextMagnifier.configuration)
/// ```
class FrostedTextMagnifier extends StatelessWidget {
  /// A lens over the drag [magnifierInfo] tells of.
  const FrostedTextMagnifier({
    super.key,
    required this.magnifierInfo,
    this.controller,
  });

  /// The lens on Android and iOS, none elsewhere: a field's
  /// `magnifierConfiguration`.
  static const TextMagnifierConfiguration configuration =
      TextMagnifierConfiguration(magnifierBuilder: _build);

  static Widget? _build(
    BuildContext context,
    MagnifierController controller,
    ValueNotifier<MagnifierInfo> magnifierInfo,
  ) => switch (RawPlatformScope.of(context)) {
    TargetPlatform.android || TargetPlatform.iOS => FrostedTextMagnifier(
      magnifierInfo: magnifierInfo,
      controller: controller,
    ),
    _ => null,
  };

  /// Where the drag is, from the configuration's builder.
  final ValueNotifier<MagnifierInfo> magnifierInfo;

  /// Shows and hides the lens, from the configuration's builder.
  final MagnifierController? controller;

  @override
  Widget build(BuildContext context) {
    final t = FrostedTheme.of(context);
    return RawTextMagnifier(
      magnifierInfo: magnifierInfo,
      controller: controller,
      decoration: MagnifierDecoration(
        shape: FrostedStyleLayers.moved(t, FrostedCorners.medium).copyWith(
          side: BorderSide(
            color: t.glass.menuEdge,
            width: FrostedStrokes.hairline,
          ),
        ),
        shadows: t.shadows.menu,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ValueNotifier<MagnifierInfo>>(
          'magnifierInfo',
          magnifierInfo,
        ),
      )
      ..add(
        DiagnosticsProperty<MagnifierController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      );
  }
}

// A page control's arrow: a chevron toward the line's start for the previous
// page and toward its end for the next, in the row's text colour, three
// quarters as tall as its text.
class _PageChevron extends StatelessWidget {
  const _PageChevron({required this.forward});

  final bool forward;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style;
    final side = (style.fontSize ?? 14) * 0.75;
    return SizedBox.square(
      dimension: side,
      child: CustomPaint(
        painter: _ChevronPainter(
          style.color ?? const Color(0xFF000000),
          toRight: forward == (Directionality.of(context) == TextDirection.ltr),
        ),
      ),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  const _ChevronPainter(this.color, {required this.toRight});

  final Color color;
  final bool toRight;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width / 2;
    final x = (size.width - w) / 2;
    final h = size.height;
    final (from, to) = toRight ? (x, x + w) : (x + w, x);
    canvas.drawPath(
      Path()
        ..moveTo(from, 0)
        ..lineTo(to, h / 2)
        ..lineTo(from, h),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = (h / 6).clamp(1.5, 2.5)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_ChevronPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.toRight != toRight;
}
