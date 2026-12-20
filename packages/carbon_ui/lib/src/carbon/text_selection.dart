import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'layer.dart' show CarbonFocusBorder;
import 'parts/menu.dart';
import 'theme.dart';
import 'parts/styled.dart';

/// Carbon's menu over a selection: Cut, Copy, Paste, Select all and what else
/// the platform offers, in the app's language. On a phone or a tablet a row of
/// menu rows above the selection, on a desktop a column of them at the pointer,
/// both on Carbon's floating menu plane.
///
/// ```dart
/// RawTextField(contextMenuBuilder: CarbonTextSelectionMenu.editable)
/// ```
///
/// {@category Forms}
class CarbonTextSelectionMenu extends StatelessWidget {
  /// A menu of [buttonItems] at [anchors].
  const CarbonTextSelectionMenu({
    super.key,
    required this.anchors,
    required this.buttonItems,
  });

  /// Where the selection is ([EditableTextState.contextMenuAnchors]).
  final TextSelectionToolbarAnchors anchors;

  /// The entries ([EditableTextState.contextMenuButtonItems]).
  final List<ContextMenuButtonItem> buttonItems;

  /// The menu for [editableTextState]'s selection, for a field's
  /// `contextMenuBuilder`. On a phone the bar keeps clear of the field's
  /// frame, and so of its focus border.
  static Widget editable(
    BuildContext context,
    EditableTextState editableTextState,
  ) => CarbonTextSelectionMenu(
    anchors: _clearOfFrame(editableTextState),
    buttonItems: editableTextState.contextMenuButtonItems,
  );

  @override
  Widget build(BuildContext context) => RawTextSelectionMenu(
    anchors: anchors,
    buttonItems: buttonItems,
    builder: _card,
  );

  static Widget _card(BuildContext context, RawTextSelectionMenuDetails menu) {
    final bar = menu.layout == RawTextSelectionMenuLayout.bar;
    final theme = CarbonTheme.of(context);
    final entries = [
      for (final item in menu.items)
        RawButton(
          onPressed: item.onPressed,
          enabled: item.onPressed != null,
          semanticLabel: item.label,
          excludeSemantics: true,
          mouseCursor: carbonCursor(const []),
          builder: (context, states, _) {
            final row = CarbonMenuRow(
              label: item.label,
              enabled: item.onPressed != null,
              styles: [theme.menuStyle],
              focused: states.contains(WidgetState.focused),
              highlighted:
                  states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.pressed),
            );
            // A row centres its words in the height it is given: in the bar, as
            // tall as its words.
            return bar
                ? IntrinsicWidth(child: IntrinsicHeight(child: row))
                : row;
          },
        ),
    ];
    // A control to the next or the previous page of a bar too wide for the
    // screen: a row of the menu's own with a chevron for its words.
    Widget page(bool forward, VoidCallback onPressed) => RawButton(
      onPressed: onPressed,
      semanticLabel: forward
          ? RawWidgetsLocalizations.of(context).nextPageTooltip
          : RawWidgetsLocalizations.of(context).previousPageTooltip,
      excludeSemantics: true,
      builder: (context, states, _) {
        final row = CarbonMenuRow(
          label: '',
          content: _PageChevron(forward: forward),
          enabled: true,
          styles: [theme.menuStyle],
          focused: states.contains(WidgetState.focused),
          highlighted:
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed),
        );
        return IntrinsicWidth(child: IntrinsicHeight(child: row));
      },
    );
    final rows = bar
        ? RawTextSelectionMenuBar(
            previousBuilder: (context, onPressed) => page(false, onPressed),
            nextBuilder: (context, onPressed) => page(true, onPressed),
            children: entries,
          )
        : IntrinsicWidth(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: entries,
            ),
          );
    return CarbonPanel(
      style: RawStyleOf([theme.menuStyle], const {}),
      child: bar
          ? rows
          : ConstrainedBox(
              constraints: const BoxConstraints(minWidth: carbonMenuMinWidth),
              child: rows,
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

/// Carbon's selection handles: a square in the interactive blue on a stem under
/// each end of the selection, square cornered as every Carbon part. On a
/// desktop there are none, as a pointer selects by dragging.
///
/// ```dart
/// RawTextField(selectionControls: CarbonTextSelectionControls.forPlatform(defaultTargetPlatform))
/// ```
///
/// {@category Forms}
abstract final class CarbonTextSelectionControls {
  /// The handles for a phone or a tablet.
  static final TextSelectionControls touch = _CarbonHandles(
    handleSize: (lineHeight) => const Size(22.0, 22.0),
    handleBuilder: (context, type, lineHeight) {
      final c = CarbonTheme.of(context).colors;
      return CustomPaint(painter: _HandlePainter(c.interactive));
    },
  );

  /// The handles for [platform]: [touch] on Android, iOS and Fuchsia, none on
  /// macOS, Windows and Linux.
  static TextSelectionControls forPlatform(TargetPlatform platform) =>
      switch (platform) {
        TargetPlatform.android ||
        TargetPlatform.fuchsia ||
        TargetPlatform.iOS => touch,
        _ => RawTextSelectionControls.platform(platform),
      };
}

// Carbon's handles, each in a [_GrabArea].
class _CarbonHandles extends RawTextSelectionControls {
  _CarbonHandles({required super.handleSize, required super.handleBuilder});

  @override
  Widget buildHandle(
    BuildContext context,
    TextSelectionHandleType type,
    double textLineHeight, [
    VoidCallback? onTap,
  ]) =>
      _GrabArea(child: super.buildHandle(context, type, textLineHeight, onTap));
}

// Takes every touch in the 48 px square centred on the handle's box, from the
// box's top down. Carbon's handle hangs inside the field's box, where the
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
  const _HandlePainter(this.fill);

  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    const side = 10.0;
    final head = Rect.fromLTWH(
      x - side / 2,
      size.height - side - 4,
      side,
      side,
    );
    canvas
      ..drawRect(
        Rect.fromLTRB(x - 1, 0, x + 1, head.top),
        Paint()..color = fill,
      )
      ..drawRect(head, Paint()..color = fill);
  }

  @override
  bool shouldRepaint(_HandlePainter oldDelegate) => oldDelegate.fill != fill;
}

