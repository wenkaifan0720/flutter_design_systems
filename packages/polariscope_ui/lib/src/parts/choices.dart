import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/moulding.dart';
import '../material/relief.dart';
import '../material/selection.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'common.dart';

/// One choice of a [PolariscopeSegmented].
///
/// {@category Actions}
@immutable
class PolariscopeToggleOption<T> {
  /// A choice of [value] reading [label].
  const PolariscopeToggleOption({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
  });

  /// What choosing it gives.
  final T value;

  /// Its words.
  final String label;

  /// An icon before the words.
  final Widget? icon;

  /// Whether it can be chosen.
  final bool enabled;
}

/// Whether keyboard focus is inside [child]: [builder] gets it.
class _FocusWithin extends StatefulWidget {
  const _FocusWithin({required this.builder});

  final Widget Function(BuildContext context, bool focused) builder;

  @override
  State<_FocusWithin> createState() => _FocusWithinState();
}

class _FocusWithinState extends State<_FocusWithin> {
  bool _has = false;
  bool _keys =
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_mode);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_mode);
    super.dispose();
  }

  void _mode(FocusHighlightMode mode) {
    final keys = mode == FocusHighlightMode.traditional;
    if (keys != _keys) setState(() => _keys = keys);
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onFocusChange: (has) => setState(() => _has = has),
    child: widget.builder(context, _has && _keys),
  );
}

