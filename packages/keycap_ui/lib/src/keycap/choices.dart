/// Keycap's choices are latching keys. A checkbox is a small key that
/// latches down with a tick printed on it; a radio a round one with a dot;
/// a switch a small key sliding along a slot cut into the case; a segmented
/// button and a tab bar a row of keys, the chosen one latched.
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

/// A checkbox: a small key that latches down when checked, a tick printed
/// on it (a bar when [tristate] and mixed). It keeps its own size in any
/// parent, as Material's `Checkbox` does: in a wider slot it stands at the
/// slot's start.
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

  /// Checked, unchecked, or (with [tristate]) null for mixed.
  final bool? value;

  /// Called with the next value; null turns the checkbox off.
  final ValueChanged<bool?>? onChanged;

  /// Whether null (mixed) is one of its values.
  final bool tristate;

  /// What it checks, for a screen reader.
  final String? semanticLabel;

  /// The key's focus node.
  final FocusNode? focusNode;

  /// Whether the key takes focus when it first appears.
  final bool autofocus;

  /// Overrides for the key, over [KeycapThemeData.checkboxStyle] and
  /// [KeycapThemeData.toggleStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `mouseCursor`, `depth`, `shadows` and `motion`.
  final KeycapStyle? style;

  /// Whether its value is wrong, as Material's `Checkbox.isError`: the key's
  /// edge and focus ring in the danger text colour, heard as invalid. A
  /// checkbox takes no message; a [KeycapField] round it gives one, and
  /// marks it wrong as this does.
  final bool isError;

  /// The key's side.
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
  /// A checkbox's small square key.
  square,

  /// A radio's round key.
  round,
}

/// A small latching key: a checkbox's or a radio's, public for a part of
/// your own that latches. Up and alpha when off; latched part way down in
/// the modifier plastic when on, its [legend] fading in on it.
///
/// ```dart
/// KeycapToggleKey(theme: theme, states: states, latched: on, shape: KeycapToggleShape.round, legend: (color, t) => dot)
/// ```
class KeycapToggleKey extends StatelessWidget {
  /// A small latching key.
  const KeycapToggleKey({
    super.key,
    required this.theme,
    required this.states,
    required this.latched,
    required this.shape,
    required this.legend,
    this.style,
  });

  /// The theme it is drawn in.
  final KeycapThemeData theme;

  /// Its pressable's states.
  final Set<WidgetState> states;

  /// Whether it is latched down (on).
  final bool latched;

  /// Square or round.
  final KeycapToggleShape shape;

  /// The legend, in [Color] and faded in by the double (0 off, 1 on).
  final Widget Function(Color color, double t) legend;

