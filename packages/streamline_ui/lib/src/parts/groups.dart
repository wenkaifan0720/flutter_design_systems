import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../material/touch.dart';
import 'common.dart';
import 'field.dart';
import 'inputs.dart';
import 'menus.dart';

// Keys sharing one bezel: the bezel's chrome runs between them as posts,
// and each key travels into its own slot of the face.

const double _height = 46;
const double _rim = 3.6;
const double _post = 3;

/// The shape of key [i] of [n] across a shared face of height [h]: round
/// at the face's ends, nearly square where a chrome post stands.
RRect _keyShape(Rect r, int i, int n, double h, bool rtl) {
  final end = Radius.circular(math.min(h / 2, keyCorner(h + 2 * _rim) - _rim));
  const post = Radius.circular(3);
  final start = rtl ? i == n - 1 : i == 0;
  final last = rtl ? i == 0 : i == n - 1;
  return RRect.fromRectAndCorners(
    r,
    topLeft: start ? end : post,
    bottomLeft: start ? end : post,
    topRight: last ? end : post,
    bottomRight: last ? end : post,
  );
}

/// One bezel round [child]'s row of keys, with chrome showing between
/// them.
class _SharedBezel extends StatelessWidget {
  const _SharedBezel({required this.kind, required this.child});

  // The kind of part it is drawn for, whose choice to sit in a seat it
  // follows (StreamlineMerges.byKind).
  final Type kind;

  final Widget child;

  @override
  Widget build(BuildContext context) => InkPaint(
    painter: _SharedBezelPainter(
      Metal.of(context),
      streamlineSeated(context, kind),
    ),
    child: Padding(padding: const EdgeInsets.all(_rim), child: child),
  );
}

class _SharedBezelPainter extends CustomPainter {
  _SharedBezelPainter(this.m, this.seated);

  final Metal m;
  final bool seated;

  @override
  void paint(Canvas c, Size s) {
    final face = m.frame(
      c,
      rr(Offset.zero & s, keyCorner(s.height)),
      _rim,
      seated,
    );
    c.rrect(face, m.chromePaint(face.outerRect));
    innerShadowAll(c, face, 1.6, const Color(0x59000000), dy: 0.8);
  }

  @override
  bool shouldRepaint(_SharedBezelPainter old) =>
      old.m != m || old.seated != seated;
}

/// A catalin key in a slot of a shared face.
class _SlotKey extends StatelessWidget {
  const _SlotKey({
    required this.states,
    required this.index,
    required this.count,
    required this.base,
    required this.child,
  });

  final Set<WidgetState> states;
  final int index;
  final int count;
  final Color base;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return MetalPart(
      states: states,
      paint: (c, s, v) {
        final key = _keyShape(Offset.zero & s, index, count, s.height, rtl);
        // Focus: the lamp behind lights the chrome round this key only.
        if (v.focus > 0) m.rimLamp(c, key.inflate(_post), key, v.focus);
        m.catalin(c, key, base, v);
      },
      travel: (v) => 1.6 * v.press,
      child: child,
    );
  }
}

// What stays clear at each end of a key's legend, and in keys short of room.
const double _side = 14;
const double _tightSide = 12;

/// A key's legend: an icon, words, or both, centred.
Widget _legend(
  BuildContext context, {
  required String label,
  required Widget? icon,
  required Color ink,
  required bool iconOnly,
  double scale = 1,
  double side = _side,
}) {
  final legend = Metal.of(context).theme.textTheme.legend;
  final style = legendAt(legend, scale).copyWith(color: ink);
  final glyph = icon == null
      ? null
      : IconTheme.merge(
          data: IconThemeData(color: ink, size: 18),
          child: icon,
        );
  if (iconOnly && icon != null) {
    return Center(
      child: KeyIcon(size: 18, most: 27, color: ink, child: icon),
    );
  }
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: side),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (glyph != null) ...[glyph, const Gap(8)],
        Flexible(child: legendOf(context, Text(label), style, maxLines: 2)),
      ],
    ),
  );
}

// How tall keys in one bezel stand, and the size of their legends, of 1. In a
// key [width] wide, [beside] of that its padding and icon, a legend of
// [labels] takes a second line where it needs one; where a word is wider than
// the key, all of them are set smaller, alike.
({double height, double scale}) _fit(
  BuildContext context,
  Iterable<String> labels,
  double width,
  double beside,
) {
  final type = Metal.of(context).theme.textTheme;
  final locale = Localizations.maybeLocaleOf(context);
  final words = [for (final l in labels) type.caps(l, locale)];
  final room = width - beside;
  final scale = legendScale(context, words, type.legend, room);
  final style = legendAt(type.legend, scale);
  return (
    height: math.max(
      _height,
      legendHeight(context, words, style, room) + legendRoom,
    ),
    scale: scale,
  );
}