/// The width a row of [labels] needs, each in [style], plus [extra] a label.
double _widest(
  BuildContext context,
  Iterable<String> labels,
  TextStyle style,
  double extra,
) {
  final scaler = MediaQuery.textScalerOf(context);
  var w = 0.0;
  for (final l in labels) {
    final p = TextPainter(
      text: TextSpan(text: l, style: style),
      textDirection: Directionality.of(context),
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    w = math.max(w, p.width);
    p.dispose();
  }
  return w + extra;
}

/// Calls [then] after this frame when [value] differs from [last].
void _afterFrame(State state, bool Function() changed, VoidCallback then) {
  SchedulerBinding.instance.addPostFrameCallback((_) {
    if (state.mounted && changed()) then();
  });
}

/// One choice of a few, moulded as one piece: grooves between the
/// choices, the chosen one marked in the plastic. All four arrows move the
/// choice, as a radio group's do.
///
/// ```dart
/// PolariscopeSegmented<String>(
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
class PolariscopeSegmented<T> extends StatefulWidget {
  /// One piece of [options] with [value] chosen.
  const PolariscopeSegmented({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.expanded = false,
    this.semanticLabel,
    this.mark,
  });

  /// The choices, in order.
  final List<PolariscopeToggleOption<T>> options;

  /// The chosen value.
  final T? value;

  /// Called with the choice; null turns it off.
  final ValueChanged<T>? onChanged;

  /// Whether it fills the width it is given, its choices sharing it evenly.
  final bool expanded;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// How the chosen one shows; the look's own when null.
  final SelectionMark? mark;

  @override
  State<PolariscopeSegmented<T>> createState() => _SegmentedState<T>();
}

class _SegmentedState<T> extends State<PolariscopeSegmented<T>> {
  int? _focused;
  int? _seen;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final n = widget.options.length;
    final enabled = widget.onChanged != null;
    final radius = theme.shapes.control;
    final mark = widget.mark ?? polariscopeSelectionMark;
    final label = theme.textTheme.label;
    final hasIcon = widget.options.any((o) => o.icon != null);
    final segment = _widest(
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
            : math.min(segment * n, constraints.maxWidth);
        final sw = w / n;
        const h = 40.0;
        Rect at(int i) {
          final rtl = Directionality.of(context) == TextDirection.rtl;
          final x = rtl ? w - (i + 1) * sw : i * sw;
          return Rect.fromLTWH(x, 0, sw, h);
        }

        final ground = enabled ? groundOf(context) : c.annealed;
        final visual = Directionality.of(context) == TextDirection.rtl
            ? n - 1 - index
            : index;
        return _FocusWithin(
          builder: (context, keyboard) => SizedBox(
            width: w,
            height: h,
            child: Moulding(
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
              hover: true,
              enabled: enabled,
              child: Stack(
                children: [
                  if (index >= 0 && enabled)
                    SelectionSlide(
                      rect: at(index),
                      builder: (context, rect) => rect == null
                          ? const SizedBox.shrink()
                          : Positioned.fromRect(
                              rect: rect,
                              child: SelectionMarkBox(
                                mark: mark,
                                radius: radius,
                              ),
                            ),
                    ),
                  RawSegmentedButton<T>(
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
                        for (final item in items) Expanded(child: item),
                      ],
                    ),
                    itemBuilder: (context, value, states) {
                      final i = widget.options.indexWhere(
                        (o) => o.value == value,
                      );
                      final o = widget.options[i];
                      if (i == 0) _seen = null;
                      if (focusedIn(states)) _seen = i;
                      if (i == n - 1) {
                        _afterFrame(this, () => _seen != _focused, () {
                          setState(() => _focused = _seen);
                        });
                      }
                      final selected = states.contains(WidgetState.selected);
                      final off = disabledIn(states) || !o.enabled;
                      final printed =
                          selected && mark == SelectionMark.print && !off;
                      final ink = off
                          ? c.annealedInk
                          : printed
                          ? c.onKey
                          : selected
                          ? c.ink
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
                                  FontVariation.weight(selected ? 600 : 500),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      );
                      if (printed) face = Relief(ground: c.key, child: face);
                      return SizedBox.expand(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: face,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// One tab of a [PolariscopeTabBar].
///
/// {@category Navigation}
@immutable
class PolariscopeTab {
  /// A tab reading [label].
  const PolariscopeTab({required this.label, this.icon, this.enabled = true});

  /// Its words.
  final String label;

  /// An icon before the words.
  final Widget? icon;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A row of tabs moulded as one bar; the chosen tab is marked in the
/// plastic and the mark slides as the choice changes.
///
/// {@category Navigation}
class PolariscopeTabBar extends StatefulWidget {
  /// A bar of [tabs] with [selectedIndex] chosen.
  const PolariscopeTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.semanticLabel,
    this.mark,
  });

  /// The tabs.
  final List<PolariscopeTab> tabs;

  /// The chosen tab.
  final int selectedIndex;

  /// Called with the tab chosen.
  final ValueChanged<int> onChanged;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// How the chosen tab shows; the look's own when null.
  final SelectionMark? mark;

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
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final mark = widget.mark ?? polariscopeSelectionMark;
    final radius = theme.shapes.control;
    return _FocusWithin(
      builder: (context, keyboard) => SizedBox(
        height: 44,
        child: Moulding(
          mould: Mould(ground: groundOf(context), radius: radius),
          focused: keyboard,
          child: RawTabBar(
            controller: _controller,
            semanticLabel: widget.semanticLabel,
            tabs: [
              for (final t in widget.tabs)
                RawTab(label: t.label, icon: t.icon, enabled: t.enabled),
            ],
            indicatorBuilder: (context, details) =>
                SelectionMarkBox(mark: mark, radius: radius),
            tabBuilder: (context, tab, details) {
              final on = details.selection;
              final printed = mark == SelectionMark.print && on > 0.5;
              final ink = !tab.enabled
                  ? c.inkFaint
                  : printed
                  ? c.onKey
                  : Color.lerp(c.inkSoft, c.ink, on)!;
              Widget face = Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Center(
                  widthFactor: 1,
                  child: ReliefText(
                    tab.label,
                    style: theme.textTheme.label.copyWith(
                      color: ink,
                      fontVariations: [
                        FontVariation.weight(on > 0.5 ? 600 : 500),
                      ],
                    ),
                    maxLines: 1,
                  ),
                ),
              );
              if (printed) face = Relief(ground: c.key, child: face);
              return face;
            },
          ),
        ),
      ),
    );
  }
}

/// A place of a [PolariscopeNavigationBar].
///
/// {@category Navigation}
@immutable
class PolariscopeDestination {
  /// A place reading [label] under [icon].
  const PolariscopeDestination({required this.icon, required this.label});

  /// Its icon.
  final Widget icon;

  /// Its name.
  final String label;
}

/// The bar of a phone's main places, moulded as one plate; the current
/// place is marked in the plastic.
///
/// {@category Navigation}
class PolariscopeNavigationBar extends StatefulWidget {
  /// A bar of [destinations] with [selectedIndex] current.
  const PolariscopeNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.mark,
  });

  /// The places.
  final List<PolariscopeDestination> destinations;

  /// The current place.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// How the current place shows; the look's own when null.
  final SelectionMark? mark;

  @override
  State<PolariscopeNavigationBar> createState() => _NavigationBarState();
}

class _NavigationBarState extends State<PolariscopeNavigationBar> {
  int? _focused;
  int? _seen;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final mark = widget.mark ?? polariscopeSelectionMark;
    final n = widget.destinations.length;
    const radius = 22.0;
    const pad = 6.0;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(12, 0, 12, math.max(12, bottom)),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final iw = (w - 2 * pad) / n;
          // Taller as the labels grow with the text.
          final size = theme.textTheme.caption.fontSize ?? 12;
          final h =
              66.0 +
              (MediaQuery.textScalerOf(context).scale(size) - size) * 1.4;
          Rect at(int i) {
            final rtl = Directionality.of(context) == TextDirection.rtl;
            final x = pad + (rtl ? (n - 1 - i) : i) * iw;
            return Rect.fromLTWH(x, pad, iw, h - 2 * pad);
          }

          return _FocusWithin(
            builder: (context, keyboard) => SizedBox(
              height: h,
              child: Moulding(
                mould: Mould(ground: c.plate, radius: radius, plate: true),
                focused: keyboard && _focused != null,
                focusBox: _focused == null ? null : at(_focused!),
                child: Stack(
                  children: [
                    SelectionSlide(
                      rect: at(widget.selectedIndex),
                      builder: (context, rect) => rect == null
                          ? const SizedBox.shrink()
                          : Positioned.fromRect(
                              rect: rect,
                              child: SelectionMarkBox(
                                mark: mark,
                                radius: radius - pad,
                                inset: 0,
                              ),
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(pad),
                      child: Row(
                        children: [
                          for (var i = 0; i < n; i++)
                            Expanded(
                              child: RawButton(
                                onPressed: () =>
                                    widget.onDestinationSelected(i),
                                selected: i == widget.selectedIndex,
                                semanticSelected: i == widget.selectedIndex,
                                semanticLabel: widget.destinations[i].label,
                                excludeSemantics: true,
                                builder: (context, states, _) {
                                  if (i == 0) _seen = null;
                                  if (focusedIn(states)) _seen = i;
                                  if (i == n - 1) {
                                    _afterFrame(
                                      this,
                                      () => _seen != _focused,
                                      () {
                                        setState(() => _focused = _seen);
                                      },
                                    );
                                  }
                                  final on = i == widget.selectedIndex;
                                  final printed =
                                      on && mark == SelectionMark.print;
                                  final ink = printed
                                      ? c.onKey
                                      : (on ? c.ink : c.inkSoft);
                                  Widget face = Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      IconTheme.merge(
                                        data: IconThemeData(
                                          color: ink,
                                          size: 22,
                                        ),
                                        child: widget.destinations[i].icon,
                                      ),
                                      const SizedBox(height: 3),
                                      // A label wider than its place shrinks to fit
                                      // it rather than lose its end.
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: ReliefText(
                                          widget.destinations[i].label,
                                          style: theme.textTheme.caption
                                              .copyWith(
                                                color: ink,
                                                fontVariations: [
                                                  FontVariation.weight(
                                                    on ? 620 : 520,
                                                  ),
                                                ],
                                              ),
                                          maxLines: 1,
                                        ),
                                      ),
                                    ],
                                  );
                                  if (printed) {
                                    face = Relief(ground: c.key, child: face);
                                  }
                                  return SizedBox.expand(child: face);
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A chip moulded as a small pill: a filter that toggles, or an input that
/// can be removed.
///
/// {@category Actions}
class PolariscopeChip extends StatelessWidget {
  /// A chip reading [label]; with [selected] it toggles.
  const PolariscopeChip({
    super.key,
    required this.label,
    this.selected,
    this.onSelected,
    this.onDeleted,
    this.icon,
    this.mark,
  });

  /// Its words.
  final String label;

  /// For a filter: whether it is on. Null: not a filter.
  final bool? selected;

  /// Called with the new state when pressed; null disables a filter.
  final ValueChanged<bool>? onSelected;

  /// Shows a remove cross that calls this.
  final VoidCallback? onDeleted;

  /// An icon before the words.
  final Widget? icon;

  /// How a selected chip shows; the look's own when null.
  final SelectionMark? mark;

  @override
  Widget build(BuildContext context) {
    final on = selected ?? false;
    final toggle = onSelected;
    return RawButton(
      onPressed: toggle == null ? null : () => toggle(!on),
      selected: on,
      semanticSelected: selected,
      semanticLabel: label,
      builder: (context, states, _) {
        final theme = PolariscopeTheme.of(context);
        final c = theme.colors;
        final m = mark ?? polariscopeSelectionMark;
        final off = disabledIn(states) && onDeleted == null;
        final printed = on && m == SelectionMark.print && !off;
        final ink = off ? c.annealedInk : (printed ? c.onKey : c.ink);
        Widget face = Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            12,
            0,
            onDeleted == null ? 12 : 4,
            0,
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
              ReliefText(
                label,
                style: theme.textTheme.label.copyWith(
                  color: ink,
                  fontSize: 14,
                  fontVariations: [FontVariation.weight(on ? 600 : 540)],
                ),
                maxLines: 1,
              ),
              if (onDeleted != null) ...[
                const Gap(2),
                _ChipDelete(onPressed: onDeleted!, color: ink, label: label),
              ],
            ],
          ),
        );
        if (printed) face = Relief(ground: c.key, child: face);
        return SizedBox(
          height: 32,
          child: Moulding(
            mould: Mould(
              ground: off ? c.annealed : groundOf(context),
              radius: 16,
              annealed: off,
            ),
            pressed: pressedIn(states),
            focused: focusedIn(states),
            enabled: !off,
            child: Stack(
              children: [
                if (on && !off)
                  Positioned.fill(child: SelectionMarkBox(mark: m, radius: 16)),
                Center(widthFactor: 1, child: face),
              ],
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
  });

  final VoidCallback onPressed;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final theme = PolariscopeTheme.of(context);
    return RawButton(
      onPressed: onPressed,
      semanticLabel: '${words.deleteButtonTooltip} $label',
      builder: (context, states, _) => SizedBox.square(
        dimension: 24,
        child: Center(
          child: IconTheme.merge(
            data: IconThemeData(color: color, size: 16),
            child: theme.glyphs.build(context, RawGlyph.close),
          ),
        ),
      ),
    );
  }
}
