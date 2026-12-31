import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../icons.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'lists.dart';

/// Tells a [StreamlineDisclosure] that it is in a [StreamlineAccordion], whose
/// card it shares.
class _InAccordion extends InheritedWidget {
  const _InAccordion({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InAccordion>() != null;

  @override
  bool updateShouldNotify(_InAccordion oldWidget) => false;
}

/// A card with a chrome edge.
class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    return StreamlinePaint(
      painter: _PanelPainter(m, m.theme.shapes.card),
      child: StreamlineSeat(
        child: Padding(
          padding: m.rimRoom(3) + const EdgeInsets.all(7),
          child: child,
        ),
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

/// A section that opens and closes with a press on its title. It stands on its
/// own card, or on that of the [StreamlineAccordion] it is in.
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
  /// A section with [title] and [child].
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
    this.style,
  });

  /// The title, which is always shown.
  final Widget title;

  /// The content shown while it is open.
  final Widget child;

  /// An icon before the title.
  final Widget? leading;

  /// A short note before the arrow, as a count or a total.
  final Widget? trailing;

  /// What stands for it in a [StreamlineAccordion].
  final Object? value;

  /// Whether it is open; null keeps this inside.
  final bool? expanded;

  /// Whether it is open at first, when [expanded] is null.
  final bool initiallyExpanded;

  /// Called when it opens or closes.
  final ValueChanged<bool>? onExpansionChanged;

  /// Whether it can be opened and closed.
  final bool enabled;

  /// Whether [child] stays built while it is closed.
  final bool maintainState;

  /// Its style, over [StreamlineThemeData.disclosureStyle]. Uses
  /// `backgroundColor`, `foregroundColor`, `textStyle`, `borderRadius`,
  /// `padding` and its effects ([StreamlineFinishStyle.asStyle],
  /// [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).disclosureStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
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
    final reduce = rawReduceMotionOf(context);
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
            constraints: BoxConstraints(
              minHeight: theme.density.height(52, least: 24),
            ),
            child: MetalPart(
              states: {...states, if (off) WidgetState.disabled},
              travel: (v) => v.press,
              paint: (cv, s, v) =>
                  m.flush(cv, rr(Offset.zero & s, theme.shapes.row), v),
              child: Padding(
                padding:
                    RawStyleOf([
                      d.style,
                      theme.disclosureStyle,
                    ], const {}).padding(Directionality.of(context)) ??
                    theme.density.padding(
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    ),
                child: IconTheme.merge(
                  data: IconThemeData(color: c.inkSoft, size: 20),
                  child: Row(
                    children: [
                      if (lead != null) ...[
                        AppContent.orWords(lead),
                        const Gap(12),
                      ],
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
                          child: AppContent.orWords(trail),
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
            child: AppContent(child: d.child),
          ),
        ),
      ),
    );
  }
}

/// Sections that open and close, on one card. Only one is open at a time unless
/// [multiple] is true. The arrow keys move between the titles; Home and End go
/// to the first and the last.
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
    this.style,
  });

  /// The sections.
  final List<Widget> children;

  /// The values of the open sections; null keeps them inside.
  final Set<T>? expanded;

  /// The values of the sections open at first, when [expanded] is null.
  final Set<T> initiallyExpanded;

  /// Called with the values of the open sections.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several sections can be open at once.
  final bool multiple;

  /// Whether the last open section can be closed.
  final bool collapsible;

  /// Its style, over [StreamlineThemeData.accordionStyle]. Uses
  /// `backgroundColor`, `foregroundColor`, `textStyle`, `borderRadius` and its
  /// effects ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).accordionStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) => RawAccordion<T>(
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

