/// What a Keycap field shows while you edit in it, in place of Material's
/// and Cupertino's: the menu over a selection (menu rows on a keycap panel), the selection
/// handles (a small accent key on a stem) and the lens.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'select.dart';
import 'theme.dart';

/// The menu over a selection in a Keycap field: Cut, Copy, Paste, Select
/// All and what else the platform offers, as menu rows ([KeycapMenuRow]) on a keycap plastic panel
/// ([KeycapMenuPanel]), the highlighted row on a plate of modifier plastic. On a phone it
/// stands as one row over the selection (under it where there is no room
/// above); on a desktop it is a column at the pointer. ui_core's
/// [RawTextSelectionMenu] places it and words its entries in the platform's
/// words.
///
/// ```dart
/// RawTextField(contextMenuBuilder: KeycapTextContextMenu.editable)
/// ```
class KeycapTextContextMenu extends StatelessWidget {
  /// A menu of [buttonItems] at [anchors].
  const KeycapTextContextMenu({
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
  ) => KeycapTextContextMenu(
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
    final bar = menu.layout == RawTextSelectionMenuLayout.bar;
    final entries = <Widget>[
      for (final item in menu.items)
        RawButton(
          onPressed: item.onPressed,
          mouseCursor: SystemMouseCursors.basic,
          semanticLabel: item.label,
          excludeSemantics: true,
          builder: (context, states, child) => KeycapMenuRow(
            label: Text(item.label),
            height: 40,
            highlighted:
                states.contains(WidgetState.focused) ||
                states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed),
          ),
        ),
    ];
    final Widget items = bar
        // One line of words on a phone, each as wide as its words; what doesn't
        // fit goes to further pages, turned by a chevron at the bar's ends.
        ? RawTextSelectionMenuBar(
            previousBuilder: (context, onPressed) =>
                _turn(context, onPressed, forward: false),
            nextBuilder: (context, onPressed) =>
                _turn(context, onPressed, forward: true),
            children: [
              for (final entry in entries) IntrinsicWidth(child: entry),
            ],
          )
        : ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 168, maxWidth: 320),
            child: IntrinsicWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: entries,
              ),
            ),
          );
    return KeycapMenuPanel(scroll: false, child: items);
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
        builder: (context, states, child) => KeycapMenuRow(
          label: _chevron(forward),
          height: 40,
          highlighted:
              states.contains(WidgetState.focused) ||
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('buttonItems', buttonItems.length));
  }
}

/// A Keycap field's selection handles: a small key in the accent plastic, its front a shade darker
/// under its top, on a stem of the same colour. On Android
/// it hangs under each end of the selection (and under the caret); on iOS
/// its stem runs the line's height with the key at its outer end, as iOS
/// draws its own, and a tap on it does nothing. A desktop has none: a
/// pointer selects.
///
/// ```dart
/// RawTextField(selectionControls: KeycapTextSelectionControls.of(defaultTargetPlatform))
/// ```
abstract final class KeycapTextSelectionControls {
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

// A finger's reach round the key: its box.
const double _reach = 22;
// The key's size and the stem over it.
const double _knob = 13;
const double _stem = 6;

final RawTextSelectionControls _hanging = RawTextSelectionControls(
  handleSize: (lineHeight) => const Size(_reach, _stem + _knob + 2),
  handleAnchor: (type, lineHeight) => const Offset(_reach / 2, 0),
  handleBuilder: (context, type, lineHeight) => CustomPaint(
    painter: _Handle(colors: KeycapTheme.of(context).colors, knobAtTop: false),
  ),
);

Size _barSize(double lineHeight) => Size(_reach, lineHeight + _knob + 2);

final RawTextSelectionControls _bars = _UntappedHandles(
  handleSize: _barSize,
  handleAnchor: (type, lineHeight) {
    final size = _barSize(lineHeight);
    return switch (type) {
      // The start's key is over the line; its anchor at the line's bottom.
      TextSelectionHandleType.left => Offset(size.width / 2, size.height),
      // The end's is turned over, its key under the line.
      TextSelectionHandleType.right => Offset(
        size.width / 2,
        size.height - (_knob + 2),
      ),
      TextSelectionHandleType.collapsed => Offset(
        size.width / 2,
        lineHeight + (size.height - lineHeight) / 2,
      ),
    };
  },
  handleBuilder: (context, type, lineHeight) {
    final Widget bar = CustomPaint(
      painter: _Handle(colors: KeycapTheme.of(context).colors, knobAtTop: true),
    );
    return switch (type) {
      TextSelectionHandleType.left => bar,
      TextSelectionHandleType.right => RotatedBox(quarterTurns: 2, child: bar),
      // An empty box, so the caret can still be dragged.
      TextSelectionHandleType.collapsed => const SizedBox.expand(),
    };
  },
);

// A key on a stem, in the accent plastic: the stem, the key's front (its
// lower edge, darker) and its top over it, as Keycap's keys are drawn.
class _Handle extends CustomPainter {
  const _Handle({required this.colors, required this.knobAtTop});

  final KeycapColors colors;
  final bool knobAtTop;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.width / 2;
    final centre = Offset(
      mid,
      knobAtTop ? _knob / 2 + 1 : size.height - _knob / 2 - 1,
    );
    final knob = Rect.fromCenter(center: centre, width: _knob, height: _knob);
    final stemFrom = Offset(mid, knobAtTop ? centre.dy : 0);
    final stemTo = Offset(mid, knobAtTop ? size.height : centre.dy);
    final accent = colors.accent;
    canvas.drawLine(
      stemFrom,
      stemTo,
      Paint()
        ..color = accent.top
        ..strokeWidth = 2,
    );
    const corner = Radius.circular(3);
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(knob, corner),
        Paint()..color = accent.front,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(knob.left, knob.top, knob.right, knob.bottom - 2.5),
          corner,
        ),
        Paint()..color = accent.top,
      );
  }

  @override
  bool shouldRepaint(_Handle old) =>
      old.colors != colors || old.knobAtTop != knobAtTop;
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

/// A Keycap field's lens on Android and iOS: the page under the finger on a keycap panel's rounded card with a
/// hairline round it and a soft shadow outside it, placed and
/// moved as the platform's own (ui_core's [RawTextMagnifier]). None on a
/// desktop.
///
/// ```dart
/// RawTextField(magnifierConfiguration: KeycapTextMagnifier.configuration)
/// ```
abstract final class KeycapTextMagnifier {
  /// The lens for a field's `magnifierConfiguration`.
  static final TextMagnifierConfiguration configuration =
      TextMagnifierConfiguration(
        magnifierBuilder: (context, controller, magnifierInfo) {
          switch (RawPlatformScope.of(context)) {
            case TargetPlatform.android ||
                TargetPlatform.fuchsia ||
                TargetPlatform.iOS:
              final c = KeycapTheme.of(context).colors;
              return RawTextMagnifier(
                magnifierInfo: magnifierInfo,
                controller: controller,
                decoration: MagnifierDecoration(
                  shape: RoundedRectangleBorder(
                    borderRadius: const BorderRadius.all(
                      Radius.circular(KeycapMenuPanel.radius),
                    ),
                    side: BorderSide(color: c.edge),
                  ),
                  // Outside the lens only: a shade inside would darken what it
                  // shows.
                  shadows: [
                    BoxShadow(
                      color: c.shadow,
                      blurRadius: 10,
                      offset: const Offset(0, 3),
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
    return keycapGlyph(
      context,
      forward ? RawGlyph.chevronEnd : RawGlyph.chevronStart,
      size: (text.fontSize ?? 14) + 4,
      color: text.color,
    );
  },
);
