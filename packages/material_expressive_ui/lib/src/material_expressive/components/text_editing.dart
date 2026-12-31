/// The menu, the handles and the magnifier of a text field.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../elevation.dart';
import '../glyphs.dart';
import '../states.dart';
import '../theme.dart';
import '../internal/tokens/tokens.g.dart';

/// The menu for selected text in a field, with Cut, Copy, Paste, Select all and
/// what else the platform has.
///
/// The text fields already have it.
///
/// ```dart
/// RawTextField(contextMenuBuilder: ExpressiveTextContextMenu.editable)
/// ```
class ExpressiveTextContextMenu extends StatelessWidget {
  /// A menu with [buttonItems] at [anchors].
  const ExpressiveTextContextMenu({
    super.key,
    required this.anchors,
    required this.buttonItems,
  });

  /// Where the selection is. The menu is above it, or below when there is too
  /// little space.
  final TextSelectionToolbarAnchors anchors;

  /// The entries of the menu.
  final List<ContextMenuButtonItem> buttonItems;

  /// The menu for the selection of [editableTextState], for a field's
  /// `contextMenuBuilder`.
  static Widget editable(
    BuildContext context,
    EditableTextState editableTextState,
  ) => ExpressiveTextContextMenu(
    anchors: editableTextState.contextMenuAnchors,
    buttonItems: editableTextState.contextMenuButtonItems,
  );

  // Material 3's toolbar: its height, and the room at its ends and between
  // its words.
  static const double _barHeight = 44;
  static const double _barEnd = 5;
  static const double _barGap = 9.5;

  // Material's desktop menu: its width, and its rows.
  static const double _cardWidth = 222;
  static const double _rowHeight = 36;

  @override
  Widget build(BuildContext context) => RawTextSelectionMenu(
    anchors: anchors,
    buttonItems: buttonItems,
    builder: _menu,
  );

  Widget _menu(BuildContext context, RawTextSelectionMenuDetails menu) {
    final t = ExpressiveTheme.of(context);
    final c = t.colors;
    final words = t.type.labelLarge.copyWith(
      color: c.onSurface,
      fontWeight: FontWeight.w400,
    );
    // The menu's own text style, whatever the page around the field has.
    // Its entries take no focus, as the bar's page turns don't: the focus
    // stays in the field, whose menu would close without it.
    return ExcludeFocus(
      child: DefaultTextStyle(style: words, child: _layout(context, menu)),
    );
  }

  Widget _layout(BuildContext context, RawTextSelectionMenuDetails menu) {
    final t = ExpressiveTheme.of(context);
    final c = t.colors;
    final words = t.type.labelLarge.copyWith(
      color: c.onSurface,
      fontWeight: FontWeight.w400,
    );
    if (menu.layout == RawTextSelectionMenuLayout.bar) {
      return _surface(
        context,
        shape: const StadiumBorder(),
        child: SizedBox(
          height: _barHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: _barEnd),
            child: RawTextSelectionMenuBar(
              previousBuilder: (context, onPressed) =>
                  _turn(context, onPressed, forward: false),
              nextBuilder: (context, onPressed) =>
                  _turn(context, onPressed, forward: true),
              children: [
                for (final item in menu.items)
                  _entry(
                    context,
                    onPressed: item.onPressed,
                    ring: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: _barGap),
                    alignment: Alignment.center,
                    child: Text(item.label, style: words, maxLines: 1),
                  ),
              ],
            ),
          ),
        ),
      );
    }
    final corners = t.shapes.of(ExpressiveMenuTokens.containerShape);
    return SizedBox(
      width: _cardWidth,
      child: _surface(
        context,
        shape: corners,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final item in menu.items)
              _entry(
                context,
                onPressed: item.onPressed,
                ring: corners,
                height: _rowHeight,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 3),
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  item.label,
                  style: words,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
      ),
    );
  }

  static Widget _surface(
    BuildContext context, {
    required ShapeBorder shape,
    required Widget child,
  }) => ExpressiveSurface(
    shape: shape,
    color: ExpressiveTheme.of(context).colors
        .role(ExpressiveMenuTokens.containerColor),
    shadowElevation: ExpressiveMenuTokens.containerElevation,
    child: child,
  );

  // One entry: a square pressable as wide as its words (or the card), its
  // ripple and state layers in `onSurface`, clipped by the menu's corners. The
  // focus shows as a [ring] inside it, which keeps clear of those corners.
  static Widget _entry(
    BuildContext context, {
    required VoidCallback? onPressed,
    required OutlinedBorder ring,
    String? semanticLabel,
    required EdgeInsetsGeometry padding,
    required AlignmentGeometry alignment,
    required Widget child,
    double? height,
  }) {
    final c = ExpressiveTheme.of(context).colors;
    return RawTextSelectionMenuControl(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      builder: (context, highlighted) => _KeyFocus(
        focused: highlighted,
        builder: (context, states) => ExpressivePressable(
          shapes: const ExpressivePressShapes.all(RoundedRectangleBorder()),
          motion: ExpressiveMotionKey.fastSpatial,
          color: const Color(0x00000000),
          contentColor: c.onSurface,
          onPressed: onPressed,
          statesController: states,
          focusInward: true,
          focusShape: ring,
          mouseCursor: SystemMouseCursors.basic,
          minimumInteractiveSize: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: 48,
              minHeight: height ?? _barHeight,
            ),
            child: Padding(
              padding: padding,
              child: Align(widthFactor: 1, alignment: alignment, child: child),
            ),
          ),
        ),
      ),
    );
  }

  // A turn of the bar's page, at its start or its end: an entry holding a
  // chevron toward the page it shows.
  static Widget _turn(
    BuildContext context,
    VoidCallback onPressed, {
    required bool forward,
  }) {
    final words = RawWidgetsLocalizations.of(context);
    final c = ExpressiveTheme.of(context).colors;
    final label = forward ? words.nextPageTooltip : words.previousPageTooltip;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: _entry(
        context,
        onPressed: onPressed,
        ring: const StadiumBorder(),
        semanticLabel: label,
        padding: EdgeInsets.zero,
        alignment: Alignment.center,
        child: ExpressiveGlyph(
          forward ? RawGlyph.chevronEnd : RawGlyph.chevronStart,
          size: 24,
          color: c.onSurface,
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
      ..add(IntProperty('buttonItems', buttonItems.length));
  }
}

// The states of an entry, as focused while the menu's keys are at it: the focus
// itself stays in the field.
class _KeyFocus extends StatefulWidget {
  const _KeyFocus({required this.focused, required this.builder});

  final bool focused;
  final Widget Function(BuildContext context, WidgetStatesController states)
  builder;

  @override
  State<_KeyFocus> createState() => _KeyFocusState();
}

class _KeyFocusState extends State<_KeyFocus> {
  final WidgetStatesController _states = WidgetStatesController();

  @override
  void didUpdateWidget(_KeyFocus oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focused == widget.focused) return;
    // What listens rebuilds, which it can't do while this one is built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _states.update(WidgetState.focused, widget.focused);
    });
  }

  @override
  void dispose() {
    _states.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _states);
}

