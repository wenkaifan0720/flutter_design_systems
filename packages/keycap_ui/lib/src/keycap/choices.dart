/// Keycap's checkbox, radio buttons, switch, segmented button and tabs.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cap.dart';
import 'parts/backlight.dart';
import 'fields.dart' show KeycapField;
import 'parts/group_radio.dart';
import 'parts/row_toggle.dart';
import 'parts/spring_value.dart';
import 'lists.dart';
import 'theme.dart';

/// A checkbox without a label. With [tristate] it can also be partly checked.
/// For several with labels, use a `KeycapCheckboxGroup`.
///
/// ```dart
/// KeycapCheckbox(value: images, onChanged: (v) => setState(() => images = v!))
/// ```
class KeycapCheckbox extends StatelessWidget {
  /// A checkbox.
  const KeycapCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.isError = false,
  }) : assert(tristate || value != null);

  /// Whether it is checked; null for partly checked, with [tristate].
  final bool? value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool?>? onChanged;

  /// Whether a press can also set it to null, for partly checked.
  final bool tristate;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The style; it overrides [KeycapThemeData.checkboxStyle] and
  /// [KeycapThemeData.toggleStyle].
  ///
  /// Doesn't use `padding` and `textStyle`. Also uses `mouseCursor` and
  /// `motion`.
  final KeycapStyle? style;

  /// Whether it shows an error. For an error text too, put it into a
  /// [KeycapField].
  final bool isError;

  /// The width and height.
  static const double size = 24;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    return _OwnSize(
      child: RawButton(
        mouseCursor: keycapCursor([
          style,
          theme.checkboxStyle,
          theme.toggleStyle,
        ]),
        onPressed: onChanged == null ? null : () => onChanged!(_next),
        focusNode: focusNode,
        autofocus: autofocus,
        role: RawButtonRole.checkbox,
        checked: value ?? false,
        mixed: value == null,
        semanticLabel: semanticLabel,
        excludeSemantics: true,
        isError: isError || RawInputDecorator.isErrorOf(context),
        builder: (context, states, _) => RawTapTargetPadding(
          child: KeycapToggleKey(
            states: states,
            latched: value != false,
            style: style,
            shape: KeycapToggleShape.square,
            legend: (color, t) => CustomPaint(
              size: const Size.square(14),
              painter: _TickPainter(t, color, mixed: value == null),
            ),
            theme: theme,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(FlagProperty('tristate', value: tristate, ifTrue: 'tristate'))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      )
      ..add(FlagProperty('isError', value: isError, ifTrue: 'error'));
  }
}

/// The shapes of a [KeycapToggleKey].
enum KeycapToggleShape {
  /// Square, as in a checkbox.
  square,

  /// Round, as in a radio button.
  round,
}

/// A small button that stays down while it is on, as in a checkbox, for a
/// control of your own. It only draws the [states]; your control handles the
/// presses.
///
/// ```dart
/// KeycapToggleKey(theme: theme, states: states, latched: on, shape: KeycapToggleShape.round, legend: (color, t) => dot)
/// ```
class KeycapToggleKey extends StatelessWidget {
  /// A small button in its [states].
  const KeycapToggleKey({
    super.key,
    required this.theme,
    required this.states,
    required this.latched,
    required this.shape,
    required this.legend,
    this.style,
  });

  /// The theme.
  final KeycapThemeData theme;

  /// Its states, such as hovered or pressed.
  final Set<WidgetState> states;

  /// Whether it is on.
  final bool latched;

  /// Whether it is square or round.
  final KeycapToggleShape shape;

  /// Builds the mark on it, in the given colour. The number is how far it is
  /// on, from 0 to 1.
  final Widget Function(Color color, double t) legend;

  /// The style; it overrides that of its [shape] in the theme,
  /// [KeycapThemeData.checkboxStyle] or [KeycapThemeData.radioStyle], and then
  /// [KeycapThemeData.toggleStyle]. Doesn't use `padding` and `textStyle`. Also
  /// uses `motion`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final layered = RawStyleOf([
      style,
      shape == KeycapToggleShape.round ? theme.radioStyle : theme.checkboxStyle,
      theme.toggleStyle,
    ], states);
    final box = keycapControlSize(
      layered,
      const Size.square(KeycapCheckbox.size),
    );
    final side = box.shortestSide;
    final strength = keycapStrengthOf(theme, layered);
    var face = keycapKeyDecoration(
      theme,
      KeycapKind.alpha,
      states,
      latched: latched,
      strength: strength,
      radius: shape == KeycapToggleShape.round
          ? side / 2
          : theme.radius(RawCorner.extraSmall),
    );
    // In error (its own, or a field's round it) the key's own plastic takes
    // the danger tint, as a select's key does; nothing is drawn round it.
    if (states.contains(WidgetState.error) &&
        !states.contains(WidgetState.disabled)) {
      face = keycapWrongFace(face, theme.colors);
    }
    face = layered.on(face, theme.shapeScheme.corners);
    // The legend grows with a key the style draws larger.
    final grow = side / KeycapCheckbox.size;
    Widget mark = KeycapSpringValue(
      value: latched ? 1 : 0,
      spring: KeycapTheme.of(context).motion.colour,
      spatial: false,
      builder: (context, t, _) => legend(face.legend, t.clamp(0.0, 1.0)),
    );
    if (grow != 1) mark = Transform.scale(scale: grow, child: mark);
    return SizedBox.fromSize(
      size: box,
      child: AnimatedKeycapCap(
        motion: layered.motion,
        decoration: face,
        walls: keycapWalls(theme, side, strength),
        child: Center(child: mark),
      ),
    );
  }
}

