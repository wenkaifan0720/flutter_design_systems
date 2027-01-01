import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawNavigationGroup,
        RawNavigationItem,
        RawNavigationMode,
        RawNavigationSafeArea,
        RawPalette,
        RawValueSemantics;

import 'places.dart' show RetroDesktopNavItem;
import 'component_themes.dart';
import 'parts/caps.dart';
import 'parts/face.dart';
import 'localizations.dart';
import 'press.dart';
import 'row_ground.dart';
import 'theme.dart';
import 'tokens.dart';
import 'parts/glyph.dart';

/// The app's pages as a list at the side, with icons and labels.
///
/// A [RetroDesktopAppShell] can show it by itself.
///
/// ```dart
/// RetroDesktopNavigationDrawer(items: const [RetroDesktopNavItem(label: 'Files', short: 'Files', icon: Icon(RetroDesktopGlyphs.folder))], onDestinationSelected: (_) {})
/// ```
class RetroDesktopNavigationDrawer extends StatelessWidget {
  /// A list of [items].
  const RetroDesktopNavigationDrawer({
    super.key,
    required this.items,
    this.selectedIndex = 0,
    this.onDestinationSelected,
    this.header,
    this.footer,
    this.semanticLabel,
    this.style,
  }) : assert(selectedIndex >= 0);

  /// The pages.
  final List<RetroDesktopNavItem> items;

  /// The open page.
  final int selectedIndex;

  /// Called with the page that is pressed.
  final ValueChanged<int>? onDestinationSelected;

  /// What is above the pages.
  final Widget? header;

  /// What is below the pages.
  final Widget? footer;

  /// The name for a screen reader; null takes one in the app's language.
  final String? semanticLabel;

  /// {@macro retro_desktop.style}
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => _SideNavigation(
    items: items,
    selectedIndex: selectedIndex,
    onDestinationSelected: onDestinationSelected,
    header: header,
    footer: footer,
    label: semanticLabel,
    style: style,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<RetroDesktopNavItem>('items', items))
      ..add(IntProperty('selectedIndex', selectedIndex, defaultValue: 0))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// The app's pages as a narrow column of icons at the side. A screen reader reads their labels.
///
/// A [RetroDesktopAppShell] can show it by itself.
///
/// ```dart
/// RetroDesktopNavigationRail(items: const [RetroDesktopNavItem(label: 'Files', short: 'Files', icon: Icon(RetroDesktopGlyphs.folder))], onDestinationSelected: (_) {})
/// ```
class RetroDesktopNavigationRail extends StatelessWidget {
  /// A column of [items].
  const RetroDesktopNavigationRail({
    super.key,
    required this.items,
    this.selectedIndex = 0,
    this.onDestinationSelected,
    this.header,
    this.footer,
    this.semanticLabel,
    this.style,
  }) : assert(selectedIndex >= 0);

  /// The pages.
  final List<RetroDesktopNavItem> items;

  /// The open page.
  final int selectedIndex;

  /// Called with the page that is pressed.
  final ValueChanged<int>? onDestinationSelected;

  /// What is above the pages.
  final Widget? header;

  /// What is below the pages.
  final Widget? footer;

  /// The name for a screen reader; null takes one in the app's language.
  final String? semanticLabel;

