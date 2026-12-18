import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../icons.dart';
import '../../localizations.dart';
import '../../parts/cap_label.dart';
import '../../parts/chosen.dart';
import '../../parts/corners.dart';
import '../../parts/field_text.dart';
import '../../parts/list_keys.dart';
import '../../parts/menu_lead.dart';
import '../../parts/relief.dart';
import '../../parts/sizes.dart';
import '../../parts/windows.dart';
import '../../parts/words.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../host.dart';
import '../icon/icon.dart';
import '../pressable/pressable.dart';
import '../pressable/cursor.dart';

/// One choice of a [Fluent2Menu] (Fluent's `MenuItem`): its [label], a
/// glyph before it ([icon]), its [secondary] words at the end (a shortcut,
/// a count), the check before it while [checked] (a `MenuItemRadio` or
/// `MenuItemCheckbox`), the danger text colour when [danger] (Delete), and the
/// [value] the menu returns. A [divider] draws a hairline above it.
///
/// ```dart
/// Fluent2MenuItem('rename', 'Rename', icon: Fluent2Icon(Fluent2Icons.edit), secondary: 'F2')
/// ```
@immutable
class Fluent2MenuItem<T> {
  /// A menu item for [value], labelled [label].
  const Fluent2MenuItem(
    this.value,
    this.label, {
    this.labelWidget,
    this.icon,
    this.secondary,
    this.checked,
    this.danger = false,
    this.divider = false,
    this.enabled = true,
    this.key,
  });

  /// The value [Fluent2Menu.onSelected] is told when the item is chosen.
  final T value;

  /// The item's words.
  final String label;

  /// [label] as a widget of the app's own, drawn in its place; [label]
  /// still names it (for a screen reader, search and type-ahead).
  final Widget? labelWidget;

  /// The glyph before [label]; null shows none.
  final Widget? icon;

  /// Quieter words at the item's end (a shortcut); null shows none.
  final String? secondary;

  /// Null draws no check column; true or false a checkable item.
  final bool? checked;

  /// Whether the item destroys something, drawn in the danger colour.
  final bool danger;

  /// Whether a divider stands over the item.
  final bool divider;

  /// False draws the item disabled; it cannot be chosen.
  final bool enabled;

  /// The item's key, for tests and tours.
  final Key? key;
}

