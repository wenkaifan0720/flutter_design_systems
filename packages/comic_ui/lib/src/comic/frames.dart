// The comic page: square inked panels, narration captions, and the tiers they stand in. Nothing here has a lip shadow; a
// panel is a 3 px contour on a flat fill, and the white between panels is the gutter.
import 'package:ui_core/ui_core.dart' show RawCorner;
import 'package:ui_core/ui_core.dart' show RawWindowSizeClass;
import 'package:flutter/foundation.dart';

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'layout.dart';
import 'theme.dart';
import 'parts/reach.dart' show ComicRingInClip;
import 'press.dart';
import 'component_themes.dart';
import 'styled.dart';
import 'parts/style_guard.dart';
import 'knobs.dart' show ComicSpace;
import 'parts/corners.dart';
import 'parts/content.dart';
import 'parts/glyph_box.dart';

/// Who a filled label belongs to: [narrator] is the narrator and today, [fact] a fact in full contour, [currentUser] is
/// yours, [group] the group, [plain] a plain box. Each brings its own letters, and each follows the print run: the
/// palette's captions, act and group colour.
enum ComicSpeaker {
  /// The narrator's caption fill (`ComicColors.caption`).
  narrator,

  /// A full-colour label: the contour's colour, lettered in paper, in light mode and by
  /// night (a light control in dark mode read as plain paper).
  fact,

  /// Yours: the act's fill (`ComicColors.primary`).
  currentUser,

  /// The group's colour (`ComicColors.shade`).
  group,

  /// Plain paper and its reading colour.
  plain,
}

/// The background and foreground colours for [tone].
(Color, Color) comicToneColors(ComicSpeaker tone, ComicColors c) =>
    switch (tone) {
      ComicSpeaker.narrator => (c.caption, c.onCaption),
      ComicSpeaker.fact => (c.outline, c.paper),
      ComicSpeaker.currentUser => (c.primary, c.onPrimary),
      ComicSpeaker.group => (c.shade, c.onShade),
      ComicSpeaker.plain => (c.paper, c.onPaper),
    };

/// A narration caption: the square box a narrator talks from. By default it is ruled on its two open sides, to hang flush
/// in a corner of art. [free] stands it alone with all four edges, as a panel's caption stands inset from its rim, or to lay
/// over art. [tight] is the size for a small panel.
///
/// ```dart
/// ComicCaption(Text('Meanwhile, by the lake'), icon: Icon(ComicGlyphs.mapPin))
/// ```
class ComicCaption extends StatelessWidget {
  /// Creates a [ComicCaption].
  const ComicCaption(
    this.words, {
    super.key,
    this.style,
    this.icon,
    this.tone = ComicSpeaker.narrator,
    this.free = false,
    this.tight = false,
    this.textStart,
  });

  /// How far in from the caption's start edge its text begins. A panel sets it to its own inset, so the caption's text
  /// lines up with its rows' text. Null keeps the caption's own padding.
  final double? textStart;

  /// Surface appearance above the badge theme.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `iconSize`.
  final ComicStyle? style;

  /// The text displayed in this composition.
  final Widget words;

  /// The optional glyph beside the text.
  final Widget? icon;

  /// The semantic or surface tone of this component.
  final ComicSpeaker tone;

  /// Draws the caption as a standalone framed label.
  final bool free;

