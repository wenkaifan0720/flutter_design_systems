import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/menu.dart';
import 'theme.dart';

/// Clay's menu over a selection: Cut, Copy, Paste, Select all and what else the
/// platform offers, in the app's language. On a phone or a tablet a row of menu
/// rows above the selection, on a desktop a column of them at the pointer, both
/// on Clay's raised menu panel.
///
/// ```dart
/// RawTextField(contextMenuBuilder: ClayTextSelectionMenu.editable)
/// ```
class ClayTextSelectionMenu extends StatelessWidget {
  /// A menu of [buttonItems] at [anchors].
  const ClayTextSelectionMenu({
    super.key,
    required this.anchors,
    required this.buttonItems,
  });

  /// Where the selection is ([EditableTextState.contextMenuAnchors]).
  final TextSelectionToolbarAnchors anchors;

  /// The entries ([EditableTextState.contextMenuButtonItems]).
  final List<ContextMenuButtonItem> buttonItems;

  /// The menu for [editableTextState]'s selection, for a field's
  /// `contextMenuBuilder`.
  static Widget editable(
    BuildContext context,
    EditableTextState editableTextState,
  ) => ClayTextSelectionMenu(
    anchors: editableTextState.contextMenuAnchors,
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
    final entries = [
      for (final item in menu.items)
        RawButton(
          onPressed: item.onPressed,
          enabled: item.onPressed != null,
          semanticLabel: item.label,
          excludeSemantics: true,
          builder: (context, states, _) {
            final row = ClayMenuRow(label: Text(item.label), states: states);
            return bar ? IntrinsicWidth(child: row) : row;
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
        final row = ClayMenuRow(
          label: _PageChevron(forward: forward),
          states: states,
        );
        return IntrinsicWidth(child: row);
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
    // The panel sizes itself to its widest row; the bar to its page.
    if (!bar) {
      return clayMenuPanel(context, bar ? [rows] : entries);
    }
    return LayoutBuilder(
      builder: (context, room) {
        final paged = _PageWidth(
          maxWidth: room.maxWidth - 2 * clayMenuInset,
          child: rows,
        );
        return clayMenuPanel(context, bar ? [paged] : entries);
      },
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

/// Clay's selection handles: a soft round of the accent's clay, lit at its top
/// and shaded under it, on a stem under each end of the selection. On a desktop
/// there are none, as a pointer selects by dragging.
///
/// ```dart
/// RawTextField(selectionControls: ClayTextSelectionControls.forPlatform(defaultTargetPlatform))
/// ```
abstract final class ClayTextSelectionControls {
  /// The handles for a phone or a tablet.
  static final TextSelectionControls touch = RawTextSelectionControls(
    handleSize: (lineHeight) => const Size(26.0, 28.0),
    handleBuilder: (context, type, lineHeight) {
      final c = ClayTheme.of(context).colors;
      return CustomPaint(
        painter: _HandlePainter(
          c.accent,
          c.accentText,
          c.light.withValues(alpha: 0.6),
          c.clayShade.withValues(alpha: 0.6),
        ),
      );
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

class _HandlePainter extends CustomPainter {
  const _HandlePainter(this.fill, this.stem, this.glow, this.shade);

  final Color fill;
  final Color stem;
  final Color glow;
  final Color shade;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    const radius = 8.0;
    final head = Offset(x, size.height - radius - 5);
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(x - 1, 0, x + 1, head.dy),
          const Radius.circular(1),
        ),
        Paint()..color = stem,
      )
      ..drawCircle(
        head.translate(0, 2),
        radius,
        Paint()
          ..color = shade
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      )
      ..drawCircle(head, radius, Paint()..color = fill)
      ..drawCircle(
        head.translate(-2.5, -2.5),
        3,
        Paint()
          ..color = glow
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
      );
  }

  @override
  bool shouldRepaint(_HandlePainter oldDelegate) =>
      oldDelegate.fill != fill ||
      oldDelegate.stem != stem ||
      oldDelegate.glow != glow ||
      oldDelegate.shade != shade;
}

/// Clay's lens over the text under a drag on Android and iOS: the menu panel's
/// large round corners on a soft shade, placed and moved as the platform's own.
///
/// ```dart
/// RawTextField(magnifierConfiguration: ClayTextMagnifier.configuration)
/// ```
class ClayTextMagnifier extends StatelessWidget {
  /// A lens over the drag [magnifierInfo] tells of.
  const ClayTextMagnifier({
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
    TargetPlatform.android || TargetPlatform.iOS => ClayTextMagnifier(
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
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    return RawTextMagnifier(
      magnifierInfo: magnifierInfo,
      controller: controller,
      decoration: MagnifierDecoration(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(clayMenuRadius(theme)),
        ),
        shadows: [
          BoxShadow(
            color: c.clayShade.withValues(alpha: 0.5),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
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

// The bar as wide as the page it shows, for a panel that sizes itself to its
// widest row: the bar's own intrinsic width is every entry in one row, and a
// bar held to one width keeps it from page to page.
class _PageWidth extends SingleChildRenderObjectWidget {
  const _PageWidth({required this.maxWidth, required super.child});

  // The room the bar has: where it pages.
  final double maxWidth;

  @override
  _RenderPageWidth createRenderObject(BuildContext context) =>
      _RenderPageWidth(maxWidth, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderPageWidth renderObject) {
    renderObject
      ..maxWidth = maxWidth
      ..textDirection = Directionality.of(context);
  }
}

class _RenderPageWidth extends RenderShiftedBox {
  _RenderPageWidth(this._maxWidth, this._textDirection) : super(null);

  double _maxWidth;
  set maxWidth(double value) {
    if (value == _maxWidth) return;
    _maxWidth = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  double _pageWidth(double height) =>
      child
          ?.getDryLayout(BoxConstraints(maxWidth: _maxWidth, maxHeight: height))
          .width ??
      0;

  BoxConstraints _room(BoxConstraints constraints) => BoxConstraints(
    maxWidth: _maxWidth.isFinite ? _maxWidth : constraints.maxWidth,
    maxHeight: constraints.maxHeight,
  );

  @override
  double computeMinIntrinsicWidth(double height) => _pageWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) => _pageWidth(height);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final bar = child;
    if (bar == null) return constraints.smallest;
    return constraints.constrain(bar.getDryLayout(_room(constraints)));
  }

  // The bar pages in the room it measured its page in, as wide as that
  // page, at the start of the width it is given.
  @override
  void performLayout() {
    final bar = child;
    if (bar == null) {
      size = constraints.smallest;
      return;
    }
    bar.layout(_room(constraints), parentUsesSize: true);
    size = constraints.constrain(bar.size);
    (bar.parentData! as BoxParentData).offset = Offset(
      _textDirection == TextDirection.rtl ? size.width - bar.size.width : 0,
      0,
    );
  }
}
