/// Gloss's anchored surfaces: the menu, the popover and the hover card,
/// porcelain panels raised beside what opened them, and the tooltip, a
/// smoke-gel capsule.
library;

import 'button.dart';
import 'parts/part_style.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'fonts.dart';
import 'parts/menu_parts.dart';
import 'surface.dart';
import 'parts/content.dart';
import 'theme.dart';
import 'parts/corners.dart';

/// One row of a [GlossMenu].
@immutable
class GlossMenuItem {
  /// A row named [label] that does [onPressed]; null disables it.
  const GlossMenuItem({
    required this.label,
    this.semanticLabel,
    this.leading,
    required this.onPressed,
    this.icon,
    this.shortcut,
    this.isDestructiveAction = false,
  });

  /// What the row says.
  final Widget label;

  /// Custom leading adornment.
  final Widget? leading;

  /// Spoken name for content that has no plain text.
  final String? semanticLabel;

  /// The name used for announcements and keyboard matching.
  String get spokenLabel => semanticLabel ?? glossLabelText(label);

  /// What it does; the menu closes first. Null disables it.
  final VoidCallback? onPressed;

  /// Its glyph, before its text: an [Icon] (sized and coloured by the row),
  /// an SVG, a painted mark.
  final Widget? icon;

  /// The keys that do it too, written at the row's end (⌘D).
  final String? shortcut;

  /// Whether it destroys something: its text takes the danger text colour.
  final bool isDestructiveAction;
}

/// A row on a Gloss menu's panel for its [states]: clear at rest, a pale
/// glazed plate under the pointer or the keys, pressed into a well under a
/// press. Menus, the menubar and the split key's list draw their rows with
/// it.
class GlossMenuRow extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// A row reading [label].
  const GlossMenuRow({
    super.key,
    required this.label,
    required this.states,
    this.icon,
    this.trailing,
    this.isDestructiveAction = false,
    this.checked = false,
    this.style,
  });

  /// What it says.
  final Widget label;

  /// Its states: hovered or focused lights it, pressed sinks it.
  final Set<WidgetState> states;

  /// Its glyph: an [Icon] (sized and coloured by the row), an SVG, a painted
  /// mark.
  final Widget? icon;

  /// At its end: a shortcut's words, a chevron to a submenu.
  final Widget? trailing;

  /// Whether its text takes the danger text colour.
  final bool isDestructiveAction;

  /// Whether it is ticked (a menu of options).
  final bool checked;

  /// This row's own style, over [GlossThemeData.menuRowStyle] and [GlossThemeData.menuStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([
      style,
      GlossTheme.of(context).menuRowStyle,
      GlossTheme.of(context).menuStyle,
    ], const {}),
    _buildPart,
    decorate: false,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([
      style,
      theme.menuRowStyle,
      theme.menuStyle,
    ], states);
    final disabled = states.contains(WidgetState.disabled);
    final ink =
        layered.foregroundColor ??
        (disabled
            ? c.textDisabled
            : isDestructiveAction
            ? c.danger
            : checked
            ? c.jadeText
            : c.text);
    final focused = !disabled && states.contains(WidgetState.focused);
    var plate = glossRowPlate(
      c,
      highlighted:
          focused || (!disabled && states.contains(WidgetState.hovered)),
      pressed: states.contains(WidgetState.pressed),
      radius:
          glossCorner(GlossTheme.of(context), RawCorner.medium) -
          glossPanelInset,
    );
    // An app's corners for the rows, drawn concentric inside the panel as
    // Gloss's own are.
    plate = plate.copyWith(
      corners: glossCornersInset(
        glossCornersOf(
          theme,
          layered,
          RawCorner.medium,
          Directionality.of(context),
        ),
        glossPanelInset,
      ),
    );
    if (layered.backgroundColor != null) {
      plate = plate.glazed(layered.backgroundColor!);
    }
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: layered.minimumSize?.height ?? theme.controlHeight - 4,
      ),
      child: AnimatedGlossSurface(
        // The lit plate alone: no streak of light across the row.
        decoration: plate.copyWith(foreground: ink),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: GlossSpacing.medium,
            vertical: GlossSpacing.tight,
          ),
          child: Row(
            children: [
              if (icon != null) ...[
                IconTheme.merge(
                  data: IconThemeData(size: layered.iconSize ?? 18, color: ink),
                  child: icon!,
                ),
                const SizedBox(width: GlossSpacing.medium),
              ],
              Expanded(
                child: RawCapCenter(
                  capHeightFactor: glossCapHeightFactor,
                  child: glossContent(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.body
                        .copyWith(color: ink)
                        .merge(layered.textStyle),
                  ),
                ),
              ),
              if (checked) ...[
                const SizedBox(width: GlossSpacing.medium),
                SizedBox.square(
                  dimension: 16,
                  child: CustomPaint(painter: _TickPainter(ink)),
                ),
              ],
              if (trailing != null) ...[
                const SizedBox(width: GlossSpacing.large),
                DefaultTextStyle(
                  style: theme.textTheme.secondary.copyWith(
                    color: disabled ? c.textDisabled : c.textSecondary,
                  ),
                  child: IconTheme.merge(
                    data: IconThemeData(size: 16, color: c.textSecondary),
                    child: trailing!,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Object?>('label', label))
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(FlagProperty('checked', value: checked, ifTrue: 'checked'));
  }
}

class _TickPainter extends CustomPainter {
  _TickPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.18, w * 0.52)
        ..lineTo(w * 0.42, w * 0.74)
        ..lineTo(w * 0.84, w * 0.28),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_TickPainter old) => old.color != color;
}

