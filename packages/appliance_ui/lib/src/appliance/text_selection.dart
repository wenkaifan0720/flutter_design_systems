import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'menus.dart';
import 'select.dart' show ApplianceMenuPlate;
import 'theme.dart';

/// Appliance's menu over a selection: Cut, Copy, Paste, Select all and what
/// else the platform offers, in the app's language. On a phone or a tablet a
/// row of keys above the selection, on a desktop a column of menu rows at the
/// pointer, both on Appliance's menu plate.
///
/// ```dart
/// RawTextField(contextMenuBuilder: ApplianceTextSelectionMenu.editable)
/// ```
class ApplianceTextSelectionMenu extends StatelessWidget {
  /// A menu of [buttonItems] at [anchors].
  const ApplianceTextSelectionMenu({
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
  ) => ApplianceTextSelectionMenu(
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
            final row = ApplianceMenuRow(
              label: Text(item.label),
              states: states,
              enabled: item.onPressed != null,
            );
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
        final row = ApplianceMenuRow(
          label: _PageChevron(forward: forward),
          states: states,
          enabled: true,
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
    return ApplianceMenuPlate(child: rows);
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

/// Appliance's selection handles: a knob in the signal colour on a stem under
/// each end of the selection, ringed in dark metal. On a desktop there are
/// none, as a pointer selects by dragging.
///
/// ```dart
/// RawTextField(selectionControls: ApplianceTextSelectionControls.forPlatform(defaultTargetPlatform))
/// ```
abstract final class ApplianceTextSelectionControls {
  /// The handles for a phone or a tablet.
  static final TextSelectionControls touch = RawTextSelectionControls(
    handleSize: (lineHeight) => const Size(24.0, 26.0),
    handleBuilder: (context, type, lineHeight) {
      final c = ApplianceTheme.of(context).colors;
      return CustomPaint(
        painter: _HandlePainter(
          c.signal,
          c.metalDark,
          c.onSignal.withValues(alpha: 0.5),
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
  const _HandlePainter(this.fill, this.ring, this.glint);

  final Color fill;
  final Color ring;
  final Color glint;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    const radius = 7.0;
    final head = Offset(x, size.height - radius - 2);
    canvas
      ..drawRect(Rect.fromLTRB(x - 1, 0, x + 1, head.dy), Paint()..color = fill)
      ..drawCircle(head, radius + 1.5, Paint()..color = ring)
      ..drawCircle(head, radius, Paint()..color = fill)
      ..drawCircle(head.translate(-2, -2), 2, Paint()..color = glint);
  }

  @override
  bool shouldRepaint(_HandlePainter oldDelegate) =>
      oldDelegate.fill != fill ||
      oldDelegate.ring != ring ||
      oldDelegate.glint != glint;
}

/// Appliance's lens over the text under a drag on Android and iOS: the menu
/// plate's corners, a dark metal bezel and the plate's shade, placed and moved
/// as the platform's own.
///
/// ```dart
/// RawTextField(magnifierConfiguration: ApplianceTextMagnifier.configuration)
/// ```
class ApplianceTextMagnifier extends StatelessWidget {
  /// A lens over the drag [magnifierInfo] tells of.
  const ApplianceTextMagnifier({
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
    TargetPlatform.android || TargetPlatform.iOS => ApplianceTextMagnifier(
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
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final night = c.brightness == Brightness.dark;
    return RawTextMagnifier(
      magnifierInfo: magnifierInfo,
      controller: controller,
      decoration: MagnifierDecoration(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(theme.radiusTrough),
          side: BorderSide(color: c.metalDark, width: 1.5),
        ),
        shadows: [
          BoxShadow(
            color: c.shade.withValues(alpha: night ? 0.5 : 0.18),
            blurRadius: 12,
            offset: const Offset(0, 4),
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