/// Fluent 2's Menu, its popover drawn in place: the surface in
/// `shadow16`, its corners 4, 4 round its items, at least 138 and at most
/// 300 wide; an optional [title] (Fluent's `MenuGroupHeader`, caption1
/// strong in the third text colour); one row per item, 32 tall (under a finger the
/// minimum where an app raises it past that), 6 round its parts, the glyph 20 in the second text colour, the
/// words in body1, a subtle fill under the pointer. A choice calls
/// [onSelected] with its value. Open one from a control with [show]: the
/// focus goes to its checked item, else its first; Down and Up move round
/// it, Home and End go to its ends, a typed letter to the next item it
/// starts, Enter chooses and Escape closes it, the focus back on the
/// control. One row is current, as in Fluent's menus: opened by a key, the
/// focused row in the focus ring; opened by a pointer, none until the
/// pointer or a key moves; the pointer's row takes the focus, so the keys
/// go on from it, and a key puts the pointer's fill out until it moves.
/// Its surface reads [style], then the menu theme
/// ([Fluent2ThemeData.menuTheme]), then Fluent's own: `fill`, `edge` or
/// `side`, `shape` and `padding`.
///
/// ```dart
/// Builder(builder: (anchor) => Fluent2IconButton(Fluent2Icon(Fluent2Icons.moreHorizontal), semanticLabel: 'More options', onPressed: () async { final picked = await Fluent2Menu.show<String>(anchor, items: actions); if (picked != null) run(picked); }))
/// ```
class Fluent2Menu<T> extends StatefulWidget {
  /// A menu of [items].
  const Fluent2Menu({
    required this.items,
    required this.onSelected,
    this.title,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The menu's items, in order.
  final List<Fluent2MenuItem<T>> items;

  /// Called with the value of the item chosen.
  final ValueChanged<T> onSelected;

  /// The group header over the items.
  final Widget? title;

  /// What a screen reader calls the menu; null says [title].
  final String? semanticLabel;

  /// This menu's own look, slot by slot, over the menu theme
  /// ([Fluent2ThemeData.menuTheme]): the slots this class's doc names.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `depth`
  /// and `shadows`.
  final Fluent2Style? style;

  /// Opens a menu under the control [context] belongs to, over the whole
  /// app: the context of a [Builder] round that control, never the page's.
  /// [anchor] widens the box it drops from. Completes with the value
  /// chosen, or null when it is dismissed.
  static Future<T?> show<T>(
    BuildContext context, {
    required List<Fluent2MenuItem<T>> items,
    String? title,
    String? semanticLabel,
    BuildContext? anchor,
    Fluent2Style? style,
  }) {
    final navigator = Fluent2Host.navigatorOf(context);
    final box = (anchor ?? context).findRenderObject()! as RenderBox;
    final overlay = navigator.overlay!.context.findRenderObject()! as RenderBox;
    final rect = Rect.fromPoints(
      box.localToGlobal(Offset.zero, ancestor: overlay),
      box.localToGlobal(box.size.bottomRight(Offset.zero), ancestor: overlay),
    );
    assert(
      rect.height < overlay.size.height / 2,
      'Fluent2Menu.show takes the context of the control that opens it (a '
      "Builder round it), not the page's.",
    );
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    // From a control in a popover (a select in a filter popover), the popover
    // stays open under it.
    return RawPopover.stayOpenWhile(
      context,
      navigator.push(
        _MenuRoute<T>(
          anchor: rect,
          keys: fluent2KeysLed(),
          label: RawWidgetsLocalizations.of(context).modalBarrierDismissLabel,
          builder: (menuContext) => themes.wrap(
            Fluent2Menu<T>(
              items: items,
              title: title == null ? null : Text(title),
              semanticLabel: semanticLabel,
              style: style,
              onSelected: (value) => Navigator.of(menuContext).pop(value),
            ),
          ),
        ),
      ),
    );
  }

  @override
  State<Fluent2Menu<T>> createState() => _Fluent2MenuState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<Fluent2MenuItem<T>>('items', items))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onSelected', onSelected))
      ..add(fluent2WidgetProperty('title', title, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}

class _Fluent2MenuState<T> extends State<Fluent2Menu<T>> {
  List<FocusNode> _nodes = const [];
  bool _placed = false;

  void _fit() {
    final n = widget.items.length;
    if (_nodes.length == n) return;
    for (final node in _nodes.skip(n)) {
      node.dispose();
    }
    _nodes = [
      for (var i = 0; i < n; i++)
        i < _nodes.length ? _nodes[i] : FocusNode(debugLabel: 'menu item $i'),
    ];
  }

  // Opened as a menu ([Fluent2Menu.show]): the focus on its checked item,
  // else its first in use, once it shows. A menu drawn in place takes none.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_placed || ModalRoute.of(context) is! _MenuRoute) return;
    _placed = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _fit();
      if (_nodes.isEmpty) return;
      final items = widget.items;
      _nodes[fluent2FirstFocus([
            for (final item in items) item.enabled,
          ], items.indexWhere((item) => item.checked ?? false))]
          .requestFocus();
    });
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final look = Fluent2StyleOf([widget.style, t.menuTheme], const {});
    final head = widget.title;
    final items = widget.items;
    _fit();
    final checks = items.any((i) => i.checked != null);
    // WinUI's MenuFlyout keeps the glyph column on every row once one row
    // has a glyph (`IconPlaceholder`, `MenuFlyoutItemPlaceholderThemeThickness`).
    final icons = fluent2OnWindows(t) && items.any((i) => i.icon != null);
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label:
          widget.semanticLabel ??
          fluent2PlainText(head) ??
          Fluent2Localizations.of(context).menu,
      child: DefaultTextStyle(
        // What an app puts here reads Fluent 2's typeface.
        style: fluent2MaterialBodyStyle(context.fluent2Theme),
        child: ConstrainedBox(
          constraints: fluent2Constraints(
            look,
            minWidth: Fluent2ChromeMetrics.menuMinWidth,
            maxWidth: Fluent2ChromeMetrics.menuMaxWidth,
          ),
          child: IntrinsicWidth(
            child: fluent2MenuPlate(
              t,
              look,
              fill: look.backgroundColor ?? t.colors.neutralBackground1,
              side: fluent2Border(
                t,
                look,
                t.isDark ? t.colors.neutralStroke2 : t.colors.transparentStroke,
              ),
              radius: BorderRadius.circular(t.radiusMedium),
              shape: look.outline(t, RawCorner.small),
              shadows: fluent2Shadows(look, t.shadows.shadow16),
              // Fluent's 4 round the items, inside the 1 px stroke.
              padding:
                  look.padding(Directionality.of(context)) ??
                  const EdgeInsets.all(
                    Fluent2ChromeMetrics.menuPadding +
                        Fluent2ChromeMetrics.hairline,
                  ),
              child: Fluent2ListKeys(
                nodes: _nodes,
                labels: [for (final item in items) item.label],
                enabled: [for (final item in items) item.enabled],
                // A menu taller than the room it opens in scrolls, its rows
                // kept in view as the keys move through them.
                child: _led(
                  SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (head != null)
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              t.spacing.s,
                              t.spacing.sNudge,
                              t.spacing.s,
                              t.spacing.xs,
                            ),
                            child: fluent2Text(
                              head,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: t.caption1Strong.c(t.textTertiary),
                            ),
                          ),
                        for (final (i, item) in items.indexed) ...[
                          if (item.divider)
                            Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: t.spacing.xxs,
                              ),
                              child: SizedBox(
                                height: 1,
                                child: ColoredBox(
                                  color: t.colors.neutralStroke2,
                                ),
                              ),
                            ),
                          _MenuRow<T>(
                            key: item.key,
                            item: item,
                            checks: checks,
                            icons: icons,
                            textStyle: look.textStyle,
                            focusNode: _nodes[i],
                            onTap: item.enabled
                                ? () => widget.onSelected(item.value)
                                : null,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Opened as a menu, one row current ([Fluent2MenuLead]); drawn in place,
  // each row draws its own states.
  Widget _led(Widget rows) => switch (ModalRoute.of(context)) {
    final _MenuRoute<Object?> route => Fluent2MenuLead(
      keys: route.keys,
      child: rows,
    ),
    _ => rows,
  };
}

class _MenuRow<T> extends StatelessWidget {
  const _MenuRow({
    required this.item,
    required this.checks,
    required this.onTap,
    this.icons = false,
    this.focusNode,
    this.textStyle,
    super.key,
  });

  final Fluent2MenuItem<T> item;
  final bool checks;
  final bool icons;
  final VoidCallback? onTap;
  final FocusNode? focusNode;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    return Fluent2Pressable(
      mouseCursor: fluent2PressCursor,
      onPressed: onTap,
      semanticLabel: item.label,
      value: item.secondary,
      selected: item.checked,
      focusNode: focusNode,
      // The face rings itself, as the open menu's lead says.
      ring: false,
      builder: (context, states) => Fluent2MenuRowSurface(
        content: item.labelWidget,
        label: item.label,
        states: states,
        icon: item.icon,
        secondary: item.secondary,
        checks: checks,
        icons: icons,
        checked: item.checked == true,
        danger: item.danger,
        ring: true,
        textStyle: textStyle,
      ),
    );
  }
}

/// A menu row's surface, Fluent's `MenuItem`: 32 tall under a pointer and 44
/// under a finger, the check column when [checks], the glyph 20 in the second text colour,
/// the text in body1, [secondary] in the third text colour at the end, a chevron
/// when [submenu]. Hover and press step the fill and turn the glyph brand; a
/// [checked] row in the check column stands out as the chosen option of an
/// open list does (the brand's fill, its pill, the check in the brand); a
/// surface a behaviour drives by key draws its ring from [ring] with the focused
/// state. In an open menu it draws what the menu's lead shows
/// ([Fluent2MenuLead]: one current row), and the pointer moving over it
/// takes the focus there. The rows of the menu, the command palette and the
/// menu bar are this one surface.
class Fluent2MenuRowSurface extends StatelessWidget {
  /// A row saying [label], drawn for [states].
  const Fluent2MenuRowSurface({
    this.content,
    super.key,
    required this.label,
    required this.states,
    this.icon,
    this.secondary,
    this.checks = false,
    this.icons = false,
    this.checked = false,
    this.danger = false,
    this.submenu = false,
    this.ring = false,
    this.emphasis = false,
    this.textStyle,
  });

  /// Its text.
  final String label;

  /// Merged over the text's own type (a menu style's `textStyle`); null
  /// keeps Fluent's.
  final TextStyle? textStyle;

  /// Drawn in place of [label] (an app's own widget); [label] still names
  /// it.
  final Widget? content;

  /// The press's states.
  final Set<WidgetState> states;

  /// The glyph before the text.
  final Widget? icon;

  /// The text at its end: a shortcut, a count.
  final String? secondary;

  /// Keep the check column, for a menu with something to tick.
  final bool checks;

  /// Keep the glyph column when it has no [icon], for a menu where another
  /// row has one.
  final bool icons;

  /// Ticked.
  final bool checked;

  /// A loss: the danger text colour.
  final bool danger;

  /// Opens a menu of its own.
  final bool submenu;

  /// Draw the focus ring here, for a row the keyboard walks without a press.
  final bool ring;

  /// The text in body1 strong (an action sheet's way out).
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final lead = Fluent2MenuLead.of(context);
    final states = lead?.shown(this.states) ?? this.states;
    final press = states.press;
    final ink = danger && press != Fluent2Press.disabled
        ? t.danger
        : press.pick(
            t.colors.neutralForeground2,
            t.colors.neutralForeground2Hover,
            t.colors.neutralForeground2Pressed,
            t.colors.neutralForegroundDisabled,
          );
    final glyph = danger && press != Fluent2Press.disabled
        ? t.danger
        : press.pick(
            t.colors.neutralForeground2,
            t.colors.neutralForeground2BrandHover,
            t.colors.neutralForeground2BrandPressed,
            t.colors.neutralForegroundDisabled,
          );
    final chosen = checks && checked;
    return fluent2EasedColors(
      [
        ink,
        glyph,
        // Fluent React's checked menu item: the checkmark alone, the row
        // stepping the neutral fill as any other. Windows keeps its
        // selection fill and pill.
        fluent2WinRowFill(t, press, chosen: chosen) ??
            fluent2RowFill(
              t.colors,
              press,
              chosen: chosen && fluent2OnWindows(t),
              resting: t.colors.neutralBackground1,
            ),
      ],
      (context, inks) {
        final [ink, glyph, rowFill] = inks;
        final face = Container(
          constraints: BoxConstraints(
            minHeight: Fluent2Layout.controlExtent(
              context,
              Fluent2ChromeMetrics.menuItem,
            ),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: Fluent2ChromeMetrics.menuItemPadding,
          ),
          decoration: BoxDecoration(
            color: rowFill,
            borderRadius: BorderRadius.circular(t.radiusMedium),
          ),
          child: Row(
            spacing: Fluent2ChromeMetrics.menuItemGap,
            children: [
              if (checks)
                SizedBox(
                  width: 16,
                  child: checked
                      ? Icon(
                          Fluent2Icons.checkmark16,
                          size: 16,
                          // In the item's own ink, as Fluent's checkmark
                          // (Windows keeps its accent).
                          color: fluent2OnWindows(t)
                              ? fluent2ChosenColor(t.colors, press)
                              : press.pick(
                                  t.colors.neutralForeground2,
                                  t.colors.neutralForeground2Hover,
                                  t.colors.neutralForeground2Pressed,
                                  t.colors.neutralForegroundDisabled,
                                ),
                        )
                      : null,
                ),
              if (icon != null)
                fluent2IconSlot(
                  icon!,
                  size: 20,
                  color: glyph,
                  active:
                      press == Fluent2Press.hover ||
                      press == Fluent2Press.pressed,
                )
              else if (icons)
                const SizedBox(width: 20),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Fluent2ChromeMetrics.menuItemTextInset,
                  ),
                  child: fluent2CapCentred(
                    fluent2Text(
                      content ?? Text(label),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: (emphasis ? t.body1Strong : t.body1)
                          .merge(textStyle)
                          .c(ink),
                    ),
                  ),
                ),
              ),
              if (secondary != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Fluent2ChromeMetrics.menuItemTextInset,
                  ),
                  child: fluent2CapCentred(
                    Text(
                      secondary!,
                      maxLines: 1,
                      style: t.caption1.c(
                        press == Fluent2Press.disabled
                            ? t.colors.neutralForegroundDisabled
                            : t.textTertiary,
                      ),
                    ),
                  ),
                ),
              if (submenu)
                // Mirrors itself right to left (matchTextDirection).
                Icon(Fluent2Icons.chevronRight, size: 16, color: glyph),
            ],
          ),
        );
        final row = fluent2ChosenRow(
          row: face,
          chosen: chosen && fluent2OnWindows(t),
          colors: t.colors,
          press: press,
        );
        if (!ring || !states.focused) return _pointed(context, lead, row);
        return _pointed(
          context,
          lead,
          Stack(
            fit: StackFit.passthrough,
            children: [
              row,
              const Positioned.fill(
                child: IgnorePointer(child: Fluent2FocusRing()),
              ),
            ],
          ),
        );
      },
    );
  }

  // In an open menu, the pointer moving over the row leads and takes the
  // focus there (not a row that comes to lie under a resting pointer).
  static Widget _pointed(
    BuildContext context,
    Fluent2MenuLeadState? lead,
    Widget row,
  ) => lead == null
      ? row
      : MouseRegion(
          opaque: false,
          // Not a finger's hover: the web sends one as a finger lifts, and no
          // exit follows it.
          onHover: (e) {
            if (e.kind != PointerDeviceKind.touch) {
              lead.pointed(Focus.maybeOf(context));
            }
          },
          child: row,
        );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Widget>('content', content, defaultValue: null),
    );
    properties
      ..add(StringProperty('label', label))
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(fluent2WidgetProperty('icon', icon, defaultValue: null))
      ..add(StringProperty('secondary', secondary, defaultValue: null))
      ..add(FlagProperty('checks', value: checks, ifTrue: 'checks'))
      ..add(FlagProperty('icons', value: icons, ifTrue: 'icons'))
      ..add(FlagProperty('checked', value: checked, ifTrue: 'checked'))
      ..add(FlagProperty('danger', value: danger, ifTrue: 'danger'))
      ..add(FlagProperty('submenu', value: submenu, ifTrue: 'submenu'))
      ..add(FlagProperty('ring', value: ring, ifTrue: 'ring'))
      ..add(FlagProperty('emphasis', value: emphasis, ifTrue: 'emphasis'))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      );
  }
}

