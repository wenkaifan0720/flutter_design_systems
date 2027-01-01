import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../material/moulding.dart';
import '../material/relief.dart';
import '../material/selection.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import '../theme/style.dart';
import 'common.dart';
import 'feedback.dart' show PolariscopeBadge;

/// An option of a [PolariscopeSegmentedButton].
///
/// {@category Actions}
@immutable
class PolariscopeToggleOption<T> {
  /// An option with [label].
  const PolariscopeToggleOption({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
  });

  /// The value that choosing it gives.
  final T value;

  /// The label.
  final String label;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it can be chosen.
  final bool enabled;
}

/// The old name of [PolariscopeSegmentedButton].
///
/// `dart fix --apply` renames it.
///
/// {@category Actions}
@Deprecated(
  'Use PolariscopeSegmentedButton. This was deprecated in polariscope_ui 5.0.0.',
)
typedef PolariscopeSegmented<T> = PolariscopeSegmentedButton<T>;

/// One choice of a few, side by side.
///
/// It is one Tab stop; the arrow keys choose.
///
/// ```dart
/// PolariscopeSegmentedButton<String>(
///   options: const [
///     PolariscopeToggleOption(value: 'day', label: 'Day'),
///     PolariscopeToggleOption(value: 'week', label: 'Week'),
///   ],
///   value: span,
///   onChanged: (v) => setState(() => span = v),
/// )
/// ```
///
/// {@category Actions}
class PolariscopeSegmentedButton<T> extends StatefulWidget {
  /// A button for each of [options], with the one for [value] selected.
  const PolariscopeSegmentedButton({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.expanded = false,
    this.semanticLabel,
    this.style,
  });

  /// The options, in order.
  final List<PolariscopeToggleOption<T>> options;

  /// The chosen value.
  final T? value;

  /// Called with the value the user chose; null disables it.
  final ValueChanged<T>? onChanged;