  /// Uses reduced spacing for the compact label.
  final bool tight;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final (fill, letters) = comicToneColors(tone, t.colors);
    final look = comicStyleOf([
      style,
      t.components.captionStyle,
      t.components.badgeStyle,
    ], const {});
    final line = comicBorderSide(t, look, t.colors.nightLine);
    final size = tight ? 11.0 : 12.0;
    return comicSized(
      look,
      Align(
        alignment: AlignmentDirectional.topStart,
        widthFactor: 1,
        heightFactor: 1,
        child: AnimatedComicShape(
          shape: comicPartShape(t, look, RawCorner.small),
          builder: (context, shape) => DecoratedBox(
            decoration: shape != null
                ? ShapeDecoration(
                    color: look.backgroundColor ?? fill,
                    shape: shape.copyWith(side: line),
                  )
                : BoxDecoration(
                    color: look.backgroundColor ?? fill,
                    border: free
                        ? Border.fromBorderSide(line)
                        : BorderDirectional(end: line, bottom: line),
                  ),
            child: Padding(
              padding:
                  (look.padding(Directionality.of(context)) ??
                          t.density.padding(
                            (tight
                                    ? const EdgeInsetsDirectional.fromSTEB(
                                        7,
                                        4,
                                        7,
                                        3,
                                      )
                                    : free
                                    ? const EdgeInsetsDirectional.fromSTEB(
                                        10,
                                        6,
                                        10,
                                        5,
                                      )
                                    : const EdgeInsetsDirectional.fromSTEB(
                                        10,
                                        5,
                                        10,
                                        4,
                                      ))
                                .resolve(Directionality.of(context)),
                          ))
                      .add(shape?.dimensions ?? EdgeInsets.zero)
                      .add(
                        shape == null
                            ? EdgeInsets.zero
                            : const EdgeInsets.all(ComicSpace.close),
                      )
                      .resolve(Directionality.of(context))
                      .startAt(textStart, Directionality.of(context)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    ComicGlyphBox(
                      icon!,
                      size: look.iconSize ?? 15,
                      color: look.iconColor ?? look.foregroundColor ?? letters,
                    ),
                    const SizedBox(width: ComicSpace.close),
                  ],
                  Flexible(
                    child: comicText(
                      words,
                      look.textStyle ??
                          t.type.text(
                            size,
                            free ? 1.3 : 1.2,
                            weight: FontWeight.w800,
                            color: look.foregroundColor ?? letters,
                            tracking: free ? .05 : .06,
                          ),
                      transform: _upper,
                    ),
                  ),
                ],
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
      ..add(DoubleProperty('textStart', textStart, defaultValue: null))
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('words', words))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        EnumProperty<ComicSpeaker>(
          'tone',
          tone,
          defaultValue: ComicSpeaker.narrator,
        ),
      )
      ..add(
        FlagProperty('free', value: free, ifTrue: 'free', defaultValue: false),
      )
      ..add(
        FlagProperty(
          'tight',
          value: tight,
          ifTrue: 'tight',
          defaultValue: false,
        ),
      );
  }
}

/// Backgrounds for [ComicPanel]. The tinted fills use full-strength text colour.
enum ComicPanelFill {
  /// The panel background.
  plain,

  /// A recessed tonal background.
  inset,

  /// The secondary print tint.
  dots,

  /// The viewer’s print tint.
  currentUserDots,

  /// The warm narration fill.
  lamp,
}

/// A slanted gutter's side, handed down by `ComicTier(slanted: true)`.
class _SlantScope extends InheritedWidget {
  const _SlantScope({
    required this.slant,
    required this.lastPanel,
    required super.child,
  });
  final double slant;
  final bool lastPanel;
  @override
  bool updateShouldNotify(_SlantScope old) =>
      old.slant != slant || old.lastPanel != lastPanel;
}

/// How much space the slanted gutter takes from a panel's end and its start: (start, end). A bleeding panel's own band reads it.
(double, double) comicSlantInset(BuildContext context) {
  final s = context.dependOnInheritedWidgetOfExactType<_SlantScope>();
  if (s == null) return (0, 0);
  return s.lastPanel ? (s.slant, 0) : (0, s.slant);
}

class _SlantClip extends CustomClipper<Path> {
  _SlantClip(this.slant, this.lastPanel, this.rtl);
  final double slant;
  final bool lastPanel, rtl;
  @override
  Path getClip(Size s) {
    final p = Path();
    double x(double v) => rtl ? s.width - v : v;
    if (lastPanel) {
      p
        ..moveTo(x(slant), 0)
        ..lineTo(x(s.width), 0)
        ..lineTo(x(s.width), s.height)
        ..lineTo(x(0), s.height);
    } else {
      p
        ..moveTo(x(0), 0)
        ..lineTo(x(s.width), 0)
        ..lineTo(x(s.width - slant), s.height)
        ..lineTo(x(0), s.height);
    }
    return p..close();
  }

