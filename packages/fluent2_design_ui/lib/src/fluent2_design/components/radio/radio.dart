import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/signal.dart';
import '../../parts/cap_label.dart';
import '../../parts/corners.dart';
import '../../parts/choice_face.dart';
import '../../parts/sizes.dart';
import '../../parts/well.dart';
import '../../parts/windows.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../field/field.dart';
import '../input/field_core.dart';
import '../pressable/pressable.dart';
import '../../parts/words.dart';

/// How the options of a radio group are laid out.
enum Fluent2RadioLayout {
  /// One below the other.
  vertical,

  /// Side by side.
  horizontal,

  /// Side by side, with each label below its circle.
  horizontalStacked,
}

class _RadioScope extends InheritedWidget {
  const _RadioScope({
    super.key,
    required this.chosen,
    required this.enabled,
    required this.stacked,
    this.invalid = false,
    required super.child,
  });

  final bool chosen;
  final bool enabled;
  final bool stacked;
  final bool invalid;

  static _RadioScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_RadioScope>();
    assert(scope != null, 'a Fluent2Radio stands in a Fluent2RadioGroup');
    return scope!;
  }

  @override
  bool updateShouldNotify(_RadioScope old) =>
      chosen != old.chosen ||
      enabled != old.enabled ||
      stacked != old.stacked ||
      invalid != old.invalid;
}

/// An option of a [Fluent2RadioGroup]; it doesn't work outside one.
///
/// In its [style], `sideColor` is the ring, `foregroundColor` the dot,
/// `backgroundColor` the inside of the ring, `minimumSize` the size of the ring
/// and `textStyle` the label.
///
/// ```dart
/// Fluent2Radio('weekly', Text('Weekly digest'))
/// ```
class Fluent2Radio<T> extends StatelessWidget {
  /// An option for [value] with [label].
  const Fluent2Radio(
    this.value,
    this.label, {
    this.secondary,
    this.enabled = true,
    this.style,
    super.key,
  });

  /// The value it stands for.
  final T value;

  /// The label.
  final Widget label;

  /// Shown after the label, such as a colour sample. A screen reader doesn't
  /// read it.
  final Widget? secondary;

  /// Whether it can be selected.
  final bool enabled;

