import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/signal.dart';
import '../../parts/cap_label.dart';
import '../../parts/choice_face.dart';
import '../../parts/corners.dart';
import '../../parts/in_row.dart';
import '../../parts/sizes.dart';
import '../../parts/well.dart';
import '../../parts/windows.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../checkbox/checkbox.dart' show Fluent2LabelPosition;
import '../pressable/pressable.dart';
import '../../parts/words.dart';

/// A switch's size, Fluent's `size`: [medium] a 40 by 20 track, [small]
/// 32 by 16 with its label in caption1.
enum Fluent2SwitchSize {
  /// The medium size.
  medium,

  /// The small size.
  small,
}

/// Fluent 2's Switch: a 40 by 20 track (32 by 16 small) 8 in from its
/// edges, its 14 thumb 3 inside the stroke, and its [label] 4 beside it in
/// body1, the whole row one switch. Off, the accessible stroke and thumb;
/// on, the brand fill (`compoundBrandBackground`) with the white thumb at
/// its end, sliding over `durationNormal`. A press or Space asks
/// [onChanged] for the other state; null [onChanged] draws it disabled.
///
/// [style] restyles the track over `Fluent2ThemeData.switchTheme`, in its
/// states (selected while on, hovered, pressed, disabled): `fill` (the
/// track), `foreground` (the thumb), `edge`, `side`, `shape` (the track's
/// outline; the thumb follows it), `minimumSize` (the track's size) and
/// `textStyle` (the label's). The track is a pill unless `shape` says
/// otherwise, and the thumb rounds in step.
///
/// ```dart
/// Fluent2Switch(value: away, label: Text('Show me as away'), onChanged: (v) => setState(() => away = v))
/// ```
class Fluent2Switch extends StatelessWidget {
  /// A switch holding [value].
  const Fluent2Switch({
    required this.value,
    required this.onChanged,
    this.label,
    this.semanticLabel,
    this.labelPosition = Fluent2LabelPosition.after,
    this.size = Fluent2SwitchSize.medium,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : assert(
         label != null || semanticLabel != null,
         'a switch is named: give it a label or a semanticLabel',
       );

  /// Whether it is on.
  final bool value;

  /// Called with the new state when the user flips it; null puts it out of use.
  final ValueChanged<bool>? onChanged;

  /// The switch's label, shown and spoken; null shows none.
  final Widget? label;

  /// What a screen reader says; null says [label].
  final String? semanticLabel;

  /// [Fluent2LabelPosition.after], [Fluent2LabelPosition.before] or
  /// [Fluent2LabelPosition.above].
  final Fluent2LabelPosition labelPosition;

  /// Fluent's `size`: medium or small.
  final Fluent2SwitchSize size;

  /// This switch's own look, slot by slot, over the switch theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `tapTargetSize`.
  final Fluent2Style? style;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final layers = [style, t.switchTheme];
    final change = onChanged;
    final tap = change == null ? null : () => change(!value);
    final small = size == Fluent2SwitchSize.small;
    final words = label;
    // The press's node stands at the switch's root, its one node.
    return MergeSemantics(
      child: RawTapTargetPadding(
        minSize: fluent2TapArea(
          Fluent2Layout.minTapTargetOf(context),
          Fluent2StyleOf(layers, const {}),
        ),
        // On the start keyline by its drawn face, the target growing
        // toward the end.
        alignment: AlignmentDirectional.centerStart,
        child: Fluent2Pressable(
          focusNode: focusNode,
          autofocus: autofocus,
          onPressed: tap,
          ring: words == null,
          semanticLabel: semanticLabel ?? fluent2PlainText(words),
          toggled: value,
          builder: (context, states) {
            final press = states.press;
            final off = press == Fluent2Press.disabled;
            final look = Fluent2StyleOf(layers, states);
            final track = _Track(
              value: value,
              press: press,
              small: small,
              look: look,
            );
            final type = (small ? t.caption1 : t.body1).merge(look.textStyle);
            final ink = off
                ? c.neutralForegroundDisabled
                : c.neutralForeground1;
            if (words == null) {
              // Alone it keeps 8 round its track; at a list row's end the
              // row's own room stands there instead.
              return Padding(
                padding:
                    look.padding(Directionality.of(context)) ??
                    (Fluent2InRow.of(context)
                        ? EdgeInsets.zero
                        : EdgeInsets.all(t.spacing.s)),
                child: track,
              );
            }
            switch (labelPosition) {
              case Fluent2LabelPosition.above:
                // Fluent React's label above: 4 over and under, 8 at the
                // sides; the track 8 in, none over it.
                return Fluent2ChoiceFocusRing(
                  focused: states.focused,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: t.spacing.s,
                          vertical: t.spacing.xs,
                        ),
                        child: fluent2Text(words, style: type.c(ink)),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          t.spacing.s,
                          0,
                          t.spacing.s,
                          t.spacing.s,
                        ),
                        child: track,
                      ),
                    ],
                  ),
                );
              case Fluent2LabelPosition.before:
              case Fluent2LabelPosition.after:
              case Fluent2LabelPosition.below:
                final before = labelPosition == Fluent2LabelPosition.before;
                // Fluent React's label: 8 round, 4 on the track's side; the
                // track 8 in from the start when it comes first.
                final text = Flexible(
                  child: Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      before ? t.spacing.s : t.spacing.xs,
                      t.spacing.s,
                      before ? t.spacing.xs : t.spacing.s,
                      t.spacing.s,
                    ),
                    child: fluent2Text(words, style: type.c(ink)),
                  ),
                );
                final box = fluent2OnFirstLine(
                  context,
                  type,
                  Padding(padding: EdgeInsets.all(t.spacing.s), child: track),
                );
                // The focus ring round the whole control, as Fluent React's
                // outline wraps its root.
                return Fluent2ChoiceFocusRing(
                  focused: states.focused,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: before ? [text, box] : [box, text],
                  ),
                );
            }
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<bool>?>.has('onChanged', onChanged))
      ..add(fluent2WidgetProperty('label', label, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        EnumProperty<Fluent2LabelPosition>(
          'labelPosition',
          labelPosition,
          defaultValue: Fluent2LabelPosition.after,
        ),
      )
      ..add(
        EnumProperty<Fluent2SwitchSize>(
          'size',
          size,
          defaultValue: Fluent2SwitchSize.medium,
        ),
      )
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

class _Track extends StatelessWidget {
  const _Track({
    required this.value,
    required this.press,
    required this.small,
    required this.look,
  });

  final bool value;
  final Fluent2Press press;
  final bool small;
  final Fluent2StyleOf look;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    if (fluent2OnWindows(t) && look.outline(t, RawCorner.full) == null) {
      return _WinTrack(value: value, press: press, small: small, look: look);
    }
    final c = t.colors;
    final off = press == Fluent2Press.disabled;
    // Fluent: the track 40 by 20 (32 by 16), the thumb CircleFilled at the
    // track's height less 2 (a disc 0.8 of that: 14, 11), sliding by the
    // width less the thumb's box less 2.
    final track = fluent2IndicatorSize(
      look,
      Size(
        look.minimumSize?.width ?? (small ? 32.0 : 40.0),
        look.minimumSize?.height ?? (small ? 16.0 : 20.0),
      ),
      least: false,
    );
    final width = track.width;
    final height = track.height;
    final box = height - 2;
    final thumb = (box * 0.8).roundToDouble();
    final Color fill;
    final Color stroke;
    final Color knob;
    if (value) {
      // Out of use, Fluent's disabled grey laid over the ground, so the
      // track stays a track on the tinted page.
      fill = off
          ? fluent2WellDisabled(t)
          : press.pick(
              c.compoundBrandBackground,
              c.compoundBrandBackgroundHover,
              c.compoundBrandBackgroundPressed,
            );
      stroke = off
          ? c.transparentStrokeDisabled
          : press == Fluent2Press.rest
          ? c.transparentStroke
          : c.transparentStrokeInteractive;
      knob = off ? c.neutralForegroundDisabled : c.neutralForegroundInverted;
    } else {
      fill = c.transparentBackground;
      stroke = press.pick(
        c.neutralStrokeAccessible,
        c.neutralStrokeAccessibleHover,
        c.neutralStrokeAccessiblePressed,
        fluent2Step(t, c.neutralStrokeDisabled),
      );
      knob = off
          ? c.neutralForegroundDisabled
          : press.pick(
              c.neutralStrokeAccessible,
              c.neutralStrokeAccessibleHover,
              c.neutralStrokeAccessiblePressed,
            );
    }
    final duration = Fluent2Motion.on(context)
        ? t.motion.normal
        : Duration.zero;
    final rim = fluent2StateBorder(look, stroke, t.strokes.thin);
    final styled = look.outline(t, RawCorner.full);
    final corner = height / 2;
    final knobFill = look.foregroundColor ?? knob;
    return AnimatedContainer(
      duration: duration,
      curve: t.motion.easyEase,
      width: width,
      height: height,
      decoration: styled != null
          ? ShapeDecoration(
              color: look.backgroundColor ?? fill,
              shape: styled.copyWith(side: rim),
            )
          : BoxDecoration(
              color: look.backgroundColor ?? fill,
              borderRadius: BorderRadius.circular(corner),
              border: Border.all(color: rim.color, width: rim.width),
            ),
      child: AnimatedAlign(
        duration: duration,
        curve: t.motion.easyEase,
        alignment: value
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: SizedBox(
          width: box,
          height: box,
          child: Center(
            // The thumb's colour turns with the track's fill, on its curve:
            // a white thumb never stands on a track still pale.
            child: AnimatedContainer(
              duration: duration,
              curve: t.motion.easyEase,
              width: thumb,
              height: thumb,
              decoration: styled != null
                  ? ShapeDecoration(
                      color: knobFill,
                      shape: fluent2Within(
                        styled,
                        EdgeInsets.all((height - thumb) / 2),
                      ),
                    )
                  : corner >= height / 2
                  ? BoxDecoration(shape: BoxShape.circle, color: knobFill)
                  : BoxDecoration(
                      color: knobFill,
                      borderRadius: BorderRadius.circular(
                        corner * thumb / height,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// WinUI's ToggleSwitch track (`ToggleSwitch_themeresources.xaml`): 40 by 20
/// (a small switch 0.8 of it), its knob 12 at rest, 14 under the pointer and
/// 17 by 14 pressed, growing over `ControlFasterAnimationDuration` (83 ms,
/// 250 ms as it goes out of use) on `ControlFastOutSlowInKeySpline`, and
/// moving 20 between its ends as an element moves from point to point
/// (motion.md: 167 ms on 0.55,0.55,0,1). Off: `ToggleSwitchFillOff*`
/// (`ControlAltFillColor*`) in the strong stroke, the knob
/// `TextFillColorSecondary`; on: the accent fill, the knob
/// `TextOnAccentFillColorPrimary`.
class _WinTrack extends StatelessWidget {
  const _WinTrack({
    required this.value,
    required this.press,
    required this.small,
    required this.look,
  });

  final bool value;
  final Fluent2Press press;
  final bool small;
  final Fluent2StyleOf look;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final w = Fluent2WinColors.of(t);
    final a = Fluent2WinAccent.of(t);
    final off = press == Fluent2Press.disabled;
    final scale = small ? 0.8 : 1.0;
    final track = fluent2IndicatorSize(
      look,
      Size(
        look.minimumSize?.width ?? Fluent2WinMetrics.switchTrack.width * scale,
        look.minimumSize?.height ??
            Fluent2WinMetrics.switchTrack.height * scale,
      ),
      least: false,
    );
    final width = track.width;
    final height = track.height;
    final fill = value
        ? press.pick(
            a.fill,
            a.fillSecondary,
            a.fillTertiary,
            w.accentFillColorDisabled,
          )
        : press.pick(
            w.controlAltFillColorSecondary,
            w.controlAltFillColorTertiary,
            w.controlAltFillColorQuarternary,
            w.controlAltFillColorDisabled,
          );
    final stroke = value
        ? fill
        : off
        ? w.controlStrongStrokeColorDisabled
        : w.controlStrongStrokeColorDefault;
    final knob = value
        ? (off
              ? w.textOnAccentFillColorDisabled
              : w.textOnAccentFillColorPrimary)
        : (off ? w.textFillColorDisabled : w.textFillColorSecondary);
    final k = height / Fluent2WinMetrics.switchTrack.height;
    final knobSize =
        switch (press) {
          Fluent2Press.hover => const Size.square(Fluent2WinMetrics.knobHover),
          Fluent2Press.pressed => Fluent2WinMetrics.knobPressed,
          _ => const Size.square(Fluent2WinMetrics.knobRest),
        } *
        k;
    final moving = Fluent2Motion.on(context);
    final keep = fluent2KeepsBorder(look);
    return fluent2EasedColors(
      [
        look.backgroundColor ?? fill,
        keep ? stroke : look.sideColor ?? stroke,
        look.foregroundColor ?? knob,
      ],
      (context, inks) {
        final [fill, stroke, knob] = inks;
        final rim = keep
            ? (look.side?.copyWith(color: stroke) ?? BorderSide(color: stroke))
            : look.side ?? BorderSide(color: stroke);
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(height / 2),
            border: Border.all(color: rim.color, width: rim.width),
          ),
          child: AnimatedAlign(
            duration: moving ? Fluent2WinMetrics.fast : Duration.zero,
            curve: Fluent2WinMetrics.pointToPoint,
            alignment: value
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: SizedBox.square(
              dimension: height,
              child: Center(
                child: TweenAnimationBuilder<Size?>(
                  tween: SizeTween(end: knobSize),
                  duration: !moving
                      ? Duration.zero
                      : off
                      ? Fluent2WinMetrics.normal
                      : Fluent2WinMetrics.faster,
                  curve: Fluent2WinMetrics.fastOutSlowIn,
                  builder: (context, size, _) => Container(
                    width: size!.width,
                    height: size.height,
                    decoration: BoxDecoration(
                      color: knob,
                      borderRadius: BorderRadius.circular(
                        size.shortestSide / 2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