/// The raised porcelain panel a menu's rows stand on, scrolling past
/// [maxHeight]; as wide as its widest row, at least [minWidth].
class GlossMenuPanel extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// Instance style over [GlossThemeData.menuPanelStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final GlossStyle? style;

  /// A panel of [children] (rows).
  const GlossMenuPanel({
    this.style,
    super.key,
    required this.children,
    this.maxHeight = 360,
    this.minWidth = 200,
  });

  /// The rows.
  final List<Widget> children;

  /// The tallest it grows before it scrolls.
  final double maxHeight;

  /// The narrowest it is.
  final double minWidth;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).menuPanelStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final c = GlossTheme.of(context).colors;
    return GlossSurface(
      decoration: glossPanelDecoration(
        c,
        radius: glossCorner(GlossTheme.of(context), RawCorner.medium),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: minWidth, maxHeight: maxHeight),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(glossPanelInset),
          child: IntrinsicWidth(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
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
      ..add(IntProperty('children', children.length))
      ..add(DoubleProperty('maxHeight', maxHeight));
  }
}

/// A panel's way in and out: it fades, and settles 6 px toward its anchor
/// as it opens.
Widget glossPanelArrival(RawPopoverInfo info, Widget child) =>
    _arrival(info.animation, info.side, child);

// A panel's or a tip's arrival, by [animation], from [side] of its anchor.
Widget _arrival(
  Animation<double> animation,
  RawPopoverSide side,
  Widget child,
) {
  final shown = animation.drive(
    Animatable<double>.fromCallback((v) => v.clamp(0.0, 1.0)),
  );
  final toward = switch (side) {
    RawPopoverSide.below => const Offset(0, -6),
    RawPopoverSide.above => const Offset(0, 6),
    RawPopoverSide.start => const Offset(6, 0),
    RawPopoverSide.end => const Offset(-6, 0),
  };
  return FadeTransition(
    opacity: shown,
    child: AnimatedBuilder(
      animation: animation,
      builder: (context, child) => Transform.translate(
        offset: toward * (1 - animation.value),
        child: child,
      ),
      child: child,
    ),
  );
}

/// The rows of an open menu: the pointer's row is the keys' row, and a
/// press closes the menu before the row's action.
class GlossMenuList extends StatefulWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// The rows for [items], closing through [close].
  const GlossMenuList({
    super.key,
    required this.items,
    required this.close,
    this.maxHeight = 360,
    this.style,
  });

  /// The rows.
  final List<GlossMenuItem> items;

  /// Closes the menu.
  final VoidCallback close;

  /// The tallest the panel grows.
  final double maxHeight;

  /// The rows' style.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final GlossStyle? style;

  @override
  State<GlossMenuList> createState() => _GlossMenuListState();
}

class _GlossMenuListState extends State<GlossMenuList> {
  late List<FocusNode> _nodes = _make();

  List<FocusNode> _make() => [
    for (final item in widget.items)
      FocusNode(debugLabel: 'GlossMenu ${item.label}'),
  ];

