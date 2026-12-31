import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../helpers/kit_paint.dart';
import '../helpers/styled.dart';
import '../theme.dart';
import 'pressable.dart';

/// The menu over selected text, with Cut, Copy, Paste and what else the
/// platform offers. Minimal's text fields have it already; pass it to a field
/// of your own.
///
/// ```dart
/// RawTextField(contextMenuBuilder: MinimalTextSelectionMenu.editable)
/// ```
class MinimalTextSelectionMenu extends StatelessWidget {
  /// A menu with [buttonItems] at [anchors].
  const MinimalTextSelectionMenu({
    super.key,
    required this.anchors,
    required this.buttonItems,
  });

  /// Where the selection is, from [EditableTextState.contextMenuAnchors].
  final TextSelectionToolbarAnchors anchors;

  /// The items, from [EditableTextState.contextMenuButtonItems].
  final List<ContextMenuButtonItem> buttonItems;

  /// The menu for [editableTextState], as the `contextMenuBuilder` of a field.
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

/// An item: a row on a desktop, a word in a bar on a phone.
class _Entry extends StatelessWidget {
  const _Entry({required this.item, required this.bar});

  final RawTextSelectionMenuItem item;
  final bool bar;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final shape = minimalKitRowShape(t);
    return RawTextSelectionMenuControl(
      onPressed: item.onPressed,
      builder: (context, highlighted) => MinimalPressable(
        onPressed: item.onPressed,
        enabled: item.onPressed != null,
        shape: shape,
        builder: (context, states) {
          if (highlighted) states = {...states, WidgetState.focused};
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
                style: t.bodySmall.medium.c(
                  off ? t.textTertiary : t.foreground,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A button to the next or the previous part of a bar that is wider than the
/// screen.
class _PageControl extends StatelessWidget {
  const _PageControl({required this.forward, required this.onPressed});

  final bool forward;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final shape = minimalKitRowShape(t);
    final words = RawWidgetsLocalizations.of(context);
    final label = forward ? words.nextPageTooltip : words.previousPageTooltip;
    return RawTextSelectionMenuControl(
      onPressed: onPressed,
      semanticLabel: label,
      builder: (context, highlighted) => MinimalPressable(
        onPressed: onPressed,
        shape: shape,
        semanticLabel: label,
        builder: (context, states) {
          final active =
              highlighted ||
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
      ),
    );
  }
}

/// The handles at both ends of selected text. Minimal's text fields have them
/// already; pass them to a field of your own.
///
/// ```dart
/// RawTextField(selectionControls: MinimalTextSelectionControls.forPlatform(RawPlatformScope.of(context)))
/// ```
abstract final class MinimalTextSelectionControls {
  /// The handles on a phone or a tablet.
  static final TextSelectionControls touch = RawTextSelectionControls(
    handleSize: (lineHeight) => const Size(_side, _side),
    handleBuilder: (context, type, lineHeight) => CustomPaint(
      painter: _PinPainter(
        pin: context.minimalTheme.primary,
        ring: context.minimalTheme.background,
      ),
    ),
  );

  /// The handles for [platform]; none on a desktop.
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

/// The magnifier over the text while a finger moves in it, on Android and iOS.
/// Minimal's text fields have it already; pass its [configuration] to a field
/// of your own.
///
/// ```dart
/// RawTextField(magnifierConfiguration: MinimalTextMagnifier.configuration)
/// ```
class MinimalTextMagnifier extends StatelessWidget {
  /// A magnifier for the place in [magnifierInfo].
  const MinimalTextMagnifier({
    super.key,
    required this.magnifierInfo,
    this.controller,
  });

  /// The magnifier for the `magnifierConfiguration` of a field.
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

  /// Where the finger is, from the builder of [configuration].
  final ValueNotifier<MagnifierInfo> magnifierInfo;

  /// What shows and hides it, from the builder of [configuration].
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
