import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawArrowKeyControl, RawCorner, RawRovingFocusGroup, RawRovingFocusItem;

import '../../parts/signal.dart';
import '../../parts/mobile.dart';
import '../../parts/sizes.dart';
import '../../parts/cap_label.dart';
import '../../parts/corners.dart';
import '../../parts/measure.dart';
import '../../parts/one_choice.dart';
import '../../parts/well.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../icon/icon.dart';
import '../../parts/words.dart';

/// A segmented control's height.
enum Fluent2SegmentedButtonSize {
  /// 24 tall.
  small,

  /// 32 tall.
  medium,

  /// 40 tall.
  large,
}

/// An option of a [Fluent2SegmentedButton].
///
/// ```dart
/// Fluent2ButtonSegment('week', 'Week')
/// ```
class Fluent2ButtonSegment<T> {
  /// An option for [value] with [label].
  const Fluent2ButtonSegment(
    this.value,
    this.label, {
    this.labelWidget,
    this.icon,
    this.enabled = true,
  });

  /// The value it stands for.
  final T value;

  /// The label.
  final String label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? labelWidget;

  /// An icon before [label].
  final Widget? icon;

  /// Whether it can be selected.
  final bool enabled;
}

/// A few options in one bar from which the user selects one. For the pages of a
/// section, use tabs; for many options, [Fluent2Select].
///
/// It is one Tab stop; the arrow keys, Home and End choose another option.
///
/// ```dart
/// Fluent2SegmentedButton(semanticLabel: 'Calendar view', segments: const [Fluent2ButtonSegment('day', 'Day'), Fluent2ButtonSegment('week', 'Week')], value: view, onChanged: (v) => setState(() => view = v))
/// ```
class Fluent2SegmentedButton<T> extends StatelessWidget {
  /// A segmented control with [segments], of which [value] is selected.
  const Fluent2SegmentedButton({
    required this.segments,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.size = Fluent2SegmentedButtonSize.medium,
    this.expand = false,
    this.style,
    super.key,
  });

  /// The options, in order. At least two.
  final List<Fluent2ButtonSegment<T>> segments;

  /// The value of the selected option.
  final T value;

  /// Called with the value of the selected option; null disables the control.
  final ValueChanged<T>? onChanged;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The size.
  final Fluent2SegmentedButtonSize size;

  /// Whether it fills the width on a phone. From a window width of 600 it is as
  /// wide as its options.
  final bool expand;

  /// Its style, over [Fluent2ThemeData.segmentedButtonTheme].
  ///
  /// `fill` is the bar, and the selected option in the state
  /// [WidgetState.selected]. Doesn't use `edge`, `iconSize` and
  /// `tapTargetSize`. Also uses `overlay`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) {
    assert(segments.length >= 2, 'a segmented control offers two or more');
    final t = context.fluent2Theme;
    final c = t.colors;
    final phone = fluent2OnMobile(t);
    final round = phone || Fluent2Layout.padded(context);
    var (
      double height,
      double side,
      TextStyle type,
      double glyph,
    ) = switch (size) {
      // SegmentedControlTokenSet.swift and PillSwitchTokens.kt: 6 over and
      // under a line of `body2`, 16 at its sides. They have one size.
      _ when phone => (
        switch (size) {
          Fluent2SegmentedButtonSize.small => 28.0,
          Fluent2SegmentedButtonSize.medium => 32.0,
          Fluent2SegmentedButtonSize.large => 40.0,
        },
        t.spacing.l,
        Fluent2Mobile.body2(t),
        20.0,
      ),
      Fluent2SegmentedButtonSize.small => (24.0, t.spacing.s, t.caption1, 16.0),
      Fluent2SegmentedButtonSize.medium => (32.0, t.spacing.m, t.body1, 20.0),
      Fluent2SegmentedButtonSize.large => (40.0, t.spacing.l, t.body2, 20.0),
    };
    // With a pointer Fluent's height at the theme's density (20 at the
    // tightest, as a button); under a finger the whole target (the floor), as
    // every control's face, and taller as its words grow, so a row shows one
    // height.
    height = fluent2GrownHeight(
      context,
      Fluent2Layout.controlExtent(context, t.density.height(height, least: 20)),
    );
    // The kits keep the chosen one's weight.
    final strong = phone ? type : t.body1Strong;
    final layers = [style, t.segmentedButtonTheme];
    final base = Fluent2StyleOf(layers, const {});
    // A style's sizes, as a Material button's, on the strip's height.
    height = fluent2IndicatorSize(base, Size(0, height)).height;
    final live = onChanged != null;
    final trackStates = {if (!live) WidgetState.disabled};
    final trackLook = Fluent2StyleOf(layers, trackStates);
    // A style's side rims the strip; a disabled strip keeps its own colour
    // on an app's plain side.
    final rim = trackLook.side;
    // Without one, a live strip on the page's own grey is outlined in
    // Fluent's neutral stroke, so its track shows there: drawn under the
    // segments and the thumb, it takes no room, so the strip keeps its size.
    final pageRim = rim == null && live && !phone ? fluent2WellRim(t) : null;
    final rimInk =
        fluent2KeepsSignal(
          layers,
          trackStates,
          (s) => (s.side?.color, s.sideColor),
        )
        ? fluent2Step(t, c.neutralStrokeDisabled)
        : rim?.color;
    final inset = rim?.width ?? 0;
    final dir = Directionality.of(context);
    // The style's or the theme's outline rounds the strip and its thumb, at most to a pill; without one
    // a pill under a finger (Fluent 2 iOS and Android) and the buttons'
    // medium corner with a pointer (Fluent's toggle buttons on the web).
    final corner = fluent2CornerOf(
      base.shape ?? fluent2RadiusOutline(t, base.borderRadius),
      height,
      round ? fluent2RoundEnd(t.shapeScheme.corners, height) : t.radiusMedium,
    ).clamp(0, height / 2).toDouble();
    // A style's corners round the strip's outer corners: the segment (and
    // the thumb) at either end takes that end's, every other corner the
    // strip's own.
    final held = base.partCorners(t, round ? RawCorner.full : RawCorner.small);
    BorderRadiusGeometry outerCell(int i) {
      if (held == null) return BorderRadius.circular(corner);
      final own = Radius.circular(corner);
      Radius at(RawCorner? step) => fluent2StepRadius(t, step, height);
      final first = i == 0, last = i == segments.length - 1;
      return BorderRadiusDirectional.only(
        topStart: first ? at(held.topStart) : own,
        bottomStart: first ? at(held.bottomStart) : own,
        topEnd: last ? at(held.topEnd) : own,
        bottomEnd: last ? at(held.bottomEnd) : own,
      );
    }

