/// A titled row that opens to show more: a disclosure, an accordion's item.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../helpers/styled.dart';
import '../glyphs.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'pressable.dart';
import 'state_bleed.dart';

/// A row that opens to show what is under it — an FAQ's answer, advanced
/// settings, a group of details: the [title] (and a quiet [subtitle]) with
/// a chevron at the end that turns as it opens, then [child] growing into
/// place under it in [MinimalMotion.base]. Like every Minimal row it draws
/// its own bottom rule, so a column of them is an accordion.
///
/// It keeps its own open state from [initiallyExpanded]; pass [expanded]
/// and [onExpansionChanged] to hold it in the page instead (an accordion that
/// closes the others). The whole row is the control, a full-bleed one: its
/// pressed overlay fills it and its focus ring runs inside its edge. A screen
/// reader hears the title and whether it is expanded.
///
/// ```dart
/// MinimalDisclosure(title: Text('Advanced'), child: Text('Webhooks, API keys and audit logs.'))
/// ```
class MinimalDisclosure extends StatefulWidget {
  /// A row titled [title] that opens [child] under it.
  const MinimalDisclosure({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.icon,
    this.initiallyExpanded = false,
    this.expanded,
    this.onExpansionChanged,
    this.padding = const EdgeInsets.only(bottom: MinimalSpacing.s12),
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.value,
    this.headingLevel,
    this.enabled = true,
  });

  /// What it holds.
  final Widget title;

  /// A line under the title.
  final Widget? subtitle;

  /// A glyph before the title.
  final Widget? icon;

  /// What opens under the row.
  final Widget child;

  /// Open on first build, when the page does not hold the state.
  final bool initiallyExpanded;

  /// The open state, when the page holds it.
  final bool? expanded;

  /// Told when the row is pressed: the state to move to.
  final ValueChanged<bool>? onExpansionChanged;

  /// The space around [child] under the row.
  final EdgeInsetsGeometry padding;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  /// The row's style, over `components.disclosure`, for its state
  /// (`selected` while open): `fill` is the row's surface, `side` (or `edge`)
  /// the rule under the item, `shape`, `borderRadius` and `corners`
  /// outline the row's surface and pressed overlay, `shadows` and `depth` lift
  /// the row, `padding` is its space (8 above and below unless given),
  /// `minimumSize`, `maximumSize` and `fixedSize` its height (the row
  /// height at least unless given), `foreground` and `textStyle` the
  /// title's colour and text style, `iconColor` and `iconSize` the glyph's and the
  /// chevron's, and `tapTargetSize` raises its press target. [padding] is
  /// the space round what opens.
  final MinimalStyle? style;

  /// Which section of a [MinimalAccordion] it is: the accordion keeps its
  /// open state by this value. Null: it keeps its own, and still joins the
  /// accordion's arrow keys.
  final Object? value;

  /// The title's level as a heading (1 to 6), as the page's outline places
  /// it; a [MinimalAccordion]'s sections take the accordion's. Given, or in
  /// an accordion, a screen reader hears the title as a heading too.
  final int? headingLevel;

  /// Whether a person may open and shut it; turned off, the row dims and
  /// takes no press. Defaults to true.
  final bool enabled;

