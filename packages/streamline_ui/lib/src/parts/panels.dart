import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import 'common.dart';
import 'lists.dart';

/// Marks the disclosures inside a [StreamlineAccordion]: they share its
/// panel instead of each standing in one of their own.
class _InAccordion extends InheritedWidget {
  const _InAccordion({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InAccordion>() != null;

  @override
  bool updateShouldNotify(_InAccordion oldWidget) => false;
}

/// An enamel panel in a chrome frame, its parts seated.
class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    return InkPaint(
      painter: _PanelPainter(m, m.theme.shapes.card),
      child: StreamlineSeat(
        child: Padding(padding: const EdgeInsets.all(7), child: child),
      ),
    );
  }
}

class _PanelPainter extends CustomPainter {
  _PanelPainter(this.m, this.radius);

  final Metal m;
  final double radius;

  @override
  void paint(Canvas c, Size s) => m.panel(c, rr(Offset.zero & s, radius), 3);

  @override
  bool shouldRepaint(_PanelPainter old) => old.m != m || old.radius != radius;
}

/// A section that opens and shuts: a hinged enamel lid with its title
/// printed on it and an engraved chevron that turns as it opens. The lid
/// is a flush plate: it travels a little when pressed, and the pointer and
/// keyboard focus light the lamp behind it. On its own it stands in a
/// panel; in a [StreamlineAccordion] it shares the accordion's.
///
/// ```dart
/// StreamlineDisclosure(
///   title: const Text('Luggage'),
///   child: const Text('Two cases and a bag you can carry.'),
/// )
/// ```
///
/// {@category Containers}
class StreamlineDisclosure extends StatelessWidget {
  /// A section titled [title], holding [child].
  const StreamlineDisclosure({
    super.key,
    required this.title,
    required this.child,
    this.leading,
    this.trailing,
    this.value,
    this.expanded,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    this.enabled = true,
    this.maintainState = false,
  });

  /// The lid's title.
  final Widget title;

  /// What it shows open.
  final Widget child;

  /// An icon before the title.
  final Widget? leading;

  /// A short note before the chevron: a count, a total.
  final Widget? trailing;

  /// Its key in a [StreamlineAccordion].
  final Object? value;

  /// Whether it is open, for a section whose owner keeps that; it keeps
  /// its own when null.
  final bool? expanded;

  /// Whether it starts open, when it keeps its own state.
  final bool initiallyExpanded;

  /// Called as it opens or shuts.
  final ValueChanged<bool>? onExpansionChanged;

  /// Whether it can be opened and shut.
  final bool enabled;

  /// Whether what it holds stays built while it is shut.
  final bool maintainState;