/// The route a menu rides: no overlay, dismissed by a tap outside, laid
/// out under its anchor.
class _MenuRoute<T> extends PopupRoute<T> {
  _MenuRoute({
    required this.anchor,
    required this.keys,
    required this.label,
    required this.builder,
  });

  final Rect anchor;

  // Whether a key opened it: its focused row shows at once.
  final bool keys;
  final String label;
  final WidgetBuilder builder;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  String? get barrierLabel => label;

  @override
  Duration get transitionDuration => Fluent2Motion.of(
    navigator!.context,
    Fluent2Theme.of(navigator!.context).motion.normal,
  );

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => FadeTransition(
    // A tween's drive, not a CurvedAnimation: nothing to dispose when the
    // route goes.
    opacity: animation.drive(
      CurveTween(curve: Fluent2Theme.of(context).motion.decelerateMid),
    ),
    child: CustomSingleChildLayout(
      delegate: _Below(anchor, Directionality.of(context)),
      child: builder(context),
    ),
  );
}

class _Below extends SingleChildLayoutDelegate {
  const _Below(this.anchor, this.direction);

  final Rect anchor;
  final TextDirection direction;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen().deflate(
        const EdgeInsets.all(Fluent2ChromeMetrics.gutter / 2),
      );

  @override
  Offset getPositionForChild(Size size, Size child) {
    const edge = Fluent2ChromeMetrics.gutter / 2;
    // Its start on the control's start, 4 under it (Fluent's
    // `below-start`); near the foot it rises above the control instead.
    final x = direction == TextDirection.rtl
        ? anchor.right - child.width
        : anchor.left;
    final below = anchor.bottom + Fluent2Spacing.xs;
    final y = below + child.height > size.height - edge
        ? anchor.top - Fluent2Spacing.xs - child.height
        : below;
    return Offset(
      x.clamp(edge, size.width - edge - child.width),
      y.clamp(edge, size.height - edge - child.height),
    );
  }

  @override
  bool shouldRelayout(_Below old) =>
      old.anchor != anchor || old.direction != direction;
}