  @override
  State<MinimalDisclosure> createState() => _MinimalDisclosureState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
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
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: const EdgeInsets.only(bottom: MinimalSpacing.s12),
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
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Object>('value', value, defaultValue: null))
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _MinimalDisclosureState extends State<MinimalDisclosure> {
  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final motion = MinimalMotion.of(context);
    final section = _MinimalAccordionScope.maybeOf(context);
    final words = minimalSlotText(widget.title);
    // The behaviour is ui_core's: the expanded state, the Expand and
    // Collapse hints, the region, the arrows in an accordion and the focus
    // that comes back to the row as the region shuts round it.
    return RawDisclosure(
      value: widget.value,
      expanded: widget.expanded,
      initiallyExpanded: widget.initiallyExpanded,
      onExpansionChanged: widget.onExpansionChanged,
      enabled: widget.enabled,
      heading: section != null || widget.headingLevel != null,
      headingLevel: widget.headingLevel ?? section?.headingLevel,
      regionLabel: words,
      motion: RawMotion.timed(duration: motion.base, curve: motion.curve),
      headerBuilder: (context, details) => _header(context, t, details, words),
      bodyBuilder: (context, details) => _MinimalDisclosureFold(
        animation: details.animation,
        child: Padding(padding: widget.padding, child: widget.child),
      ),
      layoutBuilder: (context, header, body) {
        final so = RawStyleOf([
          widget.style,
          t.components.disclosure,
        ], const {});
        return DecoratedBox(
          decoration: BoxDecoration(border: Border(bottom: so.rule(t.rule))),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [header, ?body],
          ),
        );
      },
    );
  }

  Widget _header(
    BuildContext context,
    MinimalThemeData t,
    RawDisclosureDetails details,
    String? words,
  ) {
    final open = details.isExpanded;
    final enabled = details.toggle != null;
    final motion = MinimalMotion.of(context);
    final subtitle = widget.subtitle;
    final leading = widget.icon;
    final so = RawStyleOf(
      [widget.style, t.components.disclosure],
      {if (open) WidgetState.selected, if (!enabled) WidgetState.disabled},
    );
    final OutlinedBorder? face = so.shaped
        ? so.outline(t, RawCorner.none)
        : null;
    final fill = so.backgroundColor;
    final lift = so.lift(t, null);
    final glyph = so.iconSize ?? MinimalIconSize.i16;
    final ink = so.iconColor;
    // Unstyled, the words and the chevron stay on the column's keylines and
    // the row's hover, press and focus reach its padding past them on each
    // side.
    final bleed = so.paddingIn(context) == null ? MinimalSpacing.s12 : 0.0;
    Widget row = Padding(
      padding:
          so.paddingIn(context) ??
          const EdgeInsets.symmetric(
            vertical: MinimalSpacing.s8,
            horizontal: MinimalSpacing.s12,
          ),
      child: Row(
        children: [
          if (leading != null) ...[
            minimalGlyph(leading, size: glyph, color: ink),
            const SizedBox.square(dimension: MinimalSpacing.s8 + 2),
          ],
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                minimalText(
                  widget.title,
                  style: so.text(
                    t.body.medium,
                    so.foregroundColor ?? t.foreground,
                  ),
                ),
                if (subtitle != null)
                  minimalText(
                    subtitle,
                    style: t.bodySmall.c(t.mutedForeground),
                  ),
              ],
            ),
          ),
          const SizedBox.square(dimension: MinimalSpacing.s8),
          // The chevron turns with the region: open, it points up.
          AnimatedBuilder(
            animation: details.animation,
            builder: (context, chevron) => Transform.rotate(
              angle: details.animation.value.clamp(0.0, 1.0) * math.pi,
              child: chevron,
            ),
            child: MinimalGlyph(RawGlyph.expand, size: glyph, color: ink),
          ),
        ],
      ),
    );
    if (fill != null || lift != null || face != null) {
      row = DecoratedBox(
        decoration: minimalFrame(
          face ?? const RoundedRectangleBorder(),
          fill: fill,
          shadows: lift,
        ),
        child: row,
      );
    }
    final press = MinimalPressable(
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      onPressed: details.toggle,
      enabled: enabled,
      radius: face == null ? 0 : null,
      shape: face,
      style: so.press,
      semanticLabel: words,
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: so.boxConstraints(
            BoxConstraints(
              minHeight: math.max(t.rowHeight, so.tapTargetSize?.height ?? 0),
            ),
          ),
          child: row,
        ),
      ),
    );
    // Turned off, the row dims as every turned-off Minimal control does.
    return StateBleed(
      by: bleed,
      child: enabled
          ? press
          : AnimatedOpacity(
              opacity: t.disabledOpacity,
              duration: motion.fast,
              child: press,
            ),
    );
  }
}

// How a [MinimalDisclosure]'s region folds: its height grows from nothing
// as it fades in, on the region's [animation] (a disclosure's
// [RawDisclosureDetails.animation]), and shrinks as it fades out. It is
// clipped only while it moves, so a settled child's focus ring still paints
// outside its edge.
class _MinimalDisclosureFold extends StatelessWidget {
  const _MinimalDisclosureFold({required this.animation, required this.child});