/// The handles at the ends of selected text, on a phone or a tablet.
///
/// The text fields already have them.
///
/// ```dart
/// RawTextField(selectionControls: ExpressiveTextSelectionControls.of(RawPlatformScope.of(context)))
/// ```
abstract final class ExpressiveTextSelectionControls {
  /// The handles for [platform].
  static TextSelectionControls of(TargetPlatform platform) =>
      switch (platform) {
        TargetPlatform.android || TargetPlatform.fuchsia => _drops,
        TargetPlatform.iOS => _bars,
        TargetPlatform.macOS ||
        TargetPlatform.linux ||
        TargetPlatform.windows => RawTextSelectionControls.platform(platform),
      };
}

// Material's drop.
const double _drop = 22;

Color _handleColor(BuildContext context) =>
    ExpressiveTheme.of(context).colors.primary;

final RawTextSelectionControls _drops = RawTextSelectionControls(
  handleSize: (lineHeight) => const Size.square(_drop),
  handleAnchor: (type, lineHeight) => switch (type) {
    TextSelectionHandleType.collapsed => const Offset(_drop / 2, -4),
    TextSelectionHandleType.left => const Offset(_drop, 0),
    TextSelectionHandleType.right => Offset.zero,
  },
  handleBuilder: (context, type, lineHeight) {
    final Widget drop = CustomPaint(painter: _Drop(_handleColor(context)));
    // A circle with its top-start quarter squared off, a point at 10:30:
    // turned to point up-end at the selection's start, up-start at its
    // end, and straight up under the caret.
    return switch (type) {
      TextSelectionHandleType.left => Transform.rotate(
        angle: math.pi / 2,
        child: drop,
      ),
      TextSelectionHandleType.right => drop,
      TextSelectionHandleType.collapsed => Transform.rotate(
        angle: math.pi / 4,
        child: drop,
      ),
    };
  },
);

