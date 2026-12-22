import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'select.dart';

/// The menu over a selection in a Pixel field: Cut, Copy, Paste, Select All
/// and what else the platform offers, as menu rows ([PixelMenuRow]) in a
/// menu window ([PixelMenuWindow]). On a phone it stands as one row over the
/// selection (under it where there is no room above), further entries on
/// pages turned by a chevron at its ends; on a desktop it is a column at the
/// pointer. ui_core's [RawTextSelectionMenu] places it and words its entries
/// in the platform's words.
///
/// [PixelTextField] shows it; another field takes it as its
/// `contextMenuBuilder`:
///
/// ```dart
/// RawTextField(contextMenuBuilder: PixelTextContextMenu.editable)
/// ```
///
/// {@category Inputs}
class PixelTextContextMenu extends StatelessWidget {
  /// A menu of [buttonItems] at [anchors].
  const PixelTextContextMenu({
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

  /// The window's and its rows' look; null: the theme's menu style.
  final PixelStyle? style;

  /// The menu for [editableTextState]'s selection: a field's
  /// `contextMenuBuilder`.
  static Widget editable(
    BuildContext context,
    EditableTextState editableTextState,
  ) => PixelTextContextMenu(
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
    final grid = PixelGrid.of(context);
    final entries = <Widget>[
      for (final item in menu.items)
        _row(label: item.label, onPressed: item.onPressed),
    ];
    final Widget items = switch (menu.layout) {
      RawTextSelectionMenuLayout.bar => Padding(
        padding: EdgeInsets.symmetric(horizontal: grid.art(2)),
        child: RawTextSelectionMenuBar(
          previousBuilder: (context, onPressed) =>
              _turn(context, onPressed, forward: false),
          nextBuilder: (context, onPressed) =>
              _turn(context, onPressed, forward: true),
          children: [for (final entry in entries) IntrinsicWidth(child: entry)],
        ),
      ),
      RawTextSelectionMenuLayout.list => ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: grid.art(80),
          maxWidth: grid.art(180),
        ),
        child: IntrinsicWidth(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: grid.art(3)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: entries,
            ),
          ),
        ),
      ),
    };
    return PixelMenuWindow(style: style, child: items);
  }

  Widget _row({
    required String label,
    required VoidCallback? onPressed,
    Widget? content,
  }) => RawButton(
    onPressed: onPressed,
    // The pointer keeps its arrow over the menu, as over Material's.
    mouseCursor: SystemMouseCursors.basic,
    semanticLabel: label,
    excludeSemantics: true,
    builder: (context, states, child) => PixelMenuRow(
      label: content ?? Text(label),
      states: states,
      style: style,
    ),
  );

  // A turn of the bar's page, at its start or its end: a row as the menu's,
  // a chevron toward the page it shows.
  Widget _turn(
    BuildContext context,
    VoidCallback onPressed, {
    required bool forward,
  }) {
    final words = RawWidgetsLocalizations.of(context);
    return IntrinsicWidth(
      child: _row(
        label: forward ? words.nextPageTooltip : words.previousPageTooltip,
        onPressed: onPressed,
        content: PixelIcon(
          forward ? PixelIcons.chevronEnd : PixelIcons.chevronStart,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('buttonItems', buttonItems.length))
      ..add(
        DiagnosticsProperty<PixelStyle>('style', style, defaultValue: null),
      );
  }
}

/// A Pixel field's selection handles: a small key in the fill's colours.
/// On Android it hangs from a short stem under each end of the selection
/// (and under the caret); on iOS its stem runs the line's height with the
/// key at its outer end, as iOS draws its own, and a tap on it does nothing.
/// A desktop has none: a pointer selects. Each takes a finger over at least
/// 48 by 48, as Material's do.
///
/// [PixelTextField] uses them; another field takes them as its
/// `selectionControls`:
///
/// ```dart
/// RawTextField(selectionControls: PixelTextSelectionControls.of(defaultTargetPlatform))
/// ```
///
/// {@category Inputs}
abstract final class PixelTextSelectionControls {
  /// The handles for [platform].
  static TextSelectionControls of(TargetPlatform platform) =>
      pixelSelectionControls(platform);
}

/// The handles for [platform], an art pixel [unit] logical pixels, on a
/// field whose text is drawn [scale] times
/// its layout size (a Pixel field's text is laid out in device pixels). The
/// handles follow the text's transform, so each is laid out 1 / [scale]
/// times as large and drawn back at its own size.
TextSelectionControls pixelSelectionControls(
  TargetPlatform platform, {
  double unit = PixelGrid.defaultArtPixel,
  double scale = 1,
}) => switch (platform) {
  TargetPlatform.android || TargetPlatform.fuchsia => _PixelHandles(
    unit: unit,
    scale: scale,
    bars: false,
  ),
  TargetPlatform.iOS => _PixelHandles(unit: unit, scale: scale, bars: true),
  TargetPlatform.macOS ||
  TargetPlatform.linux ||
  TargetPlatform.windows => RawTextSelectionControls.platform(platform),
};

/// [child], a field's selection menu, drawn at its own size and place over
/// a field whose text is scaled: the menu follows the text's transform, and
/// this undoes it, so the menu lays itself out in the screen's units.
Widget pixelUnscaledMenu(EditableTextState state, Widget child) {
  final editable = state.renderEditable;
  if (!editable.attached) return child;
  final toScreen = editable.getTransformTo(null);
  final origin = MatrixUtils.transformPoint(toScreen, Offset.zero);
  // Where the menu's follower puts the menu: the text's transform, less the
  // text's place on the screen.
  final follows = toScreen.clone()
    ..translateByDouble(-origin.dx, -origin.dy, 0, 1);
  if (follows.isIdentity()) return child;
  final undo = Matrix4.tryInvert(follows);
  if (undo == null) return child;
  return Transform(transform: undo, child: child);
}

// Art pixels of the key and the hanging stem.
const int _key = 8;
const int _stem = 3;
const int _barKey = 6;
// The least box a handle takes a finger in, in logical pixels.
const double _reach = 48;

class _PixelHandles extends RawTextSelectionControls {
  _PixelHandles({required this.unit, required this.scale, required this.bars})
    : super(
        handleSize: (lineHeight) => Size.zero,
        handleBuilder: (context, type, lineHeight) => const SizedBox(),
      );

  // An art pixel's logical pixels.
  final double unit;

  // How much larger the text is drawn than laid out.
  final double scale;

  // iOS's bars, else Android's hanging keys.
  final bool bars;

  Size _mark(double lineHeight) => bars
      ? Size(_barKey * unit, _barKey * unit + lineHeight * scale)
      : Size(_key * unit, (_stem + _key) * unit);

  Size _box(double lineHeight) {
    final mark = _mark(lineHeight);
    return Size(math.max(_reach, mark.width), math.max(_reach, mark.height));
  }

  @override
  Size getHandleSize(double textLineHeight) => _box(textLineHeight) / scale;

  @override
  Offset getHandleAnchor(TextSelectionHandleType type, double textLineHeight) {
    final mark = _mark(textLineHeight);
    final box = _box(textLineHeight);
    final left = box.width / 2;
    final top = (box.height - mark.height) / 2;
    final Offset anchor;
    if (!bars) {
      // The stem's top at the line's foot.
      anchor = Offset(left, top);
    } else {
      anchor = switch (type) {
        // The start's key is over the line, the stem's foot at the line's.
        TextSelectionHandleType.left => Offset(left, top + mark.height),
        // The end's key is under the line, the stem's top at the line's.
        TextSelectionHandleType.right => Offset(
          left,
          top + textLineHeight * scale,
        ),
        TextSelectionHandleType.collapsed => Offset(left, box.height / 2),
      };
    }
    return anchor / scale;
  }

  @override
  Widget buildHandle(
    BuildContext context,
    TextSelectionHandleType type,
    double textLineHeight, [
    VoidCallback? onTap,
  ]) {
    final box = _box(textLineHeight);
    final line = textLineHeight * scale;
    final Widget mark = bars && type == TextSelectionHandleType.collapsed
        // None for the caret on iOS; its box still takes the drag.
        ? const SizedBox()
        : Center(
            child: SizedBox.fromSize(
              size: _mark(textLineHeight),
              child: _Handle(
                bars: bars,
                keyAtTop: type != TextSelectionHandleType.right,
                line: line,
              ),
            ),
          );
    Widget handle = SizedBox.fromSize(
      size: box / scale,
      child: Transform.scale(
        scale: 1 / scale,
        alignment: Alignment.topLeft,
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: box.width,
          maxWidth: box.width,
          minHeight: box.height,
          maxHeight: box.height,
          child: mark,
        ),
      ),
    );
    if (bars && type != TextSelectionHandleType.collapsed) {
      // iOS's handles take a drag, not a tap.
      handle = Listener(behavior: HitTestBehavior.opaque, child: handle);
    }
    // A tap on Android's is the selection overlay's to take.
    return handle;
  }
}

