/// Choosing: `[x]` a checkbox, `(•)` a radio, `[ ■]` a switch, each with
/// its label on the same line.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid.dart';
import '../primitives/key_focus.dart';
import '../primitives/pointer.dart';
import '../primitives/box.dart';
import '../primitives/control.dart';
import '../primitives/spring.dart';
import '../style.dart';
import '../theme.dart';

/// The face of a choice: three cells (bracket, mark, bracket) then, with a
/// label, a space and the words. Shared by the checkbox and the radio.
///
/// An error is a `✗` in the danger ink a cell after the words (after the
/// box, without them), and the brackets in the danger ink while the choice
/// can still be changed. The `✗` stays when the choice is disabled, its
/// brackets and words gone dim, so a locked box still says what is wrong
/// with it. A screen reader hears the error from the control's state.
class _ChoiceFace extends StatelessWidget {
  const _ChoiceFace({
    required this.shape,
    required this.states,
    required this.mark,
    required this.label,
    required this.style,
    required this.themed,
    this.trailing,
  });

  final TermBracketShape shape;
  final Set<WidgetState> states;
  final Widget Function(TermThemeData theme, TermGrid grid, Color ink) mark;
  final String? label;
  final TermStyle? style;
  final TermStyle? themed;

  /// Cells after the label, outside the cursor.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final stroke = termStrokeWidth(theme, grid);
    final disabled = states.contains(WidgetState.disabled);
    final error = states.contains(WidgetState.error);
    final own = TermStyleOf([style, themed], states);
    return TermStateSprings(
      pressed: states.contains(WidgetState.pressed),
      focused: states.contains(WidgetState.focused),
      builder: (context, press, focus) {
        final brackets = disabled
            ? theme.rule.withValues(alpha: 0.6)
            : error
            ? theme.danger
            : termHoverInk(theme, theme.rule, states);
        final cursor = disabled ? 0.0 : focus;
        final ink = disabled
            ? theme.rule
            : termCursorInk(
                theme,
                Color.lerp(theme.accent, theme.background, press)!,
                cursor,
              );
        final box = CustomPaint(
          painter: TermBracketPainter(
            grid: grid,
            color: own.edge ?? brackets,
            stroke: stroke,
            fill: own.fill ?? (disabled ? null : theme.foreground),
            fillAmount: press,
            shape: shape,
            cursor: cursor,
            cursorColor: theme.accent,
            knockout: theme.onAccent,
          ),
          child: SizedBox(
            width: grid.cols(3),
            height: grid.lineHeight,
            child: Center(child: mark(theme, grid, ink)),
          ),
        );
        // Ordinary cells after the rest, outside the cursor: the danger ink
        // on the ground reads under any state.
        final after = trailing;
        final wrong = <Widget>[
          if (after != null) ...[SizedBox(width: grid.cellWidth), after],
          if (error) ...[
            SizedBox(width: grid.cellWidth),
            ExcludeSemantics(
              child: Text(
                '✗',
                style: theme.textStyle.copyWith(color: theme.danger),
              ),
            ),
          ],
        ];
        if (label == null) {
          return wrong.isEmpty
              ? box
              : Row(mainAxisSize: MainAxisSize.min, children: [box, ...wrong]);
        }
        // The cursor takes the whole line, the label with the box, as a
        // terminal's selection does.
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            box,
            Flexible(
              child: TermCursorSpan(
                focus: cursor,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(width: grid.cellWidth),
                    Flexible(
                      child: Text(
                        label!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        softWrap: false,
                        style: theme.textStyle
                            .merge(own.textStyle)
                            .copyWith(
                              color: termCursorInk(
                                theme,
                                own.foreground ??
                                    (disabled ? theme.rule : theme.foreground),
                                cursor,
                              ),
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ...wrong,
          ],
        );
      },
    );
  }
}

/// A checkbox, `[x]`, with its [label] after it on the same line when given
/// (the whole line is then its target, as a terminal's form toggles one).
///
/// [value] true draws `x` in the accent, false nothing, null (with
/// [tristate]) `-`. The mark springs in and out; a press fills the box in
/// inverse video; the keyboard's focus is the cursor over the line, the
/// box's brackets and mark and the label cut out of it; under the pointer
/// the brackets take the accent. [onChanged] null disables it.
///
/// ```dart
/// TermCheckbox(
///   value: autoMerge,
///   label: 'merge when checks pass',
///   onChanged: (value) => setState(() => autoMerge = value!),
/// )
/// ```
///
/// Reads [TermStyle]'s `fill` (the press), `foreground` (the label), `edge`
/// (the brackets) and `textStyle`.
class TermCheckbox extends StatelessWidget {
  /// A checkbox showing [value].
  const TermCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.semanticLabel,
    this.tristate = false,
    this.isError = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
  }) : assert(tristate || value != null);

