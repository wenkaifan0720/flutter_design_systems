import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cut.dart';
import 'label.dart';
import 'overlays.dart';
import 'theme.dart';

/// Cyberdeck's menu over a selection: Cut, Copy, Paste, Select all and what
/// else the platform offers, in the app's language. On a phone or a tablet a
/// row of menu rows above the selection, on a desktop a column of them at the
/// pointer, both on Cyberdeck's cut menu panel.
///
/// ```dart
/// RawTextField(contextMenuBuilder: CyberdeckTextSelectionMenu.editable)
/// ```
class CyberdeckTextSelectionMenu extends StatelessWidget {
  /// A menu of [buttonItems] at [anchors].
  const CyberdeckTextSelectionMenu({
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
  ) => CyberdeckTextSelectionMenu(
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
            final row = _SelectionRow(item.label, states);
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
        final row = _SelectionRow(
          '',
          states,
          content: _PageChevron(forward: forward),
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
    return _panel(context, rows);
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

/// Cyberdeck's selection handles: a diamond in the line colour on a stem
/// under each end of the selection. On a desktop there are none, as a
/// pointer selects by dragging.
///
/// ```dart
/// RawTextField(selectionControls: CyberdeckTextSelectionControls.forPlatform(defaultTargetPlatform))
/// ```
abstract final class CyberdeckTextSelectionControls {
  /// The handles for a phone or a tablet.
  static final TextSelectionControls touch = RawTextSelectionControls(
    handleSize: (lineHeight) => const Size(20.0, 24.0),
    handleBuilder: (context, type, lineHeight) {
      final c = CyberdeckTheme.of(context).colors;
      return CustomPaint(painter: _HandlePainter(c.line));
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
  const _HandlePainter(this.line);

  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    const reach = 7.0;
    final mid = size.height - reach - 1;
    final paint = Paint()..color = line;
    canvas
      ..drawRect(Rect.fromLTRB(x - 1, 0, x + 1, mid), paint)
      ..drawPath(
        Path()
          ..moveTo(x, mid - reach)
          ..lineTo(x + reach, mid)
          ..lineTo(x, mid + reach)
          ..lineTo(x - reach, mid)
          ..close(),
        paint,
      );
  }

  @override
  bool shouldRepaint(_HandlePainter oldDelegate) => oldDelegate.line != line;
}

/// Cyberdeck's lens over the text under a drag on Android and iOS: the menu
/// panel's cut corners and edge, placed and moved as the platform's own.
///
/// ```dart
/// RawTextField(magnifierConfiguration: CyberdeckTextMagnifier.configuration)
/// ```
class CyberdeckTextMagnifier extends StatelessWidget {
  /// A lens over the drag [magnifierInfo] tells of.
  const CyberdeckTextMagnifier({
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
    TargetPlatform.android || TargetPlatform.iOS => CyberdeckTextMagnifier(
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
    final theme = CyberdeckTheme.of(context);
    final layered = RawStyleOf([theme.menuStyle], const {});
    return RawTextMagnifier(
      magnifierInfo: magnifierInfo,
      controller: controller,
      decoration: MagnifierDecoration(
        shape: cyberdeckBorder(
          theme,
          RawCorner.medium,
          corners: layered.corners,
          shape: layered.shape,
          borderRadius: layered.borderRadius,
        ).copyWith(side: cyberdeckMenuSide(theme, layered)),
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

Widget _panel(BuildContext context, Widget rows) {
  final theme = CyberdeckTheme.of(context);
  final layered = RawStyleOf([theme.menuStyle], const {});
  final border = cyberdeckBorder(
    theme,
    RawCorner.medium,
    corners: layered.corners,
    shape: layered.shape,
    borderRadius: layered.borderRadius,
  );
  return DecoratedBox(
    decoration: ShapeDecoration(
      color: layered.backgroundColor ?? theme.colors.raised,
      shape: border.copyWith(side: cyberdeckMenuSide(theme, layered)),
    ),
    child: ClipPath(
      clipper: ShapeBorderClipper(
        shape: border,
        textDirection: Directionality.of(context),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: CyberdeckSpacing.tight),
        child: rows,
      ),
    ),
  );
}

class _SelectionRow extends StatelessWidget {
  const _SelectionRow(this.label, this.states, {this.content});

  final String label;
  final Set<WidgetState> states;

  // What stands in place of [label]'s words: a page control's chevron.
  final Widget? content;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final layered = RawStyleOf([theme.menuStyle], states);
    final (:fill, :ink, active: _) = cyberdeckMenuRowColors(
      theme,
      layered,
      states,
      loss: false,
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
          child: content == null
              ? cyberdeckText(
                  context,
                  Text(label),
                  style: cyberdeckTextOf(
                    theme.textTheme.body.copyWith(color: ink),
                    layered.textStyle,
                  ),
                )
              : DefaultTextStyle.merge(
                  style: cyberdeckTextOf(
                    theme.textTheme.body.copyWith(color: ink),
                    layered.textStyle,
                  ),
                  child: content!,
                ),
        ),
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