/// One key of a [StreamlineButtonGroup].
///
/// {@category Actions}
@immutable
class StreamlineButtonGroupItem {
  /// A key named [label] that runs [onPressed].
  const StreamlineButtonGroupItem({
    required this.label,
    required this.onPressed,
    this.icon,
  });

  /// Its legend; with icons only, what a screen reader says.
  final String label;

  /// What it does; null turns this key off.
  final VoidCallback? onPressed;

  /// An icon before the legend, or in its place.
  final Widget? icon;
}

/// Related actions as catalin keys sharing one chrome bezel, its chrome
/// standing between them: a pair of zoom keys, a set of alignments. Each
/// key travels into its own slot when pressed; keyboard focus lights the
/// chrome round the focused key.
///
/// ```dart
/// StreamlineButtonGroup(
///   items: [
///     StreamlineButtonGroupItem(label: 'Copy', onPressed: copy),
///     StreamlineButtonGroupItem(label: 'Paste', onPressed: paste),
///   ],
/// )
/// ```
///
/// {@category Actions}
class StreamlineButtonGroup extends StatelessWidget {
  /// A row of [items] in one bezel.
  const StreamlineButtonGroup({
    super.key,
    required this.items,
    this.iconsOnly = false,
    this.expanded = false,
    this.semanticLabel,
  });

  /// The keys, in reading order.
  final List<StreamlineButtonGroupItem> items;

  /// Whether the keys show only their icons.
  final bool iconsOnly;

  /// Whether the group fills its width; otherwise each key is as wide as
  /// the widest legend.
  final bool expanded;