  final Animation<double> animation;

  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    builder: (context, child) {
      final shown = animation.value.clamp(0.0, 1.0);
      return ClipRect(
        clipBehavior: shown < 1 ? Clip.hardEdge : Clip.none,
        child: Align(
          alignment: AlignmentDirectional.topStart,
          heightFactor: shown,
          child: Opacity(opacity: shown, child: child),
        ),
      );
    },
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Animation<double>>('animation', animation),
    );
  }
}

/// A stack of [MinimalDisclosure]s that fold under one set of headings, as
/// shadcn/ui's Accordion: each section's row and its bottom rule, the
/// chevron turning as it opens. Several may be open at once ([multiple], the
/// default) or one ([multiple] false), the open one shutting on its own
/// press unless [collapsible] is false.
///
/// Give each disclosure a `value`: the accordion keeps which are open,
/// from [initiallyExpanded], or the page does with [expanded] and
/// [onExpansionChanged]. A disclosure with no value keeps its own state.
/// Each section's row is a tab stop; with one focused, Up and Down move to
/// the previous and next row, Home and End to the first and last, wrapping
/// at the ends. A screen reader hears each row as a heading (at
/// [headingLevel]), expanded or collapsed, and an open section as a region
/// named by its title. The behaviour is ui_core's ([RawAccordion]).
///
/// ```dart
/// MinimalAccordion<String>(multiple: false, initiallyExpanded: const {'ship'}, children: const [MinimalDisclosure(value: 'ship', title: Text('Shipping'), child: Text('Ships in two days.')), MinimalDisclosure(value: 'returns', title: Text('Returns'), child: Text('Free for 30 days.'))])
/// ```
class MinimalAccordion<T> extends StatelessWidget {
  /// An accordion of [children], usually [MinimalDisclosure]s.
  const MinimalAccordion({
    super.key,
    required this.children,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.multiple = true,
    this.collapsible = true,
    this.headingLevel,
  });

  /// The sections, top to bottom.
  final List<Widget> children;

  /// The values of the open sections, when the page holds them; null keeps
  /// them here, from [initiallyExpanded].
  final Set<T>? expanded;

  /// The sections open on first build, when the page does not hold them.
  final Set<T> initiallyExpanded;

  /// Told the open sections' values as a person opens or shuts one.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several sections may be open at once. Defaults to true.
  final bool multiple;

  /// Whether the open section of a one-open accordion ([multiple] false)
  /// shuts on its own press. Defaults to true.
  final bool collapsible;

  /// The sections' level as headings, 1 to 6 (an accordion under a page's
  /// second-level heading: 3); a disclosure's own `headingLevel` wins.
  final int? headingLevel;

  @override
  Widget build(BuildContext context) => RawAccordion<T>(
    expanded: expanded,
    initiallyExpanded: initiallyExpanded,
    onExpansionChanged: onExpansionChanged,
    multiple: multiple,
    collapsible: collapsible,
    child: _MinimalAccordionScope(
      headingLevel: headingLevel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('expanded', expanded, defaultValue: null))
      ..add(
        IterableProperty<T>(
          'initiallyExpanded',
          initiallyExpanded,
          defaultValue: const <Never>{},
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(FlagProperty('multiple', value: multiple, ifFalse: 'one open'))
      ..add(
        FlagProperty(
          'collapsible',
          value: collapsible,
          ifFalse: 'not collapsible',
        ),
      )
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }
}

/// Tells a [MinimalDisclosure] it is a section of a [MinimalAccordion]: a
/// heading, at the accordion's level.
class _MinimalAccordionScope extends InheritedWidget {
  const _MinimalAccordionScope({
    required this.headingLevel,
    required super.child,
  });

  final int? headingLevel;

  static _MinimalAccordionScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_MinimalAccordionScope>();

  @override
  bool updateShouldNotify(_MinimalAccordionScope old) =>
      headingLevel != old.headingLevel;
}
