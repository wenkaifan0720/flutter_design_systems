import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'menu.dart';
import 'surface.dart';
import 'theme.dart';

/// Brutal's menu over a selection: Cut, Copy, Paste, Select all and what else
/// the platform offers, in the app's language. On a phone or a tablet a row of
/// menu rows above the selection, on a desktop a column of them at the pointer,
/// both on Brutal's ruled menu panel with its hard shadow.
///
/// ```dart
/// RawTextField(contextMenuBuilder: BrutalTextSelectionMenu.editable)
/// ```
class BrutalTextSelectionMenu extends StatelessWidget {
  /// A menu of [buttonItems] at [anchors].
  const BrutalTextSelectionMenu({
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
  ) => BrutalTextSelectionMenu(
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
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final entries = [
      for (final item in menu.items)
        RawButton(
          onPressed: item.onPressed,
          enabled: item.onPressed != null,
          semanticLabel: item.label,
          excludeSemantics: true,
          builder: (context, states, _) {
            final row = BrutalMenuRow(label: Text(item.label), states: states);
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
        final row = BrutalMenuRow(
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
              children: [
                for (final (i, entry) in entries.indexed) ...[
                  if (i > 0)
                    SizedBox(
                      height: theme.borderWidth,
                      child: ColoredBox(color: theme.ruleColor),
                    ),
                  entry,
                ],
              ],
            ),
          );
    return BrutalSurface(
      clipBehavior: Clip.antiAlias,
      decoration: RawStyleOf([theme.menuStyle], const {}).form(
        BrutalSurfaceDecoration(
          fill: c.surface,
          border: theme.ruleColor,
          foreground: c.foreground,
          shadow: theme.shadowColor,
        ),
      ),
      child: rows,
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

/// Brutal's selection handles: a square block in the signal colour, ruled and
/// shadowed hard, on a stem under each end of the selection. On a desktop there
/// are none, as a pointer selects by dragging.
///
/// ```dart
/// RawTextField(selectionControls: BrutalTextSelectionControls.forPlatform(defaultTargetPlatform))
/// ```
abstract final class BrutalTextSelectionControls {
  /// The handles for a phone or a tablet.
  static final TextSelectionControls touch = RawTextSelectionControls(
    handleSize: (lineHeight) => const Size(24.0, 26.0),
    handleBuilder: (context, type, lineHeight) {
      final theme = BrutalTheme.of(context);
      final rtl = Directionality.of(context) == TextDirection.rtl;
      return CustomPaint(
        painter: _HandlePainter(
          theme.colors.signal,
          theme.colors.foreground,
          theme.shadowColor,
          rtl ? -3.0 : 3.0,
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
  const _HandlePainter(this.fill, this.ink, this.shadow, this.lean);

  final Color fill;
  final Color ink;
  final Color shadow;
  final double lean;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    const side = 12.0;
    final head = Rect.fromLTWH(
      x - side / 2,
      size.height - side - 4,
      side,
      side,
    );
    canvas
      ..drawRect(
        Rect.fromLTRB(x - 1.5, 0, x + 1.5, head.top),
        Paint()..color = ink,
      )
      ..drawRect(head.shift(Offset(lean, 3)), Paint()..color = shadow)
      ..drawRect(head, Paint()..color = fill)
      ..drawRect(
        head.deflate(1.25),
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
  }

  @override
  bool shouldRepaint(_HandlePainter oldDelegate) =>
      oldDelegate.fill != fill ||
      oldDelegate.ink != ink ||
      oldDelegate.shadow != shadow ||
      oldDelegate.lean != lean;
}

/// Brutal's lens over the text under a drag on Android and iOS: square, in the
/// theme's rule and its hard shadow, placed and moved as the platform's own.
///
/// ```dart
/// RawTextField(magnifierConfiguration: BrutalTextMagnifier.configuration)
/// ```
class BrutalTextMagnifier extends StatelessWidget {
  /// A lens over the drag [magnifierInfo] tells of.
  const BrutalTextMagnifier({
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
    TargetPlatform.android || TargetPlatform.iOS => BrutalTextMagnifier(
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
    final theme = BrutalTheme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return RawTextMagnifier(
      magnifierInfo: magnifierInfo,
      controller: controller,
      decoration: MagnifierDecoration(
        shape: RoundedRectangleBorder(
          side: BorderSide(color: theme.ruleColor, width: theme.borderWidth),
        ),
        shadows: [
          BoxShadow(color: theme.shadowColor, offset: Offset(rtl ? -4 : 4, 4)),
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
        ..strokeCap = StrokeCap.square
        ..strokeJoin = StrokeJoin.miter,
    );
  }

  @override
  bool shouldRepaint(_ChevronPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.toRight != toRight;
}
