import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'places.dart' show RetroDesktopNavItem;
import 'component_themes.dart';
import 'parts/caps.dart';
import 'parts/face.dart';
import 'localizations.dart';
import 'press.dart';
import 'theme.dart';
import 'tokens.dart';
import 'parts/glyph.dart';

/// A permanent side navigator made from the same destinations as the bottom bar.
///
/// ```dart
/// RetroDesktopNavigationDrawer(items: const [RetroDesktopNavItem(label: 'Files', short: 'Files', icon: Icon(RetroDesktopGlyphs.folder))], onDestinationSelected: (_) {})
/// ```
class RetroDesktopNavigationDrawer extends StatelessWidget {
  /// Creates a [RetroDesktopNavigationDrawer].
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

  /// The items displayed in their supplied order.
  final List<RetroDesktopNavItem> items;

  /// The index of the currently selected item.
  final int selectedIndex;

  /// Reports the index of the navigation destination activated.
  final ValueChanged<int>? onDestinationSelected;

  /// Optional content above the main items.
  final Widget? header;

  /// Optional content below the main items.
  final Widget? footer;

  /// The visible or accessible name of this part.
  final String? semanticLabel;

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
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

/// A compact side navigator whose icon buttons retain each destination's name.
///
/// ```dart
/// RetroDesktopNavigationRail(items: const [RetroDesktopNavItem(label: 'Files', short: 'Files', icon: Icon(RetroDesktopGlyphs.folder))], onDestinationSelected: (_) {})
/// ```
class RetroDesktopNavigationRail extends StatelessWidget {
  /// Creates a [RetroDesktopNavigationRail].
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

  /// The items displayed in their supplied order.
  final List<RetroDesktopNavItem> items;

  /// The index of the currently selected item.
  final int selectedIndex;

  /// Reports the index of the navigation destination activated.
  final ValueChanged<int>? onDestinationSelected;

  /// Optional content above the main items.
  final Widget? header;

  /// Optional content below the main items.
  final Widget? footer;

  /// The visible or accessible name of this part.
  final String? semanticLabel;

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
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
      child: SizedBox(
        width: rail ? 64 : 248,
        child: Semantics(
          container: true,
          label: label ?? RetroDesktopLocalizations.of(context).mainNavigation,
          explicitChildNodes: true,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ?header,
                for (var i = 0; i < items.length; i++)
                  RetroDesktopPressable(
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
                          side: const WidgetStatePropertyAll(BorderSide.none),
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
                ?footer,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A sequence of page marks in the family's mark shape; arrows and semantic steps move the selection.
///
/// ```dart
/// RetroDesktopPageDots(count: 3, selectedIndex: 1, semanticLabel: 'Introduction pages', onChanged: (_) {})
/// ```
class RetroDesktopPageDots extends StatefulWidget {
  /// Creates a [RetroDesktopPageDots].
  const RetroDesktopPageDots({
    super.key,
    required this.count,
    required this.selectedIndex,
    required this.semanticLabel,
    this.onChanged,
    this.style,
  }) : assert(count > 0),
       assert(selectedIndex >= 0 && selectedIndex < count);

  /// The count displayed by this part.
  final int count;

  /// The index of the currently selected item.
  final int selectedIndex;

  /// The visible or accessible name of this part.
  final String semanticLabel;

  /// {@macro retro_desktop.onChanged}
  final ValueChanged<int>? onChanged;

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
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

/// A labelled progress summary along a fixed number of steps.
///
/// ```dart
/// RetroDesktopStepProgress(count: 4, currentStep: 1, name: 'Installation')
/// ```
class RetroDesktopStepProgress extends StatelessWidget {
  /// Creates a [RetroDesktopStepProgress].
  const RetroDesktopStepProgress({
    super.key,
    this.style,
    required this.count,
    required this.currentStep,
    required this.name,
    this.phase,
  }) : assert(count > 0),
       assert(currentStep >= 0 && currentStep < count);

  /// The count displayed by this part.
  final int count;

  /// The index of the current step in the sequence.
  final int currentStep;

  /// The name identifying this item.
  final String name;

  /// The progress of the current step.
  final String? phase;

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `iconSize`.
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
    final t = RetroDesktopTheme.of(context);
    final localizations = RetroDesktopLocalizations.of(context);
    // A step is 7 high and shares the row; a style's height sets its height, a fixed width its width.
    final step = retroDesktopStyleSizes([style, t.progressTheme], const {});
    final stepHeight = step.constrainHeight(7);
    final stepWidth = step.hasTightWidth ? step.maxWidth : null;
    final fraction =
        '${localizations.formatInteger(currentStep + 1)} / ${localizations.formatInteger(count)}';
    return Semantics(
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
                            shape: t.shapes.full,
                            color: i <= currentStep
                                ? t.colors.highlight
                                : t.colors.platinumDark,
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