  @override
  Widget build(BuildContext context) {
    final body = _DisclosureBody(disclosure: this);
    return _InAccordion.of(context) ? body : _Panel(child: body);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('expanded', expanded))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _DisclosureBody extends StatelessWidget {
  const _DisclosureBody({required this.disclosure});

  final StreamlineDisclosure disclosure;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final d = disclosure;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return RawDisclosure(
      value: d.value,
      expanded: d.expanded,
      initiallyExpanded: d.initiallyExpanded,
      onExpansionChanged: d.onExpansionChanged,
      enabled: d.enabled,
      heading: true,
      maintainState: d.maintainState,
      motion: reduce
          ? RawMotion.none
          : const RawMotion.timed(
              duration: Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
            ),
      layoutBuilder: (context, header, body) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [header, ?body],
      ),
      headerBuilder: (context, details) => RawButton(
        onPressed: d.enabled ? details.toggle : null,
        builder: (context, states, _) {
          final off = !d.enabled || states.contains(WidgetState.disabled);
          final ink = off ? c.inkSoft : c.ink;
          final lead = d.leading;
          final trail = d.trailing;
          return ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: MetalPart(
              states: {...states, if (off) WidgetState.disabled},
              travel: (v) => v.press,
              paint: (cv, s, v) =>
                  m.flush(cv, rr(Offset.zero & s, theme.shapes.row), v),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: IconTheme.merge(
                  data: IconThemeData(color: c.inkSoft, size: 20),
                  child: Row(
                    children: [
                      if (lead != null) ...[lead, const Gap(12)],
                      Expanded(
                        child: DefaultTextStyle.merge(
                          style: theme.textTheme.label.copyWith(color: ink),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          child: d.title,
                        ),
                      ),
                      if (trail != null) ...[
                        const Gap(12),
                        DefaultTextStyle.merge(
                          style: theme.textTheme.small.copyWith(
                            color: c.inkSoft,
                          ),
                          maxLines: 1,
                          child: trail,
                        ),
                      ],
                      const Gap(8),
                      AnimatedBuilder(
                        animation: details.animation,
                        builder: (context, glyph) => Transform.rotate(
                          angle: math.pi * details.animation.value,
                          child: glyph,
                        ),
                        child: StreamlineIcon(
                          StreamlineIcons.chevronDown,
                          size: 20,
                          color: off ? c.inkSoft : c.engraved,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
      bodyBuilder: (context, details) => AnimatedBuilder(
        animation: details.animation,
        // The lid swings up from a hard edge: a plain clip, no program of
        // its own.
        builder: (context, body) => ClipRect(
          child: Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: details.animation.value.clamp(0.0, 1.0),
            child: body,
          ),
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            d.leading == null ? 14 : 46,
            4,
            14,
            14,
          ),
          child: DefaultTextStyle.merge(
            style: theme.textTheme.body.copyWith(color: c.inkSoft),
            child: d.child,
          ),
        ),
      ),
    );
  }
}

/// Sections that open and shut, sharing one enamel panel in a chrome frame
/// with engraved grooves between their lids. With [multiple] off, opening
/// one shuts the one that was open. Arrows move between the lids; Home and
/// End go to the first and last.
///
/// ```dart
/// StreamlineAccordion<String>(
///   children: const [
///     StreamlineDisclosure(
///       value: 'bags',
///       title: Text('Luggage'),
///       child: Text('Two cases and a bag you can carry.'),
///     ),
///     StreamlineDisclosure(
///       value: 'pets',
///       title: Text('Pets'),
///       child: Text('Small pets travel free in a carrier.'),
///     ),
///   ],
/// )
/// ```
///
/// {@category Containers}
class StreamlineAccordion<T> extends StatelessWidget {
  /// An accordion of [children], each a [StreamlineDisclosure] with a
  /// [StreamlineDisclosure.value].
  const StreamlineAccordion({
    super.key,
    required this.children,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.multiple = false,
    this.collapsible = true,
  });

  /// The sections.
  final List<Widget> children;

  /// The open sections' values, for an accordion whose owner keeps them; it
  /// keeps its own when null.
  final Set<T>? expanded;

  /// The sections open at the start, when it keeps its own.
  final Set<T> initiallyExpanded;

  /// Called with the open sections' values.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several sections may be open at once.
  final bool multiple;

  /// Whether the last open section may be shut.
  final bool collapsible;

  @override
  Widget build(BuildContext context) => RawAccordion<T>(
    expanded: expanded,
    initiallyExpanded: initiallyExpanded,
    onExpansionChanged: onExpansionChanged,
    multiple: multiple,
    collapsible: collapsible,
    child: _Panel(
      child: _InAccordion(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, child) in children.indexed) ...[
              if (i > 0)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 3),
                  child: StreamlineDivider(indent: 12, endIndent: 12),
                ),
              child,
            ],
          ],
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(FlagProperty('multiple', value: multiple, ifTrue: 'multiple'));
  }
}

/// Two panes side by side (or one over the other) on a chrome rail, with a
/// catalin grip on the rail that drags the split. Arrow keys move the grip
/// while it has focus.
///
/// ```dart
/// StreamlineSplitView(
///   first: const TripList(),
///   second: const TripDetails(),
///   initialFraction: 0.35,
///   minFirst: 240,
/// )
/// ```
///
/// {@category Containers}
class StreamlineSplitView extends StatelessWidget {
  /// [first] and [second] split along [axis].
  const StreamlineSplitView({
    super.key,
    required this.first,
    required this.second,
    this.axis = Axis.horizontal,
    this.fraction,
    this.initialFraction = 0.5,
    this.onChanged,
    this.minFirst = 0,
    this.minSecond = 0,
    this.semanticLabel,
  });

  /// The start (or top) pane.
  final Widget first;

  /// The end (or bottom) pane.
  final Widget second;

  /// Side by side ([Axis.horizontal]) or one over the other.
  final Axis axis;

  /// The first pane's share, for a split whose owner keeps it; it keeps its
  /// own when null.
  final double? fraction;

  /// The first pane's share at the start, when it keeps its own.
  final double initialFraction;

  /// Called as the grip moves.
  final ValueChanged<double>? onChanged;

  /// The first pane's least extent.
  final double minFirst;

  /// The second pane's least extent.
  final double minSecond;

  /// What a screen reader calls the grip.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => RawSplitView(
    // Tab goes through one pane, then the other.
    first: FocusTraversalGroup(child: first),
    second: FocusTraversalGroup(child: second),
    axis: axis,
    fraction: fraction,
    initialFraction: initialFraction,
    onChanged: onChanged,
    minFirst: minFirst,
    minSecond: minSecond,
    semanticLabel: semanticLabel,
    dividerThickness: 14,
    hitExtent: 28,
    dividerBuilder: (context, states, axis) {
      final m = Metal.of(context);
      final across = axis == Axis.horizontal;
      final held =
          states.contains(WidgetState.pressed) ||
          states.contains(WidgetState.dragged);
      return Stack(
        alignment: Alignment.center,
        fit: StackFit.expand,
        children: [
          // The rail the panes hang on.
          Positioned.fill(
            child: InkPaint(painter: _RailPainter(m, across: across)),
          ),
          // The grip: a small catalin key on the rail.
          Center(
            child: SizedBox(
              width: across ? 14 : 46,
              height: across ? 46 : 14,
              child: MetalPart(
                states: {...states, if (held) WidgetState.pressed},
                paint: (c, s, v) {
                  final face = m.frame(
                    c,
                    stadium(Offset.zero & s),
                    2.4,
                    false,
                    focus: v.focus,
                  );
                  m.catalin(c, face, m.colors.neutral, v);
                },
              ),
            ),
          ),
        ],
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty('axis', axis))
      ..add(DoubleProperty('fraction', fraction));
  }
}

/// A chrome rail down (or across) the middle of the divider.
class _RailPainter extends CustomPainter {
  _RailPainter(this.m, {required this.across});

  final Metal m;
  final bool across;

  @override
  void paint(Canvas c, Size s) {
    if (!across) {
      m.rod(c, Rect.fromLTWH(0, s.height / 2 - 3, s.width, 6));
      return;
    }
    // The rod lies along the run: turned a quarter, its light still from
    // the top start.
    c
      ..save()
      ..translate(s.width / 2 + 3, 0)
      ..rotate(math.pi / 2);
    m.rod(c, Rect.fromLTWH(0, 0, s.height, 6));
    c.restore();
  }

  @override
  bool shouldRepaint(_RailPainter old) => old.m != m || old.across != across;
}

/// A scrolling area with its own scroll bar: a catalin thumb running in a
/// dark slot along its end edge, shown while the area scrolls or the
/// pointer is over it. With focus, arrow keys, Page Up and Page Down, Home
/// and End scroll it.
///
/// ```dart
/// StreamlineScrollArea(
///   controller: controller,
///   child: ListView(controller: controller, children: rows),
/// )
/// ```
///
/// {@category Containers}
class StreamlineScrollArea extends StatefulWidget {
  /// A scroll area round [child], which scrolls with [controller].
  const StreamlineScrollArea({
    super.key,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.alwaysShown = false,
    this.focusable = true,
    this.semanticLabel,
  });

  /// The scroll controller [child] scrolls with.
  final ScrollController controller;

  /// What scrolls.
  final Widget child;

  /// The way it scrolls.
  final Axis axis;

  /// Whether the bar shows at rest.
  final bool alwaysShown;

  /// Whether the area takes focus for the keys.
  final bool focusable;

  /// What a screen reader calls it.
  final String? semanticLabel;

  @override
  State<StreamlineScrollArea> createState() => _ScrollAreaState();
}

class _ScrollAreaState extends State<StreamlineScrollArea> {
  final FocusNode _node = FocusNode(debugLabel: 'StreamlineScrollArea');
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _node.addListener(_changed);
  }

  void _changed() {
    final f = _node.hasFocus;
    if (f != _focused) setState(() => _focused = f);
  }

  @override
  void dispose() {
    _node
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const thick = 14.0;
    final m = Metal.of(context);
    final keys =
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    final shown = widget.alwaysShown || (keys && _focused);
    return RawScrollArea(
      controller: widget.controller,
      axis: widget.axis,
      thickness: thick,
      minThumbLength: 40,
      visibility: shown
          ? RawScrollbarVisibility.always
          : RawScrollbarVisibility.auto,
      focusable: widget.focusable,
      focusNode: _node,
      semanticLabel: widget.semanticLabel,
      step: 48,
      trackBuilder: (context, thumb) => thumb.visible
          ? InkPaint(
              painter: _SlotPainter(
                m,
                streamlineSeated(context, StreamlineScrollArea),
              ),
              child: const SizedBox.expand(),
            )
          : const SizedBox.expand(),
      thumbBuilder: (context, thumb) {
        if (!thumb.visible) return const SizedBox.expand();
        return Padding(
          padding: const EdgeInsets.all(2.5),
          child: MetalPart(
            states: {
              ...thumb.states,
              if (thumb.states.contains(WidgetState.dragged))
                WidgetState.pressed,
              if (keys && _focused) WidgetState.focused,
            },
            paint: (c, s, v) =>
                m.catalin(c, stadium(Offset.zero & s), m.colors.neutral, v),
          ),
        );
      },
      child: widget.child,
    );
  }
}

class _SlotPainter extends CustomPainter {
  _SlotPainter(this.m, this.seated);