  /// {@macro retro_desktop.style}
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => _SideNavigation(
    items: items,
    selectedIndex: selectedIndex,
    onDestinationSelected: onDestinationSelected,
    header: header,
    footer: footer,
    label: semanticLabel,
    style: style,
    rail: true,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<RetroDesktopNavItem>('items', items))
      ..add(IntProperty('selectedIndex', selectedIndex, defaultValue: 0))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _SideNavigation extends StatelessWidget {
  const _SideNavigation({
    required this.items,
    required this.selectedIndex,
    this.onDestinationSelected,
    this.header,
    this.footer,
    this.label,
    this.style,
    this.rail = false,
  });
  final List<RetroDesktopNavItem> items;
  final int selectedIndex;
  final ValueChanged<int>? onDestinationSelected;
  final Widget? header, footer;
  final String? label;
  final RetroDesktopStyle? style;
  final bool rail;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    // Its own width at the start edge, even in a stretching column.
    return Align(
      alignment: AlignmentDirectional.topStart,
      widthFactor: 1,
      child: RawNavigationSafeArea(
        child: SizedBox(
          width: rail ? 64 : 248,
          child: RawNavigationGroup(
            mode: rail ? RawNavigationMode.rail : RawNavigationMode.sidebar,
            selectedIndex: selectedIndex,
            count: items.length,
            semanticLabel:
                label ?? RetroDesktopLocalizations.of(context).mainNavigation,
            child: SingleChildScrollView(
              primary: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ?header,
                  for (var i = 0; i < items.length; i++)
                    RawNavigationItem(
                      index: i,
                      child: RetroDesktopPressable(
                        key: items[i].key,
                        label: items[i].label,
                        selected: selectedIndex == i,
                        value: items[i].badgeLabel,
                        onPressed: onDestinationSelected != null
                            ? () => onDestinationSelected!(i)
                            : items[i].onPressed,
                        // A row of a list, as both desktops drew a list of
                        // places: no button face, the chosen one in the
                        // selection fill, a held one a shade darker; focus rings
                        // inside the row, which meets its neighbours.
                        builder: (context, states) => retroDesktopSurface(
                          states: states,
                          bevel: false,
                          ringInside: true,
                          component: t.navigationBarTheme.over(
                            RetroDesktopStyle(
                              backgroundColor: WidgetStateProperty.resolveWith(
                                (s) => s.contains(WidgetState.selected)
                                    ? t.colors.highlight
                                    : s.contains(WidgetState.pressed)
                                    ? t.colors.platinumDark
                                    : const Color(0x00000000),
                              ),
                              side: const WidgetStatePropertyAll(
                                BorderSide.none,
                              ),
                            ),
                          ),
                          style: style,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 9,
                          ),
                          child: Row(
                            mainAxisAlignment: rail
                                ? MainAxisAlignment.center
                                : MainAxisAlignment.start,
                            children: [
                              if (rail)
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    retroDesktopGlyph(items[i].icon),
                                    if (items[i].badgeLabel != null)
                                      Text(
                                        items[i].badgeLabel!,
                                        style: t.textTheme.caption,
                                      ),
                                  ],
                                )
                              else
                                retroDesktopGlyph(items[i].icon),
                              if (!rail) ...[
                                const SizedBox(width: RetroDesktopSpacing.s10),
                                // The place's name is the row's label: its
                                // capitals on the row's middle, beside its glyph.
                                Expanded(
                                  child: RetroDesktopCaps(Text(items[i].label)),
                                ),
                                if (items[i].badgeLabel != null) ...[
                                  const SizedBox(width: RetroDesktopSpacing.s6),
                                  Text(items[i].badgeLabel!),
                                ],
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ?footer,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A row of dots that shows which of a few pages is open, such as in a carousel.
///
/// ```dart
/// RetroDesktopPageDots(count: 3, selectedIndex: 1, semanticLabel: 'Introduction pages', onChanged: (_) {})
/// ```
class RetroDesktopPageDots extends StatefulWidget {
  /// Dots for [count] pages.
  const RetroDesktopPageDots({
    super.key,
    required this.count,
    required this.selectedIndex,
    required this.semanticLabel,
    this.onChanged,
    this.style,
  }) : assert(count > 0),
       assert(selectedIndex >= 0 && selectedIndex < count);

  /// How many pages there are.
  final int count;

  /// The open page.
  final int selectedIndex;

  /// The name for a screen reader.
  final String semanticLabel;

  /// {@macro retro_desktop.onChanged}
  final ValueChanged<int>? onChanged;

  /// {@macro retro_desktop.style}
  final RetroDesktopStyle? style;
  @override
  State<RetroDesktopPageDots> createState() => _PageDotsState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('count', count))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _PageDotsState extends State<RetroDesktopPageDots> {
  final List<FocusNode> _nodes = [];
  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    while (_nodes.length < widget.count) {
      _nodes.add(FocusNode());
    }
    final t = RetroDesktopTheme.of(context);
    final live = widget.onChanged != null;
    void choose(int index) {
      widget.onChanged?.call(index);
      _nodes[index].requestFocus();
    }

    return Semantics(
      container: true,
      label: widget.semanticLabel,
      explicitChildNodes: true,
      child: Wrap(
        children: [
          for (var i = 0; i < widget.count; i++)
            Focus(
              canRequestFocus: false,
              skipTraversal: true,
              includeSemantics: false,
              onKeyEvent: (_, event) {
                if (!live ||
                    (event is! KeyDownEvent && event is! KeyRepeatEvent)) {
                  return KeyEventResult.ignored;
                }
                final rtl = Directionality.of(context) == TextDirection.rtl;
                final key = event.logicalKey;
                if (key == LogicalKeyboardKey.home) {
                  choose(0);
                } else if (key == LogicalKeyboardKey.end) {
                  choose(widget.count - 1);
                } else if (key == LogicalKeyboardKey.arrowLeft) {
                  choose((i + (rtl ? 1 : -1)) % widget.count);
                } else if (key == LogicalKeyboardKey.arrowRight) {
                  choose((i + (rtl ? -1 : 1)) % widget.count);
                } else {
                  return KeyEventResult.ignored;
                }
                return KeyEventResult.handled;
              },
              child: Builder(
                builder: (context) {
                  _nodes[i].skipTraversal = i != widget.selectedIndex;
                  return RetroDesktopPressable(
                    label:
                        '${widget.semanticLabel} ${RetroDesktopLocalizations.of(context).formatInteger(i + 1)}',
                    value:
                        '${RetroDesktopLocalizations.of(context).formatInteger(i + 1)} / ${RetroDesktopLocalizations.of(context).formatInteger(widget.count)}',
                    selected: i == widget.selectedIndex,
                    focusNode: _nodes[i],
                    onPressed: live ? () => choose(i) : null,
                    // Each dot at its target's start: the first on its column's keyline, the rest a target apart.
                    alignment: AlignmentDirectional.centerStart,
                    builder: (context, states) => ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 12,
                        minHeight: 12,
                      ),
                      child: retroDesktopSurface(
                        states: states,
                        // A status dot: round wherever the family rounds.
                        scale: RetroDesktopSurfaceScale.mark,
                        component: t.badgeTheme,
                        style: widget.style,
                        padding: EdgeInsets.zero,
                        child: const SizedBox.shrink(),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// Shows which of a few steps somebody is at, with the name of the step.
///
/// ```dart
/// RetroDesktopStepProgress(count: 4, currentStep: 1, name: 'Installation')
/// ```
class RetroDesktopStepProgress extends StatelessWidget {
  /// A bar of [count] steps.
  const RetroDesktopStepProgress({
    super.key,
    this.style,
    required this.count,
    required this.currentStep,
    required this.name,
    this.phase,
  }) : assert(count > 0),
       assert(currentStep >= 0 && currentStep < count);

  /// How many steps there are.
  final int count;

  /// The current step; the first is 0.
  final int currentStep;

  /// The name of the current step.
  final String name;

  /// A text after the name.
  final String? phase;

  /// {@macro retro_desktop.style}
  ///
  /// Doesn't use `sideColor`, `overlayColor`, `alignment`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: RetroDesktopTheme.of(context).progressTheme,
    style: style,
    // A style's sizes are each step's.
    sized: false,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) {
    final t = retroDesktopThemeHere(context);
    final localizations = RetroDesktopLocalizations.of(context);
    // A step is 7 high and shares the row; a style's height sets its height, a fixed width its width.
    final step = retroDesktopStyleSizes([style, t.progressTheme], const {});
    final stepHeight = step.constrainHeight(7);
    final stepWidth = step.hasTightWidth ? step.maxWidth : null;
    // A step still to come is a fill alone. Where that can hardly be told from
    // what it stands on (dark mode's greys on a list box, a palette of two
    // colours), it has the line a well has round it.
    final c = t.colors;
    final lit = c.platinum != t.page.platinum;
    final bare = RetroDesktopInnerOutline.maybeOf(context) == null;
    final ground =
        (lit ? null : RetroDesktopRowGround.maybeOf(context)?.color) ??
        (bare && !lit ? c.desktop : c.platinum);
    final toCome = t.shapes.full.copyWith(
      side: RawPalette.contrastRatio(c.platinumDark, ground) < 1.13
          ? BorderSide(
              color: c.control,
              width: t.strokes.regular == 0 ? 1 : t.strokes.regular,
            )
          : null,
    );
    final fraction =
        '${localizations.formatInteger(currentStep + 1)} / ${localizations.formatInteger(count)}';
    return RawValueSemantics(
      label: name,
      value: fraction,
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                Text(name, style: t.textTheme.body),
                Text(
                  fraction,
                  textDirection: TextDirection.ltr,
                  style: t.textTheme.meta,
                ),
              ],
            ),
            const SizedBox(height: RetroDesktopSpacing.s8),
            Row(
              children: [
                for (var i = 0; i < count; i++)
                  Flexible(
                    fit: stepWidth == null ? FlexFit.tight : FlexFit.loose,
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(
                        end: i == count - 1 ? 0 : 3,
                      ),
                      child: SizedBox(
                        width: stepWidth,
                        height: stepHeight,
                        // Each step is a capsule in the theme's family.
                        child: DecoratedBox(
                          decoration: ShapeDecoration(
                            shape: i <= currentStep ? t.shapes.full : toCome,
                            color: i <= currentStep
                                ? c.highlight
                                : c.platinumDark,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (phase != null)
              Padding(
                padding: const EdgeInsets.only(top: RetroDesktopSpacing.s6),
                child: Text(phase!, style: t.textTheme.meta),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(IntProperty('count', count))
      ..add(IntProperty('currentStep', currentStep))
      ..add(StringProperty('name', name))
      ..add(StringProperty('phase', phase, defaultValue: null));
  }
}