  /// Overrides for the key, over the theme's own for its [shape] (a
  /// square's [KeycapThemeData.checkboxStyle], a round's
  /// [KeycapThemeData.radioStyle]) and [KeycapThemeData.toggleStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `depth`, `shadows` and `motion`.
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
    var face = keycapKeyDecoration(
      theme,
      KeycapKind.alpha,
      states,
      latched: latched,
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
        walls: theme.profile.walls(side),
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

/// A radio: a round key that latches down, a dot printed on it, when its
/// [value] is the group's. Most screens want [KeycapRadioGroup]. It keeps
/// its own size in any parent, as Material's `Radio` does: in a wider slot
/// it stands at the slot's start.
///
/// ```dart
/// KeycapRadio<String>(value: 'md', groupValue: format, onChanged: setFormat, semanticLabel: 'Markdown')
/// ```
class KeycapRadio<T> extends StatelessWidget {
  /// A radio for [value].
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

  /// What this radio chooses.
  final T value;

  /// What the group has chosen.
  final T? groupValue;

  /// Called with [value] when it is chosen; null turns it off.
  final ValueChanged<T>? onChanged;

  /// What it chooses, for a screen reader.
  final String? semanticLabel;

  /// The key's focus node.
  final FocusNode? focusNode;

  /// Overrides for the key, over [KeycapThemeData.radioStyle] and
  /// [KeycapThemeData.toggleStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `depth`, `shadows` and `motion`.
  final KeycapStyle? style;

  /// Whether the choice is wrong, as [KeycapCheckbox.isError]: the key's edge
  /// and focus ring in the danger text colour, heard as invalid.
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

/// A group of radios, each a round key with its text beside it and, with
/// [secondaryOf], what shows after the text (a palette's swatches). Tab
/// reaches the group once, at its choice (or its first open option); the
/// arrows choose the next or the previous, wrap, pass over options that are
/// off and run the other way right to left. A screen reader hears each row
/// as a radio named by its text. Built on Flutter's `RadioGroup`, each row
/// a `RawRadio`, with ui_core's `RawRadioGroupTraversal` inside.
///
/// ```dart
/// KeycapRadioGroup<String>(options: const ['A4', 'Letter'], groupValue: paper, labelOf: (p) => p, onChanged: setPaper)
/// ```
class KeycapRadioGroup<T> extends StatelessWidget {
  /// A group over [options].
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

  /// The choices.
  final List<T> options;

  /// The chosen one.
  final T? groupValue;

  /// A choice's text: what a screen reader hears, and what each row shows
  /// unless [itemBuilder] gives it a widget.
  final String Function(T value) labelOf;

  /// A choice's text as a widget, in place of [labelOf]'s [Text]: set in the
  /// row's text style.
  final Widget Function(BuildContext context, T value)? itemBuilder;

  /// Called with a new choice; null turns the group off.
  final ValueChanged<T>? onChanged;

  /// Whether a choice can be chosen.
  final bool Function(T value)? isEnabled;

  /// What shows after a choice's text, as `RadioListTile.secondary` does (a
  /// palette's swatches); null, or null for a choice, shows nothing. A screen
  /// reader hears the text alone, and a press on it chooses the choice.
  final Widget? Function(T value)? secondaryOf;

  /// A column of choices, or a row that wraps.
  final Axis direction;

  /// The group's name, for a screen reader.
  final String? semanticLabel;

  /// Overrides for the keys, over [KeycapThemeData.radioStyle] and
  /// [KeycapThemeData.toggleStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth`, `shadows` and `motion`.
  final KeycapStyle? style;

  /// What is wrong, under the choices after the error glyph, as a
  /// [KeycapField] writes it: every key's edge turns to the danger text
  /// colour and each choice is heard as invalid. Inside a [KeycapField],
  /// leave it null and give the field the error.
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

/// A switch: a small 1.25u key, its sculpt showing, in a slot cut into the
/// case. On, the key slides to the slot's end and the slot's background darkens
/// to the modifier plastic, as a lit key's housing does. It keeps its own
/// size in any parent, as Material's `Switch` does: in a wider slot (a
/// [KeycapField] in a stretching column) it stands at the slot's start.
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

  /// On or off.
  final bool value;

  /// Called with the new value; null turns the switch off.
  final ValueChanged<bool>? onChanged;

  /// What it switches, for a screen reader.
  final String? semanticLabel;

  /// The switch's focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// Overrides, over [KeycapThemeData.switchStyle] and
  /// [KeycapThemeData.toggleStyle]: [RawStyle.backgroundColor]
  /// the key's plastic, [RawStyle.sideColor] the slot's edge.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize` and `motion`.
  final KeycapStyle? style;

  /// The slot's width.
  static const double width = 56;

  /// The slot's height.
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
          var key = keycapKeyDecoration(
            theme,
            KeycapKind.alpha,
            states.difference({WidgetState.focused}),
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
            child: SizedBox(
              width: track.width,
              height: track.height,
              child: KeycapSpringValue(
                value: value ? 1 : 0,
                spring: KeycapTheme.of(context).motion.latch,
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
                        start: inset + (track.width - keyWidth - inset * 2) * t,
                        child: SizedBox(
                          width: keyWidth,
                          height: keySide,
                          child: AnimatedKeycapCap(
                            motion: layered.motion,
                            decoration: key,
                            walls: theme.profile.walls(keySide),
                            seated: false,
                          ),
                        ),
                      ),
                    ],
                  );
                },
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

/// One key in a [KeycapSegmentedButton] or a [KeycapTabBar].
///
/// ```dart
/// const KeycapSegment(value: 'all', label: Text('All notes'))
/// ```
@immutable
class KeycapSegment<T> {
  /// A segment.
  const KeycapSegment({
    required this.value,
    required this.label,
    this.icon,
    this.semanticLabel,
  });

  /// What choosing it gives.
  final T value;

  /// Its legend: a [Text], or any widget laid out as given.
  final Widget label;

  /// A glyph before the legend.
  final Widget? icon;

  /// What a screen reader says, when [label] is not enough.
  final String? semanticLabel;
}

/// A row of keys a keyboard's pitch apart; the chosen one ([selected])
/// latched down in the modifier plastic, its legend going down with it.
/// One choice by default, as Material's `SegmentedButton`; several with
/// [multiSelectionEnabled]. With one choice the keys are radios of one
/// group: Tab reaches the row once, at its choice, and the arrows choose
/// the next or the previous key and wrap. Below 600 wide the keys share the
/// row's width; from 600 each hugs its legend. A legend never cuts short:
/// when the keys' legends (long words, large text) don't fit the row, the
/// keys reflow onto as few rows as hold them, each whole, the rows
/// balanced (four keys: two and two, not three and one; five: three and
/// two), and below 600 each row shares the row's width.
///
/// ```dart
/// KeycapSegmentedButton<String>(segments: sorts, selected: {sort}, onSelectionChanged: (s) => setSort(s.first))
/// ```
class KeycapSegmentedButton<T> extends StatelessWidget {
  /// A row of keys.
  const KeycapSegmentedButton({
    super.key,
    required this.segments,
    required this.selected,
    required this.onSelectionChanged,
    this.multiSelectionEnabled = false,
    this.emptySelectionAllowed = false,
    this.expand,
    this.semanticLabel,
    this.style,
  }) : assert(segments.length >= 2);

  /// The keys.
  final List<KeycapSegment<T>> segments;

  /// What is chosen.
  final Set<T> selected;

  /// Called with the new choice; null turns the row off.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether several keys can be latched at once.
  final bool multiSelectionEnabled;

  /// Whether every key can be let up.
  final bool emptySelectionAllowed;

  /// Whether the keys share the row's width; by the screen's width when
  /// null (below 600 they do).
  final bool? expand;

  /// The row's name, for a screen reader.
  final String? semanticLabel;

  /// Overrides for the keys, over [KeycapThemeData.keyRowStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows`, `tapTargetSize`
  /// and `motion`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final wide = expand ?? MediaQuery.widthOf(context) < 600;
    String labelOf(T v) {
      final s = segments.firstWhere((s) => s.value == v);
      return s.semanticLabel ?? keycapTextOf(s.label) ?? '';
    }

    Widget keyFor(T v, Set<WidgetState> states) => KeycapRowKey(
      theme: theme,
      states: states,
      latched: states.contains(WidgetState.selected),
      segment: segments.firstWhere((s) => s.value == v),
      style: style,
    );

    Widget layout(BuildContext context, List<Widget> keys) => LayoutBuilder(
      builder: (context, box) {
        final need = [
          for (final s in segments) _rowKeyWidth(context, theme, s, style),
        ];
        final gaps = KeycapMetrics.keyGap * (keys.length - 1);
        final fits =
            !box.maxWidth.isFinite ||
            (wide
                ? need.reduce(math.max) * keys.length + gaps <= box.maxWidth
                : need.fold(0.0, (a, b) => a + b) + gaps <= box.maxWidth);
        Widget line(List<Widget> keys) => Row(
          mainAxisSize: wide ? MainAxisSize.max : MainAxisSize.min,
          children: [
            for (final (i, k) in keys.indexed) ...[
              if (i > 0) const SizedBox(width: KeycapMetrics.keyGap),
              wide ? Expanded(child: k) : k,
            ],
          ],
        );
        if (fits) return line(keys);
        // As few rows as hold the keys, balanced, the longer rows first.
        final sizes = _balancedRows(need, box.maxWidth, wide);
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
              if (i > 0) const SizedBox(height: KeycapMetrics.keyGap),
              row,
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

/// One key of a row (a segmented button's, a tab bar's), public for a row
/// of your own.
///
/// ```dart
/// KeycapRowKey(theme: theme, states: states, latched: chosen, segment: segment)
/// ```
class KeycapRowKey extends StatelessWidget {
  /// A key in a row.
  const KeycapRowKey({
    super.key,
    required this.theme,
    required this.states,
    required this.latched,
    required this.segment,
    this.style,
  });

  /// The theme it is drawn in.
  final KeycapThemeData theme;

  /// Its pressable's states.
  final Set<WidgetState> states;

  /// Whether it is latched (chosen).
  final bool latched;

  /// Its legend.
  final KeycapSegment<Object?> segment;

  /// Overrides, over [KeycapThemeData.keyRowStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows`, `tapTargetSize`
  /// and `motion`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final layered = RawStyleOf(
      [style, theme.keyRowStyle],
      {...states, if (latched) WidgetState.selected},
    );
    final height = keycapControlSize(
      layered,
      Size(
        0,
        KeycapMetrics.grown(
          context,
          layered.minimumSize?.height ?? theme.controlHeight - 4,
          theme.textTheme.label,
        ),
      ),
    ).height;
    var face = keycapKeyDecoration(
      theme,
      KeycapKind.alpha,
      states,
      latched: latched,
    );
    face = layered.on(face, theme.shapeScheme.corners);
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
        SizedBox(
          height: height,
          child: AnimatedKeycapCap(
            motion: layered.motion,
            decoration: face,
            walls: theme.profile.walls(height),
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  const EdgeInsets.symmetric(horizontal: KeycapSpacing.regular),
              child: Row(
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
                    child: RawCapCenter(
                      child: keycapText(
                        segment.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: words,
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
  }
}

// The width a key in a row needs to print its legend whole: its words at
// the window's text size, as bold as when latched, its glyph, its padding
// and its side walls at their widest.
// How many keys stand on each row when [need] (each key's width) doesn't
// fit one row [width] wide: the fewest rows that hold them, the counts as
// even as they go, the longer rows first. Sharing a row ([share]), its keys
// take the widest one's width each; else each its own.
List<int> _balancedRows(List<double> need, double width, bool share) {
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
      if (keys + KeycapMetrics.keyGap * (count - 1) > width) return false;
    }
    return true;
  }

  for (var rows = 2; rows < n; rows++) {
    final sizes = split(rows);
    if (holds(sizes)) return sizes;
  }
  return split(n);
}

double _rowKeyWidth(
  BuildContext context,
  KeycapThemeData theme,
  KeycapSegment<Object?> segment,
  KeycapStyle? style,
) {
  final layered = RawStyleOf([style, theme.keyRowStyle], <WidgetState>{});
  final direction = Directionality.of(context);
  final pad =
      layered.padding(direction) ??
      const EdgeInsets.symmetric(horizontal: KeycapSpacing.regular);
  // A legend that is not a [Text] is taken at a wide key's width (its words
  // unknown before it lays out): a row of them scrolls sooner than it must.
  final legend = keycapTextOf(segment.label);
  final glyph = segment.icon != null
      ? (layered.iconSize ?? 18) + KeycapSpacing.small
      : 0.0;
  final fixed = layered.fixedSize?.width;
  if (fixed != null && fixed.isFinite) return fixed;
  final most = layered.maximumSize?.width ?? double.infinity;
  if (legend == null) return math.min(96 + pad.horizontal + glyph, most);
  final words = TextPainter(
    text: TextSpan(
      text: legend,
      style: theme.textTheme.label
          .merge(layered.textStyle)
          .copyWith(fontWeight: FontWeight.w600),
    ),
    textDirection: direction,
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = words.width.ceilToDouble();
  words.dispose();
  return math.min(
    width +
        pad.horizontal +
        2 * theme.profile.walls(math.max(theme.controlHeight, 50)).side +
        glyph,
    most,
  );
}

/// A tab bar: a row of keys, the current tab's latched. Below 600 wide the
/// keys share the row; from 600 (or when a legend would not fit its share)
/// each hugs its legend and the row scrolls. The arrows move
/// between tabs and choose as they go. Built on ui_core's `RawTabBar`.
///
/// ```dart
/// KeycapTabBar<String>(tabs: const [KeycapSegment(value: 'notes', label: Text('Notes')), KeycapSegment(value: 'tags', label: Text('Tags'))], value: tab, onChanged: setTab)
/// ```
class KeycapTabBar<T> extends StatelessWidget {
  /// A tab bar.
  const KeycapTabBar({
    super.key,
    required this.tabs,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.style,
  }) : assert(tabs.length >= 2);

  /// The tabs.
  final List<KeycapSegment<T>> tabs;

  /// The current tab's value.
  final T value;

  /// Called with the tab chosen.
  final ValueChanged<T>? onChanged;

  /// The bar's name, for a screen reader.
  final String? semanticLabel;

  /// Overrides for the keys, over [KeycapThemeData.keyRowStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows`, `tapTargetSize`
  /// and `motion`.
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
    required this.hug,
  });

  final List<KeycapSegment<T>> tabs;
  final int index;
  final ValueChanged<T>? onChanged;
  final String? semanticLabel;
  final KeycapStyle? style;
  final bool hug;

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
    // Sharing the row cuts no legend short: past its share, each hugs.
    return LayoutBuilder(
      builder: (context, box) {
        final theme = KeycapTheme.of(context);
        final share =
            (box.maxWidth - KeycapMetrics.keyGap * (widget.tabs.length - 1)) /
            widget.tabs.length;
        final fits = widget.tabs.every(
          (s) => _rowKeyWidth(context, theme, s, widget.style) <= share,
        );
        return _strip(context, !fits);
      },
    );
  }

  Widget _strip(BuildContext context, bool hug) {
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
          start: details.index == 0 ? 0 : KeycapMetrics.keyGap / 2,
          end: details.index == details.count - 1
              ? 0
              : KeycapMetrics.keyGap / 2,
        ),
        child: KeycapRowKey(
          theme: theme,
          states: details.states,
          latched: details.index == _controller.index,
          segment: widget.tabs[details.index],
          style: widget.style,
        ),
      ),
    );
    if (!hug) return bar;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: bar,
    );
  }
}

/// A row that is a switch: its [title] (and [subtitle]) and a
/// [KeycapSwitch] at its end, the whole row taking the press, as Material's
/// `SwitchListTile`. A screen reader hears one switch named by the row, and
/// the row it outlines is the row a finger reaches.
///
/// ```dart
/// KeycapSwitchListTile(title: const Text('Check spelling'), value: spellcheck, onChanged: (v) => setState(() => spellcheck = v))
/// ```
class KeycapSwitchListTile extends StatelessWidget {
  /// A switch row reading [title].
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

  /// Overrides for the row, over [KeycapThemeData.switchListTileStyle] and
  /// [KeycapThemeData.listTileStyle]: as [KeycapListTile.style].
  ///
  /// Reads only `foreground`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize` and `mouseCursor`.
  final KeycapStyle? style;

  /// The row's text: the switch's name.
  final Widget title;

  /// A supporting line.
  final Widget? subtitle;

  /// A glyph at its start.
  final Widget? leading;

  /// Whether it is on.
  final bool value;

  /// Called with the new value; null turns the row off.
  final ValueChanged<bool>? onChanged;

  /// How many lines the [subtitle] may take.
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
