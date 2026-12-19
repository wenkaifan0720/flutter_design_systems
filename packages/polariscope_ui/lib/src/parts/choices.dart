import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/moulding.dart';
import '../material/relief.dart';
import '../material/selection.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'feedback.dart' show PolariscopeBadge;

/// One choice of a [PolariscopeSegmentedButton].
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

/// [PolariscopeSegmentedButton] under the name it had before 5.0.0.
///
/// `dart fix --apply` renames it.
///
/// {@category Actions}
@Deprecated(
  'Use PolariscopeSegmentedButton. This was deprecated in polariscope_ui 5.0.0.',
)
typedef PolariscopeSegmented<T> = PolariscopeSegmentedButton<T>;

/// One choice of a few, moulded as one piece: grooves between the
/// choices, the chosen one marked in the plastic. All four arrows move the
/// choice, as a radio group's do.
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
  /// One piece of [options] with [value] chosen.
  const PolariscopeSegmentedButton({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.expanded = false,
    this.semanticLabel,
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
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final n = widget.options.length;
    final enabled = widget.onChanged != null;
    final radius = theme.shapes.control;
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
        return FocusWithin(
          builder: (context, keyboard) => SizedBox(
            width: w,
            height: h,
            child: Moulding(
              kind: PolariscopeSegmentedButton,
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
              child: Stack(
                children: [
                  if (index >= 0 && enabled)
                    SelectionSlide(
                      rect: at(index),
                      builder: (context, rect) => rect == null
                          ? const SizedBox.shrink()
                          : Positioned.fromRect(
                              rect: rect,
                              child: SelectionPrint(radius: radius),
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
                      _focus(i, focusedIn(states));
                      final selected = states.contains(WidgetState.selected);
                      final off = disabledIn(states) || !o.enabled;
                      final printed = selected && !off;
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
  const PolariscopeTab({
    required this.label,
    this.icon,
    this.badge,
    this.enabled = true,
  });

  /// Its words.
  final String label;

  /// An icon before the words.
  final Widget? icon;

  /// A count or a dot of its own, at the end of its words, so it reads as
  /// this tab's and not the whole bar's. A screen reader hears it after the
  /// tab's name: its `semanticLabel`, else its label.
  final PolariscopeBadge? badge;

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
  });

  /// The tabs.
  final List<PolariscopeTab> tabs;

  /// The chosen tab.
  final int selectedIndex;

  /// Called with the tab chosen.
  final ValueChanged<int> onChanged;

  /// What a screen reader calls it.
  final String? semanticLabel;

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
    final radius = theme.shapes.control;
    return FocusWithin(
      builder: (context, keyboard) => SizedBox(
        height: 44,
        child: Moulding(
          kind: PolariscopeTabBar,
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
                padding: const EdgeInsets.symmetric(horizontal: 16),
                // A name wider than its tab (large text) shrinks to fit it
                // rather than lose its end, as a navigation bar's do.
                child: Center(
                  widthFactor: 1,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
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

/// How far a bar's label keeps from its place's edges.
const double _kBarLabelRoom = 6;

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
  });

  /// The places.
  final List<PolariscopeDestination> destinations;

  /// The current place.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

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
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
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
          // Every label at one size: as large as the text asks, up to the
          // size at which the longest still fits its place clear of the
          // print's edges. One still too long at 1x shrinks on its own.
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
                              child: const SelectionPrint(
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
                                  _focus(i, focusedIn(states));
                                  final on = i == widget.selectedIndex;
                                  final printed = on;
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
                                          applyTextScaling: false,
                                        ),
                                        child: widget.destinations[i].icon,
                                      ),
                                      const SizedBox(height: 3),
                                      // A label wider than its place shrinks to fit
                                      // it rather than lose its end.
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: _kBarLabelRoom,
                                        ),
                                        child: MediaQuery(
                                          data: MediaQuery.of(context)
                                              .copyWith(textScaler: labels),
                                          child: FittedBox(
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
        final off = disabledIn(states) && onDeleted == null;
        final printed = on && !off;
        final ink = off ? c.annealedInk : (printed ? c.onKey : c.ink);
        // The space above and below the words grows with them, so large
        // text keeps clear of the moulded rim (at 200%, descenders met it).
        final grow = MediaQuery.textScalerOf(context).scale(14) / 14;
        final v = 4 * grow.clamp(1.0, 2.0);
        Widget face = Padding(
          padding: EdgeInsetsDirectional.only(
            start: 12,
            end: onDeleted == null ? 12 : 0,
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
                _ChipDelete(onPressed: onDeleted!, color: ink, label: label),
            ],
          ),
        );
        if (printed) face = Relief(ground: c.key, printed: true, child: face);
        // At least 32 tall; it grows with its label at large text.
        return RawTapTargetPadding(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 32),
            child: Moulding(
              kind: PolariscopeChip,
              mould: Mould(
                ground: off ? c.annealed : groundOf(context),
                radius: 16,
                annealed: off,
              ),
              pressed: pressedIn(states),
              focused: focusedIn(states),
              enabled: !off,
              child: on && !off
                  ? PrintedFace(radius: 16, inset: 0, child: face)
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
      // The key takes the chip's room round its cross (the gap before it,
      // the chip's end and its height), so a finger reaches it at
      // Polariscope's floor without the chip growing.
      builder: (context, states, _) => RawTapTargetPadding(
        child: SizedBox(
          height: 32,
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