/// Carbon's lens over the text under a drag on Android and iOS: square, edged
/// in border-subtle on Carbon's drop shadow, placed and moved as the platform's
/// own.
///
/// ```dart
/// RawTextField(magnifierConfiguration: CarbonTextMagnifier.configuration)
/// ```
///
/// {@category Forms}
class CarbonTextMagnifier extends StatelessWidget {
  /// A lens over the drag [magnifierInfo] tells of.
  const CarbonTextMagnifier({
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
    TargetPlatform.android || TargetPlatform.iOS => CarbonTextMagnifier(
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
    final c = CarbonTheme.of(context).colors;
    return RawTextMagnifier(
      magnifierInfo: magnifierInfo,
      controller: controller,
      decoration: MagnifierDecoration(
        shape: RoundedRectangleBorder(
          side: BorderSide(color: c.borderSubtle01),
        ),
        shadows: c.dropShadow,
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
        ..strokeCap = StrokeCap.square
        ..strokeJoin = StrokeJoin.miter,
    );
  }

  @override
  bool shouldRepaint(_ChevronPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.toRight != toRight;
}

// [state]'s anchors, moved out to the edges of the field's frame (the
// [CarbonFocusBorder] round it, within a line of its text) when the selection
// is on its first line (the bar above) or its last (the bar below), so a
// phone's bar never covers the focus border. A desktop's list stands at the
// pointer, as given.
TextSelectionToolbarAnchors _clearOfFrame(EditableTextState state) {
  final anchors = state.contextMenuAnchors;
  final below = anchors.secondaryAnchor;
  final bar = switch (defaultTargetPlatform) {
    TargetPlatform.android ||
    TargetPlatform.fuchsia ||
    TargetPlatform.iOS => true,
    TargetPlatform.macOS ||
    TargetPlatform.linux ||
    TargetPlatform.windows => false,
  };
  final words = state.renderEditable;
  if (!bar || below == null || !words.attached || !words.hasSize) {
    return anchors;
  }
  RenderBox? box;
  state.context.visitAncestorElements((element) {
    if (element.widget is! CarbonFocusBorder) return true;
    final found = element.findRenderObject();
    if (found is RenderBox && found.attached && found.hasSize) box = found;
    return false;
  });
  final frame = box;
  if (frame == null) return anchors;
  final top = words.localToGlobal(Offset.zero).dy;
  final bottom = words.localToGlobal(Offset(0, words.size.height)).dy;
  final line = words.preferredLineHeight;
  final frameTop = frame.localToGlobal(Offset.zero).dy;
  final frameBottom = frame.localToGlobal(Offset(0, frame.size.height)).dy;
  // A focus border further out is a larger part's, not the field's frame.
  if (top - frameTop > line || frameBottom - bottom > line) return anchors;
  final above = anchors.primaryAnchor;
  return TextSelectionToolbarAnchors(
    primaryAnchor: above.dy < top + line / 2
        ? Offset(above.dx, math.min(above.dy, frameTop))
        : above,
    secondaryAnchor: below.dy > bottom - line / 2
        ? Offset(below.dx, math.max(below.dy, frameBottom))
        : below,
  );
}