  /// What a screen reader calls the group.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final c = m.colors;
    final theme = m.theme;
    final n = items.length;
    final icons = iconsOnly;
    final locale = Localizations.maybeLocaleOf(context);
    final glyph = items.any((i) => i.icon != null) ? 26.0 : 0.0;
    final key = icons
        ? 52.0
        : widestLabel(
            context,
            items.map((i) => theme.textTheme.caps(i.label, locale)),
            theme.textTheme.legend,
            2 * _side + glyph,
          );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: LayoutBuilder(
        builder: (context, box) {
          final natural = key * n + _post * (n - 1) + 2 * _rim;
          final w = expanded && box.hasBoundedWidth
              ? box.maxWidth
              : math.min(natural, box.maxWidth);
          final side = w < natural ? _tightSide : _side;
          final fit = icons
              ? (height: _height, scale: 1.0)
              : _fit(
                  context,
                  items.map((i) => i.label),
                  (w - _post * (n - 1) - 2 * _rim) / n,
                  2 * side + glyph,
                );
          return SizedBox(
            width: w,
            height: fit.height,
            child: _SharedBezel(
              kind: StreamlineButtonGroup,
              child: Row(
                spacing: _post,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, item) in items.indexed)
                    Expanded(
                      child: RawButton(
                        onPressed: item.onPressed,
                        semanticLabel: icons && item.icon != null
                            ? item.label
                            : null,
                        excludeSemantics: icons && item.icon != null,
                        minimumSize: Size.zero,
                        builder: (context, states, _) => _SlotKey(
                          states: states,
                          index: i,
                          count: n,
                          base: c.neutral,
                          child: _legend(
                            context,
                            label: item.label,
                            icon: item.icon,
                            ink: c.onNeutral,
                            iconOnly: icons,
                            scale: fit.scale,
                            side: side,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(FlagProperty('iconsOnly', value: iconsOnly, ifTrue: 'icons only'))
      ..add(FlagProperty('expanded', value: expanded, ifTrue: 'expanded'));
  }
}

/// One action in a [StreamlineSplitButton]'s menu.
///
/// {@category Actions}
typedef StreamlineSplitAction = RawSplitAction;

/// A key and a narrow chevron key in one chrome bezel: the key runs the
/// usual action, the chevron opens a menu of the others.
///
/// ```dart
/// StreamlineSplitButton.primary(
///   label: 'Save',
///   onPressed: save,
///   actions: [
///     StreamlineSplitAction(label: 'Save as copy', onPressed: saveCopy),
///   ],
/// )
/// ```
///
/// {@category Actions}
class StreamlineSplitButton extends StatelessWidget {
  /// A custard key with a menu of [actions].
  const StreamlineSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.icon,
    this.menuLabel,
  }) : _primary = false;

  /// A key in the accent, the screen's leading action, with a menu of
  /// [actions].
  const StreamlineSplitButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.icon,
    this.menuLabel,
  }) : _primary = true;

  final bool _primary;

  /// The main key's legend.
  final String label;

  /// The main key's action; null turns it off.
  final VoidCallback? onPressed;

  /// The menu's actions.
  final List<StreamlineSplitAction> actions;

  /// An icon before the legend.
  final Widget? icon;

  /// What a screen reader calls the chevron key.
  final String? menuLabel;

  static const double _toggle = 46;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final c = m.colors;
    final theme = m.theme;
    final locale = Localizations.maybeLocaleOf(context);
    final beside = 2 * _side + (icon != null ? 26 : 0);
    final main = widestLabel(
      context,
      [theme.textTheme.caps(label, locale)],
      theme.textTheme.legend,
      beside,
    );
    final (base, ink) = _primary
        ? (c.accent, c.onAccent)
        : (c.neutral, c.onNeutral);
    return RawSplitButton(
      label: label,
      onPressed: onPressed,
      actions: actions,
      menuLabel: menuLabel,
      minimumSize: Size.zero,
      placement: const RawPopoverPlacement(
        align: RawPopoverAlign.end,
        gap: 6,
        margin: 12,
      ),
      layoutBuilder: (context, mainKey, toggleKey) => LayoutBuilder(
        builder: (context, box) {
          const other = _toggle + _post;
          final w = math.min(main + other + 2 * _rim, box.maxWidth);
          return SizedBox(
            width: w,
            height: _fit(context, [label], w - other - 2 * _rim, beside).height,
            child: _SharedBezel(
              kind: StreamlineSplitButton,
              child: Row(
                spacing: _post,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: mainKey),
                  SizedBox(width: _toggle - 2 * _rim, child: toggleKey),
                ],
              ),
            ),
          );
        },
      ),
      buttonBuilder: (context, details) {
        final isMain = details.part == RawSplitPart.main;
        return _SlotKey(
          states: details.states,
          index: isMain ? 0 : 1,
          count: 2,
          base: base,
          child: isMain
              ? _legend(
                  context,
                  label: label,
                  icon: icon,
                  ink: ink,
                  iconOnly: false,
                )
              : Center(
                  child: KeyIcon(
                    size: 18,
                    most: 27,
                    color: ink,
                    child: StreamlineIcon(
                      details.isOpen
                          ? StreamlineIcons.chevronUp
                          : StreamlineIcons.chevronDown,
                    ),
                  ),
                ),
        );
      },
      itemBuilder: (context, action, states) => StreamlineMenuItem(
        label: action.label,
        states: states,
        highlighted:
            states.contains(WidgetState.focused) ||
            states.contains(WidgetState.hovered),
        icon: action.leading,
      ),
      surfaceBuilder: (context, info, items) => StreamlineMenuSurface(
        animation: info.animation,
        child: Padding(
          padding: const EdgeInsets.all(8),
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(IntProperty('actions', actions.length))
      ..add(FlagProperty('primary', value: _primary, ifTrue: 'primary'));
  }
}

/// A link: words printed in the accent with a printed underline, as in a
/// timetable's small print. A mouse brings the lamp's reflection, under the
/// pointer; pressing deepens the ink by day and lights it by night; keyboard
/// focus lights the lamp behind the words.
///
/// ```dart
/// StreamlineLink(
///   onPressed: openTerms,
///   child: const Text('Conditions of carriage'),
/// )
/// ```
///
/// {@category Actions}
class StreamlineLink extends StatelessWidget {
  /// A link showing [child].
  const StreamlineLink({
    super.key,
    required this.onPressed,
    required this.child,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  });

  /// What it opens; null turns it off.
  final VoidCallback? onPressed;

  /// The words, usually a [Text].
  final Widget child;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it first shows.
  final bool autofocus;

  /// What a screen reader says, when not the words.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    focusNode: focusNode,
    autofocus: autofocus,
    semanticLabel: semanticLabel,
    role: RawButtonRole.link,
    // A finger's reach round the words, which the lamp lights.
    minimumSize: const Size(40, 40),
    builder: (context, states, _) {
      final m = Metal.of(context);
      final c = m.colors;
      final off = states.contains(WidgetState.disabled);
      final link = MetalPart(
        states: states,
        // The ink follows the lamp.
        on: !off && states.contains(WidgetState.focused) ? 1 : 0,
        onDuration: const Duration(milliseconds: 260),
        offDuration: const Duration(milliseconds: 200),
        onCurve: Curves.easeInOut,
        paint: (cv, s, v) {
          final gloss = m.effects.glossReflection;
          _reflection(cv, m, s, v.touch, (m.night ? 0.2 : 1.3) * gloss);
          _lampBehind(cv, m, s, v.focus);
        },
        builder: (context, v) {
          final ink = off
              ? c.inkSoft
              // Lit by the lamp behind at night, against its light by day.
              : Color.lerp(
                  c.accent,
                  m.night ? c.lamp : const Color(0xFF000000),
                  m.night
                      ? 0.6 * v.on + (0.45 - 0.2 * v.on) * v.press
                      : 0.1 * v.on + 0.25 * v.press,
                )!;
          return InkPaint(
            foregroundPainter: _InkReflectionPainter(m, v.touch),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: DefaultTextStyle.merge(
                style: m.theme.textTheme.body.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w500,
                  // Dead, it is no link any more: words alone.
                  decoration: off
                      ? TextDecoration.none
                      : TextDecoration.underline,
                  decorationColor: ink,
                  decorationThickness: 1.3,
                ),
                // Over several lines, as wide as the longest: the lamp's width.
                textWidthBasis: TextWidthBasis.longestLine,
                child: child,
              ),
            ),
          );
        },
      );
      return Center(widthFactor: 1, heightFactor: 1, child: link);
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('semanticLabel', semanticLabel));
  }
}

