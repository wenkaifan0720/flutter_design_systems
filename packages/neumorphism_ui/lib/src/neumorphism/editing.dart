// What a Neumorphism field shows while you edit in it, in place of Material's: the selection handles (a rounded drop on a
// stem in the ink), the menu over a selection (a soft strip on a phone, a card of rows by a desktop's pointer) and the
// lens (a raised card of the page). The field itself is ui_core's RawTextField.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'helpers/corners.dart';
import 'helpers/geometry.dart';
import 'localizations.dart';
import 'controls.dart';
import 'component_themes.dart';
import 'chrome_metrics.dart';
import 'theme.dart';
import 'helpers/moulded.dart';
import 'helpers/relief.dart';
import 'helpers/icon_slot.dart';

/// Whether [platform] edits by touch: handles and a menu over the selection, rather than a pointer's right-click menu.
bool _touchEditing(TargetPlatform platform) => switch (platform) {
  TargetPlatform.android ||
  TargetPlatform.fuchsia ||
  TargetPlatform.iOS => true,
  TargetPlatform.macOS ||
  TargetPlatform.windows ||
  TargetPlatform.linux => false,
};

/// Neumorphism's selection handles: a rounded drop on a stem in the text colour, under the selection's ends. On a desktop there are
/// none, as a pointer selects by dragging.
///
/// ```dart
/// RawTextField(selectionControls: NeumorphicTextSelectionControls.of(defaultTargetPlatform))
/// ```
class NeumorphicTextSelectionControls extends TextSelectionControls
    with TextSelectionHandleControls {
  NeumorphicTextSelectionControls._(this._touch);

  /// The handles a phone or a tablet draws.
  static final NeumorphicTextSelectionControls touch =
      NeumorphicTextSelectionControls._(true);

  /// A desktop's: none.
  static final NeumorphicTextSelectionControls desktop =
      NeumorphicTextSelectionControls._(false);

  /// The controls for [platform].
  static NeumorphicTextSelectionControls of(TargetPlatform platform) =>
      _touchEditing(platform) ? touch : desktop;

  final bool _touch;
  static const double _side = 22;

  // A drag that starts in the overlay's padding round a handle can go to the
  // field: on iOS its drag wins the arena, and a Neumorphism field's reach
  // takes the finger under its line on Android too. So a handle stands in a
  // box of Material's 48 by 48 ([RawTapTargets.material]), its mark at the
  // centre.
  static final double _box = RawTapTargets.material.touch.width;

  @override
  Size getHandleSize(double textLineHeight) =>
      _touch ? Size.square(_box) : Size.zero;

  @override
  Offset getHandleAnchor(TextSelectionHandleType type, double textLineHeight) =>
      _touch ? Offset(_box / 2, (_box - _side) / 2) : Offset.zero;

  @override
  Widget buildHandle(
    BuildContext context,
    TextSelectionHandleType type,
    double textLineHeight, [
    VoidCallback? onTap,
  ]) {
    if (!_touch) return const SizedBox.shrink();
    final color = NeumorphicTheme.of(context).colors.text;
    // The overlay that stands it takes the drags and taps, as it does Material's.
    final Widget mark = SizedBox.square(
      dimension: _side,
      child: CustomPaint(painter: _HandlePainter(color)),
    );
    final Widget box = SizedBox.square(
      dimension: _box,
      child: Center(child: mark),
    );
    // The whole box of a selection's handle takes the finger; the caret's
    // only its mark, leaving the text round the caret its taps.
    if (type == TextSelectionHandleType.collapsed) return box;
    return Listener(behavior: HitTestBehavior.opaque, child: box);
  }
}

class _HandlePainter extends CustomPainter {
  _HandlePainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size s) {
    final m = s.width / 2;
    canvas.drawLine(
      Offset(m, 0),
      Offset(m, 8),
      neumorphicStrokePaint(color, 2),
    );
    canvas.drawCircle(Offset(m, 14), 6, neumorphicFillPaint(color));
  }

  @override
  bool shouldRepaint(_HandlePainter o) => o.color != color;
}

