// The page's chrome: the top bar (a masthead on a desktop), the phone's tab bar, the page's column, and what the generator's
// routes and stubs stand on. `ComicScaffold` assembles them. The bar stays while a page scrolls under it.
import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';
import 'package:flutter/widgets.dart';

import 'host.dart';
import 'nav.dart';
import 'parts/style_guard.dart';

import 'balloons.dart';
import 'controls.dart';
import 'component_themes.dart';
import 'frames.dart';
import 'parts/footer_clear.dart';
import 'parts/nav_items.dart';
import 'parts/geometry.dart';
import 'layout.dart';
import 'people.dart';
import 'print.dart';
import 'signatures/empty.dart';
import 'theme.dart';
import 'localizations.dart';
import 'press.dart';
import 'parts/cap_label.dart';
import 'parts/picture.dart';
import 'parts/glyph_box.dart';
import 'parts/lettering.dart' show comicDisplayFor;
import 'parts/content.dart';
import 'knobs.dart' show ComicSpace;
import 'parts/glyph.dart';

import 'parts/corners.dart';

class _NavTap extends StatelessWidget {
  const _NavTap({
    required this.item,
    required this.on,
    this.child,
    this.builder,
    this.onPressed,
  });
  final ComicNavItem item;
  final bool on;
  final Widget? child;

  /// Builds an item that shows hover and press itself.
  final Widget Function(BuildContext, Set<WidgetState>)? builder;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => ComicPressable(
    key: item.key,
    onPressed: onPressed ?? item.onPressed,
    semanticLabel: item.label,
    value: item.badgeLabel,
    selected: on,
    outline: WidgetStatePropertyAll(ComicTheme.of(context).shapes.small),
    tint: builder == null,
    ring: builder == null,
    builder: builder ?? (_, _) => child!,
  );
}

/// The name of an app, in large yellow letters with an outline.
///
/// ```dart
/// ComicLogo('Saucepot!')
/// ```
class ComicLogo extends StatelessWidget {
  /// Creates a [ComicLogo].
  const ComicLogo(this.name, {super.key, this.style});

  /// Its style, over [ComicComponentThemes.captionStyle].
  ///
  /// Uses only `backgroundColor` and `padding`.
  final ComicStyle? style;

  /// The name.
  final String name;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.captionStyle], const {});
    return Padding(
      padding:
          look.padding(Directionality.of(context)) ??
          const EdgeInsetsDirectional.fromSTEB(
            ComicSpace.fine,
            ComicSpace.fine,
            ComicSpace.close,
            ComicSpace.tight,
          ),
      child: ComicLettering(
        name,
        size: t.desk ? 46 : 34,
        lineHeight: 1,
        tracking: .04,
        fill: look.backgroundColor ?? t.colors.caption,
        style: ComicLetteringStyle.logo,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
    );
    properties.add(StringProperty('name', name));
  }
}

/// A button with a group's avatars and its name, such as to change the group.
///
/// ```dart
/// ComicGroupChip('The Six', people: const [ComicPerson(initials: 'AB', size: 26)], onPressed: () {})
/// ```
class ComicGroupChip extends StatelessWidget {
  /// A chip with [name].
  const ComicGroupChip(
    this.name, {
    super.key,
    this.style,
    this.people = const [],
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
  });

  /// Its style, over [ComicComponentThemes.chipStyle].
  ///
  /// Doesn't use `backgroundColor`, `sideColor`, `padding` and `side`. Also
  /// uses `tapTargetSize`.
  final ComicStyle? style;

  /// The name of the group.
  final String name;

  /// The people in the group.
  final List<ComicPerson> people;

  /// {@template comic.onPressed}
  /// Called when pressed; null disables it.
  /// {@endtemplate}
  final VoidCallback? onPressed;

