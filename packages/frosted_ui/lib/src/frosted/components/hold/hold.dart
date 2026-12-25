import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart'
    show
        BoxHitTestResult,
        ContainerBoxParentData,
        ContainerRenderObjectMixin,
        RenderBoxContainerDefaultsMixin;

import 'dart:math' as math;

import 'package:ui_core/ui_core.dart';
import 'package:flutter/widgets.dart';

import '../../chrome_metrics.dart';
import '../../glyphs.dart';
import '../../parts/cap.dart';
import '../../parts/corner.dart';
import '../../parts/cut.dart';
import '../../parts/face.dart';
import '../../parts/ink_on.dart';
import '../../parts/solid.dart';
import '../../parts/styled.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../../parts/words.dart';

/// A hairline across the width (or, [FrostedDivider.vertical], down the
/// height) in the theme's hairline text colour, standing in [height] of space with
/// [indent] off its start and [endIndent] off its end. Decoration: it says
/// nothing.
///
/// ```dart
/// FrostedDivider()
/// ```
///
/// ```dart
/// FrostedDivider(height: 24, indent: 16)
/// ```
///
/// ```dart
/// FrostedDivider.vertical(width: 16)
/// ```
class FrostedDivider extends StatelessWidget {
  /// A rule across.
  const FrostedDivider({
    this.height = 1,
    this.thickness,
    this.indent = 0,
    this.endIndent = 0,
    this.color,
    this.style,
    super.key,
  }) : axis = Axis.horizontal;

  /// A rule down, standing in [width] of space.
  const FrostedDivider.vertical({
    double width = 1,
    this.thickness,
    this.indent = 0,
    this.endIndent = 0,
    this.color,
    this.style,
    super.key,
  }) : axis = Axis.vertical,
       height = width;

  /// Which way it runs.
  final Axis axis;

  /// The space it stands in, across its run; the line sits in its middle.
  final double height;

  /// The line's width; null is the theme's hairline stroke.
  final double? thickness;

  /// The gap before the line starts and after it ends.
  final double indent;

  /// The space left at the line's end.
  final double endIndent;

  /// The line's colour; null is the theme's hairline text colour.
  final Color? color;

  /// This part's style, over the theme's `components.divider`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.divider],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final line = thickness ?? FrostedStrokes.hairline;
    final rule = ColoredBox(color: color ?? t.colorScheme.border);
    return ExcludeSemantics(
      child: axis == Axis.horizontal
          ? SizedBox(
              height: height,
              child: Center(
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: indent,
                    end: endIndent,
                  ),
                  child: SizedBox(
                    height: line,
                    width: double.infinity,
                    child: rule,
                  ),
                ),
              ),
            )
          : SizedBox(
              width: height,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.only(top: indent, bottom: endIndent),
                  child: SizedBox(
                    width: line,
                    height: double.infinity,
                    child: rule,
                  ),
                ),
              ),
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(EnumProperty<Axis>('axis', axis))
      ..add(DoubleProperty('height', height))
      ..add(DoubleProperty('thickness', thickness, defaultValue: null))
      ..add(DoubleProperty('indent', indent, defaultValue: 0))
      ..add(DoubleProperty('endIndent', endIndent, defaultValue: 0))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

/// [outline] with a style's [side] on its edge; [outline] as it is without.
ShapeBorder _withSide(OutlinedBorder outline, BorderSide? side) =>
    side == null ? outline : outline.copyWith(side: side);

