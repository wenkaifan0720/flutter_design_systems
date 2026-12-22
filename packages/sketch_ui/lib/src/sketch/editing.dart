/// What a Sketch field shows while you edit in it, in place of Material's
/// and Cupertino's: the menu over a selection (a sheet of paper with menu
/// rows on it), the selection handles (a pencilled dot on a stem, in the
/// accent) and the lens.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/menu.dart';
import 'parts/styled.dart';
import 'theme.dart';
import 'icons.dart';

/// The menu over a selection in a Sketch field: Cut, Copy, Paste, Select
/// All and what else the platform offers, as menu rows on a floating sheet
/// of paper ([SketchPanel]). On a phone it stands as one row over the
/// selection (under it where there is no room above); on a desktop it is a
/// column at the pointer. ui_core's [RawTextSelectionMenu] places it and
/// words its entries in the platform's words.
///
/// ```dart
/// RawTextField(contextMenuBuilder: SketchTextContextMenu.editable)
/// ```
///
/// {@category Forms}
class SketchTextContextMenu extends StatelessWidget {
  /// A menu of [buttonItems] at [anchors].
  const SketchTextContextMenu({
    super.key,
    required this.anchors,
    required this.buttonItems,
    this.style,
  });

  /// Where the selection is: the menu stands above it, or below where there
  /// is no room above.
  final TextSelectionToolbarAnchors anchors;

  /// What the menu offers.
  final List<ContextMenuButtonItem> buttonItems;

  /// Overrides, over [SketchThemeData.menuStyle]: the paper and its line, as
  /// [SketchPanel] reads them, and the rows', as [SketchMenuRow] reads them.
  final RawStyle? style;

  /// The menu for [editableTextState]'s selection: a field's
  /// `contextMenuBuilder`.
  static Widget editable(
    BuildContext context,
    EditableTextState editableTextState,
  ) => SketchTextContextMenu(
    anchors: editableTextState.contextMenuAnchors,
    buttonItems: editableTextState.contextMenuButtonItems,
  );

  @override
  Widget build(BuildContext context) => RawTextSelectionMenu(
    anchors: anchors,
    buttonItems: buttonItems,
    builder: _menu,
  );

  Widget _menu(BuildContext context, RawTextSelectionMenuDetails menu) {
    final styles = [style, SketchTheme.of(context).menuStyle];
    final panel = RawStyleOf(styles, const {});
    final bar = menu.layout == RawTextSelectionMenuLayout.bar;
    final entries = [
      for (final item in menu.items)
        RawButton(
          onPressed: item.onPressed,
          mouseCursor: sketchCursor(styles) ?? SystemMouseCursors.basic,
          semanticLabel: item.label,
          excludeSemantics: true,
          builder: (context, states, child) => SketchMenuRow(
            styles: styles,
            label: item.label,
            focused: states.contains(WidgetState.focused),
            highlighted:
                states.contains(WidgetState.focused) ||
                states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed),
          ),
        ),
    ];
    return SketchPanel(
      style: panel,
      child: bar
          // One line of words on a phone, each as wide as its words; what doesn't
          // fit goes to further pages, turned by a chevron at the bar's ends.
          ? RawTextSelectionMenuBar(
              previousBuilder: (context, onPressed) =>
                  _turn(context, onPressed, styles, forward: false),
              nextBuilder: (context, onPressed) =>
                  _turn(context, onPressed, styles, forward: true),
              // A row stands as high as its words: given the screen's height
              // it would fill it.
              children: [
                for (final entry in entries)
                  IntrinsicHeight(child: IntrinsicWidth(child: entry)),
              ],
            )
          : ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: sketchMenuMinWidth,
                maxWidth: sketchMenuMaxWidth,
              ),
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

