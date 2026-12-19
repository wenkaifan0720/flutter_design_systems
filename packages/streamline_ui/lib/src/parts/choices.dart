import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../material/touch.dart';
import '../theme/fonts.dart';
import 'common.dart';
import 'status.dart' show StreamlineBadge;

/// One choice of a [StreamlineSegmentedButton].
///
/// {@category Inputs}
@immutable
class StreamlineToggleOption<T> {
  /// A choice of [value], named [label].
  const StreamlineToggleOption({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
  });

  /// The value it stands for.
  final T value;

  /// Its name, engraved on its key.
  final String label;

  /// An icon before the name.
  final Widget? icon;

  /// Whether it can be chosen.
  final bool enabled;
}

// A piano key's motion: driven home and caught on the way down, popped by
// its spring on the way up.
const Duration _down = Duration(milliseconds: 120);
const Duration _up = Duration(milliseconds: 380);

/// A piano key of a bank: chrome, its legend engraved, held down by [on].
class _PianoKey extends StatelessWidget {
  const _PianoKey({
    required this.states,
    required this.on,
    required this.label,
    required this.icon,
    this.badge,
    required this.first,
    required this.last,
  });

  final Set<WidgetState> states;
  final bool on;
  final String label;
  final Widget? icon;
  final StreamlineBadge? badge;
  final bool first;
  final bool last;

  static double _travel(PV v) => Metal.keyDepth(v, v.on).clamp(0.0, 7.0) - 4;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return MetalPart(
      states: states,
      on: on ? 1 : 0,
      onDuration: _down,
      offDuration: _up,
      onCurve: Curves.easeOutCubic,
      offCurve: Curves.easeOutBack,
      travel: _travel,
      paint: (c, s, v) => m.pianoKey(
        c,
        Offset.zero & s,
        v,
        v.on,
        first: rtl ? last : first,
        last: rtl ? first : last,
      ),
      // Held down, the legend is lit from behind through the shaded key.
      builder: (context, v) {
        final style = m.pianoLegend(v.on.clamp(0.0, 1.0), size: 12.5);
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  IconTheme.merge(
                    data: IconThemeData(color: style.color, size: 16),
                    child: icon!,
                  ),
                  const Gap(6),
                ],
                Flexible(
                  child: legendOf(
                    context,
                    Text(label),
                    style,
                    caps: theme.textTheme.capitals,
                  ),
                ),
                if (badge case final badge?) ...[
                  const Gap(6),
                  ExcludeSemantics(child: badge),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The bank piano keys stand in: a dark well in a chrome frame.
class _Bank extends StatelessWidget {
  const _Bank({required this.kind, required this.child});

  // The kind of part it is drawn for, whose choice to sit in a seat it
  // follows (StreamlineMerges.byKind).
  final Type kind;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final seated = streamlineSeated(context, kind);
    return InkPaint(
      painter: _BankPainter(m, seated),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 5, 6, 5),
        child: child,
      ),
    );
  }
}

class _BankPainter extends CustomPainter {
  _BankPainter(this.m, this.seated);

  final Metal m;
  final bool seated;

  @override
  void paint(Canvas c, Size s) => m.pianoBank(c, Offset.zero & s, seated);

  @override
  bool shouldRepaint(_BankPainter old) => old.m != m || old.seated != seated;
}

/// The height of a bank of piano keys.
const double _bankHeight = 60;

// The bank grows with its legends at large text.
double _bankHeightOf(BuildContext context) =>
    _bankHeight +
    math.max(0, MediaQuery.textScalerOf(context).scale(12.5) - 12.5) * 1.3;

/// [StreamlineSegmentedButton] under the name it had before 5.0.0.
///
/// `dart fix --apply` renames it.
///
/// {@category Inputs}
@Deprecated(
  'Use StreamlineSegmentedButton. This was deprecated in streamline_ui 5.0.0.',
)
typedef StreamlineSegmented<T> = StreamlineSegmentedButton<T>;

/// A segmented control as a bank of chrome piano keys, as on a 1950s car
/// radio: the chosen key is held down, sunk below its neighbours, and
/// choosing another pops it back up with its spring. Arrow keys move
/// between keys; keyboard focus lights the lamp under the key's front edge.
///
/// ```dart
/// StreamlineSegmentedButton<Fare>(
///   options: const [
///     StreamlineToggleOption(value: Fare.economy, label: 'Economy'),
///     StreamlineToggleOption(value: Fare.first, label: 'First'),
///   ],
///   value: fare,
///   onChanged: (f) => setState(() => fare = f),
/// )
/// ```
///
/// {@category Inputs}
class StreamlineSegmentedButton<T> extends StatelessWidget {
  /// A bank of keys for [options], [value]'s held down.
  const StreamlineSegmentedButton({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.expanded = false,
    this.semanticLabel,
  });

