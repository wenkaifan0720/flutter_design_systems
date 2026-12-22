/// What a Terminal field shows while you edit in it, in place of Material's
/// and Cupertino's: the menu over a selection (a raised pane of rows), the
/// selection handles (accent blocks under the line) and the lens.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../primitives/menu.dart';
import '../primitives/menu_marks.dart';
import '../primitives/control.dart';
import '../theme.dart';
import 'pane.dart';

/// The menu over a selection in a Terminal field: Cut, Copy, Paste, Select
/// All and what else the platform offers, as a raised pane of menu rows. On a
/// phone it stands as a row over the selection (under it where there is no
/// room above); on a desktop it is a column at the pointer. ui_core's
/// [RawTextSelectionMenu] places it and words its entries in the platform's
/// words; English ones are lower case, as Terminal's own are.
///
/// ```dart
/// RawTextField(contextMenuBuilder: TermTextContextMenu.editable)
/// ```
class TermTextContextMenu extends StatelessWidget {
  /// A menu of [buttonItems] at [anchors].
  const TermTextContextMenu({
    super.key,
    required this.anchors,
    required this.buttonItems,
  });

  /// Where the selection is: the menu stands above it, or below where there
  /// is no room above.
  final TextSelectionToolbarAnchors anchors;

  /// What the menu offers.
  final List<ContextMenuButtonItem> buttonItems;

  /// The menu for [editableTextState]'s selection: a field's
  /// `contextMenuBuilder`.
  static Widget editable(
    BuildContext context,
    EditableTextState editableTextState,
  ) => TermTextContextMenu(
    anchors: editableTextState.contextMenuAnchors,
    buttonItems: editableTextState.contextMenuButtonItems,
  );

  @override
  Widget build(BuildContext context) => RawTextSelectionMenu(
    anchors: anchors,
    buttonItems: buttonItems,
    builder: _menu,
  );