// The lamp's reflection round a link, soft on every side: the words have no
// face of their own to bound it.
void _reflection(Canvas c, Metal m, Size s, Touch? t, double strength) {
  if (t == null || t.hover <= 0.01 || strength <= 0) return;
  const reach = 38.0;
  final a = t.hover * strength;
  // A round spot, pressed flat over the words.
  final at = Offset(t.pos.dx, s.height / 2);
  final spot = Size(reach, s.height / 2 + 6);
  c.rrect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: at,
        width: 2 * spot.width,
        height: 2 * spot.height,
      ),
      Radius.zero,
    ),
    Ink.round(
      at,
      spot,
      [withA(m.spec, a), withA(m.spec, 0.55 * a), withA(m.spec, 0)],
      const [0, 0.45, 1],
    ),
  );
}

/// The same reflection in a link's printed ink, so faint that the words under
/// the pointer stay at 4.5:1.
class _InkReflectionPainter extends CustomPainter {
  _InkReflectionPainter(this.m, this.touch) : super(repaint: touch);

  final Metal m;
  final Touch? touch;

  @override
  void paint(Canvas c, Size s) => _reflection(
    c,
    m,
    s,
    touch,
    math.min(0.1, 0.6 * m.effects.glossReflection),
  );

  @override
  bool shouldRepaint(_InkReflectionPainter old) =>
      old.m != m || old.touch != touch;
}

// The lamp behind a link, rising behind all its lines from a foot clear under
// the last; its light is Metal.pool's, over a height of its own.
void _lampBehind(Canvas c, Metal m, Size s, double focus) {
  if (focus <= 0) return;
  final b = Rect.fromLTRB(-6, -5.5, s.width + 6, s.height + 9.5);
  final r = rr(b, 9);
  final h = b.height;
  c
    ..save()
    ..clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(b.inflate(40))
        ..addRRect(r),
    );
  m.footLamp(
    c,
    rr(Rect.fromLTRB(b.left, b.bottom - 12, b.right, b.bottom), 6),
    focus,
  );
  c
    ..restore()
    ..rrect(
      r,
      vgrad(
        b,
        [
          withA(m.focusLamp, 0),
          withA(m.focusLamp, 0.22 * focus),
          withA(m.focusCore, (m.night ? 0.5 : 0.9) * focus),
        ],
        [7.6 / h, (h - 11.5) / h, 1],
      ),
    );
}