/// Two panes side by side, or one above the other, with a handle between them
/// to change their sizes. The arrow keys move the handle while it has the
/// focus.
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
  /// [first] and [second], divided along [axis].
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
    this.style,
  });

  /// The pane at the start, or at the top.
  final Widget first;

  /// The pane at the end, or at the bottom.
  final Widget second;

  /// Whether they are side by side ([Axis.horizontal]) or one above the other.
  final Axis axis;

  /// The part of the space the first pane has, from 0 to 1; null keeps it
  /// inside.
  final double? fraction;

  /// How much of the space the first pane has at first, when [fraction] is
  /// null.
  final double initialFraction;

  /// Called with the new part as the handle moves.
  final ValueChanged<double>? onChanged;

  /// The least width of the first pane, or its least height.
  final double minFirst;

  /// The least width of the second pane, or its least height.
  final double minSecond;

  /// The name of the handle for a screen reader.
  final String? semanticLabel;

  /// Its style, over [StreamlineThemeData.splitViewStyle]. Uses only its
  /// effects ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).splitViewStyle,
  ], _build);

  Widget _build(BuildContext context) => RawSplitView(
    // Tab goes through one pane, then the other.
    first: FocusTraversalGroup(
      policy: RawReadingOrderTraversalPolicy(
        requestFocusCallback: FocusTraversalGroup.maybeOf(context)
            ?.requestFocusCallback,
      ),
      child: AppContent(child: first),
    ),
    second: FocusTraversalGroup(
      policy: RawReadingOrderTraversalPolicy(
        requestFocusCallback: FocusTraversalGroup.maybeOf(context)
            ?.requestFocusCallback,
      ),
      child: AppContent(child: second),
    ),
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
            child: StreamlinePaint(painter: _RailPainter(m, across: across)),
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

/// Draws the chrome bar between the panes.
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

/// A scrolling area with a scroll bar in Streamline's style, which shows while
/// the area scrolls or the pointer is over it. With the focus, it scrolls with
/// the arrow keys, Page Up, Page Down, Home and End.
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
  /// A scroll bar for [child], which scrolls with [controller].
  const StreamlineScrollArea({
    super.key,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.alwaysShown = false,
    this.focusable = true,
    this.semanticLabel,
    this.style,
  });

  /// The scroll controller of [child].
  final ScrollController controller;

  /// The scrolling widget.
  final Widget child;

  /// The direction it scrolls in.
  final Axis axis;

  /// Whether the scroll bar always shows.
  final bool alwaysShown;

  /// Whether it can take the focus, to scroll with the keys.
  final bool focusable;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [StreamlineThemeData.scrollAreaStyle]. Uses only its
  /// effects ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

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
  Widget build(BuildContext context) => dressed(context, [
    widget.style,
    StreamlineTheme.of(context).scrollAreaStyle,
  ], _build);

  Widget _build(BuildContext context) {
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
          ? StreamlinePaint(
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
      child: AppContent(child: widget.child),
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

/// A picture behind glass in a chrome edge, which is round with [porthole].
/// Without a [child] it shows an icon in its place.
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
  /// A picture with [child] behind the glass.
  const StreamlineMedia({
    super.key,
    this.child,
    this.aspectRatio,
    this.porthole = false,
    this.caption,
    this.placeholderIcon = StreamlineIcons.grid,
    this.semanticLabel,
    this.clipBehavior = Clip.antiAlias,
    this.style,
  });

  /// The picture, usually an [Image] with [BoxFit.cover].
  final Widget? child;

  /// The width divided by the height; null fills the space it is given. With
  /// [porthole] it is always 1.
  final double? aspectRatio;

  /// Whether it is round.
  final bool porthole;

  /// A line of text below it.
  final String? caption;

  /// The icon shown without a [child].
  final StreamlineIconData placeholderIcon;

  /// What the picture shows, for a screen reader.
  final String? semanticLabel;

  /// How the picture is cut at the round corners. Use [Clip.none] for a [child]
  /// that is round by itself, as it is faster on the web.
  final Clip clipBehavior;

  static const double _rim = 6;

  /// Its style, over [StreamlineThemeData.mediaStyle]. Uses `borderRadius` and
  /// its effects ([StreamlineFinishStyle.asStyle],
  /// [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).mediaStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final radius = porthole ? null : theme.shapes.card;
    final picture = child == null ? null : AppContent(child: child!);
    final rim = m.rim(_rim);
    final inner = radius == null ? null : math.max(0.0, radius - rim);
    Widget shown =
        picture ??
        ColoredBox(
          color: c.dial,
          child: Center(
            child: StreamlineIcon(placeholderIcon, size: 28, color: c.engraved),
          ),
        );
    shown = inner == null
        ? ClipOval(clipBehavior: clipBehavior, child: shown)
        : ClipRRect(
            borderRadius: BorderRadius.circular(inner),
            clipBehavior: clipBehavior,
            child: shown,
          );
    Widget frame = StreamlinePaint(
      painter: _BezelPainter(m, radius),
      foregroundPainter: _GlassPainter(m, radius),
      child: Padding(padding: EdgeInsets.all(rim), child: shown),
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

/// Draws the glass over the picture: a reflection along its top and a shadow
/// round its edge.
class _GlassPainter extends CustomPainter {
  _GlassPainter(this.m, this.radius);

  final Metal m;
  final double? radius;

  @override
  void paint(Canvas c, Size s) {
    final face = _outline(s, radius).deflate(m.rim(StreamlineMedia._rim));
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
