import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../icons.dart';
import '../../localizations.dart';
import '../../parts/cap_label.dart';
import '../../parts/mobile.dart';
import '../../parts/chosen.dart';
import '../../parts/corners.dart';
import '../../parts/field_text.dart';
import '../../parts/list_keys.dart';
import '../../parts/menu_lead.dart';
import '../../parts/menu_rows.dart';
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

/// An entry of a [Fluent2Menu].
///
/// ```dart
/// Fluent2MenuItem('rename', 'Rename', icon: Fluent2Icon(Fluent2Icons.edit), secondary: 'F2')
/// ```
@immutable
class Fluent2MenuItem<T> {
  /// An entry for [value] with [label].
  const Fluent2MenuItem(
    this.value,
    this.label, {
    this.labelWidget,
    this.icon,
    this.secondary,
    this.checked,
    this.isRadio = false,
    this.danger = false,
    this.divider = false,
    this.enabled = true,
    this.children,
    this.key,
  });

  /// The value that [Fluent2Menu.onSelected] gets.
  final T value;

  /// The label.
  final String label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? labelWidget;

  /// An icon before [label].
  final Widget? icon;

  /// A second, grey text at the end, such as a keyboard shortcut.
  final String? secondary;

  /// Whether it has a check mark; null when it can't have one.
  final bool? checked;

  /// Whether it is one of several of which one is [checked], such as the order of a list. A screen reader says so, and on
  /// Windows it has a dot in place of the check mark.
  final bool isRadio;

  /// Whether it deletes something, which makes it red.
  final bool danger;

  /// Whether there is a line above it.
  final bool divider;

  /// Whether it can be chosen.
  final bool enabled;

  /// The entries of a menu that opens beside it. [Fluent2Menu.onSelected] gets the value of the one chosen there, and not
  /// this [value].
  final List<Fluent2MenuItem<T>>? children;

  /// The key, as for a test.
  final Key? key;
}

