import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'badge.dart';
import 'common.dart';
import 'opening.dart';

/// An item of an [AntMenu]: a page, a submenu or a group with a title.
///
/// {@category Navigation}
@immutable
class AntMenuItem<T extends Object> {
  /// An item with [label] for the page [value], or with [children] a submenu.
  const AntMenuItem({
    required this.value,
    required this.label,
    this.icon,
    this.extra,
    this.danger = false,
    this.enabled = true,
    this.children,
  }) : isGroup = false;

  /// A title above [children].
  const AntMenuItem.group({
    required this.label,
    required List<AntMenuItem<T>> this.children,
  }) : value = null,
       icon = null,
       extra = null,
       danger = false,
       enabled = true,
       isGroup = true;

  /// The value it stands for.
  final T? value;

  /// The label.
  final String label;

  /// An icon before the label.
  final Widget? icon;

  /// What is at the end of the row, usually a number. While the menu is
  /// collapsed, an [AntBadge] is on the icon.
  final Widget? extra;

  /// Whether the item is destructive, such as deleting. It is then red.
  final bool danger;

  /// Whether it can be selected.
  final bool enabled;

  /// The items in the submenu or the group.
  final List<AntMenuItem<T>>? children;

  /// Whether it is a title above its [children].
  final bool isGroup;

  bool _holds(T? chosen) =>
      children?.any((child) => child.value == chosen || child._holds(chosen)) ??
      false;
}

/// Whether an [AntMenu] is at the side or at the top.
///
/// {@category Navigation}
enum AntMenuMode {
  /// At the side. A submenu opens below its item.
  inline,

  /// At the top. A submenu opens over the page.
  horizontal,
}

/// The navigation of an app, at the side or at the top.
///
/// On a phone, use an [AntTabBar].
///
/// ```dart
/// AntMenu<Place>(
///   items: const [
///     AntMenuItem(
///       value: Place.today,
///       label: 'Today',
///       icon: AntIcon(AntIcons.calendarOutlined),
///     ),
///     AntMenuItem(value: Place.projects, label: 'Projects'),
///   ],
///   value: place,
///   onChanged: (next) => setState(() => place = next),
/// )
/// ```
///
/// {@category Navigation}
class AntMenu<T extends Object> extends StatefulWidget {
  /// A menu with [items].
  const AntMenu({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.mode = AntMenuMode.inline,
    this._collapsed,
    this.dark,
    this.initiallyOpen,
    this.semanticLabel,
    this.style,
  });

  /// The items, in order.
  final List<AntMenuItem<T>> items;

  /// The value of the selected item; null for none.
  final T? value;

  /// Called with the value of the pressed item; null disables the items.
  final ValueChanged<T>? onChanged;

  /// Whether it is at the side or at the top.
  final AntMenuMode mode;

  final bool? _collapsed;

  /// Whether only the icons are shown, in a column 80 wide. A submenu then
  /// opens beside its item.
  ///
  /// When the constructor gets none, this is false, and the menu is collapsed
  /// when the [AntSider] around it is.
  bool get collapsed => _collapsed ?? false;

  /// Whether it has white text on a dark background. When null, it looks as the
  /// [AntSider] around it, or light without one.
  final bool? dark;

  /// The values of the submenus that are open at first; when null, those with
  /// [value] in them.
  final Set<T>? initiallyOpen;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [AntThemeData.menuStyle]. The text and the icon can differ
  /// for [WidgetState.selected].
  ///
  /// Uses only `backgroundColor`, that of the whole menu, `foregroundColor`,
  /// `textStyle`, `iconColor`, `iconSize` and `mouseCursor`.
  final AntStyle? style;