  /// Its style, over [Fluent2ThemeData.radioTheme].
  ///
  /// Doesn't use `iconSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) {
    final scope = _RadioScope.of(context);
    final chosen = scope.chosen;
    return MergeSemantics(
      // A radio of a group in error says it is invalid.
      child: Semantics(
        validationResult: scope.invalid
            ? SemanticsValidationResult.invalid
            : SemanticsValidationResult.none,
        child: RawTapTargetPadding(
          minSize: fluent2TapArea(
            Fluent2Layout.minTapTargetOf(context),
            Fluent2StyleOf([style, context.fluent2Theme.radioTheme], const {}),
          ),
          // On the start keyline by its drawn face, the target growing
          // toward the end.
          alignment: AlignmentDirectional.centerStart,
          child: _RadioPress<T>(
            value: value,
            enabled: scope.enabled,
            label: fluent2PlainText(label) ?? '',
            builder: (context, states) => Fluent2PressTarget(
              states: states,
              ring: scope.stacked,
              child: _face(
                context,
                states,
                chosen: chosen,
                stacked: scope.stacked,
                invalid: scope.invalid,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _face(
    BuildContext context,
    Set<WidgetState> states, {
    required bool chosen,
    required bool stacked,
    bool invalid = false,
  }) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final layers = [style, t.radioTheme];
    final press = states.press;
    final off = press == Fluent2Press.disabled;
    // An invalid radio's ring is the invalid input's red while it can be used.
    final stroke = invalid && !off
        ? t.sharedColors.paletteRedBorder2
        : chosen
        ? press.pick(
            c.compoundBrandStroke,
            c.compoundBrandStrokeHover,
            c.compoundBrandStrokePressed,
            fluent2Step(t, c.neutralStrokeDisabled),
          )
        : press.pick(
            c.neutralStrokeAccessible,
            c.neutralStrokeAccessibleHover,
            c.neutralStrokeAccessiblePressed,
            fluent2Step(t, c.neutralStrokeDisabled),
          );
    final dot = press.pick(
      c.compoundBrandForeground1,
      c.compoundBrandForeground1Hover,
      c.compoundBrandForeground1Pressed,
      c.neutralForegroundDisabled,
    );
    final ink = off
        ? c.neutralForegroundDisabled
        : chosen
        ? c.neutralForeground1
        : press.pick(
            c.neutralForeground3,
            c.neutralForeground2,
            c.neutralForeground1,
          );
    // On Windows, WinUI's RadioButton (`RadioButton_themeresources.xaml`):
    // the outer ellipse `ControlAltFillColor*` in the strong stroke, filled
    // with the accent once chosen, the dot in `TextOnAccentFillColorPrimary`
    // and the words in the first ink.
    final win = fluent2OnWindows(t) ? Fluent2WinColors.of(t) : null;
    final accent = win == null ? null : Fluent2WinAccent.of(t);
    final List<Color> faces;
    if (win != null && accent != null) {
      final ring = chosen
          ? press.pick(
              accent.fill,
              accent.fillSecondary,
              accent.fillTertiary,
              win.accentFillColorDisabled,
            )
          : press.pick(
              win.controlStrongStrokeColorDefault,
              win.controlStrongStrokeColorDefault,
              win.controlStrongStrokeColorDisabled,
              win.controlStrongStrokeColorDisabled,
            );
      final inside = chosen
          ? ring
          : press.pick(
              win.controlAltFillColorSecondary,
              win.controlAltFillColorTertiary,
              win.controlAltFillColorQuarternary,
              win.controlAltFillColorDisabled,
            );
      faces = [
        ring,
        win.textOnAccentFillColorPrimary,
        off ? win.textFillColorDisabled : win.textFillColorPrimary,
        inside,
      ];
    } else {
      faces = [stroke, dot, ink];
    }
    return fluent2EasedColors(faces, (context, inks) {
      final [stroke, dot, ink, ...windows] = inks;
      final look = Fluent2StyleOf(layers, states);
      final ring = fluent2StateBorder(look, stroke, t.strokes.thin);
      final outline = look.outline(t, RawCorner.full);
      final ring0 = fluent2IndicatorSize(
        look,
        Size.square(look.minimumSize?.shortestSide ?? 16.0),
        least: false,
      );
      final side = ring0.shortestSide;
      final room =
          look.padding(Directionality.of(context)) ??
          EdgeInsets.all(t.spacing.s);
      final fill = look.backgroundColor;
      final mark = look.foregroundColor ?? dot;
      // The dot: the disc scaled to .625, in the ring's outline.
      final inner = side * .625;
      final circle = windows.isNotEmpty && outline == null
          ? Padding(
              padding: room,
              child: _WinRadioCircle(
                chosen: chosen,
                press: press,
                side: fluent2IndicatorSize(
                  look,
                  Size.square(
                    look.minimumSize?.shortestSide ?? Fluent2WinMetrics.radio,
                  ),
                  least: false,
                ).shortestSide,
                ring: ring,
                fill: fill ?? windows.first,
                dot: mark,
              ),
            )
          : Padding(
              padding: room,
              child: Container(
                width: ring0.width,
                height: ring0.height,
                alignment: Alignment.center,
                decoration: outline == null
                    ? BoxDecoration(
                        shape: BoxShape.circle,
                        color: fill,
                        border: Border.all(
                          color: ring.color,
                          width: ring.width,
                        ),
                      )
                    : ShapeDecoration(
                        color: fill,
                        shape: outline.copyWith(side: ring),
                      ),
                // The dot grows from the middle as the radio is chosen
                // and shrinks away as another is (durationNormal,
                // decelerating; at once under Reduce Motion).
                child: AnimatedScale(
                  scale: chosen ? 1 : 0,
                  duration: Fluent2Motion.on(context)
                      ? t.motion.normal
                      : Duration.zero,
                  curve: t.motion.decelerateMid,
                  child: Container(
                    width: inner,
                    height: inner,
                    decoration: outline == null
                        ? BoxDecoration(shape: BoxShape.circle, color: mark)
                        : ShapeDecoration(
                            color: mark,
                            shape: fluent2Within(
                              outline,
                              EdgeInsets.all((side - inner) / 2),
                            ),
                          ),
                  ),
                ),
              ),
            );
      final type = t.body1.merge(look.textStyle);
      if (stacked) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            circle,
            Padding(
              padding: EdgeInsets.fromLTRB(
                t.spacing.s,
                0,
                t.spacing.s,
                t.spacing.s,
              ),
              child: fluent2Text(
                label,
                textAlign: TextAlign.center,
                style: type.c(ink),
              ),
            ),
            if (secondary case final secondary?)
              Padding(
                padding: EdgeInsets.only(bottom: t.spacing.s),
                child: ExcludeSemantics(child: secondary),
              ),
          ],
        );
      }
      // The circle 8 in from the start, as Fluent React sets its indicator,
      // the focus ring round the whole control.
      return Fluent2ChoiceFocusRing(
        focused: states.focused,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            fluent2OnFirstLine(context, type, circle),
            Flexible(
              child: Padding(
                // 4 after the circle, 8 at the end; the 20 line drawn
                // 2 into the circle's room above and under.
                padding: EdgeInsetsDirectional.fromSTEB(
                  t.spacing.xs,
                  t.spacing.sNudge,
                  t.spacing.s,
                  t.spacing.sNudge,
                ),
                child: fluent2Text(label, style: type.c(ink)),
              ),
            ),
            if (secondary case final secondary?)
              Padding(
                padding: EdgeInsetsDirectional.only(end: t.spacing.s),
                // Centred on the words' first line, as the circle is.
                child: fluent2OnFirstLine(
                  context,
                  type,
                  SizedBox(
                    height: side + 2 * t.spacing.s,
                    child: Center(
                      widthFactor: 1,
                      child: ExcludeSemantics(child: secondary),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(fluent2WidgetProperty('label', label))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}

/// A list of options from which the user selects one. For many options, use
/// [Fluent2Select].
///
/// ```dart
/// Fluent2RadioGroup<String>(label: Text('Digest'), value: digest, onChanged: (v) => setState(() => digest = v), options: const [Fluent2Radio('daily', Text('Daily')), Fluent2Radio('weekly', Text('Weekly'))])
/// ```
class Fluent2RadioGroup<T> extends StatefulWidget {
  /// A group with [options], of which [value] is selected.
  const Fluent2RadioGroup({
    required this.options,
    required this.value,
    required this.onChanged,
    this.label,
    this.layout = Fluent2RadioLayout.vertical,
    this.invalid = false,
    this.style,
    super.key,
  });

  /// The options, in order.
  final List<Fluent2Radio<T>> options;

  /// The value of the selected option; null when none is.
  final T? value;

  /// Called with the value of the selected option; null disables the group.
  final ValueChanged<T>? onChanged;

  /// The label above the options; when null, the one of the form field around
  /// it.
  final Widget? label;

  /// How the options are laid out.
  final Fluent2RadioLayout layout;

  /// Whether the circles are red for an error. A form field with an error sets
  /// it too.
  final bool invalid;

  /// Its style, around the whole component; see [Fluent2Styled]. The components
  /// inside use [Fluent2ComponentThemes.radio].
  final Fluent2Style? style;

  @override
  State<Fluent2RadioGroup<T>> createState() => _Fluent2RadioGroupState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<Fluent2Radio<T>>('options', options))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>?>.has('onChanged', onChanged))
      ..add(fluent2WidgetProperty('label', label, defaultValue: null))
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'))
      ..add(
        EnumProperty<Fluent2RadioLayout>(
          'layout',
          layout,
          defaultValue: Fluent2RadioLayout.vertical,
        ),
      );
  }
}

class _Fluent2RadioGroupState<T> extends State<Fluent2RadioGroup<T>> {
  @override
  Widget build(BuildContext context) =>
      Fluent2Styled(layers: [widget.style], child: _buildPart(context));

  Widget _buildPart(BuildContext context) {
    final layout = widget.layout;
    final change = widget.onChanged;
    final wrong = widget.invalid || RawInputDecorator.isErrorOf(context);
    final items = [
      for (final option in widget.options)
        _RadioScope(
          key: ValueKey<T>(option.value),
          chosen: option.value == widget.value,
          enabled: change != null && option.enabled,
          stacked: layout == Fluent2RadioLayout.horizontalStacked,
          invalid: wrong,
          child: option,
        ),
    ];
    final group = Semantics(
      container: true,
      explicitChildNodes: true,
      label:
          fluent2PlainText(widget.label) ??
          Fluent2FieldScope.maybeOf(context)?.label,
      child: RadioGroup<T>(
        groupValue: widget.value,
        // RadioGroup takes no null: a group out of use gives a no-op, and
        // turns each radio off.
        onChanged: (value) {
          if (change == null || value == null || value == widget.value) return;
          change(value);
        },
        child: RawRadioGroupTraversal<T>(
          child: switch (layout) {
            Fluent2RadioLayout.vertical => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: items,
            ),
            _ => Wrap(
              crossAxisAlignment: WrapCrossAlignment.start,
              children: items,
            ),
          },
        ),
      ),
    );
    final words = widget.label;
    if (words == null) return group;
    // The label is drawn over the group as a field's is (2 over it, 4
    // under), and said once, as the group's name.
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            top: Fluent2Spacing.xxs,
            bottom: Fluent2Spacing.xxs * 2,
          ),
          child: ExcludeSemantics(child: Fluent2Label(words)),
        ),
        group,
      ],
    );
  }
}

/// An option that can be pressed.
class _RadioPress<T> extends StatefulWidget {
  const _RadioPress({
    required this.value,
    required this.enabled,
    required this.label,
    required this.builder,
  });

  final T value;
  final bool enabled;
  final String label;
  final Widget Function(BuildContext context, Set<WidgetState> states) builder;

  @override
  State<_RadioPress<T>> createState() => _RadioPressState<T>();
}

class _RadioPressState<T> extends State<_RadioPress<T>> {
  // A pointer can hover even when touch was the last input, as over a
  // pressable.
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final registry = RadioGroup.maybeOf<T>(context);
    final enabled = widget.enabled && registry != null;
    return RawRadioButton<T>(
      value: widget.value,
      groupRegistry: registry,
      enabled: enabled,
      builder: (context, radio, radioStates) => Semantics(
        label: widget.label,
        child: ExcludeSemantics(
          child: MouseRegion(
            onEnter: (_) => setState(() => _hover = true),
            onExit: (_) => setState(() => _hover = false),
            // The whole radio takes the press, its gaps too.
            child: MetaData(
              behavior: HitTestBehavior.opaque,
              child: widget.builder(context, {
                ...radioStates.difference(const {WidgetState.hovered}),
                if (enabled && _hover) WidgetState.hovered,
                if (enabled && radio.downPosition != null) WidgetState.pressed,
              }),
            ),
          ),
        ),
      ),
    );
  }
}

/// The circle in the Windows flavor.
class _WinRadioCircle extends StatelessWidget {
  const _WinRadioCircle({
    required this.chosen,
    required this.press,
    required this.side,
    required this.ring,
    required this.fill,
    required this.dot,
  });