  /// The choices, in order.
  final List<StreamlineToggleOption<T>> options;

  /// The chosen value, or null for none.
  final T? value;

  /// Called with the chosen value; null turns the bank off.
  final ValueChanged<T>? onChanged;

  /// Whether the bank fills its width; otherwise each key is as wide as the
  /// widest name.
  final bool expanded;

  /// What a screen reader calls the group.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final locale = Localizations.maybeLocaleOf(context);
    final n = options.length;
    final hasIcon = options.any((o) => o.icon != null);
    final key = widestLabel(
      context,
      options.map(
        (o) => theme.textTheme.capitals
            ? theme.textTheme.caps(o.label, locale)
            : o.label,
      ),
      m.engraved(size: 12.5),
      28 + (hasIcon ? 22 : 0),
    );
    final index = options.indexWhere((o) => o.value == value);
    return LayoutBuilder(
      builder: (context, constraints) {
        final full = constraints.hasBoundedWidth;
        final w = expanded && full
            ? constraints.maxWidth
            : math.min(key * n + 4 * (n - 1) + 12, constraints.maxWidth);
        return SizedBox(
          width: w,
          height: _bankHeightOf(context),
          child: _Bank(
            kind: StreamlineSegmentedButton,
            child: RawSegmentedButton<T>(
              options: [for (final o in options) o.value],
              selected: {if (index >= 0) value as T},
              onSelectionChanged: onChanged == null
                  ? null
                  : (next) => onChanged!(next.first),
              isEnabled: (v) => options.firstWhere((o) => o.value == v).enabled,
              labelOf: (v) => options.firstWhere((o) => o.value == v).label,
              semanticLabel: semanticLabel,
              layoutBuilder: (context, items) => Row(
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0) const Gap(4),
                    Expanded(child: items[i]),
                  ],
                ],
              ),
              itemBuilder: (context, v, states) {
                final i = options.indexWhere((o) => o.value == v);
                final o = options[i];
                return _PianoKey(
                  states: {...states, if (!o.enabled) WidgetState.disabled},
                  on: states.contains(WidgetState.selected),
                  label: o.label,
                  icon: o.icon,
                  first: i == 0,
                  last: i == n - 1,
                );
              },
            ),
          ),
        );
      },
    );
  }
}

/// A row of piano keys where several may be held down at once: text
/// styles, days of the week, filters. Each key stays down until it is
/// pressed again; with [multiSelectionEnabled] off, pressing one pops the
/// others. Arrow keys move between keys; keyboard focus lights the lamp
/// under the key's front edge.
///
/// ```dart
/// StreamlineToggleGroup<Day>(
///   options: [
///     for (final d in Day.values)
///       StreamlineToggleOption(value: d, label: d.short),
///   ],
///   selected: days,
///   onSelectionChanged: (v) => setState(() => days = v),
/// )
/// ```
///
/// {@category Inputs}
class StreamlineToggleGroup<T> extends StatelessWidget {
  /// A bank of keys for [options], those in [selected] held down.
  const StreamlineToggleGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelectionChanged,
    this.multiSelectionEnabled = true,
    this.emptySelectionAllowed = true,
    this.expanded = false,
    this.semanticLabel,
  });

  /// The choices, in order.
  final List<StreamlineToggleOption<T>> options;

  /// The values held down.
  final Set<T> selected;

  /// Called with the new set; null turns the bank off.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether several keys may be held down at once.
  final bool multiSelectionEnabled;

  /// Whether every key may be up at once.
  final bool emptySelectionAllowed;

  /// Whether the bank fills its width; otherwise each key is as wide as the
  /// widest name, or, in a [StreamlineToolbar], as its own.
  final bool expanded;

  /// What a screen reader calls the group.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final locale = Localizations.maybeLocaleOf(context);
    final n = options.length;
    final hasIcon = options.any((o) => o.icon != null);
    final widths = labelWidths(
      context,
      options.map(
        (o) => theme.textTheme.capitals
            ? theme.textTheme.caps(o.label, locale)
            : o.label,
      ),
      m.engraved(size: 12.5),
      28 + (hasIcon ? 22 : 0),
    );
    // In a toolbar each key is as wide as its own words, so more of the bar
    // fits before any of it folds away; elsewhere the keys match.
    final own = InToolbar.of(context) && !expanded;
    final keys = own ? widths : List.filled(n, widths.fold(0.0, math.max));
    final natural = keys.fold(0.0, (a, b) => a + b) + 4 * (n - 1) + 12;
    return LayoutBuilder(
      builder: (context, constraints) {
        final full = constraints.hasBoundedWidth;
        final w = expanded && full
            ? constraints.maxWidth
            : math.min(natural, constraints.maxWidth);
        return SizedBox(
          width: w,
          height: _bankHeightOf(context),
          child: _Bank(
            kind: StreamlineToggleGroup,
            child: RawSegmentedButton<T>(
              options: [for (final o in options) o.value],
              selected: selected,
              onSelectionChanged: onSelectionChanged,
              multiSelectionEnabled: multiSelectionEnabled,
              emptySelectionAllowed: emptySelectionAllowed,
              isEnabled: (v) => options.firstWhere((o) => o.value == v).enabled,
              labelOf: (v) => options.firstWhere((o) => o.value == v).label,
              semanticLabel: semanticLabel,
              layoutBuilder: (context, items) => Row(
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0) const Gap(4),
                    // Each key's share is its width's: its own words' in a
                    // toolbar, so with room enough each is exactly as wide.
                    Expanded(
                      flex: own ? (keys[i] * 16).round() : 1,
                      child: items[i],
                    ),
                  ],
                ],
              ),
              itemBuilder: (context, v, states) {
                final i = options.indexWhere((o) => o.value == v);
                final o = options[i];
                return _PianoKey(
                  states: {...states, if (!o.enabled) WidgetState.disabled},
                  on: states.contains(WidgetState.selected),
                  label: o.label,
                  icon: o.icon,
                  first: i == 0,
                  last: i == n - 1,
                );
              },
            ),
          ),
        );
      },
    );
  }
}