class _TickPainter extends CustomPainter {
  _TickPainter(this.t, this.color, {required this.mixed});

  final double t;
  final Color color;
  final bool mixed;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final paint = Paint()
      ..color = color.withValues(alpha: color.a * t)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final w = size.width;
    final h = size.height;
    if (mixed) {
      canvas.drawLine(Offset(w * 0.2, h / 2), Offset(w * 0.8, h / 2), paint);
      return;
    }
    // The tick draws itself in as it fades: short stroke, then long.
    final path = Path()
      ..moveTo(w * 0.14, h * 0.52)
      ..lineTo(w * 0.40, h * 0.76)
      ..lineTo(w * 0.86, h * 0.26);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_TickPainter old) =>
      old.t != t || old.color != color || old.mixed != mixed;
}

/// A radio button. For a list of options with labels, use a [KeycapRadioGroup].
///
/// ```dart
/// KeycapRadio<String>(value: 'md', groupValue: format, onChanged: setFormat, semanticLabel: 'Markdown')
/// ```
class KeycapRadio<T> extends StatelessWidget {
  /// A radio button for [value].
  const KeycapRadio({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.semanticLabel,
    this.focusNode,
    this.style,
    this.isError = false,
  });

  /// The value it stands for.
  final T value;

  /// The chosen value of the group; the button is on when it equals [value]. In
  /// a [RadioGroup] that of the group counts.
  final T? groupValue;

  /// Called with [value] when it is chosen; null disables it.
  final ValueChanged<T>? onChanged;

  /// The name for a screen reader, if no text beside it says it.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The style; it overrides [KeycapThemeData.radioStyle] and
  /// [KeycapThemeData.toggleStyle].
  ///
  /// Doesn't use `padding` and `textStyle`. Also uses `motion`.
  final KeycapStyle? style;

  /// Whether it shows an error. For an error text too, put it into a
  /// [KeycapField].
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final chosen = value == groupValue;
    return _OwnSize(
      child: RawButton(
        onPressed: onChanged == null ? null : () => onChanged!(value),
        focusNode: focusNode,
        role: RawButtonRole.radio,
        checked: chosen,
        semanticLabel: semanticLabel,
        excludeSemantics: true,
        isError: isError || RawInputDecorator.isErrorOf(context),
        builder: (context, states, _) => RawTapTargetPadding(
          child: KeycapToggleKey(
            theme: theme,
            states: states,
            latched: chosen,
            style: style,
            shape: KeycapToggleShape.round,
            legend: (color, t) => _Dot(color: color, t: t),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(DiagnosticsProperty<T>('groupValue', groupValue))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'error'));
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.t});

  final Color color;
  final double t;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 8,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: color.a * t),
      ),
    ),
  );
}

/// Radio buttons with labels, of which one can be chosen. The arrow keys choose
/// the next or the previous one.
///
/// ```dart
/// KeycapRadioGroup<String>(options: const ['A4', 'Letter'], groupValue: paper, labelOf: (p) => p, onChanged: setPaper)
/// ```
class KeycapRadioGroup<T> extends StatelessWidget {
  /// Radio buttons for [options], of which [groupValue] is chosen.
  const KeycapRadioGroup({
    super.key,
    required this.options,
    required this.groupValue,
    required this.labelOf,
    required this.onChanged,
    this.itemBuilder,
    this.isEnabled,
    this.secondaryOf,
    this.direction = Axis.vertical,
    this.semanticLabel,
    this.style,
    this.errorText,
  });

  /// The options, in order.
  final List<T> options;

  /// The chosen one.
  final T? groupValue;

  /// Returns the label of an option.
  final String Function(T value) labelOf;

  /// Builds the label of an option in place of the text from [labelOf]. A
  /// screen reader still reads that text.
  final Widget Function(BuildContext context, T value)? itemBuilder;

  /// Called with the value of the chosen option; null disables the group.
  final ValueChanged<T>? onChanged;

  /// Returns whether an option can be chosen; null allows all.
  final bool Function(T value)? isEnabled;

  /// Builds a widget after the label of an option, such as a small preview;
  /// null shows none.
  final Widget? Function(T value)? secondaryOf;

