import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawBoxDecoration,
        RawNavigationGroup,
        RawNavigationMode,
        RawToasterKeepClear;

import '../parts/corners.dart' show fluent2RoundEnd;
import '../parts/relief.dart';
import '../chrome_metrics.dart';
import '../localizations.dart';
import '../parts/footer_band.dart';
import '../parts/mobile.dart';
import '../parts/measure.dart';
import '../parts/nav_rows.dart';
import '../parts/well.dart';
import '../styled.dart';
import '../theme.dart';
import 'acrylic.dart';
import 'app_shell.dart';
import 'pressable/pressable.dart';
import 'icon/icon.dart';
import '../parts/words.dart';

/// A destination in the tab bar or the navigation pane.
///
/// ```dart
/// Fluent2NavItem(Fluent2Icon(Fluent2Icons.home), 'Home', ValueKey('open-home'))
/// ```
@immutable
class Fluent2NavItem {
  /// A destination with [icon] and [label].
  const Fluent2NavItem(
    this.icon,
    this.label, [
    this.key,
    this.selectedIcon,
    this.labelWidget,
  ]);

  /// The icon.
  final Widget icon;

  /// The label, also the name for a screen reader.
  final String label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? labelWidget;

  /// The icon while selected; when null, [icon] is drawn filled, or on Windows as it is.
  final Widget? selectedIcon;

  /// The key of the tab or row that is pressed, for tests and tours.
  final Key? key;
}

/// A destination with a heading, a badge, or a group of destinations in it. The navigation pane, the rail, the tab bar
/// and [Fluent2AppShell] take it wherever they take a [Fluent2NavItem].
///
/// With [children] it is a group: pressing it opens and closes it, and it is no destination of its own. In a pane its
/// children open below it, and in the rail and the tab bar beside it. The index of a destination counts those in groups
/// from the top, open or not, and not the groups.
///
/// ```dart
/// Fluent2NavDestination(icon: Fluent2Icon(Fluent2Icons.folder), label: 'Projects', children: [Fluent2NavItem(Fluent2Icon(Fluent2Icons.apps), 'All'), Fluent2NavItem(Fluent2Icon(Fluent2Icons.archive), 'Archived')])
/// ```
class Fluent2NavDestination extends Fluent2NavItem {
  /// A destination with [icon] and [label], or with [children] a group.
  const Fluent2NavDestination({
    required Widget icon,
    required String label,
    Key? key,
    Widget? selectedIcon,
    Widget? labelWidget,
    this.heading,
    this.divider = false,
    this.badge,
    this.children = const [],
  }) : super(icon, label, key, selectedIcon, labelWidget);

  /// The heading above it, for it and those that follow. Only a pane shows it.
  final String? heading;

  /// Whether a line stands above it. Only a pane and a rail show it.
  final bool divider;

  /// Shown at its end, or on its icon in the rail and the tab bar, such as a
  /// [Fluent2Badge]. A closed group shows its own and not those of its
  /// children.
  final Widget? badge;

  /// The destinations in it, which may be groups too. In a pane on the web they
  /// are shown without their icons, as in Fluent's.
  final List<Fluent2NavItem> children;
}

/// A tab bar for the bottom of a phone's screen. [Fluent2AppShell] shows one by itself, so you only need it for a
/// layout of your own.
///
/// ```dart
/// Fluent2NavigationBar(items: tabs, selectedIndex: 0, onDestinationSelected: select)
/// ```
class Fluent2NavigationBar extends StatelessWidget {
  /// A tab bar with [items].
  const Fluent2NavigationBar({
    required this.items,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.accessory,
    this.action,
    this.solid = false,
    this.style,
    super.key,
  });

  /// The tabs, three to five.
  final List<Fluent2NavItem> items;

  /// The index of the selected tab.
  final int selectedIndex;

  /// Called with the index of the pressed tab.
  final ValueChanged<int> onDestinationSelected;

  /// Shown above the bar, such as a player or a call in progress.
  final Widget? accessory;

  /// The app's main action, a floating button above the bar.
  final Fluent2ShellAction? action;

  /// Whether it has a solid background instead of a blurred one.
  final bool solid;

  /// The bar's height in [theme] with a bottom [inset] of the device; the
  /// web's when [theme] is null.
  static double heightIn(double inset, [Fluent2ThemeData? theme]) =>
      (theme == null
          ? Fluent2ChromeMetrics.tabBarHeight
          : Fluent2Mobile.tabBar(theme)) +
      inset;

  /// How much height the floating button adds above the bar.
  static const double actionRise =
      Fluent2ChromeMetrics.fab + Fluent2ChromeMetrics.fabInset;

