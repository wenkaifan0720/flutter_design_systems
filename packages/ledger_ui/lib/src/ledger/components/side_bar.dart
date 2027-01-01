import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../chrome_metrics.dart';
import '../parts/cap_center.dart';
import '../parts/corners.dart';
import '../parts/end_glyph.dart';
import '../parts/face.dart';
import '../parts/shell_faces.dart';
import '../parts/state_face.dart';
import '../theme.dart';
import 'avatar/avatar.dart';
import 'brand/brand.dart';
import 'nav_bar.dart';
import 'pressable/pressable.dart';
import 'top_bar.dart';
import '../localizations.dart';
import '../parts/content.dart';

import '../style.dart';
import '../parts/styled.dart';

/// The sidebar of a desktop, or the rail of a tablet with [extended] false.
///
/// It shows who is signed in from the [LedgerAccountScope]. A [LedgerAppShell]
/// has a sidebar already.
///
/// ```dart
/// LedgerSideBar(items: tabs, selectedIndex: 0, onDestinationSelected: select, brand: Text('Wren'))
/// ```
///
/// ```dart
/// LedgerSideBar(items: tabs, selectedIndex: 0, onDestinationSelected: select, extended: false)
/// ```
class LedgerSideBar extends StatelessWidget {
  /// A sidebar of [items].
  const LedgerSideBar({
    required this.items,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.raised = true,
    this.action,
    this.brand,
    this.profileSelected = false,
    this.extended = true,
    this.style,
    super.key,
  });

  /// The width of the sidebar.
  static const double width = LedgerChromeMetrics.sideWidth;

  /// The width of the rail.
  static const double railWidth = 80;

  /// Whether it is the sidebar; false for a rail with icons only.
  final bool extended;

  /// The destinations.
  final List<LedgerNavItem> items;

  /// The index of the selected destination; null for none.
  final int? selectedIndex;

  /// Called with the index of the destination that is pressed.
  final ValueChanged<int> onDestinationSelected;

  /// Whether the middle one of five destinations is the main action, as a green
  /// button.
  final bool raised;

  /// The main action, when it isn't one of the [items].
  final LedgerShellAction? action;

  /// The app's name beside its logo; null shows neither.
  final Widget? brand;

  /// Whether the profile is open, so that it is selected at the bottom.
  final bool profileSelected;