/// One tab of a [StreamlineTabBar].
///
/// {@category Navigation}
@immutable
class StreamlineTab {
  /// A tab named [label].
  const StreamlineTab({
    required this.label,
    this.icon,
    this.badge,
    this.enabled = true,
  });

  /// Its name, engraved on its key.
  final String label;

  /// An icon before the name.
  final Widget? icon;

  /// A count or a lamp of its own, after its name on its key, so it reads
  /// as this tab's and not the whole bank's. A screen reader hears it after
  /// the tab's name: its `semanticLabel`, else its label.
  final StreamlineBadge? badge;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A tab bar as a bank of chrome piano keys: the open tab's key is held
/// down. Arrow keys move between tabs, as a tab list's do; keyboard focus
/// lights the lamp under the key's front edge.
///
/// ```dart
/// StreamlineTabBar(
///   tabs: const [
///     StreamlineTab(label: 'Outbound'),
///     StreamlineTab(label: 'Return'),
///   ],
///   selectedIndex: leg,
///   onChanged: (i) => setState(() => leg = i),
/// )
/// ```
///
/// {@category Navigation}
class StreamlineTabBar extends StatefulWidget {
  /// A bar of [tabs], [selectedIndex] open.
  const StreamlineTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.semanticLabel,
  });

  /// The tabs, in order.
  final List<StreamlineTab> tabs;

  /// The open tab.
  final int selectedIndex;

  /// Called with the tab chosen.
  final ValueChanged<int> onChanged;

  /// What a screen reader calls the bar.
  final String? semanticLabel;

  @override
  State<StreamlineTabBar> createState() => _TabBarState();
}

class _TabBarState extends State<StreamlineTabBar>
    with TickerProviderStateMixin {
  late RawTabController _controller = _make();

  RawTabController _make() => RawTabController(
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
  void didUpdateWidget(StreamlineTabBar old) {
    super.didUpdateWidget(old);
    if (widget.tabs.length != old.tabs.length) {
      _controller.dispose();
      _controller = _make();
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
    final n = widget.tabs.length;
    return SizedBox(
      height: _bankHeightOf(context),
      child: _Bank(
        kind: StreamlineTabBar,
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
              ),
          ],
          tabBuilder: (context, tab, details) {
            final i = details.index;
            final t = widget.tabs[i];
            return Padding(
              padding: EdgeInsetsDirectional.only(
                start: i == 0 ? 0 : 2,
                end: i == n - 1 ? 0 : 2,
              ),
              child: _PianoKey(
                states: details.states,
                on: details.index == _controller.index,
                label: t.label,
                icon: t.icon,
                badge: t.badge,
                first: i == 0,
                last: i == n - 1,
              ),
            );
          },
        ),
      ),
    );
  }
}