  /// Whether it is a column or a row.
  final Axis direction;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style; it overrides [KeycapThemeData.radioStyle] and
  /// [KeycapThemeData.toggleStyle].
  ///
  /// Doesn't use `padding`. Also uses `motion`.
  final KeycapStyle? style;

  /// The error text under it. In a [KeycapField], set the error there.
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final errorText = this.errorText;
    final group = _group(context);
    if (errorText == null) return group;
    // The field writes the message and marks the choices inside it; each
    // choice keeps its own node.
    return KeycapField(
      errorText: errorText,
      enabled: onChanged != null,
      mergeSemantics: false,
      child: group,
    );
  }

  Widget _group(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final change = onChanged;
    final rows = [
      // Each row is one radio named by its words: the key and the words take
      // the press together.
      for (final option in options)
        KeycapGroupRadio<T>(
          key: ObjectKey(option),
          value: option,
          enabled: change != null && (isEnabled?.call(option) ?? true),
          label: labelOf(option),
          builder: (context, states) {
            final off = states.contains(WidgetState.disabled);
            final secondary = secondaryOf?.call(option);
            final layered = RawStyleOf([
              style,
              theme.radioStyle,
              theme.toggleStyle,
            ], states);
            return ConstrainedBox(
              constraints: BoxConstraints(minHeight: theme.controlHeight),
              child: Row(
                mainAxisSize: direction == Axis.vertical
                    ? MainAxisSize.max
                    : MainAxisSize.min,
                children: [
                  KeycapToggleKey(
                    theme: theme,
                    states: states,
                    latched: states.contains(WidgetState.selected),
                    style: style,
                    shape: KeycapToggleShape.round,
                    legend: (color, t) => _Dot(color: color, t: t),
                  ),
                  const SizedBox(width: KeycapSpacing.medium),
                  Flexible(
                    child: RawCapCenter(
                      child: keycapText(
                        itemBuilder?.call(context, option) ??
                            Text(labelOf(option)),
                        style: theme.textTheme.body
                            .merge(layered.textStyle)
                            .copyWith(color: off ? c.textDisabled : c.text),
                      ),
                    ),
                  ),
                  // Right after the words, not at the row's far end.
                  if (secondary case final secondary?) ...[
                    const SizedBox(width: KeycapSpacing.small),
                    secondary,
                  ],
                ],
              ),
            );
          },
        ),
    ];
    return KeycapGroupRadios<T>(
      value: groupValue,
      onChanged: (choice) {
        if (choice != null) change?.call(choice);
      },
      semanticLabel: semanticLabel,
      child: direction == Axis.vertical
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rows,
            )
          : Wrap(spacing: KeycapSpacing.large, children: rows),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(DiagnosticsProperty<T>('groupValue', groupValue))
      ..add(
        ObjectFlagProperty<Widget? Function(T value)>.has(
          'secondaryOf',
          secondaryOf,
        ),
      )
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      )
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

/// A switch without a label. For a row with one, use a [KeycapSwitchListTile].
///
/// ```dart
/// KeycapSwitch(value: spellcheck, onChanged: (v) => setState(() => spellcheck = v), semanticLabel: 'Check spelling')
/// ```
class KeycapSwitch extends StatelessWidget {
  /// A switch.
  const KeycapSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// Whether it is on.
  final bool value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The style; it overrides [KeycapThemeData.switchStyle] and
  /// [KeycapThemeData.toggleStyle]. `backgroundColor` is for the knob, and
  /// `sideColor` for the edge of the track.
  ///
  /// Doesn't use `padding` and `textStyle`. Also uses `mouseCursor`,
  /// `tapTargetSize` and `motion`.
  final KeycapStyle? style;

  /// The width.
  static const double width = 56;