class _Drop extends CustomPainter {
  const _Drop(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.width / 2;
    canvas.drawPath(
      Path()
        ..addOval(
          Rect.fromCircle(center: Offset(radius, radius), radius: radius),
        )
        ..addRect(Rect.fromLTWH(0, 0, radius, radius)),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_Drop old) => old.color != color;
}

// iOS's bar: a dot of radius 6 over a 2-wide line that overlaps it by 1.5.
const double _dot = 6;
const double _overlap = 1.5;

Size _barSize(double lineHeight) =>
    Size(_dot * 2, lineHeight + _dot * 2 - _overlap);

final RawTextSelectionControls _bars = _UntappedHandles(
  handleSize: _barSize,
  handleAnchor: (type, lineHeight) {
    final size = _barSize(lineHeight);
    return switch (type) {
      // The start's dot is over the line; its anchor at the line's bottom.
      TextSelectionHandleType.left => Offset(size.width / 2, size.height),
      // The end's is turned over, its dot under the line.
      TextSelectionHandleType.right => Offset(
        size.width / 2,
        size.height - 2 * _dot + _overlap,
      ),
      TextSelectionHandleType.collapsed => Offset(
        size.width / 2,
        lineHeight + (size.height - lineHeight) / 2,
      ),
    };
  },
  handleBuilder: (context, type, lineHeight) {
    final Widget bar = CustomPaint(painter: _Bar(_handleColor(context)));
    return switch (type) {
      TextSelectionHandleType.left => bar,
      TextSelectionHandleType.right => RotatedBox(quarterTurns: 2, child: bar),
      // An empty box, so the caret can still be dragged.
      TextSelectionHandleType.collapsed => const SizedBox.expand(),
    };
  },
);

class _Bar extends CustomPainter {
  const _Bar(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..addOval(
          Rect.fromCircle(center: const Offset(_dot, _dot), radius: _dot),
        )
        ..addRect(
          Rect.fromPoints(
            const Offset(_dot - 1, 2 * _dot - _overlap),
            Offset(_dot + 1, size.height),
          ),
        ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_Bar old) => old.color != color;
}

// iOS's handles take a drag, not a tap. There a drag that starts in the
// overlay's padding round a handle goes to the field, whose own drag wins
// the arena, so a selection's handle stands in a box at least Material's 48
// by 48 ([RawTapTargets.material]), its mark drawn at the centre, and the
// whole box takes the finger. The caret's handle keeps a
// finger only on its mark: Flutter lets it win a drag anyway, and a wider
// one would take the taps meant for the text round the caret.
class _UntappedHandles extends RawTextSelectionControls {
  _UntappedHandles({
    required super.handleBuilder,
    required super.handleSize,
    super.handleAnchor,
  });

  @override
  Size getHandleSize(double textLineHeight) {
    final mark = handleSize(textLineHeight);
    return Size(
      math.max(mark.width, RawTapTargets.material.touch.width),
      math.max(mark.height, RawTapTargets.material.touch.height),
    );
  }

  @override
  Offset getHandleAnchor(TextSelectionHandleType type, double textLineHeight) {
    final mark = handleSize(textLineHeight);
    final box = getHandleSize(textLineHeight);
    return super.getHandleAnchor(type, textLineHeight) +
        Offset((box.width - mark.width) / 2, (box.height - mark.height) / 2);
  }

  @override
  Widget buildHandle(
    BuildContext context,
    TextSelectionHandleType type,
    double textLineHeight, [
    VoidCallback? onTap,
  ]) {
    final Widget box = SizedBox.fromSize(
      size: getHandleSize(textLineHeight),
      child: Center(
        child: SizedBox.fromSize(
          size: handleSize(textLineHeight),
          child: handleBuilder(context, type, textLineHeight),
        ),
      ),
    );
    if (type == TextSelectionHandleType.collapsed) return box;
    return Listener(behavior: HitTestBehavior.opaque, child: box);
  }
}

/// The magnifier over the text while dragging, on Android and iOS.
///
/// The text fields already have it.
///
/// ```dart
/// RawTextField(magnifierConfiguration: ExpressiveTextMagnifier.configuration)
/// ```
abstract final class ExpressiveTextMagnifier {
  /// The magnifier for a field's `magnifierConfiguration`.
  static final TextMagnifierConfiguration configuration =
      TextMagnifierConfiguration(
        magnifierBuilder: (context, controller, magnifierInfo) {
          final c = ExpressiveTheme.of(context).colors;
          final faint = c.shadow.withValues(alpha: 25 / 255);
          final MagnifierDecoration decoration;
          switch (RawPlatformScope.of(context)) {
            case TargetPlatform.android || TargetPlatform.fuchsia:
              decoration = MagnifierDecoration(
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(40)),
                ),
                shadows: [
                  BoxShadow(
                    color: faint,
                    blurRadius: 1.5,
                    offset: const Offset(0, 2),
                    spreadRadius: 0.75,
                  ),
                ],
              );
            case TargetPlatform.iOS:
              decoration = MagnifierDecoration(
                shape: RoundedRectangleBorder(
                  borderRadius: const BorderRadius.all(
                    Radius.elliptical(60, 50),
                  ),
                  side: BorderSide(color: c.primary, width: 2),
                ),
                shadows: [
                  BoxShadow(color: faint, blurRadius: 11, spreadRadius: 0.2),
                ],
              );
            case TargetPlatform.macOS ||
                TargetPlatform.linux ||
                TargetPlatform.windows:
              return null;
          }
          return RawTextMagnifier(
            magnifierInfo: magnifierInfo,
            controller: controller,
            decoration: decoration,
          );
        },
      );
}