  @override
  bool shouldReclip(_SlantClip o) =>
      o.slant != slant || o.lastPanel != lastPanel || o.rtl != rtl;
}

extension _StartAt on EdgeInsets {
  /// These insets with the start side set to [start], when given.
  EdgeInsets startAt(double? start, TextDirection direction) => start == null
      ? this
      : direction == TextDirection.ltr
      ? copyWith(left: start)
      : copyWith(right: start);
}

/// The start side of [insets] in [context]'s direction.
double _startOf(EdgeInsetsGeometry insets, BuildContext context) {
  final direction = Directionality.of(context);
  final resolved = insets.resolve(direction);
  return direction == TextDirection.ltr ? resolved.left : resolved.right;
}

/// The everyday inside of a panel: 14 on a phone, 20 22 22 on a desktop.
EdgeInsets comicPanelInset(ComicThemeData t) => t.desk
    ? const EdgeInsets.fromLTRB(
        ComicSpace.room,
        ComicSpace.wide,
        ComicSpace.room,
        ComicSpace.room,
      )
    : const EdgeInsets.all(ComicSpace.gap);

/// The panel: a 3 px square contour on a fill, with an optional caption inset in its top corner. Every box on a page is one of these. It
/// takes the height its tier gives it, and its child grows to fill that. Children: anything. [bleed] takes away the inside, for
/// art that runs to the contour. [compact] asks a star inside for its short form on a phone.
///
/// ```dart
/// ComicPanel(caption: Text('Coming up'), captionIcon: Icon(ComicGlyphs.calendar), child: ComicListTile(isFirst: true, title: Text('Fri 4 Dec')))
/// ```
class ComicPanel extends StatelessWidget {
  /// Creates a [ComicPanel].
  const ComicPanel({
    super.key,
    this.style,
    this.child,
    this.caption,
    this.captionIcon,
    this.captionTone = ComicSpeaker.narrator,
    this.fill = ComicPanelFill.plain,
    this.bleed = false,
    this.padding,
    this.compact = false,
    this.shrinkWrap = false,
    this.onPressed,
    this.semanticLabel,
    this.selected,
    this.focusNode,
    this.autofocus = false,
  });

  /// Per-state frame and content style, above cardTheme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `tapTargetSize`.
  final ComicStyle? style;

  /// Content placed inside this widget.
  final Widget? child;

  /// The optional narration caption.
  final Widget? caption;

  /// An optional glyph beside the narration caption.
  final Widget? captionIcon;

  /// The caption's semantic surface treatment.
  final ComicSpeaker captionTone;

  /// The background treatment behind this content.
  final ComicPanelFill fill;

  /// Allows content to reach the frame's inside edges.
  final bool bleed;

  /// Uses the compact form of the composition.
  final bool compact;

  /// Hugs the content of a captionless panel, for compact control surfaces.
  final bool shrinkWrap;

  /// Space between the content and its boundary.
  final EdgeInsetsGeometry? padding;

  /// {@macro comic.onPressed}
  final VoidCallback? onPressed;

  /// What a screen reader says of a pressable panel.
  final String? semanticLabel;

  /// The selection state of a selectable panel; null omits that state.
  final bool? selected;