// Flutter's touch delegate places a toolbar below its selection when it cannot
// fit above, even if a tall menu then extends off-screen. Keep the scrollable
// menu within the safe viewport while retaining its normal anchor placement.
class _SelectionLayout extends TextSelectionToolbarLayoutDelegate {
  _SelectionLayout({required super.anchorAbove, required super.anchorBelow});

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final at = super.getPositionForChild(size, childSize);
    return Offset(
      at.dx.clamp(0.0, math.max(0.0, size.width - childSize.width)),
      at.dy.clamp(0.0, math.max(0.0, size.height - childSize.height)),
    );
  }
}

/// The menu over a selection: Cut, Copy, Paste, Select all and what else the platform offers, as a soft strip on a
/// phone and a card of rows by a desktop's pointer. Its text is `NeumorphicLocalizations`'.
///
/// ```dart
/// RawTextField(contextMenuBuilder: NeumorphicTextContextMenu.editable)
/// ```
class NeumorphicTextContextMenu extends StatelessWidget {
  /// A menu of [buttonItems] at [anchors].
  const NeumorphicTextContextMenu({
    super.key,
    required this.anchors,
    required this.buttonItems,
    this.style,
  });

  /// Selection-menu styling before menuStyle.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
  final NeumorphicStyle? style;

  /// Where the selection is: the menu stands above it, or below when there is no space.
  final TextSelectionToolbarAnchors anchors;

  /// What the menu offers.
  final List<ContextMenuButtonItem> buttonItems;

  /// The menu for [state]'s selection: `EditableText.contextMenuBuilder`.
  static Widget editable(BuildContext context, EditableTextState state) =>
      NeumorphicTextContextMenu(
        anchors: state.contextMenuAnchors,
        buttonItems: state.contextMenuButtonItems,
      );