/// A chip as a small catalin key with a jewel lamp: chosen, it latches down
/// in its bezel and its jewel lights; pressed again, it pops back up dark.
/// With [onDeleted] it carries a small engraved cross that removes it.
///
/// ```dart
/// StreamlineChip(
///   label: 'Direct only',
///   selected: direct,
///   onSelected: (v) => setState(() => direct = v),
/// )
/// ```
///
/// {@category Inputs}
class StreamlineChip extends StatelessWidget {
  /// A chip named [label].
  const StreamlineChip({
    super.key,
    required this.label,
    this.selected,
    this.onSelected,
    this.onDeleted,
    this.icon,
  });

  /// Its name.
  final String label;

  /// Whether it is chosen; null for a chip that is not a choice.
  final bool? selected;

  /// Called with the next choice when pressed; null for none.
  final ValueChanged<bool>? onSelected;

  /// Called when its cross is pressed; null shows no cross.
  final VoidCallback? onDeleted;

  /// An icon before the name, for a chip that is not a choice.
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final on = selected ?? false;
    final toggle = onSelected;
    final delete = onDeleted;
    // A chip with only a cross is one key that removes it: the whole chip
    // takes the press, and says so.
    final removes = toggle == null && delete != null;
    // A chip with both carries its cross as a key of its own, as tall as a
    // finger needs where one reaches it.
    final floor = RawTapTargets.of(context).sizeOn();
    final both = toggle != null && delete != null;
    final height = both ? math.max(36.0, floor.height) : 36.0;
    final words = RawWidgetsLocalizations.of(context);
    return RawTapTargetPadding(
      child: RawButton(
        onPressed: removes
            ? delete
            : (toggle == null ? null : () => toggle(!on)),
        selected: on,
        semanticSelected: selected,
        semanticLabel: removes ? '${words.deleteButtonTooltip} $label' : label,
        builder: (context, states, _) {
          final m = Metal.of(context);
          final theme = m.theme;
          final c = theme.colors;
          final seated = streamlineSeated(context, StreamlineChip);
          final rtl = Directionality.of(context) == TextDirection.rtl;
          final jewel = selected != null;
          final style = theme.textTheme.label.copyWith(
            color: c.onNeutral,
            fontSize: 13.5,
          );
          return ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: MetalPart(
              states: states,
              on: on ? 1 : 0,
              onDuration: const Duration(milliseconds: 260),
              onCurve: Curves.easeInOutCubic,
              travel: (v) => 1.6 * v.press + 1.8 * v.on,
              paint: (cv, s, v) {
                final face = m.frame(
                  cv,
                  stadium(Offset.zero & s),
                  3,
                  seated,
                  focus: v.focus,
                );
                m.catalin(cv, face, m.neutral, v, latch: 1.8 * v.on);
                if (jewel) {
                  final x = rtl ? s.width - 17 : 17.0;
                  m.jewel(
                    cv,
                    Offset(x, s.height / 2 + 1.6 * v.press + 1.8 * v.on),
                    4,
                    v.on.clamp(0.0, 1.0),
                  );
                }
              },
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  jewel ? 30 : 16,
                  6,
                  both ? 0 : (removes ? 10 : 16),
                  6,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null && !jewel) ...[
                      IconTheme.merge(
                        data: IconThemeData(color: c.onNeutral, size: 16),
                        child: icon!,
                      ),
                      const Gap(6),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        softWrap: false,
                        style: streamlineScriptStyle(style, label),
                      ),
                    ),
                    if (removes) ...[
                      const Gap(6),
                      StreamlineIcon(
                        StreamlineIcons.close,
                        size: 15,
                        color: c.onNeutral,
                      ),
                    ] else if (delete != null) ...[
                      const Gap(2),
                      _ChipDelete(
                        onPressed: delete,
                        color: c.onNeutral,
                        label: label,
                        size: Size(math.max(32, floor.width), height),
                      ),
                    ],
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

class _ChipDelete extends StatelessWidget {
  const _ChipDelete({
    required this.onPressed,
    required this.color,
    required this.label,
    required this.size,
  });

  final VoidCallback onPressed;
  final Color color;
  final String label;
  final Size size;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return RawButton(
      onPressed: onPressed,
      semanticLabel: '${words.deleteButtonTooltip} $label',
      builder: (context, states, _) => RawTapTargetPadding(
        child: SizedBox.fromSize(
          size: size,
          child: Center(
            child: StreamlineIcon(
              StreamlineIcons.close,
              size: 15,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}