  final bool chosen;
  final Fluent2Press press;
  final double side;
  final BorderSide ring;
  final Color fill;
  final Color dot;

  @override
  Widget build(BuildContext context) {
    final k = side / Fluent2WinMetrics.radio;
    final double size;
    final Duration duration;
    if (chosen) {
      size = switch (press) {
        Fluent2Press.hover ||
        Fluent2Press.disabled => Fluent2WinMetrics.radioDotHover,
        Fluent2Press.pressed => Fluent2WinMetrics.radioDotPressed,
        Fluent2Press.rest => Fluent2WinMetrics.radioDot,
      };
      duration = press == Fluent2Press.disabled
          ? Fluent2WinMetrics.fast
          : Fluent2WinMetrics.normal;
    } else {
      size = press == Fluent2Press.pressed
          ? Fluent2WinMetrics.radioDotPressed
          : 0;
      duration = Fluent2WinMetrics.fast;
    }
    return Container(
      width: side,
      height: side,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fill,
        border: Border.all(color: ring.color, width: ring.width),
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: size * k),
        duration: Fluent2Motion.on(context) ? duration : Duration.zero,
        curve: Fluent2WinMetrics.fastOutSlowIn,
        builder: (context, d, _) => Container(
          width: d,
          height: d,
          decoration: BoxDecoration(shape: BoxShape.circle, color: dot),
        ),
      ),
    );
  }
}