  @override
  State<AntMenu<T>> createState() => _AntMenuState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(EnumProperty<AntMenuMode>('mode', mode))
      ..add(FlagProperty('collapsed', value: _collapsed, ifTrue: 'collapsed'))
      ..add(FlagProperty('dark', value: dark, ifTrue: 'dark', ifFalse: 'light'))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _AntMenuState<T extends Object> extends State<AntMenu<T>> {
  late final Set<T> _open = {...?widget.initiallyOpen};

  @override
  void initState() {
    super.initState();
    if (widget.initiallyOpen == null) _openOver(widget.items);
  }

  @override
  void didUpdateWidget(AntMenu<T> old) {
    super.didUpdateWidget(old);
    // A place chosen elsewhere is not left hidden.
    if (old.value != widget.value) _openOver(widget.items);
  }

  void _openOver(List<AntMenuItem<T>> items) {
    for (final item in items) {
      if (!item._holds(widget.value)) continue;
      if (item.value case final value?) _open.add(value);
      _openOver(item.children!);
    }
  }

  void _toggle(T value) => setState(
    () => _open.contains(value) ? _open.remove(value) : _open.add(value),
  );

  List<AntStyle?> get _layers => [widget.style, AntTheme.of(context).menuStyle];

  bool get _dark => widget.dark ?? AntSideScope.maybeOf(context)?.dark ?? false;

  bool get _collapsed =>
      widget._collapsed ?? AntSideScope.maybeOf(context)?.collapsed ?? false;

  // What it stands on: the side's own ground, as dark as that says.
  Color get _ground {
    final c = AntTheme.of(context).colors;
    final side = widget.dark == null ? AntSideScope.maybeOf(context) : null;
    return RawStyleOf(_layers, const {}).backgroundColor ??
        side?.ground ??
        (_dark ? c.sider : c.container);
  }

  // The rows of [items], [depth] deep, those of closed names left out.
  List<Widget> _rows(List<AntMenuItem<T>> items, int depth) => [
    for (final (i, item) in items.indexed)
      if (item.isGroup) ...[
        // A name keeps as far from the row over it as two rows do.
        if (i > 0 && !_open.contains(items[i - 1].value))
          const SizedBox(height: 4),
        _GroupName(item.label, depth: depth, dark: _dark),
        ..._rows(item.children!, depth),
      ] else if (item.children == null)
        _MenuRow<T>(
          key: ValueKey(item.value),
          item: item,
          depth: depth,
          chosen: item.value == widget.value,
          dark: _dark,
          layers: _layers,
          onPressed: _press(item),
        )
      else ...[
        _MenuRow<T>(
          key: ValueKey(item.value),
          item: item,
          depth: depth,
          chosen: false,
          holds: item._holds(widget.value),
          isOpen: _open.contains(item.value),
          dark: _dark,
          layers: _layers,
          onPressed: item.enabled ? () => _toggle(item.value!) : null,
        ),
        AntUnfold(
          open: _open.contains(item.value),
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: ColoredBox(
              // On the usual deep blue it is 000C17.
              color: _dark
                  ? Color.alphaBlend(const Color(0x70000000), _ground)
                  : AntTheme.of(context).colors.fillQuaternary,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ..._rows(item.children!, depth + 1),
                  const SizedBox(height: 4),
                ],
              ),
            ),
          ),
        ),
      ],
  ];

  VoidCallback? _press(AntMenuItem<T> item) {
    final change = widget.onChanged;
    final value = item.value;
    return change == null || !item.enabled || value == null
        ? null
        : () => change(value);
  }

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, _layers, const {});
    final c = part.colors;
    final flat = widget.mode == AntMenuMode.horizontal;
    final ground = _ground;
    final Widget body;
    if (flat) {
      body = SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final item in widget.items)
              for (final own in item.isGroup ? item.children! : [item])
                own.children == null
                    ? _BarItem<T>(
                        item: own,
                        chosen: own.value == widget.value,
                        dark: _dark,
                        layers: _layers,
                        onPressed: _press(own),
                      )
                    : _opener(own, flat: true),
          ],
        ),
      );
    } else if (_collapsed) {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, item) in widget.items.indexed) ...[
            if (item.isGroup) ...[
              if (i > 0) const SizedBox(height: 4),
              _GroupName(item.label, collapsed: true, dark: _dark),
            ],
            for (final own in item.isGroup ? item.children! : [item])
              own.children == null
                  ? _MenuRow<T>(
                      key: ValueKey(own.value),
                      item: own,
                      depth: 0,
                      collapsed: true,
                      chosen: own.value == widget.value,
                      dark: _dark,
                      layers: _layers,
                      onPressed: _press(own),
                    )
                  : _opener(own, flat: false),
          ],
          const SizedBox(height: 4),
        ],
      );
    } else {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [..._rows(widget.items, 0), const SizedBox(height: 4)],
      );
    }
    final menu = Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: RawRovingFocusGroup(
        orientation: flat ? Axis.horizontal : Axis.vertical,
        child: body,
      ),
    );
    return AnimatedContainer(
      duration: rawReduceMotionOf(context) ? Duration.zero : antSlow,
      curve: const Cubic(0.2, 0, 0, 1),
      width: !flat && _collapsed ? part.metrics.controlHeightLarge * 2 : null,
      decoration: BoxDecoration(color: ground),
      foregroundDecoration: BoxDecoration(
        border: flat && !_dark
            ? Border(bottom: BorderSide(color: c.split))
            : null,
      ),
      child: menu,
    );
  }

  // A name whose places open over the page.
  Widget _opener(AntMenuItem<T> item, {required bool flat}) => _Opener<T>(
    item: item,
    flat: flat,
    chosen: widget.value,
    dark: _dark,
    ground: _ground,
    layers: _layers,
    onChanged: widget.onChanged,
  );
}