  /// Checked, unchecked, or (with [tristate]) mixed.
  final bool? value;

  /// Called with the next value; null disables the checkbox.
  final ValueChanged<bool?>? onChanged;

  /// The words after the box, or null for the box alone.
  final String? label;

  /// What a screen reader calls it in place of [label]: for a control
  /// whose words stand elsewhere on the line, such as a config file's key.
  final String? semanticLabel;

  /// Whether null is a value (mixed).
  final bool tristate;

  /// Whether it shows an error (a required box left empty): a `✗` in the
  /// danger ink after it, and its brackets in that ink while it is enabled.
  final bool isError;

  /// {@macro term.focusNode}
  final FocusNode? focusNode;

  /// {@macro term.autofocus}
  final bool autofocus;

  /// Overrides, over the theme's [TermThemeData.checkboxStyle]: `fill`
  /// (the mark), `edge` (the brackets), `foreground` and `textStyle` (the
  /// label's colour and weight).
  final TermStyle? style;

  void _toggle() {
    final next = switch (value) {
      false => true,
      true => tristate ? null : false,
      null => false,
    };
    onChanged!(next);
  }

  @override
  Widget build(BuildContext context) {
    final mark = switch (value) {
      true => 'x',
      false => '',
      null => '-',
    };
    return TermTapTarget(
      alignment: AlignmentDirectional.centerStart,
      child: RawButton(
        onPressed: onChanged == null ? null : _toggle,
        focusNode: focusNode,
        autofocus: autofocus,
        isError: isError,
        checked: value ?? false,
        mixed: value == null,
        semanticLabel: semanticLabel ?? label,
        button: false,
        excludeSemantics: true,
        mouseCursor: onChanged == null
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
        builder: (context, states, _) => _ChoiceFace(
          shape: TermBracketShape.square,
          states: states,
          label: label,
          style: style,
          themed: TermTheme.of(context).checkboxStyle,
          mark: (theme, grid, ink) => TermSpring(
            target: value == false ? 0 : 1,
            token: TermMotion.press,
            builder: (context, t, _) => Opacity(
              opacity: t.clamp(0, 1),
              child: Transform.scale(
                scale: 0.6 + 0.4 * t.clamp(0, 1),
                child: Text(
                  mark.isEmpty ? 'x' : mark,
                  style: theme.boldStyle.copyWith(color: ink),
                ),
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
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      )
      ..add(FlagProperty('tristate', value: tristate, ifTrue: 'tristate'))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'error'));
  }
}

/// A radio button, `(•)`, with its [label] after it on the same line when
/// given, and its [trailing] cells after that. Under the pointer its brackets take the accent; the keyboard's
/// focus is the cursor.
///
/// Radios of one choice stand in Flutter's [RadioGroup], which holds the
/// choice, with ui_core's [RawRadioGroupTraversal] round them: Tab stops
/// once, on the chosen radio (the first that can be chosen while none is),
/// and the arrows move and choose, round the ends and past a radio turned
/// off, Left and Right swapped right to left.
///
/// ```dart
/// RadioGroup<String>(
///   groupValue: environment,
///   onChanged: (value) => setState(() => environment = value),
///   child: RawRadioGroupTraversal<String>(
///     child: Column(
///       crossAxisAlignment: CrossAxisAlignment.start,
///       children: const [
///         TermRadio<String>(value: 'staging', label: 'staging'),
///         TermRadio<String>(value: 'production', label: 'production'),
///       ],
///     ),
///   ),
/// )
/// ```
///
/// A radio given [groupValue] or [onChanged] holds its choice itself, a Tab
/// stop of its own, as a radio outside a group does.
///
/// Reads [TermStyle]'s `fill`, `foreground`, `edge` and `textStyle`, as
/// [TermCheckbox] does.
class TermRadio<T> extends StatelessWidget {
  /// The radio for [value].
  const TermRadio({
    super.key,
    required this.value,
    this.groupValue,
    this.onChanged,
    this.enabled,
    this.label,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.trailing,
  });

  /// The value this radio stands for.
  final T value;

  /// The chosen value, for a radio that holds its own choice: this radio is
  /// chosen when it equals [value]. Leave it out inside a [RadioGroup],
  /// which holds the choice.
  final T? groupValue;

  /// Called with [value] when chosen, for a radio that holds its own
  /// choice; null disables it. Leave it out inside a [RadioGroup], which is
  /// told instead.
  final ValueChanged<T?>? onChanged;

  /// Whether it can be chosen. Null: inside a [RadioGroup] it can; holding
  /// its own choice, while [onChanged] is set.
  final bool? enabled;

  /// The words after the radio, or null.
  final String? label;

  /// What a screen reader calls it in place of [label]: for a control
  /// whose words stand elsewhere on the line, such as a config file's key.
  final String? semanticLabel;

  /// {@macro term.focusNode}
  final FocusNode? focusNode;

  /// {@macro term.autofocus}
  final bool autofocus;

  /// Overrides, over the theme's [TermThemeData.radioStyle]: `fill` (the
  /// dot), `edge` (the round brackets), `foreground` and `textStyle` (the
  /// label's colour and weight).
  final TermStyle? style;

  /// Cells after the [label], one cell between, outside the cursor (a
  /// palette's colour, `██` in its ink): what the label names, seen. A
  /// screen reader hears the label alone, so they add nothing to the
  /// radio's name.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => _TermRadioControl<T>(radio: this);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(
        DiagnosticsProperty<T>('groupValue', groupValue, defaultValue: null),
      )
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T?>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<Widget>('trailing', trailing, defaultValue: null),
      );
  }
}

