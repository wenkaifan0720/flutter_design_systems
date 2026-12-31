/// Menus, popovers, hover cards, tooltips and the tour.
library;

import 'button.dart';
import 'parts/field_room.dart';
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
  /// A row [label] that calls [onPressed]; null disables it.
  const GlossMenuItem({
    required this.label,
    this.semanticLabel,
    this.leading,
    required this.onPressed,
    this.icon,
    this.checked,
    this.shortcut,
    this.isDestructiveAction = false,
  });

  /// What the row says.
  final Widget label;

  /// Whether it is the option in use, which shows a check mark; null when it
  /// isn't an option.
  final bool? checked;

  /// Custom leading adornment.
  final Widget? leading;

  /// The name for a screen reader, where the label isn't text.
  final String? semanticLabel;

  /// The name that is read aloud, and that typing finds.
  String get spokenLabel => semanticLabel ?? glossLabelText(label);

  /// Called when pressed, after the menu closes; null disables the row.
  final VoidCallback? onPressed;

  /// An icon before the label; an [Icon] takes the row's size and colour.
  final Widget? icon;

  /// Its keyboard shortcut, shown at the end (⌘D).
  final String? shortcut;

  /// Whether it destroys something, which makes its text red.
  final bool isDestructiveAction;
}

/// Paints a row of a menu for its [states].
class GlossMenuRow extends StatelessWidget {
  /// A [GlossStyle] from plain values.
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

  /// Its states: hovered, focused or pressed.
  final Set<WidgetState> states;

  /// An icon; an [Icon] takes the row's size and colour.
  final Widget? icon;

  /// What stands at its end: a shortcut, or the arrow of a submenu.
  final Widget? trailing;

  /// Whether its text is red.
  final bool isDestructiveAction;

  /// Whether it shows a check mark.
  final bool checked;

  /// Its style, over [GlossThemeData.menuRowStyle] and
  /// [GlossThemeData.menuStyle].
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
    final ink =
        layered.foregroundColor ??
        (disabled
            ? c.textDisabled
            : isDestructiveAction
            ? c.danger
            : checked
            ? glossJadeOn(c, plate)
            : c.text);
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
              if (checked) ...[
                const SizedBox(width: GlossSpacing.medium),
                SizedBox.square(
                  dimension: 16,
                  child: CustomPaint(painter: _TickPainter(ink)),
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

/// The panel of a menu: as wide as its widest row and at least [minWidth],
/// scrolling past [maxHeight].
class GlossMenuPanel extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.menuPanelStyle].
  final GlossStyle? style;

  /// A panel with the rows [children].
  const GlossMenuPanel({
    this.style,
    super.key,
    required this.children,
    this.maxHeight = 360,
    this.minWidth = 200,
  });

  /// The rows.
  final List<Widget> children;

  /// The height past which it scrolls.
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

/// Fades a panel in and moves it 6 px towards what opened it.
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

/// The rows of an open menu. The pointer and the keyboard share one highlighted
/// row.
class GlossMenuList extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// The rows for [items]; [close] closes the menu.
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

  /// The height past which it scrolls.
  final double maxHeight;

  /// The rows' style.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => GlossMenuPanel(
    maxHeight: maxHeight,
    style: GlossTheme.of(context).menuListStyle,
    children: [
      for (final item in items)
        RawMenuRow(
          onPressed: item.onPressed == null
              ? null
              : () {
                  close();
                  item.onPressed!();
                },
          semanticLabel: item.spokenLabel,
          checked: item.checked,
          builder: (context, states) => GlossMenuRow(
            label: item.label,
            states: states,
            checked: item.checked ?? false,
            icon: glossIconColumn(item.leading ?? item.icon, [
              for (final other in items) other.leading ?? other.icon,
            ]),
            isDestructiveAction: item.isDestructiveAction,
            style: GlossStyle.layered([
              style,
              GlossTheme.of(context).menuListStyle,
            ]),
            trailing: item.shortcut == null ? null : Text(item.shortcut!),
          ),
        ),
    ],
  );
}

/// A menu that opens below [builder]'s button. The arrow keys move through it,
/// and Escape closes it.
///
/// ```dart
/// GlossMenu(items: [GlossMenuItem(label: Text('Share'), onPressed: () {})], builder: (context, toggle, open) => GlossButton(child: Text('More'), onPressed: toggle))
/// ```
class GlossMenu extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A menu of [items] below [builder]'s button.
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

  /// Builds the button that opens it: call `toggle` when it is pressed. `open`
  /// says whether the menu is open.
  final Widget Function(BuildContext context, VoidCallback toggle, bool open)
  builder;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether it lines up with the button's end, as for one at the end of a bar.
  final bool alignEnd;

  /// Its style, over [GlossThemeData.menuStyle].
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

/// A panel with a few controls or some text beside [builder]'s button. The
/// focus stays inside until Escape or a press outside closes it.
///
/// ```dart
/// GlossPopover(builder: (context, toggle, open) => GlossButton(child: Text('Share'), onPressed: toggle), content: (context, close) => const Text('Share this recipe'))
/// ```
class GlossPopover extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A popover beside [builder]'s button.
  const GlossPopover({
    super.key,
    required this.builder,
    required this.content,
    this.side = RawPopoverSide.below,
    this.width = 280,
    this.semanticLabel,
    this.alignEnd = false,
    this.style,
  });

  /// Builds the button that opens it.
  final Widget Function(BuildContext context, VoidCallback toggle, bool open)
  builder;

  /// Builds the content; `close` closes the popover.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// The side it prefers.
  final RawPopoverSide side;

  /// Its width.
  final double width;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether it lines up with the button's end, as for one at the end of a
  /// page.
  final bool alignEnd;

  /// Its style, over [GlossThemeData.popoverStyle].
  ///
  /// Doesn't use `iconColor`, `edge`, `alignment`, `iconSize`, `mouseCursor`
  /// and `tapTargetSize`.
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
      align: alignEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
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
      ..add(DoubleProperty('width', width))
      ..add(FlagProperty('alignEnd', value: alignEnd, ifTrue: 'align end'));
  }
}

