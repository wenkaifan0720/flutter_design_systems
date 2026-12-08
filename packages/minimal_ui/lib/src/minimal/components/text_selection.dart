import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../helpers/kit_paint.dart';
import '../helpers/styled.dart';
import '../theme.dart';
import 'pressable.dart';

/// Minimal's menu over a selection: Cut, Copy, Paste, Select all and what
/// else the platform offers, in the app's language. On a phone or a tablet a
/// bar of words above the selection, on a desktop a column of 32 px rows at
/// the pointer, both on Minimal's menu card.
///
/// ```dart
/// RawTextField(contextMenuBuilder: MinimalTextSelectionMenu.editable)
/// ```
class MinimalTextSelectionMenu extends StatelessWidget {
  /// A menu of [buttonItems] at [anchors].
  const MinimalTextSelectionMenu({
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
  ) => MinimalTextSelectionMenu(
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
      for (final item in menu.items) _Entry(item: item, bar: bar),
    ];
    return MinimalKitPanel(
      padding: const EdgeInsets.all(MinimalSpacing.s4),
      child: bar
          ? RawTextSelectionMenuBar(
              previousBuilder: (context, onPressed) =>
                  _PageControl(forward: false, onPressed: onPressed),
              nextBuilder: (context, onPressed) =>
                  _PageControl(forward: true, onPressed: onPressed),
              children: entries,
            )
          : ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 160),
              child: IntrinsicWidth(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: entries,
                ),
              ),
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

/// One entry: a menu row on a desktop, a word in the bar on a phone, each
/// taking the muted fill while the pointer or the keys are on it.
class _Entry extends StatelessWidget {
  const _Entry({required this.item, required this.bar});

  final RawTextSelectionMenuItem item;
  final bool bar;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final shape = minimalKitRowShape(t);
    return MinimalPressable(
      onPressed: item.onPressed,
      enabled: item.onPressed != null,
      shape: shape,
      builder: (context, states) {
        if (!bar) {
          return MinimalKitRow(
            states: states,
            ring: true,
            label: Text(item.label),
          );
        }
        final off = MinimalKitStates(states).off;
        final active =
            !off &&
            (states.contains(WidgetState.focused) ||
                states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed));
        return Container(
          constraints: const BoxConstraints(minHeight: 32, minWidth: 32),
          padding: const EdgeInsets.symmetric(horizontal: MinimalSpacing.s12),
          decoration: minimalFrame(shape, fill: active ? t.muted : null),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              item.label,
              maxLines: 1,
              style: t.bodySmall.medium.c(off ? t.textTertiary : t.foreground),
            ),
          ),
        );
      },
    );
  }
}

/// A control to the next or the previous page of a bar too wide for the
/// screen: a word of the bar's own with a chevron for its text.
class _PageControl extends StatelessWidget {
  const _PageControl({required this.forward, required this.onPressed});

  final bool forward;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final shape = minimalKitRowShape(t);
    final words = RawWidgetsLocalizations.of(context);
    return MinimalPressable(
      onPressed: onPressed,
      shape: shape,
      semanticLabel: forward
          ? words.nextPageTooltip
          : words.previousPageTooltip,
      builder: (context, states) {
        final active =
            states.contains(WidgetState.focused) ||
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed);
        return Container(
          constraints: const BoxConstraints(minHeight: 32, minWidth: 32),
          padding: const EdgeInsets.symmetric(horizontal: MinimalSpacing.s12),
          decoration: minimalFrame(shape, fill: active ? t.muted : null),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: DefaultTextStyle(
              style: t.bodySmall.medium.c(t.foreground),
              child: _PageChevron(forward: forward),
            ),
          ),
        );
      },
    );
  }
}

/// Minimal's selection handles: a pin in the primary colour hanging from the
/// line under each end of the selection, ringed in the background colour so
/// it reads over any text. On a desktop there are none, as a pointer selects
/// by dragging.
///
/// ```dart
/// RawTextField(selectionControls: MinimalTextSelectionControls.forPlatform(RawPlatformScope.of(context)))
/// ```
abstract final class MinimalTextSelectionControls {
  /// The handles for a phone or a tablet.
  static final TextSelectionControls touch = RawTextSelectionControls(
    handleSize: (lineHeight) => const Size(_side, _side),
    handleBuilder: (context, type, lineHeight) => CustomPaint(
      painter: _PinPainter(
        pin: context.minimalTheme.primary,
        ring: context.minimalTheme.background,
      ),
    ),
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

  static const double _side = 24;
}

class _PinPainter extends CustomPainter {
  const _PinPainter({required this.pin, required this.ring});

  final Color pin;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    const radius = 6.0;
    final head = Offset(x, size.height - radius - 3);
    canvas
      ..drawRect(Rect.fromLTRB(x - 1, 0, x + 1, head.dy), Paint()..color = pin)
      ..drawCircle(head, radius + 1.5, Paint()..color = ring)
      ..drawCircle(head, radius, Paint()..color = pin);
  }

  @override
  bool shouldRepaint(_PinPainter oldDelegate) =>
      oldDelegate.pin != pin || oldDelegate.ring != ring;
}

/// Minimal's lens over the text under a drag on Android and iOS: the menu
/// card's corners, border and shadow, placed and moved as the platform's own.
///
/// ```dart
/// RawTextField(magnifierConfiguration: MinimalTextMagnifier.configuration)
/// ```
class MinimalTextMagnifier extends StatelessWidget {
  /// A lens over the drag [magnifierInfo] tells of.
  const MinimalTextMagnifier({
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
    TargetPlatform.android || TargetPlatform.iOS => MinimalTextMagnifier(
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
    final t = context.minimalTheme;
    final so = RawStyleOf([t.components.menu], const {});
    return RawTextMagnifier(
      magnifierInfo: magnifierInfo,
      controller: controller,
      decoration: MagnifierDecoration(
        shape: so
            .outline(t, RawCorner.medium)
            .copyWith(side: minimalLineSide(t.border, t.borderWidth)),
        shadows: t.shadowMd,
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