  /// Whether it fills the width, with all options equally wide.
  final bool expanded;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [PolariscopeThemeData.segmentedStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle`, `borderRadius` and
  /// `minimumSize`, and [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `backgroundColor` is the colour of the selected option, and
  /// `foregroundColor` for [WidgetState.selected] that of its text.
  final PolariscopeStyle? style;

  @override
  State<PolariscopeSegmentedButton<T>> createState() => _SegmentedState<T>();
}

class _SegmentedState<T> extends State<PolariscopeSegmentedButton<T>> {
  int? _focused;
  final Set<int> _seen = {};

  // Each place reports its own focus as it changes: only a place whose state
  // changed rebuilds, so no one place sees them all.
  void _focus(int i, bool has) {
    if (has == _seen.contains(i)) return;
    has ? _seen.add(i) : _seen.remove(i);
    afterFrame(this, () => _seen.firstOrNull != _focused, () {
      setState(() => _focused = _seen.firstOrNull);
    });
  }

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [widget.style, PolariscopeTheme.of(context).segmentedStyle],
    _build,
    oneInk: true,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final n = widget.options.length;
    final enabled = widget.onChanged != null;
    final radius = theme.shapes.control;
    final look = RawStyleOf([widget.style, theme.segmentedStyle], const {});
    final h = heightOf(context, look, 40);
    final label = theme.textTheme.label;
    final hasIcon = widget.options.any((o) => o.icon != null);
    final segment = widestLabel(
      context,
      widget.options.map((o) => o.label),
      label,
      32 + (hasIcon ? 26 : 0),
    );
    final index = widget.options.indexWhere((o) => o.value == widget.value);
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = widget.expanded && constraints.hasBoundedWidth
            ? constraints.maxWidth
            : constraints.constrainWidth(segment * n);
        final sw = w / n;
        Rect at(int i) {
          final rtl = Directionality.of(context) == TextDirection.rtl;
          final x = rtl ? w - (i + 1) * sw : i * sw;
          return Rect.fromLTWH(x, 0, sw, h);
        }

        final ground = enabled ? groundOf(context) : c.annealed;
        final visual = Directionality.of(context) == TextDirection.rtl
            ? n - 1 - index
            : index;
        return FocusWithin(
          builder: (context, keyboard) => SizedBox(
            width: w,
            height: h,
            child: Moulding(
              kind: PolariscopeSegmentedButton,
              hoverLoads: false,
              mould: Mould(
                ground: ground,
                radius: radius,
                annealed: !enabled,
                // No groove beside the selected segment: the selection
                // stands on its own, as a segmented control's does.
                grooves: [
                  for (var i = 1; i < math.min(n, 5); i++)
                    if (!(index >= 0 &&
                        enabled &&
                        (i == visual || i == visual + 1)))
                      i / n,
                ],
              ),
              focused: keyboard && _focused != null,
              focusBox: _focused == null ? null : at(_focused!),
              enabled: enabled,
              child: SelectionSlide(
                rect: index >= 0 && enabled ? at(index) : null,
                print: SelectionPrint(radius: radius),
                child: RawSegmentedButton<T>(
                  options: [for (final o in widget.options) o.value],
                  selected: {if (index >= 0) widget.value as T},
                  onSelectionChanged: enabled
                      ? (next) => widget.onChanged!(next.first)
                      : null,
                  isEnabled: (v) =>
                      widget.options.firstWhere((o) => o.value == v).enabled,
                  labelOf: (v) =>
                      widget.options.firstWhere((o) => o.value == v).label,
                  semanticLabel: widget.semanticLabel,
                  layoutBuilder: (context, items) => Row(
                    children: [
                      for (final (i, item) in items.indexed)
                        Expanded(
                          child: PrintPlace(rect: at(i), child: item),
                        ),
                    ],
                  ),
                  itemBuilder: (context, value, states) {
                    final i = widget.options.indexWhere(
                      (o) => o.value == value,
                    );
                    final o = widget.options[i];
                    _focus(i, focusedIn(states));
                    final selected = states.contains(WidgetState.selected);
                    final off = disabledIn(states) || !o.enabled;
                    Widget faceOf(BuildContext context, bool printed) {
                      final ink = off
                          ? c.annealedInk
                          : printed
                          ? c.onKey
                          : c.inkSoft;
                      Widget face = Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (o.icon != null) ...[
                            IconTheme.merge(
                              data: IconThemeData(color: ink, size: 18),
                              child: o.icon!,
                            ),
                            const Gap(8),
                          ],
                          Flexible(
                            child: ReliefText(
                              o.label,
                              style: label.copyWith(
                                color: ink,
                                fontVariations: [
                                  FontVariation.weight(
                                    printed || off && selected ? 600 : 500,
                                  ),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      );
                      if (printed) {
                        face = Relief(
                          ground: c.key,
                          printed: true,
                          child: face,
                        );
                      } else if (focusedIn(states)) {
                        face = Relief(
                          ground: Moulding.focusedItemGround(context, ground),
                          child: face,
                        );
                      }
                      return face;
                    }

                    return SizedBox.expand(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: PrintedItem(
                          selected: selected && !off,
                          // An option that is off keeps its grey words.
                          builder: (context, printed) =>
                              faceOf(context, printed && !off),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A tab of a [PolariscopeTabBar].
///
/// {@category Navigation}
@immutable
class PolariscopeTab {
  /// A tab with [label].
  const PolariscopeTab({
    required this.label,
    this.icon,
    this.badge,
    this.enabled = true,
  });

  /// The label.
  final String label;

  /// An icon before the label.
  final Widget? icon;

  /// A count or a dot after the label.
  ///
  /// A screen reader reads its `semanticLabel`, or else its label, after the
  /// name of the tab.
  final PolariscopeBadge? badge;

  /// Whether it can be selected.
  final bool enabled;
}

/// Tabs side by side, one of them selected.
///
/// They are one Tab stop; the arrow keys move between them.
///
/// {@category Navigation}
class PolariscopeTabBar extends StatefulWidget {
  /// A bar with [tabs].
  const PolariscopeTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.semanticLabel,
    this.style,
  });

  /// The tabs, in order.
  final List<PolariscopeTab> tabs;

  /// The index of the selected tab.
  final int selectedIndex;

  /// Called with the index of the pressed tab.
  final ValueChanged<int> onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [PolariscopeThemeData.tabsStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle`, `borderRadius`,
  /// `padding` and `minimumSize`, and [PolariscopeBands] and
  /// [PolariscopeEffects].
  ///
  /// `backgroundColor` is the colour of the selected tab, and `foregroundColor`
  /// for [WidgetState.selected] that of its text.
  final PolariscopeStyle? style;

  @override
  State<PolariscopeTabBar> createState() => _TabBarState();
}

class _TabBarState extends State<PolariscopeTabBar>
    with TickerProviderStateMixin {
  late RawTabController _controller = RawTabController(
    length: widget.tabs.length,
    initialIndex: widget.selectedIndex,
    vsync: this,
  )..addListener(_changed);

  void _changed() {
    if (_controller.index != widget.selectedIndex) {
      widget.onChanged(_controller.index);
    }
  }

  @override
  void didUpdateWidget(PolariscopeTabBar old) {
    super.didUpdateWidget(old);
    if (widget.tabs.length != old.tabs.length) {
      _controller.dispose();
      _controller = RawTabController(
        length: widget.tabs.length,
        initialIndex: widget.selectedIndex,
        vsync: this,
      )..addListener(_changed);
    } else if (widget.selectedIndex != _controller.index) {
      _controller.animateTo(widget.selectedIndex);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [widget.style, PolariscopeTheme.of(context).tabsStyle],
    _build,
    oneInk: true,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final radius = theme.shapes.control;
    final look = RawStyleOf([widget.style, theme.tabsStyle], const {});
    final room =
        look.padding(Directionality.of(context)) ??
        theme.density.padding(const EdgeInsets.symmetric(horizontal: 16));
    final longest = [
      for (final tab in widget.tabs)
        widestLabel(
              context,
              [tab.label],
              theme.textTheme.label.copyWith(
                fontVariations: const [FontVariation.weight(600)],
              ),
              0,
            ) +
            switch (tab.badge) {
              null => 0,
              PolariscopeBadge(label: null) => 6 + 9,
              PolariscopeBadge(:final label?) =>
                6 +
                    math.max(
                      20,
                      widestLabel(
                        context,
                        [label],
                        theme.textTheme.caption.copyWith(
                          fontVariations: const [FontVariation.weight(650)],
                        ),
                        12,
                      ),
                    ),
            },
    ].fold(0.0, math.max);
    return FocusWithin(
      builder: (context, keyboard) => SizedBox(
        height: heightOf(context, look, 44),
        child: Moulding(
          kind: PolariscopeTabBar,
          hoverLoads: false,
          mould: Mould(ground: groundOf(context), radius: radius),
          focused: keyboard,
          child: RawTabBar(
            controller: _controller,
            semanticLabel: widget.semanticLabel,
            tabs: [
              for (final t in widget.tabs)
                RawTab(
                  label: switch (t.badge?.semanticLabel ?? t.badge?.label) {
                    null => t.label,
                    final said => '${t.label}, $said',
                  },
                  icon: t.icon,
                  enabled: t.enabled,
                  data: t,
                ),
            ],
            indicatorBuilder: (context, details) =>
                SelectionPrint(radius: radius),
            tabBuilder: (context, tab, details) {
              final own = tab.data! as PolariscopeTab;
              final on = details.selection;
              final printed = on > 0.5;
              final ink = !tab.enabled
                  ? c.inkFaint
                  : printed
                  ? c.onKey
                  : Color.lerp(c.inkSoft, c.ink, on)!;
              Widget face = Padding(
                padding: room,
                // Where a name is wider than its tab (large text) all of them
                // shrink, each being as wide as the longest with its badge, as a
                // navigation bar's do.
                child: Center(
                  widthFactor: 1,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minWidth: longest),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ReliefText(
                            own.label,
                            style: theme.textTheme.label.copyWith(
                              color: ink,
                              fontVariations: [
                                FontVariation.weight(on > 0.5 ? 600 : 500),
                              ],
                            ),
                            maxLines: 1,
                          ),
                          if (own.badge case final badge?) ...[
                            const SizedBox(width: 6),
                            ExcludeSemantics(child: badge),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              );
              if (printed) {
                face = Relief(ground: c.key, printed: true, child: face);
              }
              return face;
            },
          ),
        ),
      ),
    );
  }
}

/// A destination of a [PolariscopeNavigationBar], a [PolariscopeNavigationRail]
/// or a [PolariscopeScaffold].
///
/// {@category Navigation}
@immutable
class PolariscopeDestination {
  /// A destination with [icon] and [label].
  const PolariscopeDestination({
    required this.icon,
    required this.label,
    this.semanticLabel,
  });

  /// The icon.
  final Widget icon;

  /// The label.
  final String label;

  /// The name for a screen reader, when it must say more than [label], such as
  /// "Today, 3 questions".
  final String? semanticLabel;
}

/// The space beside the label of a destination.
const double _kBarLabelRoom = 6;

/// The navigation bar at the bottom of a phone.
///
/// {@category Navigation}
class PolariscopeNavigationBar extends StatefulWidget {
  /// A bar with [destinations].
  const PolariscopeNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.style,
  });

  /// The destinations, in order.
  final List<PolariscopeDestination> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the pressed destination.
  final ValueChanged<int> onDestinationSelected;

  /// Its style, over [PolariscopeThemeData.navigationStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor` and `textStyle`, and
  /// [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `backgroundColor` for [WidgetState.selected] is the colour of the selected
  /// destination.
  final PolariscopeStyle? style;

  @override
  State<PolariscopeNavigationBar> createState() => _NavigationBarState();
}

class _NavigationBarState extends State<PolariscopeNavigationBar> {
  int? _focused;
  final Set<int> _seen = {};