// A TermRadio's control: a RawRadio, with the focus node it owns when the
// caller gives none.
class _TermRadioControl<T> extends StatefulWidget {
  const _TermRadioControl({required this.radio});

  final TermRadio<T> radio;

  @override
  State<_TermRadioControl<T>> createState() => _TermRadioControlState<T>();
}

class _TermRadioControlState<T> extends State<_TermRadioControl<T>> {
  FocusNode? _ownNode;
  late final _OwnChoice<T> _ownChoice = _OwnChoice<T>(this);

  // The pointer over the face, in any highlight mode: RawRadio's own hover
  // shows in the traditional mode only, and a mouse over a touch screen
  // lights the brackets as it does a checkbox's.
  bool _pointerOver = false;

  @override
  void initState() {
    super.initState();
    TermKeyFocus.addListener(_inputChanged);
  }

  @override
  void dispose() {
    TermKeyFocus.removeListener(_inputChanged);
    _ownNode?.dispose();
    super.dispose();
  }

  void _inputChanged() => setState(() {});

  void _hover(bool over) {
    if (over != _pointerOver) setState(() => _pointerOver = over);
  }

  @override
  Widget build(BuildContext context) {
    final radio = widget.radio;
    final group = RadioGroup.maybeOf<T>(context);
    // The group above holds the choice, unless the radio was given its own.
    final inGroup =
        group != null && radio.groupValue == null && radio.onChanged == null;
    final enabled = radio.enabled ?? (inGroup || radio.onChanged != null);
    final label = radio.label;
    return TermTapTarget(
      alignment: AlignmentDirectional.centerStart,
      // One node: RawRadio's (checked, one of a group, its focus and its
      // tap) with the words.
      child: MergeSemantics(
        child: RawRadio<T>(
          value: radio.value,
          mouseCursor: WidgetStateMouseCursor.clickable,
          toggleable: false,
          focusNode: radio.focusNode ?? (_ownNode ??= FocusNode()),
          autofocus: radio.autofocus,
          groupRegistry: inGroup ? group : _ownChoice,
          enabled: enabled,
          builder: (context, state) {
            final chosen = state.value ?? false;
            return Semantics(
              label: radio.semanticLabel ?? label,
              child: ExcludeSemantics(
                child: MouseRegion(
                  onEnter: (_) => _hover(true),
                  onExit: (_) => _hover(false),
                  // The whole face takes the press, the space between the
                  // brackets and the words too.
                  child: MetaData(
                    behavior: HitTestBehavior.opaque,
                    child: _ChoiceFace(
                      shape: TermBracketShape.round,
                      states: {
                        // The cursor after a key only, as a pressable's.
                        for (final s in state.states)
                          if (s != WidgetState.focused || TermKeyFocus.shown) s,
                        if (_pointerOver && enabled) WidgetState.hovered,
                        if (state.downPosition != null) WidgetState.pressed,
                      },
                      label: label,
                      trailing: radio.trailing,
                      style: radio.style,
                      themed: TermTheme.of(context).radioStyle,
                      mark: (theme, grid, ink) => TermSpring(
                        target: chosen ? 1 : 0,
                        token: TermMotion.press,
                        builder: (context, t, _) => CustomPaint(
                          size: Size.square(grid.cellWidth),
                          painter: _Dot(color: ink, amount: t.clamp(0, 1)),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// The choice of a radio that holds its own: its groupValue and onChanged.
class _OwnChoice<T> extends RadioGroupRegistry<T> {
  _OwnChoice(this._state);

  final _TermRadioControlState<T> _state;

  @override
  T? get groupValue => _state.widget.radio.groupValue;

  @override
  ValueChanged<T?> get onChanged => _state.widget.radio.onChanged ?? _none;

  static void _none(Object? _) {}

  @override
  void registerClient(RadioClient<T> radio) {}

  @override
  void unregisterClient(RadioClient<T> radio) {}
}

class _Dot extends CustomPainter {
  const _Dot({required this.color, required this.amount});

  final Color color;
  final double amount;

  @override
  void paint(Canvas canvas, Size size) {
    if (amount <= 0) return;
    canvas.drawCircle(
      size.center(Offset.zero),
      size.width * 0.32 * amount,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_Dot old) => old.color != color || old.amount != amount;
}

/// A switch, `[■ ]` off and `[ ■]` on: a block that slides between the two
/// cells inside its brackets, dim at the start when off and in the accent at
/// the end when on, so it reads without colour. With a [label], the words
/// follow it on the line. Under the pointer its brackets take the accent.
///
/// ```dart
/// TermSwitch(
///   value: notify,
///   label: 'notify on failure',
///   onChanged: (value) => setState(() => notify = value),
/// )
/// ```
///
/// Reads [TermStyle]'s `fill` (the block), `foreground` (the label), `edge`
/// (the brackets) and `textStyle`.
class TermSwitch extends StatelessWidget {
  /// A switch showing [value].
  const TermSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// On or off.
  final bool value;

  /// Called with the next value; null disables the switch.
  final ValueChanged<bool>? onChanged;

  /// The words after the switch, or null for the switch alone.
  final String? label;

  /// What a screen reader calls it in place of [label]: for a control
  /// whose words stand elsewhere on the line, such as a config file's key.
  final String? semanticLabel;

  /// {@macro term.focusNode}
  final FocusNode? focusNode;

  /// {@macro term.autofocus}
  final bool autofocus;

  /// Overrides, over the theme's [TermThemeData.switchStyle]: `fill` (the
  /// on side), `edge` (the brackets), `foreground` and `textStyle` (the
  /// label's colour and weight).
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    return TermTapTarget(
      alignment: AlignmentDirectional.centerStart,
      child: RawButton(
        onPressed: onChanged == null ? null : () => onChanged!(!value),
        focusNode: focusNode,
        autofocus: autofocus,
        toggled: value,
        semanticLabel: semanticLabel ?? label,
        button: false,
        excludeSemantics: true,
        mouseCursor: onChanged == null
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
        builder: (context, states, _) {
          final theme = TermTheme.of(context);
          final grid = context.termGrid;
          final stroke = termStrokeWidth(theme, grid);
          final disabled = states.contains(WidgetState.disabled);
          final own = TermStyleOf([style, theme.switchStyle], states);
          final direction = Directionality.of(context);
          return TermStateSprings(
            pressed: states.contains(WidgetState.pressed),
            focused: states.contains(WidgetState.focused),
            builder: (context, press, focus) => TermSpring(
              target: value ? 1 : 0,
              token: TermMotion.move,
              spatial: true,
              builder: (context, t, _) {
                final block =
                    own.fill ??
                    (disabled
                        ? theme.rule.withValues(alpha: 0.5)
                        : Color.lerp(theme.rule, theme.accent, t.clamp(0, 1))!);
                final cursor = disabled ? 0.0 : focus;
                final face = CustomPaint(
                  painter: TermBracketPainter(
                    grid: grid,
                    color:
                        own.edge ??
                        (disabled
                            ? theme.rule.withValues(alpha: 0.6)
                            : termHoverInk(theme, theme.rule, states)),
                    stroke: stroke,
                    cursor: cursor,
                    cursorColor: theme.accent,
                    knockout: theme.onAccent,
                  ),
                  foregroundPainter: _Thumb(
                    grid: grid,
                    at: t,
                    // Held, the block lights towards the words' ink; under
                    // the cursor, block and track are cut out of it.
                    color: termCursorInk(
                      theme,
                      own.fill != null || disabled
                          ? block
                          : Color.lerp(block, theme.foreground, press * 0.6)!,
                      cursor,
                    ),
                    track: termCursorInk(theme, theme.rule, cursor),
                    press: press,
                    direction: direction,
                  ),
                  child: SizedBox(width: grid.cols(4), height: grid.lineHeight),
                );
                if (label == null) return face;
                // The cursor takes the whole line, the label with the
                // switch.
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    face,
                    Flexible(
                      child: TermCursorSpan(
                        focus: cursor,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(width: grid.cellWidth),
                            Flexible(
                              child: Text(
                                label!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                softWrap: false,
                                style: theme.textStyle
                                    .merge(own.textStyle)
                                    .copyWith(
                                      color: termCursorInk(
                                        theme,
                                        own.foreground ??
                                            (disabled
                                                ? theme.rule
                                                : theme.foreground),
                                        cursor,
                                      ),
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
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
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _Thumb extends CustomPainter {
  const _Thumb({
    required this.grid,
    required this.at,
    required this.color,
    required this.track,
    required this.press,
    required this.direction,
  });

  final TermGrid grid;
  final double at;
  final Color color;
  final Color track;
  final double press;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final cw = grid.cellWidth;
    // The block caret's size: a full cell wide, 1.25 em tall.
    final h = grid.fontSize * (1.25 - 0.15 * press);
    final cy = size.height / 2;
    // The two inner cells; the block slides from the first to the second.
    final from = cw;
    final to = cw * 2;
    var x = from + (to - from) * at;
    if (direction == TextDirection.rtl) x = size.width - x - cw;
    // A dot in the cell the block is not in, so the empty side still reads.
    final dotX = direction == TextDirection.rtl
        ? (at < 0.5 ? cw * 1.5 : cw * 2.5)
        : (at < 0.5 ? cw * 2.5 : cw * 1.5);
    canvas
      ..drawCircle(Offset(dotX, cy), 1.5, Paint()..color = track)
      ..drawRect(Rect.fromLTWH(x, cy - h / 2, cw, h), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Thumb old) =>
      old.at != at ||
      old.color != color ||
      old.track != track ||
      old.press != press ||
      old.grid != grid ||
      old.direction != direction;
}

/// A palette as a settings choice shows it: a little screen three cells
/// wide and a line tall in the palette's own ground, its accent standing in
/// the middle cell as the cursor's block, the whole edged by a frame in the
/// ink the row's words take, so it stands apart from any ground by day and
/// by night, the palette's own included.
///
/// One line tall, it sits after a [TermRadio]'s words (its `trailing`) or
/// at the end of a [TermListTile]. The row's words name the palette, so the
/// swatch says nothing to a screen reader.
///
/// ```dart
/// TermRadio<String>(
///   value: palette.id,
///   groupValue: paletteId,
///   label: palette.label,
///   trailing: TermPaletteSwatch(palette: palette),
///   onChanged: (id) => setState(() => paletteId = id!),
/// )
/// ```
class TermPaletteSwatch extends StatelessWidget {
  /// The swatch of [palette]: [TermThemeData.defaultPalette] or an app's
  /// own.
  const TermPaletteSwatch({super.key, required this.palette, this.brightness});

  /// The palette it shows: its first swatch is the accent, its second (if
  /// any) the ground.
  final RawNamedPalette palette;

  /// Which of the palette's faces it shows; null: the one for the theme's
  /// [TermThemeData.brightness], the face the app would take.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final swatches = palette.swatchesFor(brightness ?? theme.brightness);
    final accent = swatches.first;
    final ground = swatches.length > 1 ? swatches[1] : theme.background;
    // The row's own ink reads on the row's ground, chosen or not; outside a
    // row, the theme's words on its screen.
    final edge = DefaultTextStyle.of(context).style.color ?? theme.foreground;
    final stroke = theme.stroke.width;
    return ExcludeSemantics(
      child: SizedBox(
        width: grid.cols(3),
        height: grid.lineHeight,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: ground,
            border: Border.all(color: edge, width: stroke),
          ),
          child: Center(
            child: SizedBox(
              width: grid.cellWidth - stroke,
              height: grid.lineHeight - stroke * 4,
              child: ColoredBox(color: accent),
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
      ..add(StringProperty('palette', palette.id))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      );
  }
}