  final Metal m;
  final bool seated;

  @override
  void paint(Canvas c, Size s) => m.slot(c, stadium(Offset.zero & s), seated);

  @override
  bool shouldRepaint(_SlotPainter old) => old.m != m || old.seated != seated;
}

/// A picture behind glass: framed in a chrome bezel, or ([porthole]) in a
/// round one. The glass catches the room's light along its top and shades
/// the picture's edge where it meets the bezel. With no [child] it shows an
/// engraved placeholder.
///
/// ```dart
/// StreamlineMedia(
///   aspectRatio: 16 / 9,
///   caption: 'The Lisbon express at Santa Apolónia',
///   semanticLabel: 'A train at a platform',
///   child: Image.asset('assets/express.jpg', fit: BoxFit.cover),
/// )
/// ```
///
/// {@category Containers}
class StreamlineMedia extends StatelessWidget {
  /// A picture of [child] behind glass.
  const StreamlineMedia({
    super.key,
    this.child,
    this.aspectRatio,
    this.porthole = false,
    this.caption,
    this.placeholderIcon = StreamlineIcons.grid,
    this.semanticLabel,
  });

  /// The picture, usually an [Image] with [BoxFit.cover].
  final Widget? child;

  /// Its width over its height; it takes its parent's size when null. A
  /// porthole is round: its ratio is 1.
  final double? aspectRatio;