  // Each place reports its own focus as it changes: only a place whose state
  // changed rebuilds, so no one place sees them all.
  void _focus(int i, bool has) {
    if (has == _seen.contains(i)) return;
    has ? _seen.add(i) : _seen.remove(i);
    afterFrame(this, () => _seen.firstOrNull != _focused, () {
      setState(() => _focused = _seen.firstOrNull);
    });
  }

  @override
  Widget build(BuildContext context) => RawNavigationGroup(
    mode: RawNavigationMode.bar,
    selectedIndex: widget.selectedIndex,
    count: widget.destinations.length,
    child: dressed(
      context,
      [widget.style, PolariscopeTheme.of(context).navigationStyle],
      _build,
      ground: DressedGround.plate,
      oneInk: true,
    ),
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final n = widget.destinations.length;
    final radius = cornerOf(theme, 22);
    const pad = 6.0;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(12, 0, 12, math.max(12, bottom)),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final iw = (w - 2 * pad) / n;
          // Every label at one size: as large as the text asks, up to the
          // size at which the longest still fits its place clear of the
          // print's edges. Where that is still too long at 1x they all shrink.
          final caption = theme.textTheme.caption;
          var widest = 0.0;
          for (final dest in widget.destinations) {
            final painter = TextPainter(
              text: TextSpan(
                text: dest.label,
                style: caption.copyWith(
                  fontVariations: const [FontVariation.weight(620)],
                ),
              ),
              textDirection: Directionality.of(context),
              maxLines: 1,
            )..layout();
            widest = math.max(widest, painter.width);
            painter.dispose();
          }
          final fits = widest == 0
              ? double.infinity
              : (iw - 2 * _kBarLabelRoom) / widest;
          final labels = MediaQuery.textScalerOf(context)
              .clamp(maxScaleFactor: math.max(1.0, fits));
          // Taller as the labels grow with the text.
          final size = caption.fontSize ?? 12;
          final h = 66.0 + (labels.scale(size) - size) * 1.4;
          final longest = widest * labels.scale(size) / size;
          Rect at(int i) {
            final rtl = Directionality.of(context) == TextDirection.rtl;
            final x = pad + (rtl ? (n - 1 - i) : i) * iw;
            return Rect.fromLTWH(x, pad, iw, h - 2 * pad);
          }

          return FocusWithin(
            builder: (context, keyboard) => SizedBox(
              height: h,
              child: Moulding(
                kind: PolariscopeNavigationBar,
                hoverLoads: false,
                mould: Mould(ground: c.plate, radius: radius, plate: true),
                focused: keyboard && _focused != null,
                focusBox: _focused == null ? null : at(_focused!),
                child: SelectionSlide(
                  rect: at(widget.selectedIndex),
                  print: SelectionPrint(
                    radius: math.max(0, radius - pad),
                    inset: 0,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(pad),
                    child: Row(
                      children: [
                        for (var i = 0; i < n; i++)
                          Expanded(
                            child: PrintPlace(
                              rect: at(i),
                              child: RawNavigationItem(
                                index: i,
                                child: RawButton(
                                  onPressed: () =>
                                      widget.onDestinationSelected(i),
                                  selected: i == widget.selectedIndex,
                                  semanticSelected: i == widget.selectedIndex,
                                  semanticLabel:
                                      widget.destinations[i].semanticLabel ??
                                      widget.destinations[i].label,
                                  excludeSemantics: true,
                                  builder: (context, states, _) {
                                    _focus(i, focusedIn(states));
                                    Widget faceOf(
                                      BuildContext context,
                                      bool printed,
                                    ) {
                                      final ink = printed ? c.onKey : c.inkSoft;
                                      Widget face = Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          IconTheme.merge(
                                            data: IconThemeData(
                                              color: ink,
                                              size: 22,
                                              applyTextScaling: false,
                                            ),
                                            child: widget.destinations[i].icon,
                                          ),
                                          const SizedBox(height: 3),
                                          // Where a label is wider than its place all
                                          // of them shrink, each being as wide as the
                                          // longest.
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: _kBarLabelRoom,
                                            ),
                                            child: MediaQuery(
                                              data: MediaQuery.of(context)
                                                  .copyWith(textScaler: labels),
                                              child: FittedBox(
                                                fit: BoxFit.scaleDown,
                                                child: ConstrainedBox(
                                                  constraints: BoxConstraints(
                                                    minWidth: longest,
                                                  ),
                                                  child: ReliefText(
                                                    widget
                                                        .destinations[i]
                                                        .label,
                                                    style: theme
                                                        .textTheme
                                                        .caption
                                                        .copyWith(
                                                          color: ink,
                                                          fontVariations: [
                                                            FontVariation.weight(
                                                              printed
                                                                  ? 620
                                                                  : 520,
                                                            ),
                                                          ],
                                                        ),
                                                    maxLines: 1,
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                      if (printed) {
                                        face = Relief(
                                          ground: c.key,
                                          printed: true,
                                          child: face,
                                        );
                                      } else if (focusedIn(states)) {
                                        face = Relief(
                                          ground: Moulding.focusedItemGround(
                                            context,
                                            c.plate,
                                          ),
                                          child: face,
                                        );
                                      }
                                      return face;
                                    }

                                    return SizedBox.expand(
                                      child: PrintedItem(
                                        selected: i == widget.selectedIndex,
                                        builder: faceOf,
                                      ),
                                    );
                                  },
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
          );
        },
      ),
    );
  }
}

/// A small button for a filter that is on or off, or for a value that can be
/// removed.
///
/// {@category Actions}
class PolariscopeChip extends StatelessWidget {
  /// A chip with [label].
  const PolariscopeChip({
    super.key,
    required this.label,
    this.selected,
    this.onSelected,
    this.onDeleted,
    this.icon,
    this.focusNode,
    this.style,
  });

  /// The label.
  final String label;

  /// Whether it is on; null for a chip that isn't a filter.
  final bool? selected;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onSelected;

  /// Called when its remove button is pressed; null shows none.
  final VoidCallback? onDeleted;

  /// An icon before the label.
  final Widget? icon;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [PolariscopeThemeData.chipStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle`, `borderRadius`,
  /// `padding`, `minimumSize` and `mouseCursor`, and [PolariscopeBands] and
  /// [PolariscopeEffects].
  ///
  /// `backgroundColor` is its colour when it is on.
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).chipStyle],
    _build,
    oneInk: true,
  );

  Widget _build(BuildContext context) {
    final on = selected ?? false;
    final toggle = onSelected;
    final layers = [style, PolariscopeTheme.of(context).chipStyle];
    return RawButton(
      focusNode: focusNode,
      onPressed: toggle == null ? null : () => toggle(!on),
      selected: on,
      semanticSelected: selected,
      semanticLabel: label,
      mouseCursor: cursorOf(layers),
      builder: (context, states, _) {
        final theme = PolariscopeTheme.of(context);
        final c = theme.colors;
        final look = RawStyleOf(layers, states);
        final dir = Directionality.of(context);
        final h = heightOf(context, look, 32);
        final radius = radiusOf(look, roundEnd(theme, h / 2), dir);
        final ends =
            look.padding(dir) ??
            theme.density.padding(const EdgeInsets.symmetric(horizontal: 12));
        final startEnd = dir == TextDirection.rtl
            ? (ends.right, ends.left)
            : (ends.left, ends.right);
        final off = disabledIn(states) && onDeleted == null;
        final printed = on && !off;
        final ink = off ? c.annealedInk : (printed ? c.onKey : c.ink);
        // The space above and below the words grows with them, so large
        // text keeps clear of the moulded rim (at 200%, descenders met it).
        final grow = MediaQuery.textScalerOf(context).scale(14) / 14;
        final v = 4 * grow.clamp(1.0, 2.0);
        Widget face = Padding(
          padding: EdgeInsetsDirectional.only(
            start: startEnd.$1,
            end: onDeleted == null ? startEnd.$2 : 0,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                IconTheme.merge(
                  data: IconThemeData(color: ink, size: 16),
                  child: icon!,
                ),
                const Gap(6),
              ],
              // A chip narrower than its words (a narrow column at large
              // text) ends them in an ellipsis; it is heard whole.
              Flexible(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: v),
                  child: ReliefText(
                    label,
                    style: theme.textTheme.label.copyWith(
                      color: ink,
                      fontSize: 14,
                      fontVariations: [FontVariation.weight(on ? 600 : 540)],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              if (onDeleted != null)
                _ChipDelete(
                  onPressed: onDeleted!,
                  color: ink,
                  label: label,
                  height: h,
                ),
            ],
          ),
        );
        if (printed) face = Relief(ground: c.key, printed: true, child: face);
        // At least 32 tall; it grows with its label at large text.
        return RawTapTargetPadding(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: h,
              minWidth: look.minimumSize?.width ?? 0,
            ),
            child: Moulding(
              kind: PolariscopeChip,
              mould: Mould(
                ground: off ? c.annealed : groundOf(context),
                radius: radius,
                annealed: off,
              ),
              pressed: pressedIn(states),
              focused: focusedIn(states),
              enabled: !off,
              child: on && !off
                  ? PrintedFace(radius: radius, inset: 0, child: face)
                  : face,
            ),
          ),
        );
      },
    );
  }
}

class _ChipDelete extends StatelessWidget {
  const _ChipDelete({
    required this.onPressed,
    required this.color,
    required this.label,
    required this.height,
  });

  final VoidCallback onPressed;
  final Color color;
  final String label;

  /// The height of the chip.
  final double height;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final theme = PolariscopeTheme.of(context);
    return RawButton(
      onPressed: onPressed,
      semanticLabel: '${words.deleteButtonTooltip} $label',
      // The key takes the chip's room round its cross (the gap before it,
      // the chip's end and its height), so a finger reaches it at
      // Polariscope's floor without the chip growing.
      builder: (context, states, _) => RawTapTargetPadding(
        child: SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 2, end: 4),
            child: SizedBox(
              width: 24,
              child: Center(
                child: IconTheme.merge(
                  data: IconThemeData(
                    color: color,
                    size: 16,
                    applyTextScaling: false,
                  ),
                  child: theme.glyphs.build(context, RawGlyph.close),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