/// A set of check boxes under one legend: push-latches in a column (or a
/// row that wraps), with an optional box that checks them all.
///
/// ```dart
/// StreamlineCheckboxGroup<Meal>(
///   legendText: 'Meals',
///   options: Meal.values,
///   labelOf: (m) => m.label,
///   value: meals,
///   onChanged: (v) => setState(() => meals = v),
/// )
/// ```
///
/// {@category Inputs}
class StreamlineCheckboxGroup<T> extends StatelessWidget {
  /// Boxes for [options], [value]'s checked.
  const StreamlineCheckboxGroup({
    super.key,
    required this.options,
    required this.labelOf,
    required this.value,
    required this.onChanged,
    this.isEnabled,
    this.legendText,
    this.helperText,
    this.errorText,
    this.selectAllLabel,
    this.direction = Axis.vertical,
  });

  /// The choices, in order.
  final List<T> options;

  /// A choice's name.
  final String Function(T value) labelOf;

  /// The checked choices.
  final Set<T> value;

  /// Called with the new set; null turns the group off.
  final ValueChanged<Set<T>>? onChanged;

  /// Whether a choice can be changed; all can when null.
  final bool Function(T value)? isEnabled;

  /// The group's name, above it.
  final String? legendText;

  /// A hint below the group.
  final String? helperText;

  /// An error below the group, in place of the hint.
  final String? errorText;

  /// Names a box above the others that checks or clears them all.
  final String? selectAllLabel;

  /// A column, or a row that wraps.
  final Axis direction;

  @override
  Widget build(BuildContext context) => FieldFrame(
    label: legendText,
    helperText: helperText,
    errorText: errorText,
    enabled: onChanged != null,
    group: true,
    window: RawCheckboxGroup<T>(
      options: options,
      value: value,
      onChanged: onChanged,
      isEnabled: isEnabled,
      semanticLabel: legendText == null ? selectAllLabel : null,
      builder: (context, group) {
        final error = errorText != null;
        final boxes = [
          for (final item in group.items)
            StreamlineCheckbox(
              value: item.checked,
              onChanged: item.onChanged,
              isError: error,
              label: Text(labelOf(item.value)),
            ),
        ];
        final laid = direction == Axis.vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: boxes,
              )
            : Wrap(spacing: 18, children: boxes);
        final all = selectAllLabel;
        if (all == null) return laid;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StreamlineCheckbox(
              value: group.allChecked,
              tristate: true,
              onChanged: group.onAllChanged,
              isError: error,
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('options', options.length))
      ..add(IntProperty('checked', value.length))
      ..add(StringProperty('legendText', legendText));
  }
}

/// A set of [StreamlineRadio] keys with a legend: choosing one pops the
/// others out. Tab reaches the chosen key, the arrows move the choice.
///
/// ```dart
/// StreamlineRadioGroup<Fare>(
///   legendText: 'Fare',
///   options: Fare.values,
///   labelOf: (f) => f.label,
///   groupValue: fare,
///   onChanged: (f) => setState(() => fare = f),
/// )
/// ```
///
/// {@category Inputs}
class StreamlineRadioGroup<T> extends StatelessWidget {
  /// A group of keys for [options], [groupValue] the chosen one.
  const StreamlineRadioGroup({
    super.key,
    required this.options,
    required this.labelOf,
    required this.groupValue,
    required this.onChanged,
    this.isEnabled,
    this.legendText,
    this.helperText,
    this.errorText,
    this.direction = Axis.vertical,
    this.semanticLabel,
  });

  /// The choices, in order.
  final List<T> options;

  /// A choice's words.
  final String Function(T value) labelOf;

  /// The chosen one; null for none yet.
  final T? groupValue;

  /// Called with the choice made; null turns the group off.
  final ValueChanged<T>? onChanged;

  /// Whether a choice can be made; null: all can.
  final bool Function(T value)? isEnabled;

  /// The engraved legend above it.
  final String? legendText;

  /// Help below it.
  final String? helperText;

  /// What is wrong, below it in the error ink.
  final String? errorText;

  /// Down the page, or along a line that wraps.
  final Axis direction;

  /// What a screen reader calls the group when it has no [legendText].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final radios = [
      for (final o in options)
        StreamlineRadio<T>(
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
        : Wrap(spacing: 18, children: radios);
    final name = legendText == null ? semanticLabel : null;
    return FieldFrame(
      label: legendText,
      helperText: helperText,
      errorText: errorText,
      enabled: change != null,
      group: true,
      window: RadioGroup<T>(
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('options', options.length))
      ..add(DiagnosticsProperty<T>('groupValue', groupValue))
      ..add(StringProperty('legendText', legendText));
  }
}