  /// {@macro comic.focusNode}
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context),
        look = comicStyleOf([
          style,
          ComicTheme.of(context).components.panelStyle,
          ComicTheme.of(context).components.cardStyle,
        ], const {});
    if (onPressed == null) {
      final face = _build(context, {
        if (selected == true) WidgetState.selected,
      });
      return selected == null
          ? face
          : Semantics(
              container: true,
              selected: selected,
              label: semanticLabel,
              child: face,
            );
    }
    return comicSized(
      look,
      ComicPressable(
        look: look,
        focusNode: focusNode,
        autofocus: autofocus,
        onPressed: onPressed,
        semanticLabel: semanticLabel ?? comicTextOf(caption),
        selected: selected,
        outline: comicPartShapes(t, look, RawCorner.medium),
        overlay: look.overlayColor,
        builder: _build,
      ),
    );
  }

  Widget _build(BuildContext context, Set<WidgetState> states) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final look = comicStyleOf([
          style,
          t.components.panelStyle,
          t.components.cardStyle,
        ], states),
        rim = comicBorderSide(
          t,
          comicStyleOf([
            style,
            t.components.panelStyle,
            t.components.cardStyle,
          ], states),
          c.nightLine,
          3,
        );
    final (slantStart, slantEnd) = comicSlantInset(context);
    final inset =
        look.padding(Directionality.of(context)) ??
        padding ??
        comicPanelInset(t);
    // The caption stands a margin in from the rim, boxed on all four sides, with room enough inside it for its words to
    // start on the keyline of the panel's own words.
    final insetStart = _startOf(inset, context);
    final captionMargin =
        bleed || insetStart >= ComicSpace.close + ComicSpace.near
        ? ComicSpace.close
        : ComicSpace.tight;
    final Widget? body = child == null
        ? null
        : bleed
        ? child
        // The panel's words keep to its inset; the caption is the frame's corner tag, outside it.
        : Padding(
            padding: inset.add(
              EdgeInsetsDirectional.only(start: slantStart, end: slantEnd),
            ),
            child: child,
          );
    Widget inner = shrinkWrap && caption == null
        ? body ?? const SizedBox.shrink()
        : ComicColumn(
            children: [
              if (caption != null)
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: slantStart + captionMargin,
                    top: captionMargin,
                    end: slantEnd + captionMargin,
                  ),
                  child: ComicCaption(
                    caption!,
                    icon: captionIcon,
                    tone: captionTone,
                    free: true,
                    tight: slantStart + slantEnd > 0,
                    // The caption's words on the keyline of the panel's own words.
                    textStart: bleed ? null : insetStart - captionMargin,
                  ),
                ),
              if (body != null) ComicGrow(child: body),
            ],
          );
    if (compact) inner = ComicCompactScope(on: true, child: inner);
    inner = switch (fill) {
      ComicPanelFill.dots ||
      ComicPanelFill.currentUserDots => ComicDotsScope(child: inner),
      ComicPanelFill.lamp => ComicLetteringScope(c.onCaption, child: inner),
      _ => inner,
    };
    final panelColor =
        look.backgroundColor ??
        switch (fill) {
          ComicPanelFill.inset => c.inset,
          ComicPanelFill.dots => c.shadeTint,
          ComicPanelFill.currentUserDots => c.currentUserBackground,
          ComicPanelFill.lamp => c.caption,
          _ => c.card,
        };
    final slant = context.dependOnInheritedWidgetOfExactType<_SlantScope>();
    if (look.foregroundColor != null) {
      inner = ComicLetteringScope(look.foregroundColor!, child: inner);
    }
    if (look.textStyle != null) {
      inner = DefaultTextStyle.merge(style: look.textStyle!, child: inner);
    }
    final content = inner;
    return AnimatedComicShape(
      shape: slant == null
          ? comicPartShape(t, look, RawCorner.medium)
          : look.shape,
      builder: (context, shape) {
        Widget box;
        if (shape != null) {
          final outline = shape.copyWith(side: rim);
          box = ComicStateDecoration(
            decoration: ShapeDecoration(color: panelColor, shape: outline),
            child: Padding(
              padding: EdgeInsets.all(rim.width),
              child: ClipPath(
                clipper: ShapeBorderClipper(
                  shape: comicInsetShape(shape, rim.width),
                  textDirection: Directionality.of(context),
                ),
                child: ComicRingInClip(
                  child: Padding(
                    padding: shape.copyWith(side: BorderSide.none).dimensions,
                    child: content,
                  ),
                ),
              ),
            ),
          );
        } else if (slant != null) {
          final clip = _SlantClip(
            slant.slant,
            slant.lastPanel,
            Directionality.of(context) == TextDirection.rtl,
          );
          box = ClipPath(
            clipper: clip,
            child: ColoredBox(
              color: rim.color,
              child: Padding(
                padding: EdgeInsets.all(rim.width),
                child: ClipPath(
                  clipper: clip,
                  child: ColoredBox(
                    color: panelColor,
                    child: ComicRingInClip(child: inner),
                  ),
                ),
              ),
            ),
          );
        } else {
          box = ComicStateDecoration(
            decoration: BoxDecoration(
              color: panelColor,
              border: Border.fromBorderSide(rim),
            ),
            child: Padding(
              padding: EdgeInsets.all(rim.width),
              child: ClipRect(child: ComicRingInClip(child: inner)),
            ),
          );
        }
        return box;
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('caption', caption, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>(
          'captionIcon',
          captionIcon,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ComicSpeaker>(
          'captionTone',
          captionTone,
          defaultValue: ComicSpeaker.narrator,
        ),
      )
      ..add(
        EnumProperty<ComicPanelFill>(
          'fill',
          fill,
          defaultValue: ComicPanelFill.plain,
        ),
      )
      ..add(
        FlagProperty(
          'bleed',
          value: bleed,
          ifTrue: 'bleed',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'compact',
          value: compact,
          ifTrue: 'compact',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'shrinkWrap',
          value: shrinkWrap,
          ifTrue: 'shrinkWrap',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('selected', selected, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

/// How a tier stands on a phone. `pairs`: two across, a lone last taking the row. `strip`: two, one, two, one, as a comic page
/// breaks up a grid. `stack`: one under another, for panels of words.
enum ComicTierLayout {
  /// Pairs panels on a compact screen.
  pairs,

  /// Scrolls the panels in a horizontal strip.
  strip,

  /// Stacks panels vertically.
  stack,
}

/// A tier of a comic page: panels side by side from 600 up (a tablet, a desk), sharing a height and a 16 gutter, reflowed
/// on a phone (under 600) with a 10 gutter. Give it plain children, usually `ComicPanel`s. It picks their shares by how
/// many there are: one takes the row, two halves, three thirds, four quarters, five with the last one wider. [spans] sets
/// them yourself, in parts of their sum, from 600 up only: on a phone the tier reflows by [phone] and the spans don't
/// hold. Where a column would be under 130 (grown with the text size) it reflows as on a phone, however wide the
/// window. Keep it to two or three tiers before a splash breaks
/// them up. [slanted] cuts the gutter between two panels on a lean, once a page.
///
/// ```dart
/// ComicTier(spans: const [5, 3], phone: ComicTierLayout.pairs, children: [ComicPanel(child: a), ComicPanel(child: b)])
/// ```
class ComicTier extends StatelessWidget {
  /// Creates a [ComicTier].
  const ComicTier({
    super.key,
    required this.children,
    this.spans,
    this.phone = ComicTierLayout.pairs,
    this.slanted = false,
  });

  /// Child widgets in their display order.
  final List<Widget> children;

  /// The panels' shares from 600 up, in parts of their sum. A phone reflows by [phone] instead.
  final List<int>? spans;

  /// How a tier reflows on a compact screen.
  final ComicTierLayout phone;

  /// Leans adjacent panels along a shared gutter.
  final bool slanted;

  static const double _least = 130;

  static List<int> _shares(int n) => switch (n) {
    1 => const [1],
    2 => const [1, 1],
    3 => const [1, 1, 1],
    4 => const [1, 1, 1, 1],
    5 => const [1, 1, 1, 1, 2],
    _ => List.filled(n, 1),
  };

  Widget _row(List<Widget> cells, List<int> flex, double gap, double slant) {
    final sum = flex.fold<int>(0, (a, b) => a + b);
    return ComicEqualRow(
      flex: flex,
      gap: gap,
      columns: sum,
      pull: slant,
      children: slant > 0 && cells.length == 2
          ? [
              _SlantScope(slant: slant, lastPanel: false, child: cells[0]),
              _SlantScope(slant: slant, lastPanel: true, child: cells[1]),
            ]
          : cells,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final t = ComicTheme.of(context);
    final flex = spans ?? _shares(children.length);
    // A tablet lays a tier across as a desk does (a stretched phone column wastes its width), in the same gutter.
    final across = t.window != RawWindowSizeClass.compact;
    final gap = across ? 16.0 : 10.0;
    final slant = slanted && children.length == 2
        ? (t.desk ? 44.0 : 18.0)
        : 0.0;
    // Large text needs wider columns before its words break mid-word.
    final least = MediaQuery.textScalerOf(context).scale(_least);
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.hasBoundedWidth
            ? box.maxWidth
            : MediaQuery.widthOf(context);
        final sum = flex.fold<int>(0, (a, b) => a + b);
        final smallest = flex.reduce(math.min);
        final fits = (w + gap) * smallest / sum - gap >= least;
        if (across && fits) {
          if (children.length <= 5 || spans != null) {
            return _row(children, flex, gap, slant);
          }
          // More than five stay a page of tiers of three.
          return ComicColumn(
            gap: gap,
            children: [
              for (var i = 0; i < children.length; i += 3)
                _row(
                  children.sublist(i, math.min(i + 3, children.length)),
                  List.filled(math.min(3, children.length - i), 1),
                  gap,
                  0,
                ),
            ],
          );
        }
        final halves = (w - gap) / 2 >= least;
        if (phone == ComicTierLayout.stack || !halves || children.length == 1) {
          return ComicColumn(gap: gap, children: children);
        }
        final rows = <Widget>[];
        var i = 0, turn = 0;
        while (i < children.length) {
          final single =
              i == children.length - 1 ||
              (phone == ComicTierLayout.strip && turn % 2 == 1);
          if (single) {
            rows.add(children[i]);
            i += 1;
          } else {
            rows.add(
              _row([children[i], children[i + 1]], const [1, 1], gap, slant),
            );
            i += 2;
          }
          turn += 1;
        }
        return ComicColumn(gap: gap, children: rows);
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<int>('spans', spans, defaultValue: null))
      ..add(
        EnumProperty<ComicTierLayout>(
          'phone',
          phone,
          defaultValue: ComicTierLayout.pairs,
        ),
      )
      ..add(
        FlagProperty(
          'slanted',
          value: slanted,
          ifTrue: 'slanted',
          defaultValue: false,
        ),
      );
  }
}

/// A column of panels inside a tier, with the page's gutter. [grow] lets its last panel take the height the tier has left, so
/// the column ends level with its neighbour rather than on a blank third.
///
/// ```dart
/// ComicPanelStack(children: [ComicPanel(child: a), ComicPanel(child: b)])
/// ```
class ComicPanelStack extends StatelessWidget {
  /// Creates a [ComicPanelStack].
  const ComicPanelStack({super.key, required this.children, this.grow = true});

  /// Child widgets in their display order.
  final List<Widget> children;

  /// Whether the layout uses available space for this child.
  final bool grow;
  @override
  Widget build(BuildContext context) => ComicColumn(
    gap: ComicTheme.of(context).desk ? 16 : 10,
    children: [
      for (var i = 0; i < children.length; i++)
        grow && i == children.length - 1
            ? ComicGrow(child: children[i])
            : children[i],
    ],
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty(
        'grow',
        value: grow,
        ifFalse: 'grow: false',
        defaultValue: true,
      ),
    );
  }
}

/// A box inside a panel, a step off its fill: one space of three, one figure of three.
///
/// ```dart
/// ComicWell(child: Text('30 min'))
/// ```
class ComicWell extends StatelessWidget {
  /// Creates a [ComicWell].
  const ComicWell({
    super.key,
    this.style,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(
      ComicSpace.close,
      ComicSpace.close,
      ComicSpace.close,
      ComicSpace.close,
    ),
    this.lamp = false,
  });

  /// Per-state surface appearance above the card theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding` and `textStyle`.
  final ComicStyle? style;

  /// Content placed inside this widget.
  final Widget child;

  /// Space between the content and its boundary.
  final EdgeInsetsGeometry padding;

  /// The one that matters: the narrator's fill and its letters.
  final bool lamp;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf([style, t.components.cardStyle], const {});
    final rim = comicBorderSide(t, look, c.nightLine);
    Widget inside = lamp
        ? ComicLetteringScope(c.onCaption, child: child)
        : child;
    if (look.foregroundColor != null) {
      inside = ComicLetteringScope(look.foregroundColor!, child: inside);
    }
    if (look.textStyle != null) {
      inside = DefaultTextStyle.merge(style: look.textStyle, child: inside);
    }
    return AnimatedComicShape(
      shape: comicPartShape(t, look, RawCorner.medium),
      builder: (context, shape) => DecoratedBox(
        decoration: ShapeDecoration(
          color: look.backgroundColor ?? (lamp ? c.caption : c.inset),
          shape: (shape ?? const RoundedRectangleBorder()).copyWith(side: rim),
        ),
        child: Padding(
          padding:
              (look.padding(Directionality.of(context)) ??
                  t.density.padding(
                    padding.resolve(Directionality.of(context)),
                  )) +
              EdgeInsets.all(
                rim.width + comicCornerInset(shape, Directionality.of(context)),
              ) +
              (shape?.dimensions.resolve(Directionality.of(context)) ??
                  EdgeInsets.zero),
          child: inside,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: const EdgeInsets.fromLTRB(
            ComicSpace.close,
            ComicSpace.close,
            ComicSpace.close,
            ComicSpace.close,
          ),
        ),
      )
      ..add(
        FlagProperty('lamp', value: lamp, ifTrue: 'lamp', defaultValue: false),
      );
  }
}

/// What a `ComicPanel(compact: true)` tells the star inside it; a star asks with [comicCompactHere].
///
/// ```dart
/// ComicCompactScope(on: true, child: ComicBurst(number: '12'))
/// ```
class ComicCompactScope extends InheritedWidget {
  /// Creates a [ComicCompactScope].
  const ComicCompactScope({super.key, required this.on, required super.child});

  /// Whether the mark is active.
  final bool on;
  @override
  bool updateShouldNotify(ComicCompactScope old) => old.on != on;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('on', value: on, ifTrue: 'on', ifFalse: 'on: false'),
    );
  }
}

/// Whether a star should draw its compact form: inside a compact frame, on a phone.
bool comicCompactHere(BuildContext context) =>
    !ComicTheme.of(context).desk &&
    (context.dependOnInheritedWidgetOfExactType<ComicCompactScope>()?.on ??
        false);

String _upper(String words) => words.toUpperCase();