  /// Its style, over [Fluent2ComponentThemes.navigationBar], around the whole component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.navigationBar],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final inset = MediaQuery.paddingOf(context).bottom;
    final label = Fluent2Mobile.tabLabel(t, selected: true);
    // A notice raised on the page stands over the bar, in an app's own frame as
    // in the shell.
    final bar = Fluent2BottomStand(
      child: Fluent2Acrylic(
        solid: solid,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: Fluent2Mobile.barLine(t)),
          ),
          child: Padding(
            padding: EdgeInsets.only(bottom: inset),
            child: LayoutBuilder(
              builder: (context, box) {
                // Every label whole, one size across the bar, 8 in from its
                // tab's sides (so from the screen's edge): the reader's text
                // size where all fit, else the largest at which they do (iOS
                // and Fluent's iOS tab bar keep these words at their size as
                // text grows; never an ellipsis). The bar grows by what that
                // line grows.
                final scale = fluent2FitScale(
                  context,
                  [
                    for (final item in items)
                      fluent2PlainText(item.labelWidget) ?? item.label,
                  ],
                  label,
                  box.maxWidth / math.max(1, items.length) -
                      2 * Fluent2ChromeMetrics.tabLabelSide,
                );
                final size = label.fontSize ?? 12;
                final grown = (scale - 1) * size * (label.height ?? 1);
                return SizedBox(
                  height: Fluent2Mobile.tabBar(t) + math.max(0, grown),
                  child: RawNavigationGroup(
                    mode: RawNavigationMode.bar,
                    selectedIndex: selectedIndex,
                    count: items.length,
                    child: Fluent2NavTabs(
                      items: items,
                      selectedIndex: selectedIndex,
                      onSelected: onDestinationSelected,
                      scale: scale,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    final act = action;
    final stack = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (act != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              end: Fluent2ChromeMetrics.fabInset,
              bottom: Fluent2ChromeMetrics.fabInset,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Fluent2FloatingActionButton(
                key: act.key,
                icon: act.icon,
                label:
                    act.labelWidget ??
                    (act.label == null ? null : Text(act.label!)),
                onPressed: () => act.onPressed(context),
              ),
            ),
          ),
        if (accessory != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Fluent2ChromeMetrics.gutter,
              0,
              Fluent2ChromeMetrics.gutter,
              Fluent2ChromeMetrics.accessoryGap,
            ),
            child: accessory,
          ),
        bar,
      ],
    );
    // On the media ground the shell ends the page above the act and the
    // accessory, so they stand on the bar's dark surface, not on nothing.
    return solid ? ColoredBox(color: t.acrylic.fallback, child: stack) : stack;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<Fluent2NavItem>('items', items))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(
        DiagnosticsProperty<Fluent2ShellAction>(
          'action',
          action,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('solid', value: solid, ifTrue: 'solid'));
  }
}

/// A round floating button for a screen's main action, or a wider one with a [label].
///
/// ```dart
/// Fluent2FloatingActionButton(icon: Fluent2Icon(Fluent2Icons.edit), label: Text('New message'), onPressed: compose)
/// ```
class Fluent2FloatingActionButton extends StatelessWidget {
  /// A floating button with [icon].
  const Fluent2FloatingActionButton({
    required this.icon,
    required this.onPressed,
    this.label,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The icon.
  final Widget icon;

  /// Called when pressed; null disables the button.
  final VoidCallback? onPressed;

  /// The label; when null the button is round and shows only its icon.
  final Widget? label;

  /// The name for a screen reader; when null [label], or else "Create" in the app's language.
  final String? semanticLabel;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// Its style, over [Fluent2ComponentThemes.fab], around the whole component; see [Fluent2Styled].
  ///
  /// Also uses `depth` and `shadows`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.fab],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final words = label;
    final extended = words != null && fluent2PlainText(words) != '';
    // A phone's is 56 tall with a label too (ButtonTokenSet.swift,
    // FABTokens.kt). Android's is round in the source; Microsoft's pictures
    // show a square one with round corners.
    final mobile = fluent2OnMobile(t);
    final h = extended && !mobile
        ? Fluent2ChromeMetrics.fabExtended
        : Fluent2ChromeMetrics.fab;
    final radius = fluent2RoundEnd(t.shapeScheme.corners, h);
    // Its own size wherever it stands: a column that stretches its
    // children never runs it across.
    final fab = Fluent2Pressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      semanticLabel:
          semanticLabel ??
          fluent2PlainText(words) ??
          Fluent2Localizations.of(context).create,
      radius: radius,
      builder: (context, states) {
        // Disabled, it is Fluent's disabled primary button: the grey fill,
        // the disabled ink and no lift.
        final off = states.press == Fluent2Press.disabled;
        final ink = off
            ? t.colors.neutralForegroundDisabled
            : t.colors.neutralForegroundOnBrand;
        return fluent2EasedColors(
          [
            ink,
            states.press.pick(
              t.colors.brandBackground,
              t.colors.brandBackgroundHover,
              t.colors.brandBackgroundPressed,
              fluent2WellDisabled(t),
            ),
          ],
          (context, inks) {
            final [ink, fabFill] = inks;
            return Container(
              height: h,
              width: extended ? null : h,
              padding: extended
                  ? EdgeInsetsDirectional.only(
                      start: t.spacing.l,
                      end: mobile ? t.spacing.xl : t.spacing.l,
                    )
                  : null,
              decoration: RawBoxDecoration(
                color: fabFill,
                borderRadius: BorderRadius.circular(radius),
                boxShadow: off
                    ? null
                    : fluent2Shadows(
                        Fluent2StyleOf([style, t.components.fab], states),
                        t.brandShadows.shadow8,
                      ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: t.spacing.s,
                children: [
                  fluent2IconSlot(
                    icon,
                    size: Fluent2ChromeMetrics.fabGlyph,
                    color: ink,
                  ),
                  if (extended)
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 200),
                      child: fluent2Text(
                        words,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.body1Strong.c(ink),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: RawToasterKeepClear(child: fab),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(fluent2WidgetProperty('icon', icon))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(fluent2WidgetProperty('label', label, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// The height to keep free for a tab bar with a bottom [inset], and with [action] for its floating button.
double fluent2BarAllowance(
  double inset, {
  bool action = false,
  Fluent2ThemeData? theme,
}) =>
    Fluent2NavigationBar.heightIn(inset, theme) +
    (action ? math.max(0, Fluent2NavigationBar.actionRise) : 0);
