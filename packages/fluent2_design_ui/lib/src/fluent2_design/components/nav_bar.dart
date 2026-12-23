import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawToasterKeepClear;

import '../parts/relief.dart';
import '../chrome_metrics.dart';
import '../localizations.dart';
import '../parts/measure.dart';
import '../parts/nav_faces.dart';
import '../parts/well.dart';
import '../styled.dart';
import '../theme.dart';
import 'acrylic.dart';
import 'app_shell.dart';
import 'pressable/pressable.dart';
import 'icon/icon.dart';
import '../parts/words.dart';

/// A destination in the tab bar or navigation pane. [label] provides the
/// visible name and screen reader label. [key] identifies its hit target.
/// The selected destination uses the brand color and [selectedIcon], or
/// the filled variant of [icon] when available.
///
/// ```dart
/// Fluent2NavItem(Fluent2Icon(Fluent2Icons.home), 'Home', ValueKey('open-home'))
/// ```
@immutable
class Fluent2NavItem {
  /// A destination showing [icon] and [label].
  const Fluent2NavItem(
    this.icon,
    this.label, [
    this.key,
    this.selectedIcon,
    this.labelWidget,
  ]);

  /// The destination's glyph.
  final Widget icon;

  /// The destination's word, under the glyph and spoken.
  final String label;

  /// [label] as a widget of the app's own, drawn in its place; [label]
  /// still names it (for a screen reader, search and type-ahead).
  final Widget? labelWidget;

  /// The glyph while selected (Fluent's filled design); null wears
  /// [icon]'s filled twin.
  final Widget? selectedIcon;

  /// The key on its hit target, for tests and walkthroughs.
  final Key? key;
}

/// The phone tab bar, Fluent 2's mobile tab bar: the acrylic under a hairline
/// along its top, 56 tall over the device inset; the tabs share its width
/// evenly, each its glyph 2 over its word in caption1 (every word whole and
/// at one size, 8 in from its tab's sides: as the reader's text grows the
/// words grow only while all of them fit, as iOS keeps a tab bar's), at rest the regular
/// glyph in the third text colour, selected the filled glyph and the word in the
/// brand under a short brand mark along the bar's top. An [accessory]
/// stands 8 over the bar; the shell's act floats over its end
/// ([Fluent2FloatingActionButton]). On the media background ([solid]) the bar, and the space
/// over it the act and accessory stand in, are the dark surface and
/// nothing blurs.
///
/// The shell mounts the one bar at the foot of every root; a page never
/// composes navigation.
///
/// ```dart
/// Fluent2NavigationBar(items: tabs, selectedIndex: 0, onDestinationSelected: select)
/// ```
class Fluent2NavigationBar extends StatelessWidget {
  /// A phone tab bar of [items].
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

  /// The destinations, three to five.
  final List<Fluent2NavItem> items;

  /// The index of the selected tab.
  final int selectedIndex;

  /// Called with a tab's index when it is pressed.
  final ValueChanged<int> onDestinationSelected;

  /// What rides over the bar (a now-playing strip, a call in progress).
  final Widget? accessory;

  /// The shell's act, floating over the bar's end.
  final Fluent2ShellAction? action;

  /// Paint the solid background and blur nothing (the media background).
  final bool solid;

  /// The bar's height over a bottom [inset]: the bar and the inset under
  /// it.
  static double heightIn(double inset) =>
      Fluent2ChromeMetrics.tabBarHeight + inset;

  /// How far the shell's act rises over the bar's top: the button and the
  /// gap under it.
  static const double actionRise =
      Fluent2ChromeMetrics.fab + Fluent2ChromeMetrics.fabInset;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.navigationBar]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.navigationBar],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final inset = MediaQuery.paddingOf(context).bottom;
    final bar = Fluent2Acrylic(
      solid: solid,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: t.colors.neutralStroke2)),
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
                [for (final item in items) item.label],
                t.caption1Strong,
                box.maxWidth / math.max(1, items.length) -
                    2 * Fluent2ChromeMetrics.tabLabelSide,
              );
              final size = t.caption1.fontSize ?? 12;
              final grown = (scale - 1) * size * (t.caption1.height ?? 1);
              return SizedBox(
                height: Fluent2ChromeMetrics.tabBarHeight + math.max(0, grown),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, item) in items.indexed)
                      Expanded(
                        child: _Tab(
                          item: item,
                          selected: i == selectedIndex,
                          scale: scale,
                          onTap: () => onDestinationSelected(i),
                        ),
                      ),
                  ],
                ),
              );
            },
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

class _Tab extends StatelessWidget {
  const _Tab({
    required this.item,
    required this.selected,
    required this.scale,
    required this.onTap,
  });

  final Fluent2NavItem item;
  final bool selected;

  /// The text scale the bar's labels share.
  final double scale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Fluent2Pressable(
    key: item.key,
    onPressed: onTap,
    semanticLabel: item.label,
    selected: selected,
    builder: (context, states) => Fluent2TabSurface(
      icon: item.icon,
      selectedIcon: item.selectedIcon,
      content: item.labelWidget,
      label: item.label,
      selected: selected,
      scale: scale,
      states: states,
    ),
  );
}

/// Fluent 2's floating action button, the shell's act on a phone: a 56
/// disc of the brand with its glyph 24 in the text colour on brand, in the brand's
/// `shadow8`; with [label] the extended button, a 48 pill with the glyph 8
/// before the text. Read as a button named [label] (or [semanticLabel]).
///
/// ```dart
/// Fluent2FloatingActionButton(icon: Fluent2Icon(Fluent2Icons.edit), label: Text('New message'), onPressed: compose)
/// ```
class Fluent2FloatingActionButton extends StatelessWidget {
  /// A floating action button showing [icon].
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

  /// The glyph on its typeface.
  final Widget icon;

  /// Called when it is pressed.
  final VoidCallback? onPressed;

  /// The text of the extended button; null draws the disc.
  final Widget? label;

  /// What a screen reader says; null says [label].
  final String? semanticLabel;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.fab]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth`, `shadows` and `tapTargetSize`.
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
    final h = extended
        ? Fluent2ChromeMetrics.fabExtended
        : Fluent2ChromeMetrics.fab;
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
      radius: h / 2,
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
                  ? EdgeInsets.symmetric(horizontal: t.spacing.l)
                  : null,
              decoration: BoxDecoration(
                color: fabFill,
                borderRadius: BorderRadius.circular(h / 2),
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

/// The least a tab bar's allowance can be: its bar over [inset], and the
/// act's rise when it floats over it. Plumbing of the shell.
double fluent2BarAllowance(double inset, {bool action = false}) =>
    Fluent2NavigationBar.heightIn(inset) +
    (action ? math.max(0, Fluent2NavigationBar.actionRise) : 0);