  /// The text for [item]: its own label, else the part's word for its kind.
  static String labelOf(BuildContext context, ContextMenuButtonItem item) {
    if (item.label != null) return item.label!;
    final w = NeumorphicLocalizations.of(context);
    return switch (item.type) {
      ContextMenuButtonType.cut => w.cut,
      ContextMenuButtonType.copy => w.copy,
      ContextMenuButtonType.paste => w.paste,
      ContextMenuButtonType.selectAll => w.selectAll,
      ContextMenuButtonType.delete => w.delete,
      ContextMenuButtonType.lookUp => w.lookUp,
      ContextMenuButtonType.searchWeb => w.searchWeb,
      ContextMenuButtonType.share => w.share,
      ContextMenuButtonType.liveTextInput => w.scanText,
      _ => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    if (buttonItems.isEmpty) return const SizedBox.shrink();
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final touch = _touchEditing(defaultTargetPlatform);
    final look = neumorphicStyleOf([style, t.menuStyle], const {});
    final border =
        neumorphicCut(
          context,
          look,
          t.shapes.corner(t.shapes.control),
        ).copyWith(
          side:
              look.side ??
              (look.sideColor != null || t.highContrast
                  ? BorderSide(
                      color: look.sideColor ?? c.edge,
                      width: neumorphicEdgeWidth,
                    )
                  : BorderSide.none),
        );
    final relief = neumorphicElevation(t, look);
    Color shown(Color color) =>
        color.withValues(alpha: math.min(1.0, color.a * relief.strength));
    Widget frame(Widget child) => DecoratedBox(
      decoration: ShapeDecoration(
        color: look.backgroundColor ?? c.background,
        shape: border,
        shadows:
            relief.shadows ??
            [
              BoxShadow(
                color: shown(c.highlight),
                offset: c.lit(const Offset(-3, -3)) * relief.depth,
                blurRadius: 10 * relief.depth * relief.blur,
              ),
              BoxShadow(
                color: shown(c.shadow),
                offset: c.lit(const Offset(4, 4)) * relief.depth,
                blurRadius: 12 * relief.depth * relief.blur,
              ),
            ],
      ),
      child: ConstrainedBox(
        constraints: neumorphicSizeConstraints(look),
        child: Padding(
          padding:
              (look.padding(Directionality.of(context)) ?? EdgeInsets.zero) +
              (look.shape?.dimensions.resolve(Directionality.of(context)) ??
                  EdgeInsets.zero),
          child: child,
        ),
      ),
    );
    final floor = NeumorphicChromeMetrics.targetOf(context);
    final items = [
      for (final item in buttonItems)
        NeumorphicTap(
          onPressed: item.onPressed,
          semanticLabel: labelOf(context, item),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: floor.height,
              minWidth: floor.width,
            ),
            child: Padding(
              padding: t.density.padding(
                const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              ),
              child: Align(
                alignment: touch
                    ? Alignment.center
                    : AlignmentDirectional.centerStart,
                widthFactor: 1,
                heightFactor: 1,
                child: ExcludeSemantics(
                  child: Text(
                    labelOf(context, item),
                    style: t.textTheme.caption
                        .merge(look.textStyle)
                        .copyWith(color: look.foregroundColor ?? c.text),
                  ),
                ),
              ),
            ),
          ),
        ),
    ];
    // A turn of the bar's page: a press like the menu's rows, reading a chevron
    // toward the page it shows.
    Widget turn(
      BuildContext context,
      VoidCallback onPressed, {
      required bool forward,
    }) {
      final words = RawWidgetsLocalizations.of(context);
      return NeumorphicTap(
        onPressed: onPressed,
        semanticLabel: forward
            ? words.nextPageTooltip
            : words.previousPageTooltip,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: floor.height,
            minWidth: floor.height,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: neumorphicGlyph(
              context,
              forward ? RawGlyph.chevronEnd : RawGlyph.chevronStart,
              size: 18,
              color: look.foregroundColor ?? c.text,
            ),
          ),
        ),
      );
    }

    final padding = MediaQuery.paddingOf(context);
    if (touch) {
      const gap = 8.0;
      final above = padding.top + gap;
      final shift = Offset(gap, above);
      return Padding(
        padding: EdgeInsets.fromLTRB(gap, above, gap, gap),
        child: CustomSingleChildLayout(
          delegate: _SelectionLayout(
            anchorAbove: anchors.primaryAnchor - shift - const Offset(0, gap),
            anchorBelow:
                (anchors.secondaryAnchor ?? anchors.primaryAnchor) -
                shift +
                const Offset(0, gap),
          ),
          // One line on a phone; what doesn't fit goes to further pages,
          // turned by a chevron at the bar's ends.
          child: frame(
            RawTextSelectionMenuBar(
              previousBuilder: (context, onPressed) =>
                  turn(context, onPressed, forward: false),
              nextBuilder: (context, onPressed) =>
                  turn(context, onPressed, forward: true),
              children: items,
            ),
          ),
        ),
      );
    }
    final shift = Offset(padding.left, padding.top);
    return Padding(
      padding: EdgeInsets.fromLTRB(padding.left, padding.top, 0, 0),
      child: CustomSingleChildLayout(
        delegate: DesktopTextSelectionToolbarLayoutDelegate(
          anchor: anchors.primaryAnchor - shift,
        ),
        child: frame(
          SingleChildScrollView(
            child: IntrinsicWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: items,
              ),
            ),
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
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextSelectionToolbarAnchors>('anchors', anchors),
      )
      ..add(
        IterableProperty<ContextMenuButtonItem>('buttonItems', buttonItems),
      );
  }
}

/// A Neumorphism field's lens on Android and iOS: the page under the finger on
/// a card raised from the wall, lit on the light's side and shaded on the
/// other, placed and moved as the platform's own (ui_core's
/// [RawTextMagnifier]). None on a desktop.
///
/// ```dart
/// RawTextField(magnifierConfiguration: NeumorphicTextMagnifier.configuration)
/// ```
abstract final class NeumorphicTextMagnifier {
  /// The lens for a field's `magnifierConfiguration`.
  static final TextMagnifierConfiguration configuration =
      TextMagnifierConfiguration(
        magnifierBuilder: (context, controller, magnifierInfo) {
          if (!_touchEditing(RawPlatformScope.of(context))) return null;
          final c = NeumorphicTheme.of(context).colors;
          return RawTextMagnifier(
            magnifierInfo: magnifierInfo,
            controller: controller,
            decoration: MagnifierDecoration(
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              // Outside the lens only: a shade inside would darken what it
              // shows.
              shadows: [
                BoxShadow(
                  color: c.highlight,
                  offset: c.lit(const Offset(-3, -3)),
                  blurRadius: 8,
                  blurStyle: BlurStyle.outer,
                ),
                BoxShadow(
                  color: c.shadow,
                  offset: c.lit(const Offset(4, 4)),
                  blurRadius: 10,
                  blurStyle: BlurStyle.outer,
                ),
              ],
            ),
          );
        },
      );
}