  /// {@template comic.focusNode}
  /// The focus node; null creates one.
  /// {@endtemplate}
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.chipStyle], const {});
    return comicSized(
      look,
      ComicPressable(
        look: look,
        // An app's outline shapes the chip's press and focus; Comic's own otherwise.
        outline: comicGivesOutline(look)
            ? WidgetStatePropertyAll(
                comicShapeOr(look, t.shapes.small, t, RawCorner.small),
              )
            : null,
        focusNode: focusNode,
        autofocus: autofocus,
        onPressed: onPressed,
        semanticLabel: name,
        button: onPressed != null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (people.isNotEmpty) ...[
              ComicPeople(people, overlap: true, max: 3),
              const SizedBox(width: ComicSpace.close),
            ],
            Flexible(
              child: ComicCapLabel(
                child: Text(
                  upperCaseFor(name, Localizations.maybeLocaleOf(context)),
                  semanticsLabel: name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: comicTextStyle(
                    t.type.letter(
                      t.desk ? 24 : 20,
                      lineHeight: 1,
                      tracking: .05,
                    ),
                    look,
                  ),
                ),
              ),
            ),
            if (onPressed != null) ...[
              const SizedBox(width: ComicSpace.close),
              ComicGlyph(
                RawGlyph.dropdown,
                size: 18,
                color: look.foregroundColor ?? t.colors.text,
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(StringProperty('name', name))
      ..add(
        IterableProperty<ComicPerson>('people', people, defaultValue: const []),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink(this.item, this.on);
  final ComicNavItem item;
  final bool on;
  @override
  Widget build(BuildContext context) => _NavTap(
    item: item,
    on: on,
    child: comicLinkItem(context, item, on: on),
  );
}

/// The navigation bar at the bottom of a phone.
///
/// [ComicAppShell] shows one by itself. Use this only in a layout of your own.
///
/// ```dart
/// ComicNavigationBar(destinations: const [ComicNavItem(label: 'Home', short: 'Home', icon: Icon(ComicGlyphs.house))], selectedIndex: 0, onDestinationSelected: select)
/// ```
class ComicNavigationBar extends StatelessWidget {
  /// A bar with [destinations].
  const ComicNavigationBar({
    super.key,
    this.style,
    required this.destinations,
    this.selectedIndex = 0,
    this.onDestinationSelected,
    this.action,
  });

  /// Its style, over [ComicComponentThemes.navigationBarStyle].
  ///
  /// Doesn't use `foregroundColor`, `textStyle` and `depth`. Also uses
  /// `shadows`.
  final ComicStyle? style;

  /// The destinations, in order.
  final List<ComicNavItem> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination, in place of its own
  /// `onPressed`.
  final ValueChanged<int>? onDestinationSelected;

  /// The app's main action, in the middle of the bar.
  final ComicAppAction? action;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final look = comicStyleOf([
      style,
      t.components.navigationBarStyle,
    ], const {});
    final bottom = MediaQuery.paddingOf(context).bottom;
    Widget word(String w, Color ink) => comicTabWord(t, w, ink);
    Widget tab(int i) {
      final on = i == selectedIndex;
      return Expanded(
        child: RawNavigationItem(
          index: i,
          child: _NavTap(
            item: destinations[i],
            onPressed: onDestinationSelected == null
                ? null
                : () => onDestinationSelected!(i),
            on: on,
            builder: (context, states) =>
                comicTabItem(context, destinations[i], on: on, states: states),
          ),
        ),
      );
    }

    return RawNavigationGroup(
      mode: RawNavigationMode.bar,
      selectedIndex: selectedIndex,
      count: destinations.length,
      child: comicSized(
        look,
        DecoratedBox(
          decoration: comicBarDecoration(
            look,
            t,
            BoxDecoration(
              color: look.backgroundColor ?? c.card,
              border: Border(
                top:
                    look.side ??
                    BorderSide(
                      color: look.sideColor ?? c.darkModeLine,
                      width: t.borderWidth(3),
                    ),
              ),
            ),
          ),
          child: Padding(
            padding:
                look
                    .padding(Directionality.of(context))
                    ?.add(EdgeInsets.only(bottom: bottom)) ??
                EdgeInsets.fromLTRB(
                  ComicSpace.close,
                  ComicSpace.close,
                  ComicSpace.close,
                  10 + bottom,
                ),
            child: Row(
              crossAxisAlignment: action == null
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.end,
              children: [
                for (var i = 0; i <= destinations.length; i++) ...[
                  if (action != null && i == (destinations.length + 1) ~/ 2)
                    Expanded(
                      child: _TabAct(action: action!, word: word),
                    ),
                  if (i < destinations.length) tab(i),
                ],
              ],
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
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IterableProperty<ComicNavItem>('destinations', destinations))
      ..add(IntProperty('selectedIndex', selectedIndex, defaultValue: 0))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(
        DiagnosticsProperty<ComicAppAction>(
          'action',
          action,
          defaultValue: null,
        ),
      );
  }
}

class _TabAct extends StatelessWidget {
  const _TabAct({required this.action, required this.word});
  final ComicAppAction action;
  final Widget Function(String, Color) word;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    return ComicPressable(
      key: action.key,
      onPressed: action.onPressed,
      semanticLabel: action.label,
      tint: false,
      ring: false,
      // The tab face's geometry, a little wider: its glyph on the tabs' glyph line and its words on theirs.
      builder: (context, states) => Padding(
        padding: const EdgeInsets.only(top: ComicSpace.tight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ComicHighlight(
              states: states,
              shape: t.shapes.small,
              tintColor: action.accent ? c.onPrimary : null,
              child: ComicStateDecoration.box(
                width: 56,
                height: 32,
                decoration: ShapeDecoration(
                  color: action.accent
                      ? c.primary
                      : c.dark
                      ? c.card
                      : c.control,
                  shape: t.shapes.small.copyWith(
                    side: BorderSide(
                      color: c.darkModeLine,
                      width: t.borderWidth(3),
                    ),
                  ),
                ),
                child: ComicGlyphBox(
                  action.icon,
                  size: 23,
                  color: action.accent
                      ? c.onPrimary
                      : c.dark
                      ? c.text
                      : c.onPaper,
                ),
              ),
            ),
            if (action.label.isNotEmpty || action.labelWidget != null) ...[
              const SizedBox(height: ComicSpace.nib),
              comicTabWord(t, action.label, c.text, action.labelWidget),
            ],
          ],
        ),
      ),
    );
  }
}

// ui_core's shell names a place by its label and asks Comic's faces to draw it: the place's own icon widget, so the
// shell's glyph slot carries a blank.
const Widget _drawnByThePlace = SizedBox.shrink();

/// The main action of an app, such as to add something.
///
/// [ComicAppShell] shows it in the middle of the bar on a phone, at the top of
/// the rail, and at the end of the top bar on a desktop.
///
/// ```dart
/// ComicAppAction(icon: Icon(ComicGlyphs.plus), label: 'Add', onPressed: add)
/// ```
@immutable
class ComicAppAction with Diagnosticable {
  /// An action with [icon] and [label].
  const ComicAppAction({
    this.labelWidget,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.accent = true,
    this.key,
  });

  /// The label as a widget, shown in place of [label]. A screen reader still
  /// reads [label].
  final Widget? labelWidget;

  /// The icon.
  final Widget icon;

  /// The label, under the icon on a phone and beside it on a desktop.
  final String label;

  /// Called when pressed.
  final VoidCallback onPressed;

  /// Whether it is filled with the accent colour.
  final bool accent;

  /// The key of the button.
  final Key? key;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(StringProperty('label', label))
      ..add(
        FlagProperty(
          'accent',
          value: accent,
          ifFalse: 'plain',
          defaultValue: true,
        ),
      );
  }
}

/// The navigation of an app around its pages: a bar at the bottom of a phone, a
/// rail at the side below [comicDeskWidth], and links at the top of a desktop.
///
/// Use [ComicAppShell.branches] to give each destination its own pages.
///
/// ```dart
/// ComicAppShell.branches(destinations: const [ComicNavItem(label: 'Home', short: 'Home', icon: Icon(ComicGlyphs.house)), ComicNavItem(label: 'Alerts', short: 'Alerts', icon: Icon(ComicGlyphs.bell))], selectedIndex: place, onDestinationSelected: (index) => setState(() => place = index), branches: [(context) => const Text('Home'), (context) => const Text('Alerts')])
/// ```
class ComicAppShell extends StatefulWidget {
  /// The navigation around [body].
  const ComicAppShell({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required Widget this.body,
    this.brand,
    this.action,
    this.modeForWidth = ComicAppShell.modeFor,
    this.showNavigation = true,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination,
       hideBarOnPush = false;

  /// The navigation, with pages of its own for each destination. The first one
  /// is built by [branches].
  const ComicAppShell.branches({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required List<WidgetBuilder> this.branches,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.hideBarOnPush = true,
    this.brand,
    this.action,
    this.modeForWidth = ComicAppShell.modeFor,
    this.showNavigation = true,
  }) : body = null;

  /// The navigation for a width: a bar below 600, a rail below
  /// [comicDeskWidth], and links at the top from there on.
  static RawNavigationMode modeFor(double width) => width < 600
      ? RawNavigationMode.bar
      : width < comicDeskWidth
      ? RawNavigationMode.rail
      : RawNavigationMode.top;

  /// The destinations, in order.
  final List<ComicNavItem> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination.
  final ValueChanged<int> onDestinationSelected;

  /// The page; null with [ComicAppShell.branches].
  final Widget? body;

  /// Builds the first page of each destination; null with a [body].
  final List<WidgetBuilder>? branches;

  /// The keys of the destinations' navigators, to open a page from outside;
  /// null creates them.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where back goes from the first page of a destination.
  final RawBranchBackBehavior backBehavior;

  /// Whether a pushed page hides the bottom bar on a phone.
  final bool hideBarOnPush;

  /// The name of the app, at the start of the top bar on a desktop.
  ///
  /// On a phone only a page without a title shows it.
  final String? brand;

  /// The app's main action.
  final ComicAppAction? action;

  /// Chooses the navigation for the width; [modeFor] by default.
  final RawNavigationModeForWidth modeForWidth;

  /// Whether the navigation bar of a phone shows.
  final bool showNavigation;

  @override
  State<ComicAppShell> createState() => _ComicAppShellState();

  Widget _build(BuildContext context, GlobalKey bar) {
    final places = [
      for (final d in destinations)
        RawNavigationDestination(
          label: d.badgeLabel == null ? d.label : '${d.label}, ${d.badgeLabel}',
          icon: _drawnByThePlace,
          data: d,
        ),
    ];
    Widget destination(
      BuildContext context,
      RawNavigationDestination place,
      RawDestinationDetails details,
    ) {
      final t = ComicTheme.of(context);
      final item = destinations[details.index];
      final on = details.states.contains(WidgetState.selected);
      return KeyedSubtree(
        key: item.key,
        child: switch (details.mode) {
          RawNavigationMode.bar => comicTabItem(
            context,
            item,
            on: on,
            states: details.states,
          ),
          RawNavigationMode.top => ComicHighlight(
            states: details.states,
            shape: t.shapes.small,
            child: comicLinkItem(context, item, on: on),
          ),
          RawNavigationMode.rail => comicRailItem(
            context,
            item,
            on: on,
            states: details.states,
          ),
          RawNavigationMode.sidebar => ComicHighlight(
            states: details.states,
            shape: t.shapes.small,
            child: comicDrawerItem(context, item, on: on),
          ),
        },
      );
    }

    Widget navigation(BuildContext context, RawNavigationDetails details) =>
        switch (details.mode) {
          RawNavigationMode.bar => _ShellBar(
            key: bar,
            details: details,
            action: action,
          ),
          RawNavigationMode.top => _ShellMasthead(
            details: details,
            brand: brand,
            action: action,
          ),
          RawNavigationMode.rail => _ShellSide(
            details: details,
            action: action,
            width: 88,
          ),
          RawNavigationMode.sidebar => _ShellSide(
            details: details,
            brand: brand,
            action: action,
            width: 304,
          ),
        };
    final branches = this.branches;
    // A toast or a snack bar raised over the app's own pages stands above the tab bar.
    return ComicFooterClear(
      footer: bar,
      child: ComicChromeScope(
        brand: ComicBrand(name: brand ?? ''),
        nav: destinations,
        active: selectedIndex,
        shellDrawn: true,
        child: branches == null
            ? RawAdaptiveShell(
                destinations: places,
                selectedIndex: selectedIndex,
                onDestinationSelected: onDestinationSelected,
                destinationBuilder: destination,
                navigationBuilder: navigation,
                modeForWidth: modeForWidth,
                showNavigation: showNavigation,
                body: body!,
              )
            : RawAdaptiveShell.branches(
                destinations: places,
                selectedIndex: selectedIndex,
                onDestinationSelected: onDestinationSelected,
                destinationBuilder: destination,
                navigationBuilder: navigation,
                modeForWidth: modeForWidth,
                showNavigation: showNavigation,
                hideBarOnPush: hideBarOnPush,
                backBehavior: backBehavior,
                navigatorKeys: navigatorKeys,
                branches: branches,
              ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ComicNavItem>('destinations', destinations))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(IntProperty('branches', branches?.length, defaultValue: null))
      ..add(
        IterableProperty<GlobalKey<NavigatorState>>(
          'navigatorKeys',
          navigatorKeys,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<RawBranchBackBehavior>(
          'backBehavior',
          backBehavior,
          defaultValue: RawBranchBackBehavior.firstDestination,
        ),
      )
      ..add(
        FlagProperty(
          'hideBarOnPush',
          value: hideBarOnPush,
          ifTrue: 'bar hidden on push',
        ),
      )
      ..add(
        ObjectFlagProperty<RawNavigationModeForWidth>(
          'modeForWidth',
          modeForWidth,
          ifPresent: modeForWidth == ComicAppShell.modeFor ? null : 'custom',
        ),
      )
      ..add(StringProperty('brand', brand, defaultValue: null))
      ..add(
        DiagnosticsProperty<ComicAppAction>(
          'action',
          action,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'showNavigation',
          value: showNavigation,
          ifFalse: 'navigation hidden',
          defaultValue: true,
        ),
      );
  }
}

class _ComicAppShellState extends State<ComicAppShell> {
  final _bar = GlobalKey(debugLabel: 'ComicAppShell bar');

  @override
  Widget build(BuildContext context) => widget._build(context, _bar);
}

// The shell's tab bar: the places' tabs across a phone's foot, the act a balloon rising from the middle. The act stands
// over a gap among the tabs, outside the tab bar a screen reader hears, which holds the tabs alone.
class _ShellBar extends StatelessWidget {
  const _ShellBar({super.key, required this.details, required this.action});
  final RawNavigationDetails details;
  final ComicAppAction? action;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final act = action;
    final count = details.destinations.length;
    final middle = (count + 1) ~/ 2;
    final slots = act == null ? count : count + 1;
    final tabs = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i <= count; i++) ...[
          if (act != null && i == middle) const Expanded(child: SizedBox()),
          if (i < count) Expanded(child: details.destinations[i]),
        ],
      ],
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.card,
        border: Border(
          top: BorderSide(color: c.darkModeLine, width: t.borderWidth(3)),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          ComicSpace.close,
          ComicSpace.close,
          ComicSpace.close,
          10 + bottom,
        ),
        child: act == null
            ? details.group(tabs)
            : Stack(
                alignment: AlignmentDirectional.bottomCenter,
                children: [
                  details.group(tabs),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var i = 0; i < slots; i++)
                        Expanded(
                          child: i == middle
                              ? _TabAct(
                                  action: act,
                                  word: (w, ink) => comicTabWord(t, w, ink),
                                )
                              : const SizedBox(),
                        ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

// The shell's masthead: the app's name, its places as lettered links, and the act at the end, on the page's measure.
class _ShellMasthead extends StatelessWidget {
  const _ShellMasthead({
    required this.details,
    required this.brand,
    required this.action,
  });
  final RawNavigationDetails details;
  final String? brand;
  final ComicAppAction? action;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final name = brand ?? '';
    final act = action;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.card,
        border: Border(
          bottom: BorderSide(color: c.darkModeLine, width: t.borderWidth(3)),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: ComicSpace.nib),
          child: SizedBox(
            height: 75,
            child: _OnMeasure(
              measure: _pageMeasure,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ComicSpace.tier,
                ),
                child: Row(
                  children: [
                    if (name.isNotEmpty) ...[
                      Flexible(
                        flex: 0,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Semantics(
                            header: true,
                            child: ComicLogo(name),
                          ),
                        ),
                      ),
                      const SizedBox(width: ComicSpace.tier + ComicSpace.tight),
                    ],
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: details.group(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (final (i, place)
                                    in details.destinations.indexed) ...[
                                  if (i > 0)
                                    const SizedBox(width: ComicSpace.close),
                                  place,
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (act != null) ...[
                      const SizedBox(width: ComicSpace.gap),
                      _ShellAct(action: act),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// The shell's rail or sidebar: the places in a column at the window's start, on the card with the bar's rule at its
// end; the act above them, and on a sidebar the app's name at its head.
class _ShellSide extends StatelessWidget {
  const _ShellSide({
    required this.details,
    required this.action,
    required this.width,
    this.brand,
  });
  final RawNavigationDetails details;
  final ComicAppAction? action;
  final double width;
  final String? brand;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final name = brand ?? '';
    final act = action;
    final rail = width < 120;
    return ComicStateDecoration(
      decoration: BoxDecoration(
        color: c.card,
        border: BorderDirectional(
          end: BorderSide(color: c.darkModeLine, width: t.borderWidth(3)),
        ),
      ),
      child: SizedBox(
        width: width,
        // The window's start edge: its notch or rounded corner stays clear; the page beside keeps the end's.
        child: SafeArea(
          left: Directionality.of(context) == TextDirection.ltr,
          right: Directionality.of(context) == TextDirection.rtl,
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: rail ? 0 : ComicSpace.near,
              vertical: ComicSpace.near,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: rail
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.stretch,
              children: [
                if (name.isNotEmpty) ...[
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Semantics(header: true, child: ComicLogo(name)),
                    ),
                  ),
                  const SizedBox(height: ComicSpace.gap),
                ],
                if (act != null) ...[
                  Align(
                    alignment: rail
                        ? Alignment.center
                        : AlignmentDirectional.centerStart,
                    child: _ShellAct(action: act),
                  ),
                  const SizedBox(height: ComicSpace.gap),
                ],
                for (final (i, place) in details.destinations.indexed) ...[
                  if (i > 0 && !rail)
                    SizedBox(height: t.focus.gap + t.focus.width),
                  place,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A page: a [topBar], a [body], and a [footer] for its button.
///
/// The body scrolls, has the page's margins and is at most [maxWidth] wide.
/// While a phone's keyboard is open, the page ends above it.
///
/// ```dart
/// ComicScaffold(topBar: ComicAppBar(title: Text('Your stay')), body: ComicSections(children: [ComicTier(children: [a, b])]))
/// ```
class ComicScaffold extends StatelessWidget {
  /// A page with [body].
  const ComicScaffold({
    super.key,
    this.style,
    required this.body,
    this.topBar,
    this.footer,
    this.scroll = true,
    this.fullBleed = false,
    this.maxWidth = readableWidth,
    this.scrollController,
  });

  /// Its style, over [ComicComponentThemes.scaffoldStyle].
  ///
  /// Doesn't use `foregroundColor`, `textStyle` and `depth`. Also uses
  /// `shadows`.
  final ComicStyle? style;

  /// The default of [maxWidth], for text, lists and forms.
  static const double readableWidth = 880;

  /// The page's content.
  final Widget body;

  /// The bar at the top, usually a `ComicAppBar`.
  final Widget? topBar;

  /// Something that stays at the bottom, such as the main button. In a wide
  /// window it is at the end.
  final Widget? footer;

  /// Whether [body] scrolls. Set it to false for one that scrolls by itself.
  final bool scroll;

  /// Whether [body] fills the page, without margins.
  final bool fullBleed;

  /// The most the content can be wide.
  ///
  /// 640 is good for a form, and [double.infinity] uses the whole window.
  final double maxWidth;

  /// The scroll controller of the page. Dispose it yourself.
  final ScrollController? scrollController;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final look = comicStyleOf([style, t.components.scaffoldStyle], const {});
    final chrome = ComicChromeScope.maybeOf(context);
    final sheet =
        RawRoutePresentation.of(context) == RawRoutePresentation.sheet;
    final ground = look.backgroundColor ?? (sheet ? c.card : c.background);
    final inset =
        look.padding(Directionality.of(context)) ??
        (t.desk
            ? const EdgeInsets.fromLTRB(
                ComicSpace.tier,
                ComicSpace.room,
                ComicSpace.tier,
                ComicSpace.spread + ComicSpace.gap,
              )
            : const EdgeInsets.fromLTRB(
                ComicSpace.near,
                ComicSpace.near,
                ComicSpace.near,
                ComicSpace.room,
              ));
    final bar =
        topBar ?? (chrome != null && !sheet ? const ComicAppBar() : null);
    final bar0 = topBar;
    // A desktop bar carries the app's nav, so the page's own title stands at the head of its column.
    final title = t.desk && chrome != null && !sheet && bar0 is ComicAppBar
        ? bar0.title
        : null;
    // Under ComicAppShell's masthead a page has no bar of its own: its way back and its actions stand in that head,
    // beside its title.
    final head =
        t.desk &&
            !sheet &&
            (chrome?.shellDrawn ?? false) &&
            bar0 is ComicAppBar &&
            bar0.logo == null
        ? bar0
        : null;
    final exit = head == null
        ? null
        : head.leading ?? ComicAppBar.autoLeading(context);
    final Widget? heading = title == null
        ? null
        : comicText(
            title,
            comicDisplayFor(
              comicTextOf(title) ?? '',
              t.type.section,
              locale: Localizations.maybeLocaleOf(context),
            ),
            capitals: true,
          );
    final Widget? headRow =
        head == null || (exit == null && head.actions.isEmpty)
        ? heading
        : Row(
            children: [
              if (exit != null) ...[
                exit,
                const SizedBox(width: ComicSpace.gap),
              ],
              Expanded(child: heading ?? const SizedBox.shrink()),
              for (final a in head.actions) ...[
                const SizedBox(width: ComicSpace.gap),
                a,
              ],
            ],
          );
    final inner = headRow == null
        ? body
        : ComicColumn(
            gap: 16,
            children: [
              headRow,
              if (scroll) body else ComicGrow(child: body),
            ],
          );
    // The page's measure: the width of its column with its gutters, which the top bar's and the footer's contents keep
    // to. A sheet is narrower than any column.
    final measure = fullBleed || sheet
        ? double.infinity
        : (maxWidth + inset.horizontal).clamp(0.0, _pageMeasure);
    // The page body holds the page's margins; its panels and words keep to them.
    final Widget region = Padding(padding: inset, child: inner);
    final Widget column = fullBleed
        ? inner
        : _OnMeasure(measure: measure, child: region);
    final Widget content = scroll
        ? ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: t.desk),
            child: SingleChildScrollView(
              controller: scrollController,
              // Scroll offsets repaint the viewport. Keep the static page's
              // display list separate so scrolling only moves its layer.
              child: RepaintBoundary(child: column),
            ),
          )
        : column;
    // Halftone belongs to editorial art. A form or settings page needs a quiet
    // ground so its fields, status and focus are the visual hierarchy.
    final page = ColoredBox(color: ground, child: content);
    // A snack bar raised from the page stands above its footer.
    return RawStatusBarScrollToTop(
      child: comicSized(
        look,
        _FooterHost(
          builder: (footerKey) => ComicBurstLedger(
            child: ColoredBox(
              color: ground,
              child: RawAboveKeyboard(
                child: Column(
                  mainAxisSize: sheet ? MainAxisSize.min : MainAxisSize.max,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (bar != null && head == null)
                      _PageMeasure(measure: measure, child: bar),
                    sheet ? Flexible(child: page) : Expanded(child: page),
                    // The tab bar draws its own rule and keeps clear of the home indicator: it stands bare. The app's toasts
                    // stand above the footer.
                    if (footer is ComicNavigationBar)
                      RawToasterKeepClear(
                        child: KeyedSubtree(key: footerKey, child: footer!),
                      )
                    else if (footer != null)
                      RawToasterKeepClear(
                        child: DecoratedBox(
                          key: footerKey,
                          decoration: comicBarDecoration(
                            look,
                            t,
                            BoxDecoration(
                              color: c.card,
                              border: Border(
                                top:
                                    look.side ??
                                    BorderSide(
                                      color: look.sideColor ?? c.darkModeLine,
                                      width: t.borderWidth(3),
                                    ),
                              ),
                            ),
                          ),
                          child: SafeArea(
                            top: false,
                            // From 600 wide the act is as wide as its words and ends where the page's column ends. What fills a
                            // width, a field, fills the column, on a desktop 360 of it.
                            child: _OnMeasure(
                              measure: sheet ? double.infinity : measure,
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: t.desk && !sheet
                                      ? ComicSpace.tier
                                      : ComicSpace.near,
                                  vertical: ComicSpace.near,
                                ),
                                child: t.width >= 600 && !sheet
                                    ? Align(
                                        alignment:
                                            AlignmentDirectional.centerEnd,
                                        heightFactor: 1,
                                        child: ConstrainedBox(
                                          constraints: BoxConstraints(
                                            maxWidth: t.desk
                                                ? 360
                                                : double.infinity,
                                          ),
                                          child: footer!,
                                        ),
                                      )
                                    : footer!,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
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
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(
        FlagProperty(
          'scroll',
          value: scroll,
          ifFalse: 'scroll: false',
          defaultValue: true,
        ),
      )
      ..add(
        FlagProperty(
          'fullBleed',
          value: fullBleed,
          ifTrue: 'fullBleed',
          defaultValue: false,
        ),
      )
      ..add(DoubleProperty('maxWidth', maxWidth, defaultValue: readableWidth))
      ..add(
        DiagnosticsProperty<ScrollController>(
          'scrollController',
          scrollController,
          defaultValue: null,
        ),
      );
  }
}

/// The sections of a page, below each other with the usual space between them.
///
/// ```dart
/// ComicSections(children: [ComicTier(children: [a, b]), const ComicSectionHeader(Text('Coming up')), ComicTier(children: [c, d, e])])
/// ```
class ComicSections extends StatelessWidget {
  /// Creates a [ComicSections].
  const ComicSections({super.key, required this.children});

  /// The sections.
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => ComicColumn(
    gap: ComicTheme.of(context).desk ? 16 : 10,
    children: children,
  );
}

/// The button that goes back, or that closes a sheet.
///
/// [ComicAppBar] has one by itself.
///
/// ```dart
/// ComicBackButton(onPressed: () => Navigator.of(context).maybePop())
/// ```
class ComicBackButton extends StatelessWidget {
  /// Creates a [ComicBackButton].
  const ComicBackButton({
    super.key,
    this.style,
    this.close = false,
    this.onPressed,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  /// Its style, over [ComicComponentThemes.iconButtonStyle].
  ///
  /// Doesn't use `padding`. Also uses `iconColor`, `overlayColor`, `iconSize`
  /// and `tapTargetSize`.
  final ComicStyle? style;

  /// The name for a screen reader; "Back" or "Close" in the app's language when
  /// null.
  final String? semanticLabel;

  /// Whether it is a cross instead of an arrow.
  final bool close;

  /// {@macro comic.onPressed}
  final VoidCallback? onPressed;

  /// {@macro comic.focusNode}
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return ComicIconButton(
      style: style,
      focusNode: focusNode,
      autofocus: autofocus,
      ComicGlyph(close ? RawGlyph.close : RawGlyph.back),
      semanticLabel:
          semanticLabel ??
          (close
              ? RawWidgetsLocalizations.of(context).closeButtonLabel
              : RawWidgetsLocalizations.of(context).backButtonTooltip),
      size: 38,
      // The way out stands on its bar's start keyline, its target growing toward the end.
      targetAlignment: AlignmentDirectional.centerStart,
      onPressed: onPressed,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'close',
          value: close,
          ifTrue: 'close',
          defaultValue: false,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

/// The bar at the top of a page, with its [title] and [actions]. It has a back
/// button by itself, or a close button in a sheet.
///
/// On a desktop with a [ComicAppShell], the title and the actions are at the
/// top of the page instead.
///
/// ```dart
/// ComicAppBar(title: Text('The plan'), leading: ComicAppBar.autoLeading(context, key: const ValueKey('back')), actions: [ComicIconButton(Icon(ComicGlyphs.share2), semanticLabel: 'Share')])
/// ```
class ComicAppBar extends StatelessWidget {
  /// A bar with [title].
  const ComicAppBar({
    super.key,
    this.style,
    this.title,
    this.leading,
    this.logo,
    this.actions = const [],
  });

  /// Its style, over [ComicComponentThemes.appBarStyle].
  ///
  /// Doesn't use `depth` and `iconSize`. Also uses `shadows`.
  final ComicStyle? style;

  /// The title of the page.
  final Widget? title;

  /// Something before the title, in place of the back button.
  final Widget? leading;

  /// Something in place of the title, such as a `ComicGroupChip`.
  final Widget? logo;

  /// The buttons at the end.
  final List<Widget> actions;

  /// The back or close button for the current route; null on the first page of
  /// a destination.
  static Widget? autoLeading(BuildContext context, {Key? key}) {
    final register = RawRoutePresentation.of(context);
    if (register == RawRoutePresentation.root) return null;
    return ComicBackButton(
      key: key,
      close: register == RawRoutePresentation.sheet,
      onPressed: () => Navigator.of(context).maybePop(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final look = comicStyleOf([style, t.components.appBarStyle], const {});
    final chrome = ComicChromeScope.maybeOf(context);
    final sheet =
        RawRoutePresentation.of(context) == RawRoutePresentation.sheet;
    final exit = leading ?? autoLeading(context);
    final gap = t.desk ? 18.0 : 10.0;
    // Under ComicAppShell on a desktop the shell's masthead carries the app's name, its places and its act: the page's
    // bar keeps its way back and its own actions, and stands away when it has neither.
    final underMasthead = t.desk && !sheet && (chrome?.shellDrawn ?? false);
    if (underMasthead && exit == null && actions.isEmpty && logo == null) {
      return const SizedBox.shrink();
    }
    final masthead = t.desk && chrome != null && !sheet && !underMasthead;
    final name = underMasthead ? '' : chrome?.brand.name ?? '';
    final showTitle = title != null && !masthead && !underMasthead;
    final Widget? who = logo != null
        ? logo!
        : showTitle
        ? ComicCapLabel(
            child: comicText(
              title!,
              comicTextStyle(
                comicDisplayFor(
                  (comicTextOf(title) ?? ''),
                  t.type.letter(t.desk ? 34 : 26, lineHeight: 1),
                  locale: Localizations.maybeLocaleOf(context),
                ),
                look,
              ),
              capitals: true,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          )
        : name.isNotEmpty
        ? FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: ComicLogo(name),
          )
        : null;
    final shellAction = masthead ? chrome.action : null;
    final action = shellAction == null
        ? null
        : ComicAppAction(
            icon: Icon(shellAction.icon),
            label: shellAction.label ?? '',
            accent: shellAction.accent,
            key: shellAction.key,
            onPressed: () => shellAction.onPressed(context),
          );
    return comicSized(
      look,
      DecoratedBox(
        decoration: comicBarDecoration(
          look,
          t,
          BoxDecoration(
            color: look.backgroundColor ?? c.card,
            border: Border(
              bottom:
                  look.side ??
                  BorderSide(
                    color: look.sideColor ?? c.darkModeLine,
                    width: t.borderWidth(3),
                  ),
            ),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.only(bottom: ComicSpace.nib),
            child: SizedBox(
              height: t.desk && !underMasthead ? 75 : 57,
              // On a desktop the bar's words keep to the page's column, as the title at its head does.
              // A bar that carries the app's name is the app's masthead: it spans the desktop's frame, as the shell's does.
              child: _OnMeasure(
                measure: !t.desk
                    ? double.infinity
                    : logo != null
                    ? _pageMeasure
                    : _PageMeasure.of(context),
                child: Padding(
                  padding:
                      look.padding(Directionality.of(context)) ??
                      EdgeInsets.symmetric(
                        horizontal: t.desk ? ComicSpace.tier : ComicSpace.near,
                      ),
                  child: Row(
                    children: [
                      if (exit != null) ...[exit, SizedBox(width: gap)],
                      if (who != null)
                        masthead || logo == null && !showTitle
                            ? Flexible(flex: 0, child: who)
                            : Expanded(
                                child: Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: who,
                                ),
                              ),
                      if (masthead) ...[
                        const SizedBox(
                          width: ComicSpace.tier + ComicSpace.tight,
                        ),
                        Expanded(
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (
                                    var i = 0;
                                    i < chrome.nav.length;
                                    i++
                                  ) ...[
                                    if (i > 0)
                                      const SizedBox(width: ComicSpace.close),
                                    _NavLink(chrome.nav[i], i == chrome.active),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ] else if (who == null || (logo == null && !showTitle))
                        const Spacer(),
                      if (action != null) ...[
                        SizedBox(width: gap),
                        _ShellAct(action: action),
                      ],
                      for (final a in actions) ...[SizedBox(width: gap), a],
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('leading', leading, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('logo', logo, defaultValue: null));
  }
}

class _ShellAct extends StatelessWidget {
  const _ShellAct({required this.action});
  final ComicAppAction action;
  @override
  Widget build(BuildContext context) {
    final label = action.label;
    final t = ComicTheme.of(context);
    // The accent action: the filled button with its words, or, with none, the icon button in its fill.
    return action.accent && label.isNotEmpty
        ? ComicButton.filled(
            key: action.key,
            icon: action.icon,
            size: ComicButtonSize.small,
            onPressed: action.onPressed,
            child: Text(label),
          )
        : ComicIconButton(
            action.icon,
            key: action.key,
            semanticLabel: label,
            onPressed: action.onPressed,
            style: action.accent
                ? ComicStyle(
                    backgroundColor: WidgetStatePropertyAll(t.colors.primary),
                    foregroundColor: WidgetStatePropertyAll(t.colors.onPrimary),
                  )
                : null,
          );
  }
}

class _NoPicturePainter extends CustomPainter {
  _NoPicturePainter(this.fill, this.line, this.small);
  final Color fill, line;
  final bool small;
  @override
  void paint(Canvas canvas, Size s) {
    final w = small ? 26.0 : 72.0, h = small ? 22.0 : 60.0;
    canvas.translate((s.width - w) / 2, (s.height - h) / 2);
    final star = comicPolyPath(
      comicBurstPoints(w, h, spikes: small ? 8 : 12, pad: 1),
    );
    canvas.drawPath(star, comicFillPaint(fill));
    canvas.drawPath(
      star,
      comicStrokePaint(line, small ? 1.5 : 2.5)..strokeJoin = StrokeJoin.miter,
    );
  }

  @override
  bool shouldRepaint(_NoPicturePainter o) =>
      o.fill != fill || o.line != line || o.small != small;
}

/// A picture with an outline, as wide as the space for it.
///
/// Until it has loaded, or when it can't, it shows the [placeholder].
///
/// ```dart
/// ComicMedia(image: AssetImage('images/first.png'), aspect: 1, semanticLabel: 'First piece')
/// ```
class ComicMedia extends StatelessWidget {
  /// Creates a [ComicMedia].
  const ComicMedia({
    super.key,
    this.style,
    this.image,
    this.placeholder,
    this.aspect = 4 / 3,
    this.semanticLabel,
    this.fit = BoxFit.cover,
    this.width,
    this.bare = false,
  });

  /// Its style.
  ///
  /// Doesn't use `foregroundColor`, `sideColor`, `padding` and `textStyle`.
  final ComicStyle? style;

  /// The picture; null shows the [placeholder].
  final ImageProvider? image;

  /// What shows until the picture has loaded; dots when null.
  final Widget? placeholder;

  /// The width divided by the height of the picture.
  final double aspect;

  /// What the picture shows, for a screen reader.
  final String? semanticLabel;

  /// How the picture fills the frame.
  final BoxFit fit;

  /// The width, for a small picture in a row; null fills the space.
  final double? width;

  /// Whether it has only a line below, for a picture at the top of a panel.
  final bool bare;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final look = comicStyleOf([style], const {});
    final small = width != null && width! < 72;
    final outline = comicPartShape(t, look, RawCorner.medium);
    final fallback =
        placeholder ??
        ColoredBox(
          color: look.backgroundColor ?? c.inset,
          child: ComicBenDay(
            color: c.dotTint,
            pitch: 10,
            radius: 2,
            child: CustomPaint(
              painter: _NoPicturePainter(c.card, c.textSecondary, small),
              child: const SizedBox.expand(),
            ),
          ),
        );
    final picture = Semantics(
      image: semanticLabel != null,
      label: semanticLabel,
      child: AspectRatio(
        aspectRatio: aspect,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: bare
              ? BoxDecoration(
                  border: Border(
                    bottom:
                        look.side ??
                        BorderSide(
                          color: c.darkModeLine,
                          width: t.borderWidth(3),
                        ),
                  ),
                )
              : ShapeDecoration(
                  shape: outline.copyWith(
                    side:
                        look.side ??
                        BorderSide(color: c.darkModeLine, width: small ? 2 : 3),
                  ),
                ),
          child: ClipPath(
            clipper: ShapeBorderClipper(
              shape: bare ? const RoundedRectangleBorder() : outline,
            ),
            child: switch (image) {
              final picture? => comicPicture(
                picture,
                placeholder: fallback,
                fit: fit,
              ),
              null => fallback,
            },
          ),
        ),
      ),
    );
    return comicSized(
      look,
      width == null
          ? ComicFill(maxWidth: 1200, child: picture)
          : comicOwnSize(width: width, child: picture),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      )
      ..add(DoubleProperty('aspect', aspect, defaultValue: 4 / 3))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(EnumProperty<BoxFit>('fit', fit, defaultValue: BoxFit.cover))
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(
        FlagProperty('bare', value: bare, ifTrue: 'bare', defaultValue: false),
      );
  }
}

/// A panel with a picture above its [title], for one of several things, such as
/// a place.
///
/// Put several in a `ComicTier`.
///
/// ```dart
/// ComicPictureCard(image: AssetImage('images/first.png'), title: Text('First piece'), subtitle: Text('Kind A'), trailing: const ComicTag(Text('New')), onPressed: () {})
/// ```
class ComicPictureCard extends StatelessWidget {
  /// Creates a [ComicPictureCard].
  const ComicPictureCard({
    super.key,
    this.image,
    this.placeholder,
    required this.title,
    this.subtitle,
    this.figure,
    this.trailing,
    this.aspect = 4 / 3,
    this.onPressed,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });

  /// The picture; null shows the [placeholder].
  final ImageProvider? image;

  /// What shows until the picture has loaded; dots when null.
  final Widget? placeholder;

  /// Its style, over [ComicComponentThemes.panelStyle], then
  /// [ComicComponentThemes.cardStyle].
  ///
  /// Also uses `overlayColor` and `tapTargetSize`.
  final ComicStyle? style;

  /// The title.
  final Widget title;

  /// The text below the title.
  final Widget? subtitle;

  /// A number, such as a price.
  final Widget? figure;

  /// Something beside the number, such as a `ComicTag`.
  final Widget? trailing;

  /// The width divided by the height of the picture.
  final double aspect;

  /// {@macro comic.onPressed}
  final VoidCallback? onPressed;

  /// {@macro comic.focusNode}
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    return ComicPanel(
      focusNode: focusNode,
      autofocus: autofocus,
      bleed: true,
      style: style,
      onPressed: onPressed,
      semanticLabel: comicTextOf(title),
      child: ComicColumn(
        children: [
          ComicMedia(
            image: image,
            placeholder: placeholder,
            aspect: aspect,
            semanticLabel: comicTextOf(title),
            bare: true,
          ),
          ComicGrow(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                ComicSpace.near,
                ComicSpace.close,
                ComicSpace.near,
                ComicSpace.near,
              ),
              child: ComicColumn(
                children: [
                  comicText(title, t.type.title),
                  if (subtitle != null) comicText(subtitle!, t.type.meta),
                  if (figure != null || trailing != null) ...[
                    const SizedBox(height: ComicSpace.close),
                    // The figure and the tag stand at the card's foot, so a tier's cards keep them on one line whatever
                    // their titles wrap to.
                    const ComicGrow(child: SizedBox.shrink()),
                    ComicSplit(
                      start: figure == null
                          ? const SizedBox.shrink()
                          : comicText(figure!, t.type.number(24)),
                      end: trailing ?? const SizedBox.shrink(),
                      gap: 8,
                      runGap: 6,
                    ),
                  ],
                ],
              ),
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
      ..add(
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      )
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Widget>('figure', figure, defaultValue: null))
      ..add(DoubleProperty('aspect', aspect, defaultValue: 4 / 3))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

/// A page that is loading: a balloon with three dots.
///
/// ```dart
/// ComicLoadingState(semanticLabel: 'Loading issue')
/// ```
class ComicLoadingState extends StatelessWidget {
  /// Creates a [ComicLoadingState].
  const ComicLoadingState({super.key, this.style, this.semanticLabel});

  /// Its style, over [ComicComponentThemes.emptyStateStyle].
  ///
  /// Uses only `foregroundColor`, `padding` and `textStyle`.
  final ComicStyle? style;

  /// The text for a screen reader; "Loading" in the app's language when null.
  final String? semanticLabel;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.emptyStateStyle], const {});
    return Center(
      child: Semantics(
        label:
            semanticLabel ?? RawWidgetsLocalizations.of(context).loadingLabel,
        child: Padding(
          padding:
              look.padding(Directionality.of(context)) ??
              const EdgeInsets.all(ComicSpace.spread),
          child: ComicThought(
            const Text('...'),
            style: ComicStyle(
              textStyle: WidgetStatePropertyAll(
                comicTextStyle(
                  t.type.letter(
                    28,
                    lineHeight: 1,
                    color: t.colors.onPaper,
                    tracking: .1,
                  ),
                  look,
                ),
              ),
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
      DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
    );
    properties.add(
      StringProperty('semanticLabel', semanticLabel, defaultValue: null),
    );
  }
}

/// A page that failed to load, with a button to try again.
///
/// ```dart
/// ComicErrorState(title: Text('Could not load'), message: Text('Check your connection.'), onRetry: () {})
/// ```
class ComicErrorState extends StatelessWidget {
  /// A page with the error [title].
  const ComicErrorState({
    super.key,
    this.style,
    required this.title,
    this.message,
    this.onRetry,
    this.retryLabel,
    this.action,
  });

  /// Its style, over [ComicComponentThemes.emptyStateStyle].
  ///
  /// Uses only `foregroundColor`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final ComicStyle? style;

  /// What went wrong.
  final Widget title;

  /// What to do about it.
  final Widget? message;

  /// Called by the button to try again; null leaves the button out.
  final VoidCallback? onRetry;

  /// A button of your own, in place of the one to try again.
  final Widget? action;

  /// The label of the button; "Try again" in the app's language when null.
  final String? retryLabel;
  @override
  Widget build(BuildContext context) => Center(
    child: ComicEmptyState(
      style: style,
      title: title,
      body: message,
      action:
          action ??
          (onRetry == null
              ? null
              : ComicButton(
                  onPressed: onRetry,
                  child: Text(
                    retryLabel ?? ComicLocalizations.of(context).tryAgain,
                  ),
                )),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('message', message, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onRetry', onRetry))
      ..add(StringProperty('retryLabel', retryLabel, defaultValue: null));
  }
}

// The desktop's frame: the widest the masthead and a page's column stand; past it the frame stands in the middle.
const double _pageMeasure = 1376;

// The measure of the page a top bar stands on, so its words keep to the page's column.
class _PageMeasure extends InheritedWidget {
  const _PageMeasure({required this.measure, required super.child});

  final double measure;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PageMeasure>()?.measure ??
      double.infinity;

  @override
  bool updateShouldNotify(_PageMeasure old) => measure != old.measure;
}

// [child] across [measure], or the width it is given when that is narrower, at the start of the desktop's frame: the
// frame stands in the middle of a window wider than it, and a column narrower than the frame keeps its start keyline.
class _OnMeasure extends StatelessWidget {
  const _OnMeasure({required this.measure, required this.child});

  final double measure;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (measure == double.infinity) return child;
    Widget across(double width, Widget child) => ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: SizedBox(width: double.infinity, child: child),
    );
    return Center(
      heightFactor: 1,
      child: across(
        _pageMeasure,
        Align(
          alignment: AlignmentDirectional.topStart,
          heightFactor: 1,
          child: across(measure, child),
        ),
      ),
    );
  }
}

// Holds a page's footer key for as long as the page stands, and tells what is
// raised from the page where the footer is ([ComicFooterClear]).
class _FooterHost extends StatefulWidget {
  const _FooterHost({required this.builder});

  final Widget Function(GlobalKey footerKey) builder;

  @override
  State<_FooterHost> createState() => _FooterHostState();
}

class _FooterHostState extends State<_FooterHost> {
  final _footer = GlobalKey(debugLabel: 'ComicScaffold.footer');

  @override
  Widget build(BuildContext context) =>
      ComicFooterClear(footer: _footer, child: widget.builder(_footer));
}