/// A count, or a dot, on the top end corner of [child] (a glyph, an
/// avatar, a tab): a capsule of the unread coral, the [count] in white (past
/// [max], `99+`), the child cut clear of it by a 2 px gap so what the child
/// stands on shows between them (a gap is cut, never painted);
/// [FrostedBadge.dot] the dot alone. Without a child it stands on its own
/// in a line. A count of 0 hides it. Read aloud with the child as [label]
/// (the count by default).
///
/// ```dart
/// FrostedBadge(3, child: Icon(FrostedGlyphs.notifications))
/// ```
///
/// ```dart
/// FrostedBadge.dot(label: 'New', child: FrostedAvatar('IP', name: 'Ines Park'))
/// ```
///
/// ```dart
/// FrostedBadge(12)
/// ```
class FrostedBadge extends StatelessWidget {
  /// [count] on [child].
  const FrostedBadge(
    int this.count, {
    this.child,
    this.label,
    this.max = 99,
    this.isLabelVisible = true,
    this.style,
    super.key,
  }) : assert(count >= 0, 'A badge counts from zero.'),
       assert(max > 0, 'A badge shows counts up to a positive max.');

  /// The dot alone on [child]: something new, uncounted.
  const FrostedBadge.dot({
    this.child,
    this.label,
    this.isLabelVisible = true,
    this.style,
    super.key,
  }) : count = null,
       max = 99;

  /// How many; null for the dot.
  final int? count;

  /// What it stands on; null stands it alone.
  final Widget? child;

  /// The largest count it prints; past it, `max+`.
  final int max;

  /// Whether it shows at all.
  final bool isLabelVisible;

  /// What a screen reader adds to the child; null says the count.
  final String? label;