  static Widget _menu(BuildContext context, RawTextSelectionMenuDetails menu) {
    final grid = context.termGrid;
    final english = Localizations.maybeLocaleOf(context)?.languageCode == 'en';
    final bar = menu.layout == RawTextSelectionMenuLayout.bar;
    final entries = [
      for (final item in menu.items)
        RawButton(
          onPressed: item.onPressed,
          // The pointer keeps its arrow over the menu, as over a menu's rows.
          mouseCursor: SystemMouseCursors.basic,
          builder: (context, states, child) => TermMenuRow(
            label: Text(english ? item.label.toLowerCase() : item.label),
            states: states,
          ),
        ),
    ];
    return TermPane(
      raised: true,
      focused: true,
      // The bar stands on one line inside its frame, a cell in from its
      // sides; the list as a menu's pane, a cell in all round.
      padding: bar
          ? EdgeInsets.symmetric(horizontal: grid.cellWidth)
          : grid.cells(1),
      child: TermMenuMarks(
        // A row's label takes its row's width: in the bar each entry is as
        // wide as its words, in the list every row as wide as the widest.
        child: bar
            ? RawTextSelectionMenuBar(
                previousBuilder: (context, onPressed) =>
                    _turn(context, onPressed, forward: false),
                nextBuilder: (context, onPressed) =>
                    _turn(context, onPressed, forward: true),
                children: [
                  for (final entry in entries) IntrinsicWidth(child: entry),
                ],
              )
            : IntrinsicWidth(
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
    VoidCallback onPressed, {
    required bool forward,
  }) {
    final words = RawWidgetsLocalizations.of(context);
    final name = forward ? words.nextPageTooltip : words.previousPageTooltip;
    return IntrinsicWidth(
      child: RawButton(
        onPressed: onPressed,
        mouseCursor: SystemMouseCursors.basic,
        semanticLabel: name,
        excludeSemantics: true,
        builder: (context, states, child) =>
            TermMenuRow(label: _chevron(context, forward), states: states),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('buttonItems', buttonItems.length));
  }
}

/// A Terminal field's selection handles, in the accent: on Android a block
/// a cell wide under each end of the selection (and under the caret), on iOS
/// a bar the line's height with a square at its outer end, as iOS draws its
/// own with a dot. A desktop has none: a pointer selects.
///
/// ```dart
/// RawTextField(selectionControls: TermTextSelectionControls.of(defaultTargetPlatform))
/// ```
abstract final class TermTextSelectionControls {
  /// The handles for [platform].
  static TextSelectionControls of(TargetPlatform platform) =>
      switch (platform) {
        TargetPlatform.android || TargetPlatform.fuchsia => _blocks,
        TargetPlatform.iOS => _bars,
        TargetPlatform.macOS ||
        TargetPlatform.linux ||
        TargetPlatform.windows => RawTextSelectionControls.platform(platform),
      };
}

// A finger's reach round a block: its box, the block drawn at its top.
const double _reach = 22;

final RawTextSelectionControls _blocks = RawTextSelectionControls(
  handleSize: (lineHeight) => const Size.square(_reach),
  handleAnchor: (type, lineHeight) => switch (type) {
    // The start's block ends on the selection's start, the end's begins on
    // its end, the caret's stands centred under it.
    TextSelectionHandleType.left => const Offset(_reach, 0),
    TextSelectionHandleType.right => Offset.zero,
    TextSelectionHandleType.collapsed => const Offset(_reach / 2, 0),
  },
  handleBuilder: (context, type, lineHeight) => CustomPaint(
    painter: _Block(
      color: TermTheme.of(context).accent,
      width: context.termGrid.cellWidth,
      height: context.termGrid.lineHeight * 0.75,
      type: type,
    ),
  ),
);

class _Block extends CustomPainter {
  const _Block({
    required this.color,
    required this.width,
    required this.height,
    required this.type,
  });

  final Color color;
  final double width;
  final double height;
  final TextSelectionHandleType type;

  @override
  void paint(Canvas canvas, Size size) {
    final left = switch (type) {
      TextSelectionHandleType.left => size.width - width,
      TextSelectionHandleType.right => 0.0,
      TextSelectionHandleType.collapsed => (size.width - width) / 2,
    };
    canvas.drawRect(
      Rect.fromLTWH(left, 0, width, height),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_Block old) =>
      old.color != color ||
      old.width != width ||
      old.height != height ||
      old.type != type;
}

// iOS's handle: a square in place of the dot, on a bar the line's height.
const double _square = 10;
const double _stem = 2;

Size _barSize(double lineHeight) => Size(_square, lineHeight + _square);

final RawTextSelectionControls _bars = _UntappedHandles(
  handleSize: _barSize,
  handleAnchor: (type, lineHeight) {
    final size = _barSize(lineHeight);
    return switch (type) {
      // The start's square is at its top; its anchor at the line's bottom.
      TextSelectionHandleType.left => Offset(size.width / 2, size.height),
      // The end's is turned over, its square under the line.
      TextSelectionHandleType.right => Offset(
        size.width / 2,
        size.height - _square,
      ),
      TextSelectionHandleType.collapsed => Offset(
        size.width / 2,
        lineHeight + (size.height - lineHeight) / 2,
      ),
    };
  },
  handleBuilder: (context, type, lineHeight) {
    final Widget bar = CustomPaint(painter: _Bar(TermTheme.of(context).accent));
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
    final paint = Paint()..color = color;
    canvas
      ..drawRect(const Rect.fromLTWH(0, 0, _square, _square), paint)
      ..drawRect(
        Rect.fromLTWH(
          (size.width - _stem) / 2,
          _square,
          _stem,
          size.height - _square,
        ),
        paint,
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

/// A Terminal field's lens on Android and iOS: square, outlined in the
/// accent with no shade, as Terminal's raised panes are; placed and moved
/// as the platform's own (ui_core's [RawTextMagnifier]). None on a desktop.
///
/// ```dart
/// RawTextField(magnifierConfiguration: TermTextMagnifier.configuration)
/// ```
abstract final class TermTextMagnifier {
  /// The lens for a field's `magnifierConfiguration`.
  static final TextMagnifierConfiguration configuration =
      TextMagnifierConfiguration(
        magnifierBuilder: (context, controller, magnifierInfo) =>
            switch (RawPlatformScope.of(context)) {
              TargetPlatform.android ||
              TargetPlatform.fuchsia ||
              TargetPlatform.iOS => RawTextMagnifier(
                magnifierInfo: magnifierInfo,
                controller: controller,
                decoration: MagnifierDecoration(
                  shape: RoundedRectangleBorder(
                    side: BorderSide(
                      color: TermTheme.of(context).accent,
                      width: termStrokeWidth(
                        TermTheme.of(context),
                        context.termGrid,
                      ),
                    ),
                  ),
                ),
              ),
              _ => null,
            },
      );
}

// A bar's page turn: the chevron toward the page it shows, the other of the
// pair right to left.
Widget _chevron(BuildContext context, bool forward) => Text(
  forward == (Directionality.of(context) == TextDirection.ltr)
      ? context.termGlyphs.chevronEnd
      : context.termGlyphs.chevronStart,
);