class _GroupName extends StatelessWidget {
  const _GroupName(
    this.text, {
    this.depth = 0,
    this.collapsed = false,
    required this.dark,
  });

  final String text;
  final int depth;
  final bool collapsed, dark;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, const [], const {});
    return Semantics(
      header: true,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          collapsed
              ? 8
              : depth == 0
              ? part.metrics.base
              : part.metrics.xl,
          part.metrics.xs,
          collapsed ? 8 : part.metrics.base,
          part.metrics.xs,
        ),
        child: Text(
          text,
          maxLines: collapsed ? 1 : null,
          overflow: collapsed ? TextOverflow.ellipsis : null,
          style: part.type.base.copyWith(
            color: dark
                ? const Color.fromRGBO(255, 255, 255, 0.65)
                : part.colors.textTertiary,
          ),
        ),
      ),
    );
  }
}

// How a row of a menu is drawn in its states.
({Color ink, Color fill}) _tones(
  AntPart part, {
  required bool dark,
  required bool chosen,
  required bool holds,
  required bool danger,
  bool flat = false,
}) {
  final c = part.colors;
  const white = Color(0xFFFFFFFF);
  final tone = danger ? c.error : c.primary;
  if (dark) {
    final Color ink;
    if (part.isDisabled) {
      ink = const Color.fromRGBO(255, 255, 255, 0.25);
    } else if (chosen || holds) {
      ink = chosen ? c.onSolid : white;
    } else if (danger) {
      ink = part.isHovered ? c.error.hover : c.error.base;
    } else {
      ink = part.isHovered || part.isPressed
          ? white
          : const Color.fromRGBO(255, 255, 255, 0.65);
    }
    return (
      ink: ink,
      fill: chosen || danger && part.isPressed && !part.isDisabled
          ? tone.base
          : tone.base.withValues(alpha: 0),
    );
  }
  final Color ink;
  if (part.isDisabled) {
    ink = c.textQuaternary;
  } else if (danger) {
    ink = c.error.base;
  } else if (chosen || holds || flat && part.isHovered) {
    ink = c.primary.base;
  } else {
    ink = c.text;
  }
  final Color fill;
  if (flat || part.isDisabled) {
    fill = c.fillSecondary.withValues(alpha: 0);
  } else if (chosen || part.isPressed) {
    fill = tone.bg;
  } else {
    fill = c.fillSecondary.withValues(alpha: part.isHovered ? null : 0);
  }
  return (ink: ink, fill: fill);
}

// One row down the side.
class _MenuRow<T extends Object> extends StatefulWidget {
  const _MenuRow({
    super.key,
    required this.item,
    required this.depth,
    required this.chosen,
    this.holds = false,
    this.isOpen,
    this.collapsed = false,
    this.beside = false,
    this.inPopup = false,
    required this.dark,
    required this.layers,
    required this.onPressed,
    this.onKeyEvent,
  });

  final AntMenuItem<T> item;
  final int depth;

  // Whether it shows, or holds the place that does.
  final bool chosen, holds;