    // Inside a rim the segments and the thumb keep concentric with it.
    BorderRadiusGeometry cell(int i) =>
        inset == 0 ? outerCell(i) : fluent2InnerRadii(outerCell(i), inset, dir);

    final n = segments.length;
    final at = segments.indexWhere((s) => s.value == value);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final duration = Fluent2Motion.on(context)
        ? t.motion.normal
        : Duration.zero;
    final change = onChanged;
    Widget segment(int i) {
      final s = segments[i];
      final chosen = i == at;
      final on = live && s.enabled;
      return Expanded(
        child: _Segment(
          order: i,
          enabled: on,
          selected: chosen,
          onMovedTo: () {
            if (!chosen) change?.call(s.value);
          },
          builder: (node) => Fluent2Pressable(
            focusNode: node,
            onPressed: on && change != null ? () => change(s.value) : null,
            semanticLabel: s.label,
            selected: chosen,
            radius: corner,
            shape: held == null
                ? null
                : WidgetStatePropertyAll(
                    RoundedRectangleBorder(borderRadius: cell(i)),
                  ),
            builder: (context, states) {
              final press = states.press;
              final look = Fluent2StyleOf(layers, states);
              final fill = chosen
                  ? press.pick(
                      const Color(0x00000000),
                      c.brandBackgroundHover,
                      c.brandBackgroundPressed,
                      const Color(0x00000000),
                    )
                  : fluent2WellOverlay(t, press);
              final ink =
                  look.foregroundColor ??
                  (!on
                      ? c.neutralForegroundDisabled
                      : chosen
                      ? c.neutralForegroundOnBrand
                      : press.pick(
                          c.neutralForeground2,
                          c.neutralForeground2Hover,
                          c.neutralForeground2Pressed,
                        ));
              TextStyle inked(TextStyle base) => base
                  .copyWith(fontSize: type.fontSize, height: type.height)
                  .merge(look.textStyle)
                  .copyWith(color: ink);
              // Every name has the room it takes in bold, so that the control is
              // as wide whichever one is chosen.
              final words = s.labelWidget == null
                  ? s.label
                  : fluent2PlainText(s.labelWidget);
              final room = words == null
                  ? 0.0
                  : fluent2TextWidth(context, [words], inked(strong));
              return fluent2EasedColors([fill, ink], (context, inks) {
                final [fill, ink] = inks;
                final wash = look.overlayColor?.resolve(look.states);
                final icon = s.icon;
                return Container(
                  constraints: BoxConstraints(minHeight: height - 2 * inset),
                  padding:
                      look.padding(dir) ??
                      EdgeInsets.symmetric(horizontal: side),
                  decoration: BoxDecoration(
                    color: wash == null ? fill : Color.alphaBlend(wash, fill),
                    borderRadius: cell(i),
                  ),
                  child: Align(
                    heightFactor: 1,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: t.spacing.xs,
                      children: [
                        if (icon != null)
                          fluent2IconSlot(icon, size: glyph, color: ink),
                        // Segments share the track evenly, so a label that
                        // outgrows its share (a large text size) is drawn
                        // smaller, whole, as iOS's segmented control does,
                        // never cut to a letter.
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(minWidth: room),
                              child: fluent2CapCentred(
                                fluent2Text(
                                  s.labelWidget ?? Text(s.label),
                                  maxLines: 1,
                                  textAlign: TextAlign.center,
                                  style: inked(chosen ? strong : type)
                                      .copyWith(color: ink),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              });
            },
          ),
        ),
      );
    }

    final x = n == 1 || at < 0 ? -1.0 : -1 + 2 * at / (n - 1);
    Widget trackBox({required Decoration decoration, required Widget child}) =>
        pageRim != null
        ? DecoratedBox(decoration: decoration, child: child)
        : Container(decoration: decoration, child: child);
    final track = trackBox(
      decoration: BoxDecoration(
        color:
            trackLook.backgroundColor ??
            (!live
                ? fluent2WellDisabled(t)
                : phone
                ? Fluent2Mobile.well(t)
                : fluent2Well(t)),
        borderRadius: held == null
            ? BorderRadius.circular(corner)
            : fluent2CornerRadii(t, held, height),
        border: rim == null
            ? (pageRim == null
                  ? null
                  : Border.all(color: pageRim, width: t.strokes.thin))
            : Border.all(color: rimInk ?? rim.color, width: rim.width),
      ),
      child: Stack(
        children: [
          if (at >= 0)
            Positioned.fill(
              child: AnimatedAlign(
                duration: duration,
                curve: t.motion.easyEase,
                alignment: Alignment(rtl ? -x : x, 0),
                child: FractionallySizedBox(
                  widthFactor: 1 / n,
                  heightFactor: 1,
                  // The thumb's corners ease as it slides to an end and
                  // takes that end's.
                  child: TweenAnimationBuilder<BorderRadiusGeometry?>(
                    tween: _RadiusTween(end: cell(at)),
                    duration: duration,
                    curve: t.motion.easyEase,
                    builder: (context, radius, _) => DecoratedBox(
                      decoration: BoxDecoration(
                        color:
                            Fluent2StyleOf(layers, {
                              WidgetState.selected,
                              if (!live) WidgetState.disabled,
                            }).backgroundColor ??
                            (live ? c.brandBackground : c.neutralBackground1),
                        border: live
                            ? null
                            : Border.all(
                                color: fluent2Step(t, c.neutralStrokeDisabled),
                              ),
                        borderRadius: radius ?? cell(at),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          // Every segment as tall as the track (a finger's row is taller
          // than the face), so a pressed or hovered fill covers its whole
          // cell as the thumb does.
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (var i = 0; i < n; i++) segment(i)],
            ),
          ),
        ],
      ),
    );
    // Filling a phone's row; from 600 it keeps its segments' width.
    final sized = expand && !fluent2Roomy(context)
        ? fluent2Sized(base, track)
        : Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            heightFactor: 1,
            child: fluent2Sized(base, IntrinsicWidth(child: track)),
          );
    return Semantics(
      container: true,
      label: semanticLabel,
      explicitChildNodes: true,
      child: RawArrowKeyControl(
        axis: Axis.horizontal,
        child: RawRovingFocusGroup(
          orientation: Axis.horizontal,
          child: Fluent2OneChoice(child: sized),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<Fluent2ButtonSegment<T>>('segments', segments))
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<T>?>.has('onChanged', onChanged))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(
        EnumProperty<Fluent2SegmentedButtonSize>(
          'size',
          size,
          defaultValue: Fluent2SegmentedButtonSize.medium,
        ),
      )
      ..add(FlagProperty('expand', value: expand, ifTrue: 'expand'))
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}

// One segment with a focus node of its own, on which the arrow keys land.
class _Segment extends StatefulWidget {
  const _Segment({
    required this.order,
    required this.enabled,
    required this.selected,
    required this.onMovedTo,
    required this.builder,
  });

  final int order;
  final bool enabled;
  final bool selected;
  final VoidCallback onMovedTo;
  final Widget Function(FocusNode node) builder;

  @override
  State<_Segment> createState() => _SegmentState();
}

class _SegmentState extends State<_Segment> {
  final FocusNode _node = FocusNode(debugLabel: 'Fluent2SegmentedButton');

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawRovingFocusItem(
    focusNode: _node,
    enabled: widget.enabled,
    selected: widget.selected,
    order: widget.order,
    onMovedTo: widget.onMovedTo,
    child: widget.builder(_node),
  );
}

// A radius tween across directional and plain radii.
class _RadiusTween extends Tween<BorderRadiusGeometry?> {
  _RadiusTween({super.end});

  @override
  BorderRadiusGeometry? lerp(double t) =>
      BorderRadiusGeometry.lerp(begin, end, t);
}