  /// This badge's own style, over `FrostedThemeData.components.badge`: its
  /// fill, the count's colour and style, its shape (a count's capsule; the
  /// dot stays round) and padding.
  ///
  /// ```dart
  /// FrostedBadge(
  ///   3,
  ///   style: const FrostedStyle(
  ///     fill: WidgetStatePropertyAll(Color(0xFF5B5BD6)),
  ///   ),
  ///   child: inboxIcon,
  /// )
  /// ```
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final count = this.count;
    final shown = isLabelVisible && (count == null || count > 0);
    const gap = FrostedChromeMetrics.unreadDotRing;
    final digits = RawWidgetsLocalizations.of(context);
    final s = FrostedStyleLayers(
      style,
      t.components.badge,
      const <WidgetState>{},
      t,
    );
    final fill = s.fill ?? t.colorScheme.unreadDot;
    final direction = Directionality.of(context);
    final Widget mark;
    // The mark's own size and outline, for the gap cut round it.
    final Size size;
    final ShapeBorder outline;
    final room = s.sizeConstraints;
    if (count == null) {
      const d = FrostedChromeMetrics.unreadDot + gap * 2;
      size = room?.constrain(const Size.square(d)) ?? const Size.square(d);
      outline = _withSide(
        s.given(FrostedCorners.full) ?? const CircleBorder(),
        s.side,
      );
      mark = SizedBox.fromSize(
        size: size,
        child: DecoratedBox(
          decoration: ShapeDecoration(shape: outline, color: fill),
        ),
      );
    } else {
      final words = count > max
          ? '${digits.formatDecimal(max)}+'
          : digits.formatDecimal(count);
      final padding =
          (s.padding ??
                  const EdgeInsets.symmetric(
                    horizontal: FrostedChromeMetrics.badgeInset,
                  ))
              .resolve(direction);
      // Words that read best on the fill the badge wears: the danger's own
      // words, white or the day's ink (the danger's words were chosen for
      // the danger fill; white on the unread dot's salmon read faintly).
      final wordsStyle = s.resolveTextStyle(
        t.textTheme.labelSmall.tabular.c(
          s.fill == null
              ? t.onUnreadDot
              : frostedForegroundOn(t, fill, preferred: t.colorScheme.onDanger),
        ),
      );
      final painter = TextPainter(
        text: TextSpan(text: words, style: wordsStyle),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      final own = Size(
        (painter.width + padding.horizontal).clamp(18, double.infinity),
        (painter.height + padding.vertical).clamp(18, double.infinity),
      );
      size = room?.constrain(own) ?? own;
      painter.dispose();
      outline = _withSide(
        s.given(FrostedCorners.full) ?? FrostedCorners.full,
        s.side,
      );
      mark = Container(
        width: size.width,
        height: size.height,
        padding: padding,
        decoration: ShapeDecoration(shape: outline, color: fill),
        // As wide as its words: a lone badge in a wrap or a column is
        // offered the whole width, and an aligned box would take it.
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: frostedCapCentred(
            Text(
              words,
              maxLines: 1,
              // "99+" in any language, never "+99".
              textDirection: TextDirection.ltr,
              textScaler: TextScaler.noScaling,
              style: wordsStyle,
            ),
          ),
        ),
      );
    }
    final spoken =
        label ?? (count == null ? null : digits.formatDecimal(count));
    final child = this.child;
    if (child == null) {
      return shown
          ? Semantics(
              label: spoken,
              child: ExcludeSemantics(child: mark),
            )
          : const SizedBox.shrink();
    }
    return Semantics(
      label: shown ? spoken : null,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (shown)
            ClipPath(
              clipper: FrostedCutClipper((box) {
                final at = Offset(
                  direction == TextDirection.rtl
                      ? -6
                      : box.width + 6 - size.width,
                  -6,
                );
                return outline.getOuterPath(
                  (at & size).inflate(gap),
                  textDirection: direction,
                );
              }, (size, outline, direction)),
              child: child,
            )
          else
            child,
          if (shown)
            PositionedDirectional(
              top: -6,
              end: -6,
              child: ExcludeSemantics(child: mark),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('count', count))
      ..add(IntProperty('max', max))
      ..add(
        FlagProperty(
          'isLabelVisible',
          value: isLabelVisible,
          ifFalse: 'isLabelVisible: false',
        ),
      )
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

/// A heading that opens to show what it holds: the [title] (and a quiet
/// [meta] under it) beside a chevron that turns as it opens, over [child]
/// once open, its height easing open and shut (a cut under Reduce Motion).
/// One target: a press, Enter or Space opens and shuts it; a screen reader
/// hears a button that is expanded or collapsed, a heading too in a
/// [FrostedAccordion] or at a [headingLevel], and what it holds, open, as a
/// region named by its title. Open by itself from [initiallyExpanded]; with
/// [expanded] the page holds it, told by [onExpansionChanged]; in a
/// [FrostedAccordion] its [value] names it in the accordion's open set, and
/// the arrows move between the headings.
///
/// ```dart
/// FrostedDisclosure(title: Text('What does the plan include?'), child: Text(answer))
/// ```
///
/// ```dart
/// FrostedDisclosure(title: Text('Advanced'), meta: Text('3 settings'), expanded: open, onExpansionChanged: (v) => setState(() => open = v), child: settings)
/// ```
class FrostedDisclosure extends StatefulWidget {
  /// A heading over [child], shut until opened.
  const FrostedDisclosure({
    required this.title,
    required this.child,
    this.meta,
    this.leading,
    this.initiallyExpanded = false,
    this.expanded,
    this.onExpansionChanged,
    this.focusNode,
    this.autofocus = false,
    this.value,
    this.headingLevel,
    this.style,
    super.key,
  }) : assert(
         headingLevel == null || (headingLevel >= 1 && headingLevel <= 6),
         'a heading level is 1 to 6',
       );

  /// The heading's words.
  final Widget title;

  /// A quiet line under the title.
  final Widget? meta;

  /// What stands before the title (a glyph).
  final Widget? leading;

  /// What it holds.
  final Widget child;

  /// Whether it starts open, when the page does not hold it.
  final bool initiallyExpanded;

  /// Whether it is open, when the page holds it.
  final bool? expanded;

  /// Told the new state on each press.
  final ValueChanged<bool>? onExpansionChanged;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Its name in a [FrostedAccordion]'s open set; null keeps its own state.
  final Object? value;

  /// The heading's level to a screen reader, 1 to 6, where the page's
  /// outline places it. Null: a heading with no level in an accordion, none
  /// alone.
  final int? headingLevel;

  /// This part's style, over the theme's `components.disclosure`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  State<FrostedDisclosure> createState() => _FrostedDisclosureState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('meta', meta, defaultValue: null))
      ..add(
        FlagProperty(
          'initiallyExpanded',
          value: initiallyExpanded,
          ifTrue: 'initiallyExpanded',
        ),
      )
      ..add(DiagnosticsProperty<bool>('expanded', expanded, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DiagnosticsProperty<Object>('value', value, defaultValue: null))
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }
}

class _FrostedDisclosureState extends State<FrostedDisclosure> {
  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [widget.style, FrostedTheme.of(context).components.disclosure],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final motion = FrostedMotion.of(context);
    Widget head(bool open) => ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: FrostedBreakpoints.hitTargetOf(context),
      ),
      child: Row(
        spacing: FrostedSpacing.s12,
        children: [
          ?widget.leading,
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: FrostedSpacing.s10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  frostedText(
                    context,
                    widget.title,
                    t.textTheme.titleMedium.semibold,
                  ),
                  if (widget.meta case final meta?)
                    frostedText(context, meta, t.textTheme.bodySmall),
                ],
              ),
            ),
          ),
          AnimatedRotation(
            turns: open ? .5 : 0,
            duration: motion.base,
            curve: motion.curve,
            child: FrostedGlyph(
              RawGlyph.expand,
              size: 18,
              color: t.colorScheme.textTertiary,
            ),
          ),
        ],
      ),
    );
    return RawDisclosure(
      value: widget.value,
      expanded: widget.expanded,
      initiallyExpanded: widget.initiallyExpanded,
      onExpansionChanged: widget.onExpansionChanged,
      heading: _InAccordion.of(context) || widget.headingLevel != null,
      headingLevel: widget.headingLevel,
      regionLabel: frostedPlainText(widget.title),
      // Its height eases open and shut; a cut under Reduce Motion.
      motion: motion.base == Duration.zero
          ? RawMotion.none
          : RawMotion.timed(duration: motion.base, curve: motion.curve),
      layoutBuilder: (context, header, body) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [header, ?body],
      ),
      headerBuilder: (context, details) => FrostedPressable(
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        onPressed: details.toggle,
        semanticLabel: frostedPlainText(widget.title),
        value: frostedPlainText(widget.meta),
        radius: t.corner(RawCorner.medium, FrostedChromeMetrics.rowMarkRadius),
        // The heading lights as a list row does: its plate bleeds past the
        // words on both sides, so they keep the card's keyline and stand
        // clear of the plate's edges.
        ringInsets: const EdgeInsets.symmetric(
          horizontal: -FrostedChromeMetrics.rowMarkBleed,
        ),
        ringInside: true,
        child: head(details.isExpanded),
      ),
      bodyBuilder: (context, details) => AnimatedBuilder(
        animation: details.animation,
        builder: (context, held) => ClipRect(
          child: Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: details.animation.value.clamp(0.0, 1.0),
            child: held,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(
            top: FrostedSpacing.s4,
            bottom: FrostedSpacing.s12,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

// Marks the disclosures of a FrostedAccordion: their titles are headings.
class _InAccordion extends InheritedWidget {
  const _InAccordion({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InAccordion>() != null;

  @override
  bool updateShouldNotify(_InAccordion old) => false;
}

/// An accordion: [children] ([FrostedDisclosure]s, each with its own
/// [FrostedDisclosure.value]) one under another, a hairline between each.
/// One or several open at once ([multiple]); the open one shuts again when
/// [collapsible]. Which are open is the caller's ([expanded], told through
/// [onExpansionChanged]) or the accordion's own from [initiallyExpanded].
/// It stands on the glass it is set on (a card's, a sheet's).
///
/// Each heading is a Tab stop; while one has the focus, Down and Up move to
/// the next and the previous heading, round the ends, and Home and End to
/// the first and the last. Each is a heading to a screen reader.
///
/// ```dart
/// FrostedAccordion<String>(multiple: false, initiallyExpanded: const {'plan'}, children: const [FrostedDisclosure(value: 'plan', title: Text('What does the plan include?'), child: Text('Every account, synced daily.')), FrostedDisclosure(value: 'cancel', title: Text('Can I cancel?'), child: Text('Any time, from Settings.'))])
/// ```
class FrostedAccordion<T> extends StatelessWidget {
  /// An accordion of [children].
  const FrostedAccordion({
    required this.children,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.multiple = true,
    this.collapsible = true,
    super.key,
  }) : assert(
         collapsible || !multiple,
         'every section of a multiple accordion can shut',
       );

  /// The disclosures, each with a value.
  final List<Widget> children;

  /// The open disclosures' values, the caller's; null: its own, from
  /// [initiallyExpanded].
  final Set<T>? expanded;

  /// The disclosures open at first, by value.
  final Set<T> initiallyExpanded;

  /// Called with the open disclosures' values after a press.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether more than one may stand open.
  final bool multiple;

  /// Whether the open one may be shut again (with none open after).
  final bool collapsible;

  @override
  Widget build(BuildContext context) => RawAccordion<T>(
    expanded: expanded,
    initiallyExpanded: initiallyExpanded,
    onExpansionChanged: onExpansionChanged,
    multiple: multiple,
    collapsible: collapsible,
    child: _InAccordion(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0) const FrostedDivider(),
            child,
          ],
        ],
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(IterableProperty<T>('expanded', expanded, defaultValue: null))
      ..add(
        IterableProperty<T>(
          'initiallyExpanded',
          initiallyExpanded,
          defaultValue: const {},
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>?>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(FlagProperty('multiple', value: multiple, ifFalse: 'one open'))
      ..add(
        FlagProperty(
          'collapsible',
          value: collapsible,
          ifFalse: 'collapsible: false',
        ),
      );
  }
}

/// One moment of a [FrostedTimeline]: its [title], a quiet [meta] under it,
/// the [time] at its end, and the dot it stands on, in [hue] (the accent
/// by default); [current] rings the dot, the moment the record stands at.
class FrostedTimelineEntry {
  /// A moment.
  const FrostedTimelineEntry({
    required this.title,
    this.meta,
    this.time,
    this.hue,
    this.current = false,
  });

  /// What happened.
  final Widget title;

  /// A line under it.
  final Widget? meta;

  /// When, at the row's end.
  final Widget? time;

  /// The dot's hue.
  final FrostedHue? hue;

  /// Whether the record stands here now.
  final bool current;
}

/// Moments in order down a rail: a hairline joining a dot for each, the
/// entry's words beside it and its time at the row's end. Read aloud entry
/// by entry, the current one said to be current.
///
/// ```dart
/// FrostedTimeline(entries: const [FrostedTimelineEntry(title: Text('Order placed'), time: Text('9:02')), FrostedTimelineEntry(title: Text('Packed'), time: Text('11:40'), current: true), FrostedTimelineEntry(title: Text('Out for delivery'))])
/// ```
class FrostedTimeline extends StatelessWidget {
  /// The [entries], first at the top.
  const FrostedTimeline({required this.entries, this.style, super.key});

  /// The moments, in order.
  final List<FrostedTimelineEntry> entries;

  /// This part's style, over the theme's `components.timeline`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.timeline],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    const dot = 10.0;
    const rail = 24.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, e) in entries.indexed)
          Semantics(
            container: true,
            label: [
              ?frostedPlainText(e.title),
              ?frostedPlainText(e.meta),
              ?frostedPlainText(e.time),
            ].join(', '),
            selected: e.current,
            excludeSemantics: true,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: rail,
                    child: CustomPaint(
                      painter: _RailPainter(
                        line: t.colorScheme.border,
                        width: FrostedStrokes.hairline,
                        above: i > 0,
                        below: i < entries.length - 1,
                        dotTop: FrostedChromeMetrics.timelineDotTop + dot / 2,
                        // The rail stops 2 short of the dot (and of the
                        // current one's ring): a gap, not a painted ring.
                        clear: dot / 2 + (e.current ? 3 : 0) + 2,
                      ),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(
                            top: FrostedChromeMetrics.timelineDotTop,
                          ),
                          child: SizedBox.square(
                            dimension: dot,
                            child: DecoratedBox(
                              decoration: ShapeDecoration(
                                shape: const CircleBorder(),
                                gradient: (e.hue ?? t.hues.iris).band,
                                shadows: [
                                  if (e.current)
                                    BoxShadow(
                                      color: t.colorScheme.accent,
                                      spreadRadius: 3,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: FrostedSpacing.s8),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        bottom: i < entries.length - 1 ? FrostedSpacing.s16 : 0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _titleWithTime(
                            frostedText(
                              context,
                              e.title,
                              e.current
                                  ? t.textTheme.titleMedium.semibold
                                  : t.textTheme.titleMedium,
                            ),
                            e.time == null
                                ? null
                                : frostedText(
                                    context,
                                    e.time!,
                                    t.textTheme.bodySmall.tabular,
                                  ),
                          ),
                          if (e.meta case final meta?)
                            frostedText(context, meta, t.textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties.add(IterableProperty<FrostedTimelineEntry>('entries', entries));
  }
}

// [title], and [time] at the end of its line, or under it where it doesn't fit.
Widget _titleWithTime(Widget title, Widget? time) => time == null
    ? title
    : _TitleTime(title: title, time: time, gap: FrostedSpacing.s12, drop: 0);

/// A timeline moment's [title] with its [time] at the end of its line, their
/// tops level, while the title keeps room there for its longest word; when it
/// doesn't, the time on a line of its own under the title, at its start, so a
/// long time (a date in words, at twice the text) never runs past the row.
class _TitleTime extends MultiChildRenderObjectWidget {
  _TitleTime({
    required Widget title,
    required Widget time,
    required this.gap,
    required this.drop,
  }) : super(children: [title, time]);

  /// The room between the two beside each other.
  final double gap;

  /// The room between the two, one under the other.
  final double drop;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTitleTime(gap, drop, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderTitleTime renderObject) {
    renderObject
      ..gap = gap
      ..drop = drop
      ..direction = Directionality.of(context);
  }
}

class _TitleTimeSlot extends ContainerBoxParentData<RenderBox> {}

class _RenderTitleTime extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TitleTimeSlot>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TitleTimeSlot> {
  _RenderTitleTime(this._gap, this._drop, this._direction);

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  double _drop;
  set drop(double value) {
    if (value == _drop) return;
    _drop = value;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TitleTimeSlot) {
      child.parentData = _TitleTimeSlot();
    }
  }

  RenderBox get _first => firstChild!;
  RenderBox get _second => lastChild!;

  // Whether the second stands beside the first at [width]: while the first
  // keeps room there for its longest word.
  bool _beside(double width) =>
      _first.getMinIntrinsicWidth(double.infinity) +
          _gap +
          _second.getMaxIntrinsicWidth(double.infinity) <=
      width;

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _first.getMinIntrinsicWidth(double.infinity),
    _second.getMinIntrinsicWidth(double.infinity),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _first.getMaxIntrinsicWidth(double.infinity) +
      _gap +
      _second.getMaxIntrinsicWidth(double.infinity);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _arrange(BoxConstraints(maxWidth: width), dry: true).size.height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _arrange(constraints, dry: true).size;

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => _arrange(constraints, dry: true, baselineOf: baseline).baseline;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  void performLayout() {
    size = _arrange(constraints, dry: false).size;
  }

  // The two at [constraints], laid out and placed, or, [dry], measured: beside,
  // the second at its own width and the first in the rest; else a line each,
  // at the start; with [baselineOf], the first's baseline from the top, dry.
  ({Size size, double? baseline}) _arrange(
    BoxConstraints constraints, {
    required bool dry,
    TextBaseline? baselineOf,
  }) {
    final baseline = baselineOf ?? TextBaseline.alphabetic;
    Size lay(RenderBox child, BoxConstraints at) => dry
        ? child.getDryLayout(at)
        : (child..layout(at, parentUsesSize: true)).size;
    double? line(RenderBox child, BoxConstraints at) => dry
        ? child.getDryBaseline(at, baseline)
        : child.getDistanceToBaseline(baseline, onlyReal: true);
    final width = constraints.maxWidth;
    final bounded = width.isFinite;
    final ltr = _direction == TextDirection.ltr;
    final BoxConstraints firstAt;
    final Offset firstTo, secondTo;
    final Size box;
    if (!bounded || _beside(width)) {
      final secondAt = BoxConstraints(maxWidth: width);
      final second = lay(_second, secondAt);
      firstAt = bounded
          ? BoxConstraints.tightFor(
              width: math.max(0, width - _gap - second.width),
            )
          : const BoxConstraints();
      final first = lay(_first, firstAt);
      final double firstY, secondY;
      firstY = 0;
      secondY = 0;
      box = Size(
        bounded ? width : first.width + _gap + second.width,
        math.max(firstY + first.height, secondY + second.height),
      );
      firstTo = Offset(ltr ? 0 : box.width - first.width, firstY);
      secondTo = Offset(ltr ? box.width - second.width : 0, secondY);
    } else {
      firstAt = BoxConstraints(maxWidth: width);
      final first = lay(_first, firstAt);
      final second = lay(_second, BoxConstraints(maxWidth: width));
      box = Size(width, first.height + _drop + second.height);
      firstTo = Offset(ltr ? 0 : width - first.width, 0);
      secondTo = Offset(ltr ? 0 : width - second.width, first.height + _drop);
    }
    if (!dry) {
      (_first.parentData! as _TitleTimeSlot).offset = firstTo;
      (_second.parentData! as _TitleTimeSlot).offset = secondTo;
    }
    final firstLine = dry && baselineOf != null ? line(_first, firstAt) : null;
    return (
      size: constraints.constrain(box),
      baseline: firstLine == null ? null : firstLine + firstTo.dy,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

class _RailPainter extends CustomPainter {
  const _RailPainter({
    required this.line,
    required this.width,
    required this.above,
    required this.below,
    required this.dotTop,
    required this.clear,
  });

  final Color line;
  final double width;
  final bool above;
  final bool below;
  final double dotTop;
  final double clear;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    final paint = Paint()
      ..color = line
      ..strokeWidth = width;
    if (above) {
      canvas.drawLine(Offset(x, 0), Offset(x, dotTop - clear), paint);
    }
    if (below) {
      canvas.drawLine(Offset(x, dotTop + clear), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_RailPainter old) =>
      old.line != line ||
      old.width != width ||
      old.above != above ||
      old.below != below ||
      old.dotTop != dotTop ||
      old.clear != clear;
}

/// A column of a [FrostedTable]: its [label], whether its cells are
/// [numeric] (set to the end in figures of one width), and its share of the
/// width ([flex]).
class FrostedTableColumn {
  /// A column headed [label].
  const FrostedTableColumn(this.label, {this.numeric = false, this.flex = 1});

  /// The column's head.
  final Widget label;

  /// Whether its cells are figures, set to the end.
  final bool numeric;

  /// Its share of the width.
  final double flex;
}

/// Rows of cells under column heads, on a glass tile: the heads in the
/// quiet caption, each row ruled from the next by a hairline, numeric
/// columns set to the end in figures of one width. Where the columns do not
/// fit their [minColumnWidth] (a phone), each row stands as its own block
/// of label and value lines, so nothing is cut or scrolled sideways. A cell
/// is any widget; a [String] cell is set in the body type.
///
/// ```dart
/// FrostedTable(columns: const [FrostedTableColumn(Text('Item')), FrostedTableColumn(Text('Qty'), numeric: true), FrostedTableColumn(Text('Price'), numeric: true)], rows: const [['Notebook', '2', '\$12.00'], ['Pens', '10', '\$8.50']])
/// ```
class FrostedTable extends StatelessWidget {
  /// A table of [rows] under [columns].
  const FrostedTable({
    required this.columns,
    required this.rows,
    this.minColumnWidth = 96,
    this.semanticsLabel,
    this.style,
    super.key,
  });

  /// The columns, start to end.
  final List<FrostedTableColumn> columns;

  /// The rows, each a cell per column: a [String] or a [Widget].
  final List<List<Object>> rows;

  /// The narrowest a column may be before the rows stand as blocks.
  final double minColumnWidth;

  /// What a screen reader calls the table.
  final String? semanticsLabel;

  /// This part's style, over the theme's `components.table`: its own surface's
  /// fill, edge or side, outline, shadows, depth and space
  /// ([FrostedStyled.isSurface]), its size, and its text and glyphs.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `depth` and
  /// `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.table],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final radius = frostedRadiusOf(
      FrostedStyleLayers.moved(t, FrostedCorners.medium),
    );
    Widget cell(Object value, FrostedTableColumn column, {bool head = false}) {
      final style = head
          ? t.textTheme.labelMedium.c(t.colorScheme.textSecondary)
          : column.numeric
          ? t.textTheme.titleMedium.tabular
          : t.textTheme.titleMedium;
      final align = column.numeric ? TextAlign.end : TextAlign.start;
      return switch (value) {
        final String s => Text(s, style: style, textAlign: align),
        final Widget w => DefaultTextStyle.merge(
          style: style,
          textAlign: align,
          child: Align(
            alignment: column.numeric
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: w,
          ),
        ),
        _ => Text('$value', style: style, textAlign: align),
      };
    }

    const pad = EdgeInsets.symmetric(
      horizontal: FrostedSpacing.s16,
      vertical: FrostedSpacing.s12,
    );
    final rule = BorderSide(
      color: t.colorScheme.border,
      width: FrostedStrokes.hairline,
    );
    return Semantics(
      label: semanticsLabel,
      container: true,
      child: FrostedGlass(
        material: FrostedMaterial.paint,
        radius: radius,
        color: frostedWash(context, t.glass.fill),
        edge: t.glass.edge,
        sheen: t.glass.rim,
        clipChild: true,
        child: LayoutBuilder(
          builder: (context, box) {
            final fits = box.maxWidth >= columns.length * minColumnWidth;
            if (fits) {
              return Table(
                columnWidths: {
                  for (final (i, c) in columns.indexed)
                    i: FlexColumnWidth(c.flex),
                },
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                border: TableBorder(horizontalInside: rule),
                children: [
                  TableRow(
                    decoration: BoxDecoration(border: Border(bottom: rule)),
                    children: [
                      for (final c in columns)
                        Padding(
                          padding: pad,
                          child: Semantics(
                            header: true,
                            child: cell(c.label, c, head: true),
                          ),
                        ),
                    ],
                  ),
                  for (final row in rows)
                    TableRow(
                      children: [
                        for (final (i, c) in columns.indexed)
                          Padding(
                            padding: pad,
                            child: cell(i < row.length ? row[i] : '', c),
                          ),
                      ],
                    ),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (r, row) in rows.indexed)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: r == 0 ? null : Border(top: rule),
                    ),
                    child: Padding(
                      padding: pad,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: FrostedSpacing.s4,
                        children: [
                          for (final (i, c) in columns.indexed)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: FrostedSpacing.s12,
                              children: [
                                Expanded(
                                  child: frostedText(
                                    context,
                                    c.label,
                                    t.textTheme.labelMedium.c(
                                      t.colorScheme.textSecondary,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: cell(
                                    i < row.length ? row[i] : '',
                                    FrostedTableColumn(c.label, numeric: true),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<FrostedTableColumn>('columns', columns))
      ..add(IterableProperty<List<Object>>('rows', rows))
      ..add(DoubleProperty('minColumnWidth', minColumnWidth, defaultValue: 96))
      ..add(
        StringProperty('semanticsLabel', semanticsLabel, defaultValue: null),
      );
  }
}