  /// The height.
  static const double height = 28;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    return _OwnSize(
      child: RawButton(
        mouseCursor: keycapCursor([
          style,
          theme.switchStyle,
          theme.toggleStyle,
        ]),
        onPressed: onChanged == null ? null : () => onChanged!(!value),
        focusNode: focusNode,
        autofocus: autofocus,
        role: RawButtonRole.toggleSwitch,
        checked: value,
        semanticLabel: semanticLabel,
        excludeSemantics: true,
        builder: (context, states, _) {
          final layered = RawStyleOf([
            style,
            theme.switchStyle,
            theme.toggleStyle,
          ], states);
          final off = states.contains(WidgetState.disabled);
          final focused = states.contains(WidgetState.focused);
          final light = c.brightness == Brightness.light;
          // On: the slot's floor turns the modifier's plastic, dark enough to
          // stand out from the well's floor beside it.
          final onFloor = light
              ? Color.lerp(c.modifier.front, c.text, 0.32)!
              : Color.lerp(c.modifier.top, c.text, 0.35)!;
          final strength = keycapStrengthOf(theme, layered);
          var key = keycapKeyDecoration(
            theme,
            KeycapKind.alpha,
            states.difference({WidgetState.focused}),
            strength: strength,
            radius: theme.radius(RawCorner.extraSmall),
          );
          key = layered.on(
            key,
            theme.shapeScheme.corners,
            RawCorner.extraSmall,
          );
          const inset = 2.0;
          // A shape the style gives the key: the slot runs concentric round
          // it, so the key sits at the slot's radius less the inset.
          final given = keycapShaped(layered) ? key.shape : null;
          final slot = given == null ? null : keycapOutset(given, inset);
          final track = keycapControlSize(layered, const Size(width, height));
          final keySide = track.height - inset * 2;
          // A 1.25u key: a quarter wider than it is deep.
          final keyWidth = keySide * 1.25;
          return RawTapTargetPadding(
            minSize: layered.tapTargetSize,
            child: RawSwitchDrag(
              value: value,
              onChanged: onChanged,
              travel: track.width - keyWidth - inset * 2,
              builder: (context, thumb) => SizedBox(
                width: track.width,
                height: track.height,
                child: KeycapSpringValue(
                  value: thumb.position,
                  spring: thumb.isHeld
                      ? RawMotion.none
                      : KeycapTheme.of(context).motion.latch,
                  builder: (context, t, _) {
                    final p = t.clamp(0.0, 1.0);
                    final floor = Color.lerp(c.well, onFloor, p)!;
                    return Stack(
                      children: [
                        Positioned.fill(
                          child: KeycapWell(
                            outlineStyle: layered,
                            radius: BorderRadius.circular(
                              theme.radius(RawCorner.extraSmall) + inset,
                            ),
                            backgroundColor: off
                                ? Color.lerp(floor, c.background, 0.5)
                                : floor,
                            borderColor: focused ? keycapFocusLight(c) : null,
                            clip: false,
                            style: slot == null
                                ? null
                                : KeycapStyle(
                                    shape: WidgetStatePropertyAll(slot),
                                  ),
                          ),
                        ),
                        PositionedDirectional(
                          top: inset,
                          start:
                              inset + (track.width - keyWidth - inset * 2) * t,
                          child: SizedBox(
                            width: keyWidth,
                            height: keySide,
                            child: AnimatedKeycapCap(
                              motion: layered.motion,
                              decoration: key,
                              walls: keycapWalls(theme, keySide, strength),
                              seated: false,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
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
      ..add(FlagProperty('value', value: value, ifTrue: 'on', ifFalse: 'off'))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

// A small control at its own size in any parent, as Material's switch,
// checkbox and radio keep theirs: in a wider slot (a field in a stretching
// column) it stands at the slot's start, and only its own key takes a press.
class _OwnSize extends StatelessWidget {
  const _OwnSize({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    widthFactor: 1,
    heightFactor: 1,
    child: child,
  );
}

/// An option of a [KeycapSegmentedButton], or a tab of a [KeycapTabBar].
///
/// ```dart
/// const KeycapSegment(value: 'all', label: Text('All notes'))
/// ```
@immutable
class KeycapSegment<T> {
  /// An option for [value] with [label].
  const KeycapSegment({
    required this.value,
    required this.label,
    this.icon,
    this.semanticLabel,
  });

  /// The value it stands for.
  final T value;

  /// The label, usually a [Text].
  final Widget label;

  /// An icon before the label.
  final Widget? icon;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;
}

/// Options side by side, of which one can be chosen, or several with
/// [multiSelectionEnabled]. If they don't fit in one row, they are in several
/// rows.
///
/// ```dart
/// KeycapSegmentedButton<String>(segments: sorts, selected: {sort}, onSelectionChanged: (s) => setSort(s.first))
/// ```
class KeycapSegmentedButton<T> extends StatelessWidget {
  /// A segmented button with [segments].
  const KeycapSegmentedButton({
    super.key,
    required this.segments,
    required this.selected,
    required this.onSelectionChanged,
    this.multiSelectionEnabled = false,
    this.emptySelectionAllowed = false,
    this.expand,
    this.tray,
    this.semanticLabel,
    this.style,
  }) : assert(segments.length >= 2);

  /// The options, in order.
  final List<KeycapSegment<T>> segments;

  /// The values of the chosen options.
  final Set<T> selected;

  /// Called with the chosen values after a press; null disables it.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether several options can be chosen.
  final bool multiSelectionEnabled;

  /// Whether the last chosen option can be deselected.
  final bool emptySelectionAllowed;

  /// Whether it fills the available width; null does this in a window under 600
  /// wide.
  final bool? expand;

  /// Whether all options are on one recessed surface, where only the chosen one
  /// looks like a button; null uses [KeycapThemeData.tabTray].
  final bool? tray;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style; it overrides [KeycapThemeData.keyRowStyle]. It is for the
  /// options.
  ///
  /// Also uses `iconSize`, `tapTargetSize` and `motion`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final wide = expand ?? MediaQuery.widthOf(context) < 600;
    final tray = this.tray ?? theme.tabTray;
    // On a card or a sheet each key has a socket: the sockets stand a key's gap
    // apart, as the keys do on the plate.
    final gap = tray
        ? 0.0
        : KeycapMetrics.keyGap + 2 * keycapSocketReach(context);
    Widget laid(Widget row) => tray ? KeycapTray(child: row) : row;
    String labelOf(T v) {
      final s = segments.firstWhere((s) => s.value == v);
      return s.semanticLabel ?? keycapTextOf(s.label) ?? '';
    }

    Widget keyFor(T v, Set<WidgetState> states) => KeycapRowKey(
      theme: theme,
      states: states,
      latched: states.contains(WidgetState.selected),
      segment: segments.firstWhere((s) => s.value == v),
      tray: tray,
      style: style,
    );

    Widget layout(BuildContext context, List<Widget> keys) => LayoutBuilder(
      builder: (context, box) {
        final need = [
          for (final s in segments)
            _rowKeyWidth(context, theme, s, style, tray: tray),
        ];
        final gaps = gap * (keys.length - 1);
        final fits =
            !box.maxWidth.isFinite ||
            (wide
                ? need.reduce(math.max) * keys.length + gaps <= box.maxWidth
                : need.fold(0.0, (a, b) => a + b) + gaps <= box.maxWidth);
        Widget line(List<Widget> keys) => Row(
          mainAxisSize: wide ? MainAxisSize.max : MainAxisSize.min,
          children: [
            for (final (i, k) in keys.indexed) ...[
              if (i > 0) SizedBox(width: gap),
              wide ? Expanded(child: k) : k,
            ],
          ],
        );
        if (fits) return laid(line(keys));
        // As few rows as hold the keys, balanced, the longer rows first.
        final sizes = _balancedRows(need, box.maxWidth, wide, gap);
        final rows = <Widget>[];
        var at = 0;
        for (final count in sizes) {
          rows.add(line(keys.sublist(at, at + count)));
          at += count;
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: wide
              ? CrossAxisAlignment.stretch
              : CrossAxisAlignment.start,
          children: [
            for (final (i, row) in rows.indexed) ...[
              if (i > 0) SizedBox(height: math.max(gap, KeycapMetrics.keyGap)),
              laid(row),
            ],
          ],
        );
      },
    );
    final options = [for (final s in segments) s.value];
    if (multiSelectionEnabled) {
      return RawSegmentedButton<T>(
        options: options,
        selected: selected,
        onSelectionChanged: onSelectionChanged,
        multiSelectionEnabled: true,
        emptySelectionAllowed: emptySelectionAllowed,
        labelOf: labelOf,
        semanticLabel: semanticLabel,
        direction: Axis.horizontal,
        minimumSize: Size.zero,
        layoutBuilder: layout,
        itemBuilder: (context, v, states) => keyFor(v, states),
      );
    }
    // One choice: the keys are radios of one group, as Flutter's RadioGroup
    // makes them (one Tab stop, the arrows choose).
    final change = onSelectionChanged;
    final chosen = selected.isEmpty ? null : selected.first;
    return KeycapGroupRadios<T>(
      value: chosen,
      onChanged: (v) {
        if (v != null) {
          change?.call({v});
        } else if (emptySelectionAllowed) {
          change?.call(<T>{});
        }
      },
      semanticLabel: semanticLabel,
      child: Builder(
        builder: (context) => layout(context, [
          for (final v in options)
            KeycapGroupRadio<T>(
              key: ObjectKey(v),
              value: v,
              enabled: change != null,
              // The chosen key lets up when the row may be left empty.
              toggleable: emptySelectionAllowed,
              label: labelOf(v),
              builder: (context, states) => keyFor(v, states),
            ),
        ]),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('selected', selected))
      ..add(IntProperty('segments', segments.length));
  }
}

/// The recessed surface behind the options of a segmented button, or behind
/// tabs.
///
/// ```dart
/// KeycapTray(child: Row(children: keys))
/// ```
class KeycapTray extends StatelessWidget {
  /// A recessed surface behind [child].
  const KeycapTray({super.key, required this.child});

  /// The options.
  final Widget child;

  /// The space between its edge and the options.
  static const double inset = 3;

  /// Its height for options of this [strength] in [theme].
  static double height(KeycapThemeData theme, KeycapStrength strength) =>
      keycapHeight(theme, strength);

  @override
  Widget build(BuildContext context) => KeycapWell(
    radius: BorderRadius.circular(
      KeycapTheme.of(context).radius(RawCorner.small),
    ),
    // The key in it is of the plastic of what the tray is cut into.
    child: KeycapGroundScope(
      ground: KeycapGroundScope.of(context),
      child: child,
    ),
  );
}

/// An option of a segmented button or of tabs, for a row of your own.
///
/// ```dart
/// KeycapRowKey(theme: theme, states: states, latched: chosen, segment: segment)
/// ```
class KeycapRowKey extends StatelessWidget {
  /// An option in its [states].
  const KeycapRowKey({
    super.key,
    required this.theme,
    required this.states,
    required this.latched,
    required this.segment,
    this.tray = false,
    this.style,
  });

  /// The theme.
  final KeycapThemeData theme;

  /// Its states, such as hovered or pressed.
  final Set<WidgetState> states;

  /// Whether it is chosen.
  final bool latched;

  /// Its label and its icon.
  final KeycapSegment<Object?> segment;

  /// Whether it is in a [KeycapTray], where only the chosen option looks like a
  /// button.
  final bool tray;

  /// The style; it overrides [KeycapThemeData.keyRowStyle].
  ///
  /// Also uses `iconSize`, `tapTargetSize` and `motion`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final layered = RawStyleOf(
      [style, theme.keyRowStyle],
      {...states, if (latched) WidgetState.selected},
    );
    final strength = keycapStrengthOf(theme, layered);
    final height = keycapControlSize(
      layered,
      Size(
        0,
        KeycapMetrics.grown(
          context,
          layered.minimumSize?.height ??
              (tray
                  ? KeycapTray.height(theme, strength) - 2 * KeycapTray.inset
                  : strength == KeycapStrength.full
                  ? theme.controlHeight - 4
                  : keycapHeight(theme, strength)),
          theme.textTheme.label,
        ),
      ),
    ).height;
    final face = tray
        ? _inTray(context, layered, strength)
        : layered.on(
            keycapKeyDecoration(
              theme,
              KeycapKind.alpha,
              states,
              latched: latched,
              chosen: latched,
              strength: strength,
              ground: KeycapGroundScope.of(context),
            ),
            theme.shapeScheme.corners,
          );
    final words = theme.textTheme.label
        .merge(layered.textStyle)
        .copyWith(
          color: face.legend,
          fontWeight: latched ? FontWeight.w600 : FontWeight.w500,
        );
    return RawTapTargetPadding(
      minSize: layered.tapTargetSize,
      child: keycapSized(
        layered,
        Padding(
          padding: EdgeInsets.all(tray ? KeycapTray.inset : 0),
          child: SizedBox(
            height: height,
            child: AnimatedKeycapCap(
              motion: layered.motion,
              decoration: face,
              walls: keycapWalls(theme, height, strength),
              child: Padding(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    keycapLegendPadding(theme, KeycapSpacing.regular, strength),
                child: keycapLegendPlaced(
                  theme,
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (segment.icon != null) ...[
                        IconTheme.merge(
                          // The glyph grows with the words beside it.
                          data: IconThemeData(
                            size: MediaQuery.textScalerOf(context)
                                .scale(layered.iconSize ?? 18),
                            color: face.legend,
                          ),
                          child: segment.icon!,
                        ),
                        const SizedBox(width: KeycapSpacing.small),
                      ],
                      Flexible(
                        // As wide as the heavier legend of a key held down, so that
                        // a press moves neither it nor the keys beside it.
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minWidth:
                                _legendWidth(context, segment.label, words) ??
                                0,
                          ),
                          child: Center(
                            widthFactor: 1,
                            heightFactor: 1,
                            child: RawCapCenter(
                              child: keycapText(
                                segment.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: words,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  strength,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // In a tray the chosen one is a key and the others are words, on a faint plate
  // while they are pressed.
  KeycapCapDecoration _inTray(
    BuildContext context,
    RawStyleOf layered,
    KeycapStrength strength,
  ) {
    final c = theme.colors;
    final key = keycapKeyDecoration(
      theme,
      KeycapKind.alpha,
      latched ? states : states.difference({WidgetState.pressed}),
      radius: math.max(2, theme.radius(RawCorner.small) - KeycapTray.inset),
      chosen: latched,
      strength: strength,
      ground: KeycapGroundScope.of(context),
    );
    if (latched) return layered.on(key, theme.shapeScheme.corners);
    final off = states.contains(WidgetState.disabled);
    final pressed = states.contains(WidgetState.pressed) && !off;
    return key.printed(
      plate: c.text.withValues(alpha: pressed ? .1 : 0),
      legend: off ? c.textDisabled : c.textMuted,
    );
  }
}

// The width a key in a row needs to print its legend whole: its words at
// the window's text size, as bold as when latched, its glyph, its padding
// and its side walls at their widest.
// How many keys stand on each row when [need] (each key's width) doesn't
// fit one row [width] wide: the fewest rows that hold them, the counts as
// even as they go, the longer rows first. Sharing a row ([share]), its keys
// take the widest one's width each; else each its own.
List<int> _balancedRows(
  List<double> need,
  double width,
  bool share,
  double gap,
) {
  final n = need.length;
  List<int> split(int rows) => [
    for (var i = 0; i < rows; i++) n ~/ rows + (i < n % rows ? 1 : 0),
  ];
  bool holds(List<int> sizes) {
    var at = 0;
    for (final count in sizes) {
      final row = need.sublist(at, at + count);
      at += count;
      final keys = share
          ? row.reduce(math.max) * count
          : row.fold(0.0, (a, b) => a + b);
      if (keys + gap * (count - 1) > width) return false;
    }
    return true;
  }

  for (var rows = 2; rows < n; rows++) {
    final sizes = split(rows);
    if (holds(sizes)) return sizes;
  }
  return split(n);
}

// How wide the words of [legend] are as bold as on a key held down, or null for
// a legend that is no [Text].
double? _legendWidth(BuildContext context, Widget legend, TextStyle style) {
  final bold = style.copyWith(fontWeight: FontWeight.w600);
  final span = switch (legend) {
    Text(:final String data, style: final own) => TextSpan(
      text: data,
      style: bold.merge(own),
    ),
    Text(:final InlineSpan textSpan) => TextSpan(
      style: bold,
      children: [textSpan],
    ),
    _ => null,
  };
  if (span == null) return null;
  final words = TextPainter(
    text: span,
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = words.width;
  words.dispose();
  return width;
}

double _rowKeyWidth(
  BuildContext context,
  KeycapThemeData theme,
  KeycapSegment<Object?> segment,
  KeycapStyle? style, {
  required bool tray,
}) {
  final layered = RawStyleOf([style, theme.keyRowStyle], <WidgetState>{});
  final strength = keycapStrengthOf(theme, layered);
  final direction = Directionality.of(context);
  final pad =
      layered.padding(direction) ??
      const EdgeInsets.symmetric(horizontal: KeycapSpacing.regular);
  // A legend that is not a [Text] is taken at a wide key's width (its words
  // unknown before it lays out): a row of them scrolls sooner than it must.
  final legend = _legendWidth(
    context,
    segment.label,
    theme.textTheme.label.merge(layered.textStyle),
  );
  final glyph = segment.icon != null
      ? (layered.iconSize ?? 18) + KeycapSpacing.small
      : 0.0;
  final fixed = layered.fixedSize?.width;
  if (fixed != null && fixed.isFinite) return fixed;
  final most = layered.maximumSize?.width ?? double.infinity;
  if (legend == null) return math.min(96 + pad.horizontal + glyph, most);
  return math.min(
    legend.ceilToDouble() +
        pad.horizontal +
        2 *
            keycapWalls(
              theme,
              math.max(keycapHeight(theme, strength), tray ? 44 : 50),
              strength,
            ).side +
        (tray ? 2 * KeycapTray.inset : 0) +
        glyph,
    most,
  );
}

/// Tabs side by side, of which one is selected. If there are too many for the
/// width, they scroll.
///
/// ```dart
/// KeycapTabBar<String>(tabs: const [KeycapSegment(value: 'notes', label: Text('Notes')), KeycapSegment(value: 'tags', label: Text('Tags'))], value: tab, onChanged: setTab)
/// ```
class KeycapTabBar<T> extends StatelessWidget {
  /// A tab bar with [tabs].
  const KeycapTabBar({
    super.key,
    required this.tabs,
    required this.value,
    required this.onChanged,
    this.tray,
    this.semanticLabel,
    this.style,
  }) : assert(tabs.length >= 2);

  /// The tabs, in order; at least two.
  final List<KeycapSegment<T>> tabs;

  /// The value of the selected tab.
  final T value;

  /// Called with the value of the pressed tab; null disables the tabs.
  final ValueChanged<T>? onChanged;

  /// Whether all tabs are on one recessed surface, where only the selected one
  /// looks like a button; null uses [KeycapThemeData.tabTray].
  final bool? tray;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style; it overrides [KeycapThemeData.keyRowStyle]. It is for the tabs.
  ///
  /// Also uses `iconSize`, `tapTargetSize` and `motion`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final index = tabs.indexWhere((t) => t.value == value);
    return _TabStrip<T>(
      tabs: tabs,
      index: index < 0 ? 0 : index,
      onChanged: onChanged,
      semanticLabel: semanticLabel,
      style: style,
      tray: tray ?? KeycapTheme.of(context).tabTray,
      hug: MediaQuery.widthOf(context) >= 600,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(IntProperty('tabs', tabs.length));
  }
}

class _TabStrip<T> extends StatefulWidget {
  const _TabStrip({
    required this.tabs,
    required this.index,
    required this.onChanged,
    required this.semanticLabel,
    required this.style,
    required this.tray,
    required this.hug,
  });

  final List<KeycapSegment<T>> tabs;
  final int index;
  final ValueChanged<T>? onChanged;
  final String? semanticLabel;
  final KeycapStyle? style;
  final bool tray;
  final bool hug;

  double get gap => tray ? 0 : KeycapMetrics.keyGap;

  @override
  State<_TabStrip<T>> createState() => _TabStripState<T>();
}

class _TabStripState<T> extends State<_TabStrip<T>>
    with TickerProviderStateMixin {
  late RawTabController _controller = _make();

  RawTabController _make() => RawTabController(
    motion: RawMotion.spring(
      dampingRatio: KeycapTheme.of(context).motion.latchSpring.dampingRatio,
      stiffness: KeycapTheme.of(context).motion.latchSpring.stiffness,
    ),
    length: widget.tabs.length,
    initialIndex: widget.index,
    vsync: this,
  )..addListener(_chosen);

  void _chosen() {
    final i = _controller.index;
    if (i != widget.index) widget.onChanged?.call(widget.tabs[i].value);
  }

  @override
  void didUpdateWidget(_TabStrip<T> old) {
    super.didUpdateWidget(old);
    if (widget.tabs.length != _controller.length) {
      final was = _controller..removeListener(_chosen);
      _controller = _make();
      WidgetsBinding.instance.addPostFrameCallback((_) => was.dispose());
    } else if (widget.index != _controller.index) {
      _controller.animateTo(widget.index);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.hug) return _strip(context, true);
    // Sharing the row cuts no legend short: past its share, each has the room of
    // its own, and as much of what is left as the others.
    return LayoutBuilder(
      builder: (context, box) {
        final theme = KeycapTheme.of(context);
        final n = widget.tabs.length;
        final room = box.maxWidth - widget.gap * (n - 1);
        final need = [
          for (final s in widget.tabs)
            _rowKeyWidth(context, theme, s, widget.style, tray: widget.tray),
        ];
        if (need.every((width) => width <= room / n)) {
          return _strip(context, false);
        }
        final left = room - need.fold(0.0, (a, b) => a + b);
        return _strip(
          context,
          true,
          widths: left > 0
              ? [for (final width in need) width + left / n]
              : null,
        );
      },
    );
  }

  Widget _strip(BuildContext context, bool hug, {List<double>? widths}) {
    final theme = KeycapTheme.of(context);
    final bar = RawTabBar(
      controller: _controller,
      semanticLabel: widget.semanticLabel,
      isScrollable: hug,
      tabs: [
        for (final s in widget.tabs)
          RawTab(
            label: s.semanticLabel ?? keycapTextOf(s.label) ?? '',
            enabled: widget.onChanged != null,
          ),
      ],
      tabBuilder: (context, tab, details) => Padding(
        padding: EdgeInsetsDirectional.only(
          start: details.index == 0 ? 0 : widget.gap / 2,
          end: details.index == details.count - 1 ? 0 : widget.gap / 2,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: widths?[details.index] ?? 0),
          child: KeycapRowKey(
            theme: theme,
            states: details.states,
            latched: details.index == _controller.index,
            segment: widget.tabs[details.index],
            tray: widget.tray,
            style: widget.style,
          ),
        ),
      ),
    );
    final laid = widget.tray ? KeycapTray(child: bar) : bar;
    if (!hug) return laid;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: laid,
    );
  }
}

/// A row of a list with a switch at its end. A press anywhere on the row turns
/// it on or off.
///
/// ```dart
/// KeycapSwitchListTile(title: const Text('Check spelling'), value: spellcheck, onChanged: (v) => setState(() => spellcheck = v))
/// ```
class KeycapSwitchListTile extends StatelessWidget {
  /// A row with [title] and a switch.
  const KeycapSwitchListTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.leading,
    this.maxSubtitleLines = 1,
    this.style,
  });

  /// The style; it overrides [KeycapThemeData.switchListTileStyle] and
  /// [KeycapThemeData.listTileStyle].
  ///
  /// Doesn't use `backgroundColor`, `sideColor`, `overlayColor`, `depth` and
  /// `shadows`. Also uses `iconSize` and `mouseCursor`.
  final KeycapStyle? style;

  /// The title, usually a [Text].
  final Widget title;

  /// A second line below the title.
  final Widget? subtitle;

  /// An icon at the start.
  final Widget? leading;

  /// Whether it is on.
  final bool value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// The largest number of lines of the [subtitle].
  final int maxSubtitleLines;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return MergeSemantics(
      child: Semantics(
        toggled: value,
        child: KeycapRowToggle(
          value: value,
          child: KeycapListTile(
            title: title,
            subtitle: subtitle,
            leading: leading,
            maxSubtitleLines: maxSubtitleLines,
            style:
                style?.merge(KeycapTheme.of(context).switchListTileStyle) ??
                KeycapTheme.of(context).switchListTileStyle,
            showChevron: false,
            enabled: change != null,
            onTap: change == null ? null : () => change(!value),
            // The row is the switch: Tab and a screen reader stop on it once.
            trailing: ExcludeFocus(
              child: ExcludeSemantics(
                child: KeycapSwitch(value: value, onChanged: change),
              ),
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
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(FlagProperty('value', value: value, ifTrue: 'on', ifFalse: 'off'));
  }
}
