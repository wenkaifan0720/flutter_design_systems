import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/moulding.dart';
import '../material/relief.dart';
import '../material/selection.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'choices.dart';
import 'common.dart';
import 'field.dart';
import 'inputs.dart';
import 'kit.dart';
import '../material/merge.dart';

/// The height of a one-piece row of keys: 40, growing with the text.
double _rowHeight(BuildContext context) =>
    math.max(40, MediaQuery.textScalerOf(context).scale(20) + 20);

/// The grooves between [n] equal keys, skipping those beside a key in
/// [bare] (a printed key stands on its own). Visual order; four at most.
List<double> _grooves(int n, bool Function(int visual) bare) => [
  for (var i = 1; i < math.min(n, 5); i++)
    if (!bare(i - 1) && !bare(i)) i / n,
];

/// A one-piece group at its own width [w]: where its box is narrower (a
/// phone, large text) it scrolls sideways rather than squeeze its keys'
/// words out of sight.
Widget _fit(BoxConstraints box, double w, Widget group) =>
    !box.hasBoundedWidth || w <= box.maxWidth + 0.5
    ? group
    : AtLeastWide(minWidth: w, overhang: 1, child: group);

/// The room a key's icon takes before its words: the icon, which grows with
/// the text as the words do, and the gap after it.
double iconRoom(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(20) + 8;

/// A key's words and icon, centred, in [ink].
Widget _keyFace(
  BuildContext context, {
  required String label,
  required Widget? icon,
  required Color ink,
  required bool iconOnly,
  required double weight,
}) {
  final theme = PolariscopeTheme.of(context);
  final glyph = icon == null
      ? null
      : IconTheme.merge(
          data: IconThemeData(color: ink, size: 20),
          child: icon,
        );
  if (iconOnly && glyph != null) return Center(child: glyph);
  return Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      if (glyph != null) ...[glyph, const Gap(8)],
      Flexible(
        child: ReliefText(
          label,
          style: theme.textTheme.label.copyWith(
            color: ink,
            fontVariations: [FontVariation.weight(weight)],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}

/// One key of a [PolariscopeButtonGroup].
///
/// {@category Actions}
@immutable
class PolariscopeButtonGroupItem {
  /// A key reading [label] that calls [onPressed].
  const PolariscopeButtonGroupItem({
    required this.label,
    required this.onPressed,
    this.icon,
  });

  /// Its words; with [PolariscopeButtonGroup.iconsOnly], what a screen
  /// reader hears.
  final String label;

  /// What a press does; null turns the key off.
  final VoidCallback? onPressed;

  /// An icon before the words.
  final Widget? icon;
}

/// A few related actions moulded as one piece: grooves between the keys,
/// and a press on any of them shows in the whole piece.
///
/// ```dart
/// PolariscopeButtonGroup(
///   items: [
///     PolariscopeButtonGroupItem(label: 'Copy', onPressed: copy),
///     PolariscopeButtonGroupItem(label: 'Paste', onPressed: paste),
///   ],
/// )
/// ```
///
/// {@category Actions}
class PolariscopeButtonGroup extends StatefulWidget {
  /// One piece of [items].
  const PolariscopeButtonGroup({
    super.key,
    required this.items,
    this.iconsOnly = false,
    this.expanded = false,
    this.semanticLabel,
    this.merge,
  });

  /// The keys, in reading order. Up to five show grooves between them.
  final List<PolariscopeButtonGroupItem> items;

  /// Whether the keys show only their icons (each heard by its label).
  final bool iconsOnly;

  /// Whether it fills the width it is given, the keys sharing it.
  final bool expanded;

  /// What a screen reader calls the group.
  final String? semanticLabel;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  State<PolariscopeButtonGroup> createState() => _ButtonGroupState();
}

class _ButtonGroupState extends State<PolariscopeButtonGroup>
    with KeyStates<PolariscopeButtonGroup> {
  @override
  void didUpdateWidget(PolariscopeButtonGroup old) {
    super.didUpdateWidget(old);
    trimKeys(widget.items.length);
  }

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final items = widget.items;
    final n = items.length;
    final enabled = items.any((i) => i.onPressed != null);
    final h = _rowHeight(context);
    final icons = widget.iconsOnly;
    final key = icons
        ? h + 4
        : widestLabel(
            context,
            items.map((i) => i.label),
            theme.textTheme.label,
            36 + (items.any((i) => i.icon != null) ? iconRoom(context) : 0),
          );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = widget.expanded && constraints.hasBoundedWidth
              ? math.max(constraints.maxWidth, key * n)
              : key * n;
          final kw = w / n;
          final rtl = Directionality.of(context) == TextDirection.rtl;
          Rect at(int i) =>
              Rect.fromLTWH(rtl ? w - (i + 1) * kw : i * kw, 0, kw, h);
          final focused = focusedKey;
          return _fit(
            constraints,
            w,
            FocusWithin(
              builder: (context, keyboard) => SizedBox(
                width: w,
                height: h,
                child: Moulding(
                  kind: PolariscopeButtonGroup,
                  merge: widget.merge,
                  mould: Mould(
                    ground: enabled ? groundOf(context) : c.annealed,
                    radius: theme.shapes.control,
                    annealed: !enabled,
                    grooves: _grooves(n, (_) => false),
                  ),
                  pressed: pressedKey != null,
                  focused: keyboard && focused != null,
                  focusBox: focused == null ? null : at(focused),
                  enabled: enabled,
                  child: Row(
                    children: [
                      for (final (i, item) in items.indexed)
                        Expanded(
                          child: RawButton(
                            onPressed: item.onPressed,
                            semanticLabel: icons && item.icon != null
                                ? item.label
                                : null,
                            excludeSemantics: icons && item.icon != null,
                            builder: (context, states, _) {
                              reportKey(i, states);
                              final off = disabledIn(states);
                              return SizedBox.expand(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: icons ? 4 : 12,
                                  ),
                                  child: focusedItemFace(
                                    context,
                                    focusedIn(states),
                                    _keyFace(
                                      context,
                                      label: item.label,
                                      icon: item.icon,
                                      ink: off ? c.annealedInk : c.ink,
                                      iconOnly: icons,
                                      weight: 560,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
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

/// One choice of a [PolariscopeToggleGroup] (the same as a segmented
/// control's).
typedef PolariscopeToggleGroupOption<T> = PolariscopeToggleOption<T>;

/// Toggles moulded as one piece: any number on (or one, with
/// [multiSelectionEnabled] false), each one that is on printed in the key
/// ink, a press showing through its print.
///
/// ```dart
/// PolariscopeToggleGroup<String>(
///   options: const [
///     PolariscopeToggleOption(value: 'b', label: 'Bold'),
///     PolariscopeToggleOption(value: 'i', label: 'Italic'),
///   ],
///   selected: styles,
///   onSelectionChanged: (next) => setState(() => styles = next),
/// )
/// ```
///
/// {@category Actions}
class PolariscopeToggleGroup<T> extends StatefulWidget {
  /// One piece of [options], [selected] on.
  const PolariscopeToggleGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelectionChanged,
    this.multiSelectionEnabled = true,
    this.emptySelectionAllowed = true,
    this.iconsOnly = false,
    this.expanded = false,
    this.semanticLabel,
    this.merge,
  });

  /// The toggles, in reading order. Up to five show grooves between them.
  final List<PolariscopeToggleOption<T>> options;

  /// The values that are on.
  final Set<T> selected;

  /// Called with the values on after a press; null turns the group off.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether more than one can be on.
  final bool multiSelectionEnabled;

  /// Whether all can be off.
  final bool emptySelectionAllowed;

  /// Whether the toggles show only their icons (each heard by its label).
  final bool iconsOnly;

  /// Whether it fills the width it is given, the toggles sharing it.
  final bool expanded;

  /// What a screen reader calls the group.
  final String? semanticLabel;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  State<PolariscopeToggleGroup<T>> createState() => _ToggleGroupState<T>();
}

class _ToggleGroupState<T> extends State<PolariscopeToggleGroup<T>>
    with KeyStates<PolariscopeToggleGroup<T>> {
  @override
  void didUpdateWidget(PolariscopeToggleGroup<T> old) {
    super.didUpdateWidget(old);
    trimKeys(widget.options.length);
  }

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final options = widget.options;
    final n = options.length;
    final enabled = widget.onSelectionChanged != null;
    final h = _rowHeight(context);
    final icons = widget.iconsOnly;
    final radius = theme.shapes.control;
    final key = icons
        ? h + 4
        : widestLabel(
            context,
            options.map((o) => o.label),
            theme.textTheme.label.copyWith(
              fontVariations: const [FontVariation.weight(600)],
            ),
            36 + (options.any((o) => o.icon != null) ? iconRoom(context) : 0),
          );
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = widget.expanded && constraints.hasBoundedWidth
            ? math.max(constraints.maxWidth, key * n)
            : key * n;
        final kw = w / n;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        Rect at(int i) =>
            Rect.fromLTWH(rtl ? w - (i + 1) * kw : i * kw, 0, kw, h);
        bool on(int i) => enabled && widget.selected.contains(options[i].value);
        final focused = focusedKey;
        return _fit(
          constraints,
          w,
          FocusWithin(
            builder: (context, keyboard) => SizedBox(
              width: w,
              height: h,
              child: Moulding(
                kind: PolariscopeToggleGroup,
                merge: widget.merge,
                mould: Mould(
                  ground: enabled ? groundOf(context) : c.annealed,
                  radius: radius,
                  annealed: !enabled,
                  grooves: _grooves(n, (v) => on(rtl ? n - 1 - v : v)),
                ),
                pressed: pressedKey != null,
                focused: keyboard && focused != null,
                focusBox: focused == null ? null : at(focused),
                enabled: enabled,
                child: Stack(
                  children: [
                    for (var i = 0; i < n; i++)
                      if (on(i) && options[i].enabled)
                        Positioned.fromRect(
                          rect: at(i),
                          child: SelectionPrint(radius: radius),
                        ),
                    RawSegmentedButton<T>(
                      options: [for (final o in options) o.value],
                      selected: widget.selected,
                      onSelectionChanged: widget.onSelectionChanged,
                      multiSelectionEnabled: widget.multiSelectionEnabled,
                      emptySelectionAllowed: widget.emptySelectionAllowed,
                      isEnabled: (v) =>
                          options.firstWhere((o) => o.value == v).enabled,
                      labelOf: (v) =>
                          options.firstWhere((o) => o.value == v).label,
                      semanticLabel: widget.semanticLabel,
                      minimumSize: Size.zero,
                      layoutBuilder: (context, items) => Row(
                        children: [
                          for (final item in items) Expanded(child: item),
                        ],
                      ),
                      itemBuilder: (context, value, states) {
                        final i = options.indexWhere((o) => o.value == value);
                        final o = options[i];
                        reportKey(i, states);
                        final selected = states.contains(WidgetState.selected);
                        final off = disabledIn(states) || !o.enabled;
                        final printed = selected && !off;
                        final ink = off
                            ? c.annealedInk
                            : printed
                            ? c.onKey
                            : c.inkSoft;
                        Widget face = _keyFace(
                          context,
                          label: o.label,
                          icon: o.icon,
                          ink: ink,
                          iconOnly: icons,
                          weight: selected ? 600 : 520,
                        );
                        if (printed) {
                          face = Relief(
                            ground: c.key,
                            printed: true,
                            child: face,
                          );
                        } else {
                          face = focusedItemFace(
                            context,
                            focusedIn(states),
                            face,
                          );
                        }
                        return SizedBox.expand(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: icons ? 4 : 12,
                            ),
                            child: face,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// One action of a [PolariscopeSplitButton]'s menu.
typedef PolariscopeSplitAction = RawSplitAction;

/// A key with its main action and, moulded on the same piece past a groove,
/// a second key that opens a menu of related actions.
///
/// ```dart
/// PolariscopeSplitButton(
///   label: 'Save',
///   onPressed: save,
///   actions: [
///     PolariscopeSplitAction(label: 'Save as copy', onPressed: saveCopy),
///   ],
/// )
/// ```
///
/// {@category Actions}
class PolariscopeSplitButton extends StatefulWidget {
  /// A plastic split key.
  const PolariscopeSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.icon,
    this.menuLabel,
    this.merge,
  }) : _primary = false;

  /// A split key printed in the key ink: the screen's main action.
  const PolariscopeSplitButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.icon,
    this.menuLabel,
    this.merge,
  }) : _primary = true;

  final bool _primary;

  /// The main action's words.
  final String label;

  /// The main action; null turns the main key off.
  final VoidCallback? onPressed;

  /// The menu's actions.
  final List<PolariscopeSplitAction> actions;

  /// An icon before the words.
  final Widget? icon;

  /// What a screen reader hears for the menu key.
  final String? menuLabel;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  State<PolariscopeSplitButton> createState() => _SplitButtonState();
}

class _SplitButtonState extends State<PolariscopeSplitButton>
    with KeyStates<PolariscopeSplitButton> {
  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final h = _rowHeight(context);
    final radius = theme.shapes.control;
    final toggle = h;
    final main = widestLabel(
      context,
      [widget.label],
      theme.textTheme.label.copyWith(
        fontVariations: const [FontVariation.weight(580)],
      ),
      36 + (widget.icon != null ? iconRoom(context) : 0),
    );
    final enabled =
        widget.onPressed != null ||
        widget.actions.any((a) => a.onPressed != null);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return RawSplitButton(
      label: widget.label,
      onPressed: widget.onPressed,
      actions: widget.actions,
      menuLabel: widget.menuLabel,
      minimumSize: Size.zero,
      placement: const RawPopoverPlacement(align: RawPopoverAlign.end, gap: 6),
      layoutBuilder: (context, mainKey, toggleKey) => LayoutBuilder(
        builder: (context, constraints) {
          final w = main + toggle;
          final mw = w - toggle;
          final mainRect = Rect.fromLTWH(rtl ? toggle : 0, 0, mw, h);
          final toggleRect = Rect.fromLTWH(rtl ? 0 : mw, 0, toggle, h);
          final focused = focusedKey;
          final open = openKey != null;
          final printed = widget._primary && enabled;
          return _fit(
            constraints,
            w,
            FocusWithin(
              builder: (context, keyboard) => SizedBox(
                width: w,
                height: h,
                child: Moulding(
                  kind: PolariscopeSplitButton,
                  merge: widget.merge,
                  mould: Mould(
                    ground: enabled ? groundOf(context) : c.annealed,
                    radius: radius,
                    annealed: !enabled,
                    grooves: [(rtl ? toggle : mw) / w],
                  ),
                  pressed: pressedKey != null,
                  focused: (keyboard && focused != null) || open,
                  focusBox: open
                      ? toggleRect
                      : focused == null
                      ? null
                      : (focused == 0 ? mainRect : toggleRect),
                  enabled: enabled,
                  child: Stack(
                    children: [
                      if (printed) ...[
                        if (widget.onPressed != null)
                          Positioned.fromRect(
                            rect: mainRect,
                            child: SelectionPrint(radius: radius),
                          ),
                        Positioned.fromRect(
                          rect: toggleRect,
                          child: SelectionPrint(radius: radius),
                        ),
                      ],
                      Positioned.fromRect(rect: mainRect, child: mainKey),
                      Positioned.fromRect(rect: toggleRect, child: toggleKey),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
      buttonBuilder: (context, details) {
        final isMain = details.part == RawSplitPart.main;
        reportKey(isMain ? 0 : 1, {
          ...details.states,
          if (!isMain && details.isOpen) WidgetState.selected,
        });
        final off = disabledIn(details.states);
        final printed = widget._primary && !off;
        final ink = off ? c.annealedInk : (printed ? c.onKey : c.ink);
        Widget face = isMain
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: _keyFace(
                  context,
                  label: widget.label,
                  icon: widget.icon,
                  ink: ink,
                  iconOnly: false,
                  weight: 580,
                ),
              )
            : Center(
                child: IconTheme.merge(
                  data: IconThemeData(color: ink, size: 20),
                  child: theme.glyphs.build(
                    context,
                    details.isOpen ? RawGlyph.collapse : RawGlyph.expand,
                  ),
                ),
              );
        if (printed) {
          face = Relief(ground: c.key, printed: true, child: face);
        } else {
          face = focusedItemFace(context, focusedIn(details.states), face);
        }
        return SizedBox.expand(child: face);
      },
      itemBuilder: (context, action, states) => PolariscopeMenuItem(
        label: action.label,
        states: states,
        icon: action.leading,
      ),
      surfaceBuilder: (context, info, items) => PolariscopeMenuSurface(
        animation: info.animation,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: IntrinsicWidth(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: items,
            ),
          ),
        ),
      ),
    );
  }
}

/// A link: words on clear plastic with a printed underline. A press shows
/// in the plastic under the words; keyboard focus turns the analyser over
/// them.
///
/// ```dart
/// PolariscopeLink(onPressed: openTerms, child: const Text('Terms'))
/// ```
///
/// {@category Actions}
class PolariscopeLink extends StatelessWidget {
  /// A link reading [child] that calls [onPressed].
  const PolariscopeLink({
    super.key,
    required this.onPressed,
    required this.child,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.merge,
  });

  /// What a press does; null turns it off.
  final VoidCallback? onPressed;

  /// The words, usually a [Text].
  final Widget child;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it appears.
  final bool autofocus;

  /// What a screen reader hears in place of the words.
  final String? semanticLabel;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    focusNode: focusNode,
    autofocus: autofocus,
    semanticLabel: semanticLabel,
    role: RawButtonRole.link,
    builder: (context, states, _) {
      final theme = PolariscopeTheme.of(context);
      final c = theme.colors;
      final off = disabledIn(states);
      final hovered = states.contains(WidgetState.hovered);
      final ink = off ? c.inkFaint : c.ink;
      final style = theme.textTheme.body.copyWith(
        color: ink,
        fontVariations: const [FontVariation.weight(540)],
        decoration: TextDecoration.underline,
        // With an accent, the underline is printed in its ink; the words
        // keep the page's, for their contrast.
        decorationColor: off
            ? c.inkFaint
            : !theme.dye.isClear
            ? c.key
            : (hovered ? c.ink : c.inkSoft),
        decorationThickness: hovered ? 2 : 1.4,
      );
      return Moulding(
        kind: PolariscopeLink,
        merge: merge,
        // No moulding stress and no edge: words on the page until touched.
        // Off, it takes no load and shows nothing of the plastic.
        mould: Mould(ground: groundOf(context), radius: 6, residual: 0),
        pressed: pressedIn(states),
        focused: focusedIn(states),
        enabled: !off,
        core: 9,
        // Its plastic keeps clear of the words, whose halo stays inside it.
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
          child: relieved(child, style),
        ),
      );
    },
  );
}

/// Checkboxes that answer one question, under a legend: "Select all that
/// apply". With [selectAllLabel], a parent box checks them all (mixed while
/// some are). An error puts every box in error.
///
/// ```dart
/// PolariscopeCheckboxGroup<String>(
///   legendText: 'Remind me by',
///   options: const ['Mail', 'Text'],
///   labelOf: (v) => v,
///   value: channels,
///   onChanged: (next) => setState(() => channels = next),
/// )
/// ```
///
/// {@category Inputs}
class PolariscopeCheckboxGroup<T> extends StatelessWidget {
  /// A group of a box per option, [value] checked.
  const PolariscopeCheckboxGroup({
    super.key,
    required this.options,
    required this.labelOf,
    required this.value,
    required this.onChanged,
    this.isEnabled,
    this.legendText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.selectAllLabel,
    this.direction = Axis.vertical,
  });

  /// The options, in order.
  final List<T> options;

  /// An option's words.
  final String Function(T value) labelOf;

  /// The options checked.
  final Set<T> value;

  /// Called with the options checked after a press; null turns the group
  /// off.
  final ValueChanged<Set<T>>? onChanged;

  /// Whether an option takes a press.
  final bool Function(T value)? isEnabled;

  /// The question, above the boxes.
  final String? legendText;

  /// A line of help under them.
  final String? helperText;

  /// What is wrong, under them.
  final String? errorText;

  /// Whether one must be checked (the legend says so to a screen reader).
  final bool required;

  /// The words of a parent box that checks them all; none when null.
  final String? selectAllLabel;

  /// Whether the boxes stand in a column or wrap along a row.
  final Axis direction;

  @override
  Widget build(BuildContext context) => Fieldset(
    legendText: legendText,
    helperText: helperText,
    errorText: errorText,
    required: required,
    enabled: onChanged != null,
    child: RawCheckboxGroup<T>(
      options: options,
      value: value,
      onChanged: onChanged,
      isEnabled: isEnabled,
      semanticLabel: legendText == null ? selectAllLabel : null,
      builder: (context, group) {
        final boxes = [
          for (final item in group.items)
            PolariscopeCheckbox(
              value: item.checked,
              onChanged: item.onChanged,
              isError: group.isError,
              label: Text(labelOf(item.value)),
            ),
        ];
        final laid = direction == Axis.vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: boxes,
              )
            : Wrap(spacing: 16, children: boxes);
        final all = selectAllLabel;
        if (all == null) return laid;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PolariscopeCheckbox(
              value: group.allChecked,
              tristate: true,
              onChanged: group.onAllChanged,
              isError: group.isError,
              label: Text(all),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 28),
              child: laid,
            ),
          ],
        );
      },
    ),
  );
}

/// Radios that answer one question, under a legend: one choice of a few.
/// Tab stops once in the group; the arrows move the choice, in the reading
/// direction.
///
/// ```dart
/// PolariscopeRadioGroup<String>(
///   legendText: 'Round to',
///   options: const ['5 min', '15 min', '30 min'],
///   labelOf: (v) => v,
///   groupValue: rounding,
///   onChanged: (v) => setState(() => rounding = v),
/// )
/// ```
///
/// {@category Inputs}
class PolariscopeRadioGroup<T> extends StatelessWidget {
  /// A group of a radio per option, [groupValue] chosen.
  const PolariscopeRadioGroup({
    super.key,
    required this.options,
    required this.labelOf,
    required this.groupValue,
    required this.onChanged,
    this.isEnabled,
    this.legendText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.direction = Axis.vertical,
    this.semanticLabel,
  });

  /// The options, in order.
  final List<T> options;

  /// An option's words.
  final String Function(T value) labelOf;

  /// The option chosen.
  final T? groupValue;

  /// Called with the option chosen; null turns the group off.
  final ValueChanged<T>? onChanged;

  /// Whether an option can be chosen.
  final bool Function(T value)? isEnabled;

  /// The question, above the radios.
  final String? legendText;

  /// A line of help under them.
  final String? helperText;

  /// What is wrong, under them.
  final String? errorText;

  /// Whether a choice must be made (the legend says so to a screen reader).
  final bool required;

  /// Whether the radios stand in a column or wrap along a row.
  final Axis direction;

  /// What a screen reader calls the group when there is no [legendText].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final radios = [
      for (final o in options)
        PolariscopeRadio<T>(
          key: ObjectKey(o),
          value: o,
          enabled: change != null && (isEnabled?.call(o) ?? true),
          label: Text(labelOf(o)),
        ),
    ];
    final laid = direction == Axis.vertical
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: radios,
          )
        : Wrap(spacing: 16, children: radios);
    final name = legendText == null ? semanticLabel : null;
    return Fieldset(
      legendText: legendText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: change != null,
      child: RadioGroup<T>(
        groupValue: groupValue,
        onChanged: (v) {
          if (v != null && v != groupValue) change?.call(v);
        },
        child: RawRadioGroupTraversal<T>(
          child: name == null ? laid : Semantics(label: name, child: laid),
        ),
      ),
    );
  }
}