  /// Whether the bezel is round.
  final bool porthole;

  /// A line printed below it.
  final String? caption;

  /// The engraved icon shown with no [child].
  final StreamlineIconData placeholderIcon;

  /// What a screen reader says the picture shows.
  final String? semanticLabel;

  static const double _rim = 6;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final radius = porthole ? null : theme.shapes.card;
    final picture = child;
    final inner = radius == null ? null : math.max(0.0, radius - _rim);
    Widget shown =
        picture ??
        ColoredBox(
          color: c.dial,
          child: Center(
            child: StreamlineIcon(placeholderIcon, size: 28, color: c.engraved),
          ),
        );
    shown = inner == null
        ? ClipOval(child: shown)
        : ClipRRect(borderRadius: BorderRadius.circular(inner), child: shown);
    Widget frame = InkPaint(
      painter: _BezelPainter(m, radius),
      foregroundPainter: _GlassPainter(m, radius),
      child: Padding(padding: const EdgeInsets.all(_rim), child: shown),
    );
    final ratio = porthole ? 1.0 : aspectRatio;
    if (ratio != null) frame = AspectRatio(aspectRatio: ratio, child: frame);
    final words = caption;
    return Semantics(
      image: true,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          frame,
          if (words != null)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(4, 8, 4, 0),
              child: Text(
                words,
                style: theme.textTheme.small.copyWith(color: c.inkSoft),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('aspectRatio', aspectRatio))
      ..add(FlagProperty('porthole', value: porthole, ifTrue: 'porthole'));
  }
}

RRect _outline(Size s, double? radius) => radius == null
    ? RRect.fromRectAndRadius(
        Offset.zero & s,
        Radius.circular(s.shortestSide / 2),
      )
    : rr(Offset.zero & s, radius);

class _BezelPainter extends CustomPainter {
  _BezelPainter(this.m, this.radius);

  final Metal m;
  final double? radius;

  @override
  void paint(Canvas c, Size s) =>
      m.bezel(c, _outline(s, radius), StreamlineMedia._rim);

  @override
  bool shouldRepaint(_BezelPainter old) => old.m != m || old.radius != radius;
}

/// The glass over the picture: the room's light along its top, and the
/// bezel's shade round its edge.
class _GlassPainter extends CustomPainter {
  _GlassPainter(this.m, this.radius);

  final Metal m;
  final double? radius;

  @override
  void paint(Canvas c, Size s) {
    final face = _outline(s, radius).deflate(StreamlineMedia._rim);
    final top = face.outerRect;
    c.rect(
      Rect.fromLTRB(top.left, top.top, top.right, top.top + top.height * 0.4),
      vgrad(
        Rect.fromLTRB(top.left, top.top, top.right, top.top + top.height * 0.4),
        [
          Color.fromRGBO(255, 255, 255, m.night ? 0.08 : 0.16),
          const Color(0x00FFFFFF),
        ],
      ),
      within: face,
    );
    innerShadowAll(c, face, 3, const Color(0x73000000), dy: 1.4);
  }

  @override
  bool shouldRepaint(_GlassPainter old) => old.m != m || old.radius != radius;
}