// A handle's mark: a key in the fill's colours (its edge round it, its top
// row lit, its foot shaded) on a stem of its face's colour.
class _Handle extends StatelessWidget {
  const _Handle({
    required this.bars,
    required this.keyAtTop,
    required this.line,
  });

  final bool bars;
  final bool keyAtTop;
  final double line;

  @override
  Widget build(BuildContext context) {
    final fill = PixelTheme.of(context).colors.fill;
    return PixelPaint(
      painter: (canvas) {
        final w = canvas.width;
        final h = canvas.height;
        final k = bars ? _barKey : _key;
        final keyY = bars ? (keyAtTop ? 0 : h - k) : _stem;
        final stemX = (w - 2) ~/ 2;
        if (bars) {
          final from = keyAtTop ? k : 0;
          canvas.rect(stemX, from, 2, h - k, fill.face);
        } else {
          canvas.rect(stemX, 0, 2, _stem, fill.face);
        }
        // The key, its corners cut.
        canvas
          ..rect(1, keyY, k - 2, 1, fill.edge)
          ..rect(1, keyY + k - 1, k - 2, 1, fill.edge)
          ..rect(0, keyY + 1, 1, k - 2, fill.edge)
          ..rect(k - 1, keyY + 1, 1, k - 2, fill.edge)
          ..rect(1, keyY + 1, k - 2, k - 2, fill.face)
          ..rect(1, keyY + 1, k - 2, 1, fill.light)
          ..rect(1, keyY + k - 2, k - 2, 1, fill.shade);
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('bars', value: bars, ifTrue: 'bars'))
      ..add(FlagProperty('keyAtTop', value: keyAtTop, ifTrue: 'key at top'))
      ..add(DoubleProperty('line', line));
  }
}

/// A Pixel field's lens on Android and iOS: the text under the finger, twice
/// its size (whole art pixels stay whole and sharp), in a square window with an edge
/// round it and a hard shadow under it, placed and moved as the platform's
/// own (ui_core's [RawTextMagnifier]). None on a desktop.
///
/// [PixelTextField] uses it; another field takes it as its
/// `magnifierConfiguration`:
///
/// ```dart
/// RawTextField(magnifierConfiguration: PixelTextMagnifier.configuration)
/// ```
///
/// {@category Inputs}
abstract final class PixelTextMagnifier {
  /// The lens for a field's `magnifierConfiguration`.
  static final TextMagnifierConfiguration configuration =
      TextMagnifierConfiguration(
        magnifierBuilder: (context, controller, magnifierInfo) {
          switch (RawPlatformScope.of(context)) {
            case TargetPlatform.android ||
                TargetPlatform.fuchsia ||
                TargetPlatform.iOS:
              final c = PixelTheme.of(context).colors;
              final grid = PixelGrid.of(context);
              return RawTextMagnifier(
                magnifierInfo: magnifierInfo,
                controller: controller,
                size: Size(grid.art(40), grid.art(20)),
                magnificationScale: 2,
                // Each enlarged pixel a sharp square, not smoothed.
                filterQuality: FilterQuality.none,
                decoration: MagnifierDecoration(
                  shape: RoundedRectangleBorder(
                    side: BorderSide(color: c.edge, width: grid.unit),
                  ),
                  // A hard shadow, outside the lens only.
                  shadows: [
                    BoxShadow(color: c.shadow, offset: Offset(0, grid.art(2))),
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