  @override
  void didUpdateWidget(GlossMenuList old) {
    super.didUpdateWidget(old);
    if (old.items.length != widget.items.length) {
      for (final node in _nodes) {
        node.dispose();
      }
      _nodes = _make();
    }
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GlossMenuPanel(
    maxHeight: widget.maxHeight,
    style: GlossTheme.of(context).menuListStyle,
    children: [
      for (final (i, item) in widget.items.indexed)
        MouseRegion(
          onEnter: item.onPressed == null
              ? null
              : (_) => _nodes[i].requestFocus(),
          child: RawButton(
            focusNode: _nodes[i],
            onPressed: item.onPressed == null
                ? null
                : () {
                    widget.close();
                    item.onPressed!();
                  },
            semanticLabel: item.spokenLabel,
            builder: (context, states, _) => GlossMenuRow(
              label: item.label,
              states: states,
              icon: item.leading ?? item.icon,
              isDestructiveAction: item.isDestructiveAction,
              style: GlossStyle.layered([
                widget.style,
                GlossTheme.of(context).menuListStyle,
              ]),
              trailing: item.shortcut == null ? null : Text(item.shortcut!),
            ),
          ),
        ),
    ],
  );
}

/// A menu: [builder]'s key opens a porcelain panel of [items] under it.
/// Down on the key opens it too; Up and Down move through the rows, Home
/// and End go to the ends, Escape closes it and gives the key its focus
/// back.
///
/// ```dart
/// GlossMenu(items: [GlossMenuItem(label: Text('Share'), onPressed: () {})], builder: (context, toggle, open) => GlossButton(child: Text('More'), onPressed: toggle))
/// ```
class GlossMenu extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// A menu of [items] opened by [builder]'s key.
  const GlossMenu({
    super.key,
    required this.items,
    required this.builder,
    this.semanticLabel,
    this.alignEnd = false,
    this.style,
  });

  /// The rows.
  final List<GlossMenuItem> items;

  /// The key that opens it: call `toggle` on its press; `open` says
  /// whether the menu shows.
  final Widget Function(BuildContext context, VoidCallback toggle, bool open)
  builder;

  /// What a screen reader calls the menu.
  final String? semanticLabel;

  /// Whether the panel lines up with the key's end rather than its start
  /// (a menu from a key at a bar's end).
  final bool alignEnd;

  /// The rows' own style, over [GlossThemeData.menuStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: GlossTheme.of(context).motion.panelSpring.dampingRatio,
      stiffness: GlossTheme.of(context).motion.panelSpring.stiffness,
    ),
    arrowKeyNavigation: true,
    semanticLabel: semanticLabel,
    placement: RawPopoverPlacement(
      align: alignEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
      gap: GlossSpacing.small,
      margin: GlossSpacing.small,
      matchAnchorWidth: false,
    ),
    anchorBuilder: (context, anchor) => Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: (node, event) {
        if (event is! KeyDownEvent ||
            event.logicalKey != LogicalKeyboardKey.arrowDown ||
            anchor.isOpen) {
          return KeyEventResult.ignored;
        }
        anchor.open();
        return KeyEventResult.handled;
      },
      child: builder(context, anchor.toggle, anchor.isOpen),
    ),
    overlayBuilder: (context, info) => glossPanelArrival(
      info,
      GlossMenuList(
        items: items,
        close: info.close,
        maxHeight: info.maxSize.height.clamp(120.0, 360.0),
        style: style,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(FlagProperty('alignEnd', value: alignEnd, ifTrue: 'end'));
  }
}

/// A popover: [builder]'s key opens a porcelain panel of [content] beside
/// it, for a few controls or words that belong to the key (share, a quick
/// edit). Focus goes in and stays in until it closes; Escape or a press
/// outside closes it.
///
/// ```dart
/// GlossPopover(builder: (context, toggle, open) => GlossButton(child: Text('Share'), onPressed: toggle), content: (context, close) => const Text('Share this recipe'))
/// ```
class GlossPopover extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// A popover opened by [builder]'s key.
  const GlossPopover({
    super.key,
    required this.builder,
    required this.content,
    this.side = RawPopoverSide.below,
    this.width = 280,
    this.semanticLabel,
    this.style,
  });

  /// The key that opens it.
  final Widget Function(BuildContext context, VoidCallback toggle, bool open)
  builder;

  /// What it holds; `close` closes it.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// The side it prefers.
  final RawPopoverSide side;

  /// Its width.
  final double width;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its own style, over [GlossThemeData.popoverStyle].
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: GlossTheme.of(context).motion.panelSpring.dampingRatio,
      stiffness: GlossTheme.of(context).motion.panelSpring.stiffness,
    ),
    semanticLabel: semanticLabel,
    placement: RawPopoverPlacement(
      side: side,
      gap: GlossSpacing.small,
      margin: GlossSpacing.small,
      matchAnchorWidth: false,
    ),
    anchorBuilder: (context, anchor) =>
        builder(context, anchor.toggle, anchor.isOpen),
    overlayBuilder: (context, info) => glossPanelArrival(
      info,
      _Card(
        width: width,
        style: style,
        styleOf: (t) => t.popoverStyle,
        child: Builder(builder: (context) => content(context, info.close)),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RawPopoverSide>('side', side))
      ..add(DoubleProperty('width', width));
  }
}