  /// Its style, over [LedgerComponentThemes.navBar].
  ///
  /// Doesn't use `overlayColor`. Also uses `tapTargetSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('extended', value: extended, ifTrue: 'extended'))
      ..add(IterableProperty<LedgerNavItem>('items', items))
      ..add(IntProperty('selectedIndex', selectedIndex, defaultValue: null))
      ..add(FlagProperty('raised', value: raised, ifFalse: 'none raised'))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(
        DiagnosticsProperty<LedgerShellAction>(
          'action',
          action,
          defaultValue: null,
        ),
      )
      ..add(ledgerSlotProperty('brand', brand, defaultValue: null))
      ..add(
        FlagProperty(
          'profileSelected',
          value: profileSelected,
          ifTrue: 'profileSelected',
        ),
      );
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final account = LedgerAccountScope.maybeOf(context);
    final act = action;
    final disc = LedgerNavBar.discTab(
      items.length,
      action: act != null,
      raised: raised,
    );
    final current = profileSelected ? -1 : selectedIndex ?? -1;
    // Under [LedgerAppShell] ui_core's shell presses the
    // destinations (one tab stop, the arrows along them) and the bar paints
    // them.
    final built = LedgerShellDestinations.maybeOf(context);
    Widget dest(int i, Widget own) => built != null && i < built.length
        ? built[i]
        : RawNavigationItem(index: i, child: own);
    final Widget? green = act != null
        ? _SideAct(
            key: act.key,
            icon: act.icon,
            label: act.label ?? '',
            current: false,
            onTap: () => act.onPressed(context),
          )
        : disc != null
        ? dest(
            disc,
            _SideAct(
              key: items[disc].key,
              icon: items[disc].icon,
              label: items[disc].actionLabel ?? items[disc].label,
              current: current == disc,
              onTap: () => onDestinationSelected(disc),
            ),
          )
        : null;
    final name = brand;
    // Its own width, the side bar's or the rail's: in a Row of the app's
    // own it stands at it, never across the row.
    final own = LedgerStyleOf(
      [style, context.ledgerTheme.components.navBar],
      const {},
    ).sized(BoxConstraints.tightFor(width: extended ? width : railWidth));
    final notch = RawNavigationSafeArea.widthOf(context);
    final Widget bar = ConstrainedBox(
      constraints: own.copyWith(
        minWidth: own.minWidth + notch,
        maxWidth: own.maxWidth + notch,
      ),
      child: extended
          ? _side(context, account, green, disc, current, name, dest)
          : _rail(context, account, act, disc, current, name, dest),
    );
    if (built == null) {
      return RawNavigationGroup(
        mode: extended ? RawNavigationMode.sidebar : RawNavigationMode.rail,
        selectedIndex: current < 0 ? null : current,
        count: items.length,
        child: bar,
      );
    }
    return LedgerDestinationFaces(
      paint: (context, i, states) {
        final item = items[i];
        if (!extended) {
          return _RailMark(
            key: item.key,
            icon: i == current ? (item.selectedIcon ?? item.icon) : item.icon,
            on: i == current,
            green: i == disc,
            states: states,
          );
        }
        return i == disc
            ? _SideAct(
                key: item.key,
                icon: item.icon,
                label: item.actionLabel ?? item.label,
                current: i == current,
                states: states,
              )
            : _Link(
                item: item,
                current: i == current,
                states: states,
                style: style,
              );
      },
      child: bar,
    );
  }

  Widget _side(
    BuildContext context,
    LedgerAccount? account,
    Widget? green,
    int? disc,
    int current,
    Widget? name,
    Widget Function(int i, Widget own) dest,
  ) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.navBar], const {});
    // A Container insets its child by the rule too, as CSS's border-box
    // does: the column's room ends 20 inside the rule.
    return Container(
      decoration: RawBoxDecoration(
        color: so.backgroundColor ?? t.sideBarFill,
        border: BorderDirectional(
          end: so.side ?? BorderSide(color: so.sideColor ?? t.border),
        ),
        boxShadow: so.lift(null),
      ),
      // In a low window the places scroll between what is above and below.
      child: RawNavigationSafeArea(
        child: PrimaryScrollController.none(
          child: RawScrollingBody(
            expand: true,
            minChildHeight: 96,
            padding:
                so.padding(Directionality.of(context)) ??
                const EdgeInsets.fromLTRB(
                  LedgerChromeMetrics.sidePad,
                  LedgerChromeMetrics.sideTop,
                  LedgerChromeMetrics.sidePad,
                  LedgerChromeMetrics.sidePad,
                ),
            // A region for the keyline check: faces on the column, the mark, the
            // glyphs, the avatar and the profile's chevron on the inner keyline.
            top: name == null && green == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(
                      bottom: LedgerChromeMetrics.sideGap,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: LedgerChromeMetrics.sideGap,
                      children: [
                        if (name != null)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: LedgerChromeMetrics.sideBrandInset,
                            ),
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: LedgerWordmark(
                                name,
                                size: LedgerWordmarkSize.large,
                                onTap: items.isEmpty
                                    ? null
                                    : () => onDestinationSelected(0),
                              ),
                            ),
                          ),
                        ?green,
                      ],
                    ),
                  ),
            bottom: account == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(
                      top: LedgerChromeMetrics.sideGap,
                    ),
                    child: _Foot(account: account, current: profileSelected),
                  ),
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: LedgerChromeMetrics.navGap,
                children: [
                  for (final (i, item) in items.indexed)
                    if (i != disc)
                      dest(
                        i,
                        _Link(
                          style: style,
                          item: item,
                          current: i == current,
                          onTap: () => onDestinationSelected(i),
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

  Widget _rail(
    BuildContext context,
    LedgerAccount? account,
    LedgerShellAction? act,
    int? disc,
    int current,
    Widget? name,
    Widget Function(int i, Widget own) dest,
  ) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.navBar], const {});
    return Container(
      decoration: RawBoxDecoration(
        color: so.backgroundColor ?? t.sideBarFill,
        border: BorderDirectional(
          end: so.side ?? BorderSide(color: so.sideColor ?? t.border),
        ),
        boxShadow: so.lift(null),
      ),
      // In a low window, as a phone held sideways, the places scroll over the
      // avatar.
      child: RawNavigationSafeArea(
        child: PrimaryScrollController.none(
          child: RawScrollingBody(
            expand: true,
            minChildHeight: 96,
            padding: const EdgeInsets.symmetric(
              vertical: LedgerChromeMetrics.sideTop,
            ),
            top: name == null && act == null && disc == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(
                      bottom: LedgerChromeMetrics.sideGap,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: LedgerChromeMetrics.sideGap,
                      children: [
                        if (name != null)
                          Semantics(
                            label: ledgerTextOf(name),
                            child: LedgerPressable(
                              onTap: items.isEmpty
                                  ? null
                                  : () => onDestinationSelected(0),
                              semanticLabel: ledgerTextOf(name),
                              child: const LedgerBrandMark(size: 30),
                            ),
                          ),
                        if (act != null)
                          _RailMark(
                            key: act.key,
                            icon: act.icon,
                            label: act.label ?? '',
                            on: false,
                            green: true,
                            onTap: () => act.onPressed(context),
                          )
                        else if (disc != null)
                          dest(
                            disc,
                            _RailMark(
                              key: items[disc].key,
                              icon: items[disc].icon,
                              label:
                                  items[disc].actionLabel ?? items[disc].label,
                              on: current == disc,
                              green: true,
                              onTap: () => onDestinationSelected(disc),
                            ),
                          ),
                      ],
                    ),
                  ),
            bottom: account == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(
                      top: LedgerChromeMetrics.sideGap,
                    ),
                    child: Center(
                      heightFactor: 1,
                      child: LedgerAvatar(
                        initials: account.initials,
                        semanticLabel: LedgerLocalizations.of(context)
                            .profileAndSettings,
                        onTap: account.onProfilePressed == null
                            ? null
                            : () => account.onProfilePressed!(context),
                      ),
                    ),
                  ),
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              child: Column(
                spacing: LedgerChromeMetrics.navGap,
                children: [
                  for (final (i, item) in items.indexed)
                    if (i != disc)
                      dest(
                        i,
                        _RailMark(
                          key: item.key,
                          icon: i == current
                              ? (item.selectedIcon ?? item.icon)
                              : item.icon,
                          label: item.label,
                          on: i == current,
                          onTap: () => onDestinationSelected(i),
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
}

/// A destination of the rail.
class _RailMark extends StatelessWidget {
  const _RailMark({
    required this.icon,
    required this.on,
    this.label = '',
    this.green = false,
    this.onTap,
    this.states,
    super.key,
  });

  final Widget icon;
  final String label;
  final bool on;
  final bool green;

  /// Called when pressed; null where a [LedgerAppShell] handles the press.
  final VoidCallback? onTap;

  /// The states given by a [LedgerAppShell].
  final Set<WidgetState>? states;

  static const double _size = 48;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    // The chosen mark's fill and ring land at once, in the frame its page
    // does, as the side bar's links do.
    final face = LedgerSurface(
      duration: Duration.zero,
      style: LedgerSurfaceStyle(
        foregroundColor: green
            ? t.onAccent
            : on
            ? t.accent
            : t.textSecondary,
        decoration: RawBoxDecoration(
          shape: BoxShape.circle,
          color: green ? t.accent : (on ? t.selectedFill : null),
          boxShadow: green
              ? (on
                    ? [
                        BoxShadow(
                          color: t.accent,
                          spreadRadius:
                              LedgerChromeMetrics.sideActionRingGap +
                              LedgerChromeMetrics.sideActionRing,
                        ),
                        BoxShadow(
                          color: t.sideBarFill,
                          spreadRadius: LedgerChromeMetrics.sideActionRingGap,
                        ),
                      ]
                    : t.primaryShadow)
              : on
              ? [BoxShadow(color: t.selectedRing, spreadRadius: 1)]
              : null,
        ),
      ),
      builder: (context, s, _) => Container(
        width: _size,
        height: _size,
        decoration: s.decoration,
        child: ledgerIcon(
          context,
          icon,
          size: LedgerChromeMetrics.navGlyph,
          color: s.foregroundColor,
        ),
      ),
    );
    final shell = states;
    if (shell != null) {
      return LedgerStateSurface(
        states: shell,
        borderRadius: BorderRadius.circular(_size / 2),
        child: face,
      );
    }
    return LedgerPressable(
      onTap: onTap,
      semanticLabel: label,
      selected: on,
      borderRadius: BorderRadius.circular(_size / 2),
      child: face,
    );
  }
}

/// The main action in the sidebar. Its style is that of a
/// [LedgerButton.filled].
class _SideAct extends StatelessWidget {
  const _SideAct({
    required this.icon,
    required this.label,
    required this.current,
    this.onTap,
    this.states,
    super.key,
  });

  final Widget icon;
  final String label;
  final bool current;

  /// Called when pressed; null where a [LedgerAppShell] handles the press.
  final VoidCallback? onTap;

  /// The states given by a [LedgerAppShell].
  final Set<WidgetState>? states;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final shell = states;
    final so = LedgerStyleOf(
      [t.components.filledButton, t.components.button],
      {...?shell, if (current) WidgetState.selected},
    );
    final corners = ledgerRadius(t, so, RawCorner.full);
    final ink = so.foregroundColor ?? t.onAccent;
    Widget press(Widget face) => shell != null
        ? LedgerStateSurface(states: shell, borderRadius: corners, child: face)
        : LedgerPressable(
            onTap: onTap,
            semanticLabel: label,
            selected: current,
            borderRadius: corners,
            child: face,
          );
    return press(
      Container(
        constraints: so.sized(
          const BoxConstraints.tightFor(height: LedgerChromeMetrics.sideAction),
        ),
        decoration: RawBoxDecoration(
          color: so.backgroundColor ?? t.accent,
          borderRadius: corners,
          // `.btn-move.is-on`: `0 0 0 3px paper-lo, 0 0 0
          // 4px green`. CSS paints its first shadow on top, Flutter its
          // last: the green ring goes first, the paper gap over it.
          boxShadow: current
              ? [
                  BoxShadow(
                    color: t.accent,
                    spreadRadius:
                        LedgerChromeMetrics.sideActionRingGap +
                        LedgerChromeMetrics.sideActionRing,
                  ),
                  BoxShadow(
                    color: t.sideBarFill,
                    spreadRadius: LedgerChromeMetrics.sideActionRingGap,
                  ),
                ]
              : t.primaryShadow,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: LedgerChromeMetrics.buttonGap,
          children: [
            ledgerIcon(
              context,
              icon,
              size: so.iconSize ?? LedgerChromeMetrics.buttonGlyph,
              color: ink,
            ),
            Flexible(
              child: ledgerCapCenter(
                t.button,
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: so.textStyleIn(
                    t.button.sized(LedgerChromeMetrics.sideActionText),
                    ink,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A destination of the sidebar.
class _Link extends StatelessWidget {
  const _Link({
    required this.item,
    required this.current,
    this.onTap,
    this.states,
    this.style,
  });

  final LedgerNavItem item;
  final bool current;

  // The bar's style, over `components.navBar`: the link's ink, corners,
  // height, words and glyph.
  final LedgerStyle? style;

  /// Called when pressed; null where a [LedgerAppShell] handles the press.
  final VoidCallback? onTap;

  /// The states given by a [LedgerAppShell].
  final Set<WidgetState>? states;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final shell = states;
    final so = LedgerStyleOf(
      [style, t.components.navBar],
      {...?shell, if (current) WidgetState.selected},
    );
    final corners = ledgerRadius(t, so, RawCorner.full);
    Widget press(Widget face) => shell != null
        ? KeyedSubtree(
            key: item.key,
            child: LedgerStateSurface(
              states: shell,
              borderRadius: corners,
              child: face,
            ),
          )
        : LedgerPressable(
            key: item.key,
            onTap: onTap,
            semanticLabel: item.label,
            selected: current,
            borderRadius: corners,
            child: face,
          );
    // The chosen link's fill, ring and ink land at once, in the frame its
    // page does: a selection never trails the page it names (the press
    // has already sunk the link on the tap).
    return press(
      LedgerSurface(
        duration: Duration.zero,
        style: LedgerSurfaceStyle(
          foregroundColor:
              so.foregroundColor ?? (current ? t.textPrimary : t.textSecondary),
          quiet: so.foregroundColor ?? (current ? t.accent : t.textSecondary),
          decoration: RawBoxDecoration(
            color: current ? t.selectedFill : null,
            borderRadius: corners,
            boxShadow: current
                ? [BoxShadow(color: t.selectedRing, spreadRadius: 1)]
                : null,
          ),
        ),
        // 40, or the tap floor where a finger reaches it (a tablet's).
        builder: (context, s, _) => Container(
          constraints: so.sized(
            BoxConstraints.tightFor(
              height: math.max(
                LedgerChromeMetrics.navLink,
                (so.tapTargetSize ?? RawTapTargets.of(context).sizeOn()).height,
              ),
            ),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: LedgerChromeMetrics.navPad,
          ),
          decoration: s.decoration,
          child: Row(
            spacing: LedgerChromeMetrics.navGlyphGap,
            children: [
              ledgerIcon(
                context,
                current ? (item.selectedIcon ?? item.icon) : item.icon,
                size: so.iconSize ?? LedgerChromeMetrics.navGlyph,
                color: s.quiet,
              ),
              Expanded(
                child: ledgerCapCenter(
                  t.navLink,
                  Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: so.textStyleIn(t.navLink, s.foregroundColor),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Who is signed in, at the bottom of the sidebar.
class _Foot extends StatelessWidget {
  const _Foot({required this.account, required this.current});

  final LedgerAccount account;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final open = account.onProfilePressed;
    final meta = switch (account.meta) {
      final words? => upperCaseFor(words, Localizations.maybeLocaleOf(context)),
      null => null,
    };
    // At a large text size the name and its meta take the bar's whole width
    // under the monogram, wrapping whole rather than a word a line beside it.
    final larger = MediaQuery.textScalerOf(context).scale(1) > 1;
    // The foot stands 16 under its rule (a Container insets by the rule).
    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: t.border)),
      ),
      padding: const EdgeInsets.fromLTRB(
        LedgerChromeMetrics.profileSide,
        LedgerChromeMetrics.profileTop,
        LedgerChromeMetrics.profileSide,
        0,
      ),
      child: LedgerPressable(
        onTap: open == null ? null : () => open(context),
        semanticLabel: LedgerLocalizations.of(context).profileAndSettings,
        selected: current,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: RawTapTargets.of(context).sizeOn().height,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: larger ? _stacked(t, meta) : _beside(t, meta),
          ),
        ),
      ),
    );
  }

  Widget get _chevron => Builder(
    builder: (context) => LedgerEndGlyph(
      LucideIcons.chevronRight,
      role: RawGlyph.chevronEnd,
      size: LedgerChromeMetrics.profileChevron,
      color: context.ledgerTheme.textFaint,
    ),
  );

  /// The avatar, the name and the chevron in a row.
  Widget _beside(LedgerThemeData t, String? meta) => Row(
    spacing: LedgerChromeMetrics.profileGap,
    children: [
      LedgerAvatar(initials: account.initials),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              account.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.navLink.line(20).colored(t.textPrimary),
            ),
            if (meta != null)
              Text(
                meta,
                semanticsLabel: account.meta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.meta,
              ),
          ],
        ),
      ),
      _chevron,
    ],
  );

  /// The name below the avatar, at a large text size.
  Widget _stacked(LedgerThemeData t, String? meta) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: LedgerChromeMetrics.profileGap,
    children: [
      Row(
        children: [
          LedgerAvatar(initials: account.initials),
          const Spacer(),
          _chevron,
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(account.name, style: t.navLink.line(20).colored(t.textPrimary)),
          if (meta != null)
            Text(meta, semanticsLabel: account.meta, style: t.meta),
        ],
      ),
    ],
  );
}