/// A preview that opens when the pointer rests on [child], when [child] has the
/// focus, or on a long press.
///
/// ```dart
/// GlossHoverCard(content: (context) => const Text('Noa Ferreira, 42 recipes'), child: const Text('Noa'))
/// ```
class GlossHoverCard extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A hover card for [child].
  const GlossHoverCard({
    super.key,
    required this.child,
    required this.content,
    this.width = 280,
    this.semanticLabel,
    this.style,
    this.controller,
  });

  /// The link or the widget it is a preview of.
  final Widget child;

  /// What the card holds.
  final WidgetBuilder content;

  /// Its width.
  final double width;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [GlossThemeData.popoverStyle].
  ///
  /// Doesn't use `iconColor`, `edge`, `alignment`, `iconSize`, `mouseCursor`
  /// and `tapTargetSize`.
  final GlossStyle? style;

  /// Opens and closes it from outside, as for a tap on a phone; null creates
  /// one.
  final MenuController? controller;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: GlossTheme.of(context).motion.panelSpring.dampingRatio,
      stiffness: GlossTheme.of(context).motion.panelSpring.stiffness,
    ),
    controller: controller,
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
            child: RawScrollingBody(
              childMayScroll: true,
              minChildHeight: glossFieldRoom(context),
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

/// A short text that shows when the pointer rests on [child], when [child] has
/// the focus, or on a long press. Escape hides it.
///
/// ```dart
/// GlossTooltip(message: 'Add to week', child: Icon(LucideIcons.calendarPlus))
/// ```
class GlossTooltip extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A tooltip [message] for [child].
  const GlossTooltip({
    super.key,
    this.message,
    this.richMessage,
    required this.child,
    this.style,
  }) : assert((message == null) != (richMessage == null));

  /// What it says.
  final String? message;

  /// Text in several styles, in place of [message].
  final InlineSpan? richMessage;

  /// What it explains.
  final Widget child;

  /// Its style, over [GlossThemeData.tooltipStyle].
  ///
  /// Doesn't use `iconColor`, `edge`, `alignment`, `iconSize`, `mouseCursor`
  /// and `tapTargetSize`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = message ?? richMessage!.toPlainText();
    // A toast's key stands over the app's navigator, with no overlay to show a
    // capsule in: a screen reader alone hears the words.
    if (Overlay.maybeOf(context) == null) {
      return RawTooltipSemantics(
        child: Semantics(tooltip: words, child: child),
      );
    }
    return _tip(words);
  }

  Widget _tip(String words) => RawTooltipPlacement(
    placement: const RawPopoverPlacement(
      side: RawPopoverSide.above,
      align: RawPopoverAlign.center,
      gap: 6,
      margin: GlossSpacing.small,
      matchAnchorWidth: false,
    ),
    builder: (context, positionDelegate) => RawTooltipSemantics(
      child: RawTooltip(
        semanticsTooltip: words,
        hoverDelay: const Duration(milliseconds: 500),
        dismissDelay: const Duration(milliseconds: 80),
        positionDelegate: positionDelegate,
        ignorePointer: richMessage == null,
        // The capsule settles toward the side it took: above, until it has
        // been laid out once.
        tooltipBuilder: (context, animation) => ExcludeSemantics(
          child: _arrival(
            animation,
            RawTooltipPlacement.sideOf(context) ?? RawPopoverSide.above,
            _Smoke(
              message: richMessage ?? TextSpan(text: message),
              style: style,
            ),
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

/// The tooltip's dark panel, the same in light and dark mode.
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

/// One step of a [GlossTour].
@immutable
class GlossTourStep {
  /// A step for [target], or in the middle of the screen without one.
  const GlossTourStep({
    this.target,
    required this.title,
    required this.body,
    this.media,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of the widget it is about; null for none.
  final GlobalKey? target;

  /// The step's title.
  final String title;

  /// What the card says.
  final String body;

  /// A picture above the title.
  final Widget? media;

  /// The side of the target the card stands on, where it has room.
  final RawPopoverSide side;

  /// Whether the target can be used during the step.
  final bool targetInteractive;
}

/// Shows people round a screen in steps: each highlights a widget and explains
/// it on a card with Skip, Back and Next.
///
/// Keep the current [step] yourself, null for none, and change it in
/// [onStepChanged]. The target scrolls into view, and the focus stays in the
/// card until the tour ends.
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

  /// The current step; null shows no tour.
  final int? step;

  /// Called with the step to show next; null when the tour ends.
  final ValueChanged<int?> onStepChanged;

  /// Called when the last step is finished.
  final VoidCallback? onFinish;

  /// Called when Skip or Escape ends it early.
  final VoidCallback? onSkip;

  /// The screen it shows.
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
      motion: RawMotion.spring(
        dampingRatio: theme.motion.panelSpring.dampingRatio,
        stiffness: theme.motion.panelSpring.stiffness,
      ),
      barrierBuilder: (context, hole, radius) =>
          RawTourBarrier(hole: hole, radius: radius, color: c.scrim),
      cardBuilder: (context, tour) => _arrival(
        tour.animation,
        tour.side ?? RawPopoverSide.below,
        _TourCard(step: steps[tour.step], tour: tour),
      ),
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