  // A turn of the bar's page, at its start or its end: a row as the menu's,
  // reading a chevron toward the page it shows.
  static Widget _turn(
    BuildContext context,
    VoidCallback onPressed,
    List<RawStyle?> styles, {
    required bool forward,
  }) {
    final words = RawWidgetsLocalizations.of(context);
    final name = forward ? words.nextPageTooltip : words.previousPageTooltip;
    return IntrinsicHeight(
      child: IntrinsicWidth(
        child: RawButton(
          onPressed: onPressed,
          mouseCursor: sketchCursor(styles) ?? SystemMouseCursors.basic,
          semanticLabel: name,
          excludeSemantics: true,
          builder: (context, states, child) => SketchMenuRow(
            styles: styles,
            label: name,
            content: _chevron(forward),
            focused: states.contains(WidgetState.focused),
            highlighted:
                states.contains(WidgetState.focused) ||
                states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('buttonItems', buttonItems.length))
      ..add(DiagnosticsProperty<RawStyle>('style', style, defaultValue: null));
  }
}

/// A Sketch field's selection handles: a dot in the accent, pencilled round
/// in the theme's line, on a short stem. On Android the dot hangs under each
/// end of the selection (and under the caret); on iOS the stem runs the
/// line's height with the dot at its outer end, as iOS draws its own, and a
/// tap on it does nothing. A desktop has none: a pointer selects.
///
/// ```dart
/// RawTextField(selectionControls: SketchTextSelectionControls.of(defaultTargetPlatform))
/// ```
///
/// {@category Forms}
abstract final class SketchTextSelectionControls {
  /// The handles for [platform].
  static TextSelectionControls of(TargetPlatform platform) =>
      switch (platform) {
        TargetPlatform.android || TargetPlatform.fuchsia => _hanging,
        TargetPlatform.iOS => _bars,
        TargetPlatform.macOS ||
        TargetPlatform.linux ||
        TargetPlatform.windows => RawTextSelectionControls.platform(platform),
      };
}

// A finger's reach round the dot: its box.
const double _reach = 22;
const double _dot = 7;
const double _stem = 6;

final RawTextSelectionControls _hanging = RawTextSelectionControls(
  handleSize: (lineHeight) => const Size(_reach, _stem + 2 * _dot + 2),
  handleAnchor: (type, lineHeight) => const Offset(_reach / 2, 0),
  handleBuilder: (context, type, lineHeight) => CustomPaint(
    painter: _Pin(theme: SketchTheme.of(context), dotAtTop: false),
  ),
);

Size _barSize(double lineHeight) => Size(_reach, lineHeight + 2 * _dot + 2);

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
        size.height - (2 * _dot + 2),
      ),
      TextSelectionHandleType.collapsed => Offset(
        size.width / 2,
        lineHeight + (size.height - lineHeight) / 2,
      ),
    };
  },
  handleBuilder: (context, type, lineHeight) {
    final Widget bar = CustomPaint(
      painter: _Pin(theme: SketchTheme.of(context), dotAtTop: true),
    );
    return switch (type) {
      TextSelectionHandleType.left => bar,
      TextSelectionHandleType.right => RotatedBox(quarterTurns: 2, child: bar),
      // An empty box, so the caret can still be dragged.
      TextSelectionHandleType.collapsed => const SizedBox.expand(),
    };
  },
);

// A dot on a stem: the stem in the accent, the dot filled with it and
// pencilled round, a little off true, as a hand draws a circle.
class _Pin extends CustomPainter {
  const _Pin({required this.theme, required this.dotAtTop});

  final SketchThemeData theme;
  final bool dotAtTop;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors;
    final mid = size.width / 2;
    final centre = Offset(mid, dotAtTop ? _dot + 1 : size.height - _dot - 1);
    final stem = Paint()
      ..color = c.accent
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(mid, dotAtTop ? centre.dy : 0),
      Offset(mid, dotAtTop ? size.height : centre.dy),
      stem,
    );
    canvas.drawCircle(centre, _dot, Paint()..color = c.accent);
    // The pencil goes round once and a little past where it began.
    final line = Paint()
      ..color = c.pencil
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, theme.stroke * 0.8)
      ..strokeCap = StrokeCap.round;
    final wobble = theme.effects.line;
    final path = Path();
    for (var i = 0; i <= 40; i++) {
      final a = -math.pi / 2 + i / 36 * 2 * math.pi;
      final r = _dot + wobble * 0.5 * math.sin(2 * a + 0.7);
      final p = centre + Offset(math.cos(a) * r, math.sin(a) * r);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path, line);
  }

  @override
  bool shouldRepaint(_Pin old) =>
      old.theme.colors.accent != theme.colors.accent ||
      old.theme.colors.pencil != theme.colors.pencil ||
      old.theme.stroke != theme.stroke ||
      old.theme.effects.line != theme.effects.line ||
      old.dotAtTop != dotAtTop;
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

/// A Sketch field's lens on Android and iOS: a card of the page under the
/// finger, its corners rounded and pencilled round, its shadow the paper's,
/// placed and moved as the platform's own (ui_core's [RawTextMagnifier]).
/// None on a desktop.
///
/// ```dart
/// RawTextField(magnifierConfiguration: SketchTextMagnifier.configuration)
/// ```
///
/// {@category Forms}
abstract final class SketchTextMagnifier {
  /// The lens for a field's `magnifierConfiguration`.
  static final TextMagnifierConfiguration configuration =
      TextMagnifierConfiguration(
        magnifierBuilder: (context, controller, magnifierInfo) {
          switch (RawPlatformScope.of(context)) {
            case TargetPlatform.android ||
                TargetPlatform.fuchsia ||
                TargetPlatform.iOS:
              final theme = SketchTheme.of(context);
              final c = theme.colors;
              return RawTextMagnifier(
                magnifierInfo: magnifierInfo,
                controller: controller,
                decoration: MagnifierDecoration(
                  shape: RoundedRectangleBorder(
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                    side: BorderSide(color: c.pencil, width: theme.stroke),
                  ),
                  // Paper lifted off the page: a hard shadow, down and right,
                  // outside the lens only, so none of it darkens what it shows.
                  shadows: [
                    BoxShadow(
                      color: c.pencil.withValues(alpha: 0.22),
                      offset: const Offset(2, 3),
                      blurRadius: 0.5,
                      blurStyle: BlurStyle.outer,
                    ),
                  ],
                ),
              );
            case TargetPlatform.macOS ||
                TargetPlatform.linux ||
                TargetPlatform.windows:
              return null;
          }
        },
      );
}

// A bar's page turn: the chevron toward the page it shows, in the row's text
// colour and a little over its text's size.
Widget _chevron(bool forward) => Builder(
  builder: (context) {
    final text = DefaultTextStyle.of(context).style;
    return sketchGlyph(
      context,
      forward ? RawGlyph.chevronEnd : RawGlyph.chevronStart,
      size: (text.fontSize ?? 14) + 4,
      color: text.color,
    );
  },
);