/// A menu with a list of entries. Open it from a button with [show], or place it in a surface of your own.
///
/// ```dart
/// Builder(builder: (anchor) => Fluent2IconButton(Fluent2Icon(Fluent2Icons.moreHorizontal), semanticLabel: 'More options', onPressed: () async { final picked = await Fluent2Menu.show<String>(anchor, items: actions); if (picked != null) run(picked); }))
/// ```
class Fluent2Menu<T> extends StatefulWidget {
  /// A menu with [items], drawn in place.
  const Fluent2Menu({
    required this.items,
    required this.onSelected,
    this.title,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The entries, in order.
  final List<Fluent2MenuItem<T>> items;

  /// Called with the value of the chosen entry.
  final ValueChanged<T> onSelected;

  /// A heading above the entries.
  final Widget? title;

  /// The name for a screen reader; [title] when null.
  final String? semanticLabel;

  /// Its style, over [Fluent2ThemeData.menuTheme].
  ///
  /// Doesn't use `foreground`, `iconSize` and `tapTargetSize`. Also uses `depth` and `shadows`.
  final Fluent2Style? style;

  /// Opens a menu under the button and returns the chosen value, or null when it is closed without a choice.
  ///
  /// [context] must belong to the button, as from a [Builder] around it, not to the page. [anchor] is another widget to
  /// open under. [align] is the edge to line up with.
  ///
  /// To tell a screen reader whether the menu is open, put a [RawOpener] round the button.
  static Future<T?> show<T>(
    BuildContext context, {
    required List<Fluent2MenuItem<T>> items,
    String? title,
    String? semanticLabel,
    BuildContext? anchor,
    RawPopoverAlign align = RawPopoverAlign.start,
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
          align: align,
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
    final windows = fluent2OnWindows(t);
    final icons = windows && items.any((i) => i.icon != null);
    final entries = [for (final item in items) _entry(item)];
    final rows = Fluent2MenuRows(
      entries,
      keepsIconRoom: windows,
      style: widget.style,
    );
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label:
          widget.semanticLabel ??
          fluent2PlainText(head) ??
          Fluent2Localizations.of(context).menu,
      child: RawMenuSemantics(
        child: DefaultTextStyle(
          // What an app puts here reads Fluent 2's typeface.
          style: fluent2MaterialBodyStyle(context.fluent2Theme),
          child: ConstrainedBox(
            constraints: fluent2Constraints(
              look,
              minWidth: Fluent2Mobile.menuMinWidth(t),
              maxWidth: Fluent2Mobile.menuMaxWidth(t),
            ),
            child: IntrinsicWidth(
              child: fluent2MenuPlate(
                t,
                look,
                fill: look.backgroundColor ?? t.colors.neutralBackground1,
                side: fluent2Border(
                  t,
                  look,
                  Fluent2Mobile.menuLine(
                    t,
                    fluent2Shadows(look, t.shadows.shadow16),
                  ),
                ),
                radius: Fluent2Mobile.menuRadius(t),
                shape: look.outline(t, Fluent2Mobile.menuCorner(t)),
                clip: fluent2OnMobile(t),
                shadows: fluent2Shadows(look, t.shadows.shadow16),
                // Fluent's 4 round the items, inside the 1 px stroke.
                padding:
                    look.padding(Directionality.of(context)) ??
                    Fluent2Mobile.menuPadding(t),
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
                                windows ? _headInset : t.spacing.s,
                                t.spacing.sNudge,
                                windows ? _headInset : t.spacing.s,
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
                            if (item.divider) const Fluent2MenuLine(),
                            if (entries[i].isSubmenu)
                              RawSubmenuRow(
                                entry: entries[i],
                                focusNode: _nodes[i],
                                mouseCursor: fluent2PressCursor,
                                itemBuilder: rows.row,
                                dividerBuilder: rows.line,
                                surfaceBuilder: rows.panel,
                                submenuDelay: rows.submenuDelay(context),
                              )
                            else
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
      ),
    );
  }

  // Where a row's words start on Windows.
  static final double _headInset =
      Fluent2WinMetrics.menuItemMargin.left + Fluent2WinMetrics.menuItemPadding;

  // [item] and the menu beside it, for ui_core's [RawSubmenuRow].
  RawMenuEntry _entry(Fluent2MenuItem<T> item) => RawMenuEntry(
    label: item.label,
    labelWidget: item.labelWidget,
    leading: item.icon,
    shortcut: item.secondary,
    checked: item.checked,
    isRadio: item.isRadio,
    isDestructiveAction: item.danger,
    data: item.key,
    onPressed: item.enabled ? () => widget.onSelected(item.value) : null,
    children: switch (item.children) {
      final children? => [
        if (item.enabled)
          for (final child in children) ...[
            if (child.divider) const RawMenuEntry.divider(),
            _entry(child),
          ],
      ],
      null => null,
    },
  );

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
      selected: item.isRadio ? null : item.checked,
      checked: item.isRadio ? item.checked : null,
      inGroup: item.isRadio,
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
        radio: item.isRadio,
        danger: item.danger,
        ring: true,
        textStyle: textStyle,
      ),
    );
  }
}

/// How an entry in a menu looks.
class Fluent2MenuRowSurface extends StatelessWidget {
  /// An entry with [label] in [states].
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
    this.radio = false,
    this.danger = false,
    this.submenu = false,
    this.ring = false,
    this.emphasis = false,
    this.textStyle,
  });

  /// The label.
  final String label;

  /// Changes to the text style.
  final TextStyle? textStyle;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? content;

  /// The current states.
  final Set<WidgetState> states;

  /// An icon before the label.
  final Widget? icon;

  /// A second, grey text at the end.
  final String? secondary;

  /// Whether it leaves room for a check mark, for a menu in which some entries have one.
  final bool checks;

  /// Whether it leaves room for an icon, for a menu in which other entries have one.
  final bool icons;

  /// Whether it has a check mark.
  final bool checked;

  /// Whether its mark is that of one of several, on Windows a dot.
  final bool radio;

  /// Whether it deletes something, which makes it red.
  final bool danger;

  /// Whether it opens another menu, shown by an arrow.
  final bool submenu;

  /// Whether it shows a focus ring while it has the focus.
  final bool ring;

  /// Whether the label is bold.
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final lead = Fluent2MenuLead.of(context);
    final states = lead?.shown(this.states) ?? this.states;
    // The row whose submenu is open stays as it is under the pointer.
    final press =
        submenu && states.selected && states.press == Fluent2Press.rest
        ? Fluent2Press.hover
        : states.press;
    final win = fluent2OnWindows(t) ? Fluent2WinColors.of(t) : null;
    final red = danger && press != Fluent2Press.disabled;
    final off =
        win?.textFillColorDisabled ?? t.colors.neutralForegroundDisabled;
    final ink = red
        ? t.danger
        : press.pick(
            win?.textFillColorPrimary ?? t.colors.neutralForeground2,
            win?.textFillColorPrimary ?? t.colors.neutralForeground2Hover,
            win?.textFillColorPrimary ?? t.colors.neutralForeground2Pressed,
            off,
          );
    final glyph = red
        ? t.danger
        : press.pick(
            win?.textFillColorPrimary ?? t.colors.neutralForeground2,
            win?.textFillColorPrimary ?? t.colors.neutralForeground2BrandHover,
            win?.textFillColorPrimary ??
                t.colors.neutralForeground2BrandPressed,
            off,
          );
    // What stands beside the words on Windows.
    final quiet = press == Fluent2Press.disabled
        ? off
        : win?.textFillColorSecondary;
    return fluent2EasedColors(
      [
        ink,
        glyph,
        // Fluent React's checked menu item: the mark alone, the row stepping
        // the neutral fill as any other. So do WinUI's ToggleMenuFlyoutItem
        // and RadioMenuFlyoutItem.
        fluent2WinRowFill(t, press, chosen: false) ??
            fluent2RowFill(
              t.colors,
              press,
              chosen: false,
              resting: t.colors.neutralBackground1,
            ),
      ],
      (context, inks) {
        final [ink, glyph, rowFill] = inks;
        final row = _face(
          context,
          t,
          fill: rowFill,
          ink: ink,
          glyph: glyph,
          mark: quiet ?? ink,
          arrow: quiet ?? glyph,
          second: quiet ?? t.textTertiary,
          active:
              !fluent2OnWindows(t) &&
              (press == Fluent2Press.hover || press == Fluent2Press.pressed),
        );
        if (!ring || !states.focused) return _pointed(context, lead, row);
        return _pointed(
          context,
          lead,
          Stack(
            fit: StackFit.passthrough,
            children: [
              row,
              Positioned.fill(
                child: IgnorePointer(
                  child: Padding(
                    padding: _margin(t),
                    child: const Fluent2FocusRing(),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static EdgeInsets _margin(Fluent2ThemeData t) =>
      fluent2OnWindows(t) ? Fluent2WinMetrics.menuItemMargin : EdgeInsets.zero;

  // The row: on Windows WinUI's MenuFlyoutItem, a column of 28 for the mark and
  // one for the icon.
  Widget _face(
    BuildContext context,
    Fluent2ThemeData t, {
    required Color fill,
    required Color ink,
    required Color glyph,
    required Color mark,
    required Color arrow,
    required Color second,
    required bool active,
  }) {
    // A phone's row is a list's: 16 at its sides, the icon 24.
    final phone = fluent2OnMobile(t);
    final windows = fluent2OnWindows(t);
    final sign = phone
        ? 24.0
        : windows
        ? Fluent2WinMetrics.menuItemIcon
        : 20.0;
    final tick = phone
        ? 20.0
        : windows
        ? Fluent2WinMetrics.checkGlyph
        : 16.0;
    final inset = phone || windows
        ? 0.0
        : Fluent2ChromeMetrics.menuItemTextInset;
    final margin = _margin(t);
    // The signs before the words start their columns.
    Widget column(double size, Widget? child) => SizedBox(
      width: windows ? Fluent2WinMetrics.menuItemColumn : size,
      child: child == null || !windows
          ? child
          : Align(alignment: AlignmentDirectional.centerStart, child: child),
    );
    Widget end(Widget child) => Padding(
      padding: windows
          ? const EdgeInsetsDirectional.only(
              start: Fluent2WinMetrics.menuItemEndGap,
            )
          : EdgeInsets.symmetric(horizontal: inset),
      child: child,
    );
    return Container(
      margin: margin,
      constraints: BoxConstraints(
        minHeight:
            Fluent2Layout.controlExtent(context, Fluent2Mobile.menuRow(t)) -
            margin.vertical,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: phone
            ? t.spacing.l
            : windows
            ? Fluent2WinMetrics.menuItemPadding
            : Fluent2ChromeMetrics.menuItemPadding,
      ),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: phone ? null : BorderRadius.circular(t.radiusMedium),
      ),
      child: Row(
        spacing: windows
            ? 0
            : phone
            ? Fluent2Mobile.pick(t, t.spacing.l, t.spacing.m)
            : Fluent2ChromeMetrics.menuItemGap,
        children: [
          if (checks)
            column(
              tick,
              !checked
                  ? null
                  : radio && windows
                  ? SizedBox(
                      width: tick,
                      child: Center(
                        child: Container(
                          width: Fluent2WinMetrics.menuItemDot,
                          height: Fluent2WinMetrics.menuItemDot,
                          decoration: BoxDecoration(
                            color: mark,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    )
                  // In the item's own ink, as Fluent's checkmark.
                  : Icon(
                      phone ? Fluent2Icons.checkmark : Fluent2Icons.checkmark16,
                      size: tick,
                      color: mark,
                    ),
            ),
          if (icon != null)
            column(
              sign,
              fluent2IconSlot(icon!, size: sign, color: glyph, active: active),
            )
          else if (icons)
            column(sign, null),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: inset),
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
            end(
              fluent2CapCentred(
                Text(secondary!, maxLines: 1, style: t.caption1.c(second)),
              ),
            ),
          if (submenu)
            // Mirrors itself right to left (matchTextDirection).
            windows
                ? end(
                    Icon(
                      Fluent2Icons.chevronRight,
                      size: Fluent2WinMetrics.checkGlyph,
                      color: arrow,
                    ),
                  )
                : Icon(Fluent2Icons.chevronRight, size: 16, color: arrow),
        ],
      ),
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
      ..add(FlagProperty('radio', value: radio, ifTrue: 'radio'))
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

/// The route of a menu.
class _MenuRoute<T> extends PopupRoute<T> with RawMenuRoute<T> {
  _MenuRoute({
    required this.anchor,
    required this.align,
    required this.keys,
    required this.label,
    required this.builder,
  });

  final Rect anchor;
  final RawPopoverAlign align;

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
      delegate: _Below(anchor, align, Directionality.of(context)),
      child: builder(context),
    ),
  );
}

class _Below extends SingleChildLayoutDelegate {
  const _Below(this.anchor, this.align, this.direction);

  final Rect anchor;
  final RawPopoverAlign align;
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
    // `below-start`), or as [align] says; near the foot it rises above the
    // control instead.
    final rtl = direction == TextDirection.rtl;
    final x = switch (align) {
      RawPopoverAlign.center => anchor.center.dx - child.width / 2,
      RawPopoverAlign.start => rtl ? anchor.right - child.width : anchor.left,
      RawPopoverAlign.end => rtl ? anchor.left : anchor.right - child.width,
    };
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
      old.anchor != anchor || old.align != align || old.direction != direction;
}