  // Whether its places show; null for a place.
  final bool? isOpen;
  final bool collapsed;

  // Whether its places open beside it, and not under it.
  final bool beside;

  // Whether it stands in a list over the page.
  final bool inPopup;
  final bool dark;
  final List<AntStyle?> layers;
  final VoidCallback? onPressed;
  final FocusOnKeyEventCallback? onKeyEvent;

  @override
  State<_MenuRow<T>> createState() => _MenuRowState<T>();
}

class _MenuRowState<T extends Object> extends State<_MenuRow<T>> {
  final FocusNode _focus = FocusNode(debugLabel: 'AntMenuItem');

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return RawRovingFocusItem(
      focusNode: _focus,
      enabled: widget.onPressed != null,
      selected: widget.chosen,
      child: RawButton(
        focusNode: _focus,
        onPressed: widget.onPressed,
        expanded: widget.isOpen,
        selected: widget.chosen,
        semanticSelected: widget.isOpen == null ? widget.chosen : null,
        semanticLabel: widget.collapsed
            ? [item.label, ?antBadgeWords(context, item.extra)].join(', ')
            : null,
        excludeSemantics: widget.collapsed,
        onKeyEvent: widget.onKeyEvent,
        mouseCursor: AntPart.cursor(
          widget.layers,
          enabled: widget.onPressed != null,
        ),
        builder: (context, states, _) {
          final part = AntPart(
            context,
            [antItemStyle(antInnerStyle(widget.layers))],
            {...states, if (widget.chosen) WidgetState.selected},
          );
          final tones = _tones(
            part,
            dark: widget.dark,
            chosen: widget.chosen,
            holds: widget.holds,
            danger: item.danger,
          );
          final ink = part.ink(tones.ink);
          final sign = part.look.iconSize ?? part.type.base.fontSize!;
          final height = part.metrics.controlHeightLarge;
          final open = widget.isOpen;
          final icon = item.icon;
          final Widget body;
          if (widget.collapsed) {
            body = Center(
              child: IconTheme.merge(
                data: IconThemeData(size: part.type.large.fontSize),
                child: antBadged(
                  icon ??
                      Text(
                        item.label.characters.first,
                        style: TextStyle(fontSize: part.type.large.fontSize),
                      ),
                  item.extra,
                ),
              ),
            );
          } else {
            body = Row(
              children: [
                if (icon != null) ...[icon, const SizedBox(width: 10)],
                Expanded(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (item.extra case final extra?)
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: part.metrics.base,
                    ),
                    child: DefaultTextStyle.merge(
                      style: TextStyle(
                        color: widget.dark
                            ? const Color.fromRGBO(255, 255, 255, 0.65)
                            : part.colors.textTertiary,
                      ),
                      child: extra,
                    ),
                  ),
                if (open != null) ...[
                  const SizedBox(width: 8),
                  widget.beside
                      ? const RotatedBox(
                          quarterTurns: 3,
                          child: _Fold(open: false),
                        )
                      : _Fold(open: open),
                ],
              ],
            );
          }
          return Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
            child: AntPressable(
              minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
              child: part.surface(
                AntFace(fill: tones.fill, radius: part.corners.lg),
                duration: antSlow,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: height),
                  child: Padding(
                    padding: widget.collapsed
                        ? EdgeInsets.zero
                        : EdgeInsetsDirectional.only(
                            start: widget.beside || widget.inPopup
                                ? part.metrics.base
                                : 24.0 * (widget.depth + 1),
                            end: part.metrics.base,
                          ),
                    child: AntWords(
                      style: part.text(part.type.base, ink),
                      icon: part.iconInk(ink),
                      iconSize: sign,
                      duration: antSlow,
                      child: body,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// The small arrow of a name with places under it: it points down, and up while
// they show.
class _Fold extends StatelessWidget {
  const _Fold({required this.open});

  final bool open;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: open ? 1 : 0),
    duration: rawReduceMotionOf(context) ? Duration.zero : antSlow,
    curve: antEaseInOut,
    builder: (context, t, _) => CustomPaint(
      size: const Size.square(10),
      painter: _FoldPainter(
        t,
        IconTheme.of(context).color!,
        rtl: Directionality.of(context) == TextDirection.rtl,
      ),
    ),
  );
}

class _FoldPainter extends CustomPainter {
  const _FoldPainter(this.turn, this.color, {required this.rtl});

  final double turn;
  final Color color;
  final bool rtl;

  // Two bars that turn round a point at the start of the arrow's place.
  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 10;
    final angle = (2 * turn - 1) * math.pi / 4;
    canvas
      ..translate((rtl ? 7 : 3) * k, size.height / 2 + (0.75 - 2 * turn) * k)
      ..scale(k);
    for (final side in const [1.0, -1.0]) {
      canvas
        ..save()
        ..translate(side * 2.5 * math.cos(angle), 2.5 * math.sin(angle))
        ..rotate(side * angle)
        ..drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-3, -0.75, 6, 1.5),
            const Radius.circular(0.75),
          ),
          Paint()..color = color,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_FoldPainter old) =>
      old.turn != turn || old.color != color || old.rtl != rtl;
}

// One place along the top.
class _BarItem<T extends Object> extends StatefulWidget {
  const _BarItem({
    required this.item,
    required this.chosen,
    this.isOpen,
    required this.dark,
    required this.layers,
    required this.onPressed,
    this.onKeyEvent,
  });

  final AntMenuItem<T> item;
  final bool chosen, dark;
  final bool? isOpen;
  final List<AntStyle?> layers;
  final VoidCallback? onPressed;
  final FocusOnKeyEventCallback? onKeyEvent;

  @override
  State<_BarItem<T>> createState() => _BarItemState<T>();
}

class _BarItemState<T extends Object> extends State<_BarItem<T>> {
  final FocusNode _focus = FocusNode(debugLabel: 'AntMenuItem');

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawRovingFocusItem(
    focusNode: _focus,
    enabled: widget.onPressed != null,
    selected: widget.chosen,
    child: RawButton(
      focusNode: _focus,
      onPressed: widget.onPressed,
      expanded: widget.isOpen,
      selected: widget.chosen,
      semanticSelected: widget.isOpen == null ? widget.chosen : null,
      onKeyEvent: widget.onKeyEvent,
      mouseCursor: AntPart.cursor(
        widget.layers,
        enabled: widget.onPressed != null,
      ),
      builder: (context, states, _) {
        final part = AntPart(
          context,
          [antItemStyle(antInnerStyle(widget.layers))],
          {
            ...states,
            if (widget.chosen) WidgetState.selected,
            if (widget.isOpen ?? false) WidgetState.hovered,
          },
        );
        final tones = _tones(
          part,
          dark: widget.dark,
          chosen: widget.chosen,
          holds: false,
          danger: widget.item.danger,
          flat: true,
        );
        final ink = part.ink(tones.ink);
        final lit =
            !widget.dark &&
            !part.isDisabled &&
            (widget.chosen || part.isHovered);
        final still = rawReduceMotionOf(context);
        final tone = widget.item.danger
            ? part.colors.error
            : part.colors.primary;
        return part.surface(
          AntFace(fill: tones.fill, radius: 0, focusGap: -3),
          duration: antSlow,
          child: Stack(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: part.metrics.base),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: part.metrics.controlHeightLarge * 1.15,
                  ),
                  child: Center(
                    widthFactor: 1,
                    child: AntWords(
                      style: part.text(part.type.base, ink),
                      icon: part.iconInk(ink),
                      iconSize: part.look.iconSize,
                      duration: antSlow,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 10,
                        children: [
                          ?widget.item.icon,
                          Text(widget.item.label),
                          ?widget.item.extra,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: part.metrics.base,
                right: part.metrics.base,
                bottom: 0,
                height: 2,
                child: AnimatedContainer(
                  duration: still ? Duration.zero : antSlow,
                  curve: antEaseInOut,
                  color: tone.base.withValues(alpha: lit ? null : 0),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

// A name whose places open over the page: below it along the top, beside it in
// a column of icons.
class _Opener<T extends Object> extends StatefulWidget {
  const _Opener({
    required this.item,
    required this.flat,
    this.inPopup = false,
    required this.chosen,
    required this.dark,
    required this.ground,
    required this.layers,
    required this.onChanged,
  });

  final AntMenuItem<T> item;
  final bool flat, inPopup, dark;

  // What a dark one's places stand on, too.
  final Color ground;
  final T? chosen;
  final List<AntStyle?> layers;
  final ValueChanged<T>? onChanged;

  @override
  State<_Opener<T>> createState() => _OpenerState<T>();
}

class _OpenerState<T extends Object> extends State<_Opener<T>> {
  final MenuController _menu = MenuController();

  KeyEventResult _key(KeyEvent event, {required bool inside}) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final ltr = Directionality.of(context) == TextDirection.ltr;
    final toward = widget.flat
        ? LogicalKeyboardKey.arrowDown
        : ltr
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowLeft;
    final back = ltr
        ? LogicalKeyboardKey.arrowLeft
        : LogicalKeyboardKey.arrowRight;
    if (!inside && event.logicalKey == toward) {
      _menu.open();
      return KeyEventResult.handled;
    }
    if (inside && !widget.flat && event.logicalKey == back) {
      _menu.close();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final holds = item._holds(widget.chosen);
    final can = item.enabled && widget.onChanged != null;
    return RawPopover(
      controller: _menu,
      motion: antPopoverMotion,
      arrowKeyNavigation: true,
      // Ant's own menu has no such key.
      typeToFind: false,
      semanticLabel: item.label,
      placement: RawPopoverPlacement(
        side: widget.flat ? RawPopoverSide.below : RawPopoverSide.end,
        gap: 8,
        margin: 8,
        matchAnchorWidth: false,
        maxWidth: 320,
      ),
      anchorBuilder: (context, anchor) => MouseRegion(
        onEnter: widget.inPopup && can ? (_) => anchor.open() : null,
        child: widget.flat
            ? _BarItem<T>(
                item: item,
                chosen: holds,
                isOpen: anchor.isOpen,
                dark: widget.dark,
                layers: widget.layers,
                onPressed: can ? anchor.toggle : null,
                onKeyEvent: (_, event) => _key(event, inside: false),
              )
            : _MenuRow<T>(
                item: item,
                depth: 0,
                chosen: !widget.inPopup && holds,
                holds: holds,
                isOpen: anchor.isOpen,
                collapsed: !widget.inPopup,
                beside: true,
                dark: widget.dark,
                layers: widget.layers,
                onPressed: can ? anchor.toggle : null,
                onKeyEvent: (_, event) => _key(event, inside: false),
              ),
      ),
      overlayBuilder: (context, info) => Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: (_, event) => _key(event, inside: true),
        child: AntFloating(
          info: info,
          layers: [antItemStyle(antInnerStyle(widget.layers))],
          fill: widget.dark ? widget.ground : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: 160,
              maxWidth: 320,
              maxHeight: info.maxSize.height,
            ),
            child: IntrinsicWidth(
              child: SingleChildScrollView(
                child: RawRovingFocusGroup(
                  orientation: Axis.vertical,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ..._rows(context, item.children!, info),
                      const SizedBox(height: 4),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _rows(
    BuildContext context,
    List<AntMenuItem<T>> items,
    RawPopoverInfo info,
  ) => [
    for (final item in items)
      if (item.isGroup) ...[
        _GroupName(item.label, dark: widget.dark),
        ..._rows(context, item.children!, info),
      ] else if (item.children != null)
        _Opener<T>(
          item: item,
          flat: false,
          inPopup: true,
          chosen: widget.chosen,
          dark: widget.dark,
          ground: widget.ground,
          layers: widget.layers,
          onChanged: (value) {
            info.closeFor(RawOpenChangeReason.itemPress);
            widget.onChanged?.call(value);
          },
        )
      else
        _MenuRow<T>(
          item: item,
          depth: 0,
          inPopup: true,
          chosen: item.value == widget.chosen,
          dark: widget.dark,
          layers: widget.layers,
          onPressed: widget.onChanged == null || !item.enabled
              ? null
              : () {
                  info.closeFor(RawOpenChangeReason.itemPress);
                  widget.onChanged!(item.value!);
                },
        ),
  ];
}