/// A hover card: a pointer resting on [child], or the keys' focus on it,
/// raises a porcelain panel of [content] beside it after a moment: a
/// preview of what a link or a name leads to. A long press opens it on a
/// touch screen.
///
/// ```dart
/// GlossHoverCard(content: (context) => const Text('Noa Ferreira, 42 recipes'), child: const Text('Noa'))
/// ```
class GlossHoverCard extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// A hover card over [child].
  const GlossHoverCard({
    super.key,
    required this.child,
    required this.content,
    this.width = 280,
    this.semanticLabel,
    this.style,
  });

  /// What the pointer rests on.
  final Widget child;

  /// What the card holds.
  final WidgetBuilder content;

  /// Its width.
  final double width;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its own style, over [GlossThemeData.popoverStyle].
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: GlossTheme.of(context).motion.panelSpring.dampingRatio,
      stiffness: GlossTheme.of(context).motion.panelSpring.stiffness,
    ),
    trigger: RawPopoverTrigger.hover,
    focusOnOpen: false,
    semanticLabel: semanticLabel,
    placement: const RawPopoverPlacement(
      gap: GlossSpacing.small,
      margin: GlossSpacing.small,
      matchAnchorWidth: false,
    ),
    anchorBuilder: (context, anchor) => child,
    overlayBuilder: (context, info) => glossPanelArrival(
      info,
      _Card(
        width: width,
        style: style,
        styleOf: (t) => GlossStyle.layered([t.hoverCardStyle, t.popoverStyle]),
        child: Builder(builder: content),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('width', width));
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.width,
    required this.style,
    required this.styleOf,
    required this.child,
  });

  final double width;
  final GlossStyle? style;
  final GlossStyle? Function(GlossThemeData theme) styleOf;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, styleOf(theme)], const {});
    var face =
        glossPanelDecoration(
          c,
          radius: glossCorner(GlossTheme.of(context), RawCorner.medium),
        ).copyWith(
          shape: glossMould(layered, theme),
          side: layered.side,
          depth: layered.depth,
          shadows: layered.shadows,
          corners: glossCornersOf(
            theme,
            layered,
            RawCorner.medium,
            Directionality.of(context),
          ),
        );
    if (layered.backgroundColor != null) {
      face = face.glazed(layered.backgroundColor!);
    }
    return ConstrainedBox(
      constraints: glossConstraints(layered),
      child: SizedBox(
        width: width,
        child: GlossSurface(
          decoration: face.copyWith(
            foreground: layered.foregroundColor ?? c.text,
          ),
          child: GlossGroundScope(
            ground: GlossGround.glaze,
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  const EdgeInsets.all(GlossSpacing.regular),
              child: DefaultTextStyle.merge(
                style: theme.textTheme.body.merge(layered.textStyle),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A tooltip: a pointer resting on [child], the keys' focus on it or a
/// long press shows [message] on a small smoke-gel capsule over it. Escape
/// hides it; the pointer may move onto it and it stays.
///
/// Built on Flutter's RawTooltip, with ui_core's RawTooltipFocusTrigger (it
/// shows on the keyboard's focus) and RawTooltipPlacement (above [child],
/// below where there is no space); the capsule arrives as Gloss's panels do.
///
/// ```dart
/// GlossTooltip(message: 'Add to week', child: Icon(LucideIcons.calendarPlus))
/// ```
class GlossTooltip extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// A tooltip saying [message] over [child].
  const GlossTooltip({
    super.key,
    this.message,
    this.richMessage,
    required this.child,
    this.style,
  }) : assert((message == null) != (richMessage == null));

  /// What it says.
  final String? message;

  /// Styled tooltip content with a plain-text accessibility equivalent.
  final InlineSpan? richMessage;

  /// What it explains.
  final Widget child;

  /// Its own style, over [GlossThemeData.tooltipStyle].
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => RawTooltipPlacement(
    placement: const RawPopoverPlacement(
      side: RawPopoverSide.above,
      align: RawPopoverAlign.center,
      gap: 6,
      margin: GlossSpacing.small,
      matchAnchorWidth: false,
    ),
    builder: (context, positionDelegate) => MergeSemantics(
      // One node for the control and its tip, as the published tooltip
      // made: a screen reader hears the tip with the control. RawTooltip's
      // own tooltip semantics do not merge, and went to the node above.
      child: RawTooltip(
        semanticsTooltip: message ?? richMessage!.toPlainText(),
        hoverDelay: const Duration(milliseconds: 500),
        dismissDelay: const Duration(milliseconds: 80),
        positionDelegate: positionDelegate,
        // The capsule settles toward the side it took: above, until it has
        // been laid out once.
        tooltipBuilder: (context, animation) => _arrival(
          animation,
          RawTooltipPlacement.sideOf(context) ?? RawPopoverSide.above,
          _Smoke(
            message: richMessage ?? TextSpan(text: message),
            style: style,
          ),
        ),
        child: RawTooltipFocusTrigger(child: child),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('message', message));
  }
}

/// The tooltip's capsule: dark tinted gel in light mode and night, its text
/// white, the top light's sheen across it.
class _Smoke extends StatelessWidget {
  const _Smoke({required this.message, required this.style});

  final InlineSpan message;
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tooltipStyle], const {});
    final light = c.brightness == Brightness.light;
    var face = GlossSurfaceDecoration(
      top: light ? const Color(0xF2505A64) : const Color(0xF25E6872),
      middle: light ? const Color(0xF2363E46) : const Color(0xF2434B53),
      bottom: light ? const Color(0xF22B3238) : const Color(0xF2383F46),
      edge: light ? const Color(0xFF1C2227) : const Color(0xFF15191D),
      glow: const Color(0x33FFFFFF),
      foreground: const Color(0xFFF7F9FA),
      lens: 0.6,
      lift: 0.6,
      radius: glossCorner(theme, RawCorner.small, 10),
      shape: glossMould(layered, theme),
      side: layered.side,
      depth: layered.depth,
      shadows: layered.shadows,
      corners: glossCornersOf(
        theme,
        layered,
        RawCorner.small,
        Directionality.of(context),
      ),
    );
    if (layered.backgroundColor != null) {
      face = face.glazed(layered.backgroundColor!);
    }
    return ConstrainedBox(
      constraints: glossConstraints(
        layered,
        maximum: const Size(260, double.infinity),
      ),
      child: GlossSurface(
        decoration: face,
        child: Padding(
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsets.symmetric(
                horizontal: GlossSpacing.small + GlossMetrics.borderPadding,
                vertical: GlossSpacing.tight + GlossMetrics.borderPadding,
              ),
          child: Text.rich(
            message,
            style: theme.textTheme.caption
                .copyWith(
                  color: layered.foregroundColor ?? face.foreground,
                  fontWeight: FontWeight.w500,
                )
                .merge(layered.textStyle),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tour
// ---------------------------------------------------------------------------

/// One step of a [GlossTour]: the part it points at and what its card says.
@immutable
class GlossTourStep {
  /// A step pointing at [target]; with none its card stands in the middle of
  /// the screen (a welcome, a last word).
  const GlossTourStep({
    this.target,
    required this.title,
    required this.body,
    this.media,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of the part the step points at; null: no part.
  final GlobalKey? target;

  /// What the step is about: its card's title, and the name a screen reader
  /// hears with the step's place ("Search, Step 1 of 3").
  final String title;

  /// What the card says.
  final String body;

  /// A picture over the title; null: none.
  final Widget? media;

  /// The side of the target the card stands on; it flips to the other side
  /// when that one lacks room.
  final RawPopoverSide side;

  /// Whether the target takes pointers through the spotlight.
  final bool targetInteractive;
}

/// A tour: walks a person through a screen a step at a time, each part it points at lifted out of the dim in a spotlight and a
/// porcelain card beside it, the popover's, with the step's place, its title
/// and words, and Skip, Back and Next as Gloss's text, pearl and jade keys.
///
/// [step] is the step shown, null for none: the page holds it, as a tab
/// bar's index. Next moves on and finishes on the last step ([onFinish]),
/// Back returns a step, Skip or Escape ends the tour early ([onSkip]); each
/// calls [onStepChanged] with the step to show, null when it ends. The
/// target is scrolled into view and followed through scrolls and resizes;
/// the card stands beside it on [GlossTourStep.side], flipping when that
/// side lacks room, mirrored right to left. Focus moves into the card on
/// Next, Tab stays inside it, and returns to where it was when the tour
/// ends; each step is announced with its title and its place, and the
/// screen behind is hidden from a screen reader.
///
/// ```dart
/// GlossTour(steps: [GlossTourStep(target: searchKey, title: 'Search', body: 'Find any task by its words.')], step: step, onStepChanged: (s) => setState(() => step = s), child: page)
/// ```
class GlossTour extends StatelessWidget {
  /// A tour of [child] through [steps], at [step].
  const GlossTour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    required this.child,
    this.onFinish,
    this.onSkip,
  });

  /// The steps, in order.
  final List<GlossTourStep> steps;

  /// The step shown; null: no tour.
  final int? step;

  /// Called with the step to show next; null when the tour ends.
  final ValueChanged<int?> onStepChanged;

  /// Called when Done ends the tour on its last step.
  final VoidCallback? onFinish;

  /// Called when Skip or Escape ends the tour early.
  final VoidCallback? onSkip;

  /// The screen the tour walks.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.title,
            placement: RawPopoverPlacement(
              side: s.side,
              gap: GlossSpacing.small,
              margin: GlossSpacing.small,
            ),
            padding: const EdgeInsets.all(GlossSpacing.small),
            radius: glossCorner(theme, RawCorner.medium),
            targetInteractive: s.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      barrierBuilder: (context, hole, radius) =>
          RawTourBarrier(hole: hole, radius: radius, color: c.scrim),
      cardBuilder: (context, tour) =>
          _TourCard(step: steps[tour.step], tour: tour),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<GlossTourStep>('steps', steps))
      ..add(IntProperty('step', step, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<int?>>.has(
          'onStepChanged',
          onStepChanged,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onFinish', onFinish))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onSkip', onSkip));
  }
}

// The widest a tour's card stands.
const double _tourWidth = 320;

// A step's card: the popover's porcelain panel holding the step's place, its
// title and words, and its keys.
class _TourCard extends StatelessWidget {
  const _TourCard({required this.step, required this.tour});

  final GlossTourStep step;
  final RawTourDetails tour;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // In a short window the words scroll, the buttons stay in view.
        Flexible(
          child: SingleChildScrollView(
            // Each step starts at its top.
            key: ValueKey(tour.step),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  tour.stepLabel,
                  style: theme.textTheme.caption.copyWith(
                    color: c.textSecondary,
                  ),
                ),
                const SizedBox(height: GlossSpacing.tight),
                if (step.media case final media?) ...[
                  media,
                  const SizedBox(height: GlossSpacing.small),
                ],
                Semantics(
                  header: true,
                  child: Text(
                    step.title,
                    style: theme.textTheme.title.copyWith(color: c.text),
                  ),
                ),
                const SizedBox(height: GlossSpacing.tight),
                Text(
                  step.body,
                  style: theme.textTheme.body.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: GlossSpacing.regular),
        // Skip (not on the last step), Back (from the second), and Next or
        // Done, which takes the first focus. Keyed, so the focus stays on
        // Next as Back appears before it.
        Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: GlossSpacing.small,
          runSpacing: GlossSpacing.small,
          children: [
            if (!tour.isLast)
              GlossButton.text(
                key: const ValueKey('skip'),
                onPressed: tour.skip,
                child: Text(words.tourSkipButtonLabel),
              ),
            if (tour.back case final back?)
              GlossButton(
                key: const ValueKey('back'),
                onPressed: back,
                child: Text(words.backButtonTooltip),
              ),
            GlossButton.filled(
              key: const ValueKey('next'),
              autofocus: true,
              onPressed: tour.next,
              child: Text(
                tour.isLast ? words.doneButtonLabel : words.tourNextButtonLabel,
              ),
            ),
          ],
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth < _tourWidth ? box.maxWidth : _tourWidth;
        return _Card(
          width: width,
          style: null,
          styleOf: (t) => t.popoverStyle,
          child: content,
        );
      },
    );
  }
}
