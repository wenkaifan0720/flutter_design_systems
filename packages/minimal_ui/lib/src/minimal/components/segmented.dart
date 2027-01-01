import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/face.dart';
import '../helpers/slots.dart';
import '../helpers/styled.dart';
import '../helpers/kit_paint.dart';
import '../shapes.dart';
import '../theme.dart';
import 'pressable.dart';

/// Two to four views of the same content, of which one shows, such as Week,
/// Month and Year.
///
/// It is one Tab stop; the arrow keys, Home and End move the choice. For
/// filters use chips, for more options a `MinimalSelect`.
///
/// ```dart
/// MinimalSegmentedButton<String>(segments: const [MinimalButtonSegment('week', Text('Week')), MinimalButtonSegment('month', Text('Month'))], value: view, onChanged: setView)
/// ```
class MinimalSegmentedButton<T> extends StatefulWidget {
  /// A control with [segments], the one of [value] selected.
  const MinimalSegmentedButton({
    super.key,
    required this.segments,
    required this.value,
    this.onChanged,
    this.semanticLabel,
    this.small = false,
    this.expand = true,
    this.style,
  });

  /// The segments, two to four.
  final List<MinimalButtonSegment<T>> segments;

  /// The value of the selected segment. It has to be one of theirs, or null for
  /// none, such as where people have set a span of time of their own.
  final T value;

  /// Called with the value of the segment pressed; null disables it.
  final ValueChanged<T>? onChanged;

  /// The name for a screen reader. Leave it null in a [MinimalFormField], whose
  /// label is read.
  final String? semanticLabel;

  /// Whether it is 28 high instead of 32, for a toolbar.
  final bool small;

  /// Whether it fills the width, up to [MinimalLayout.controlMax] on a window
  /// wider than a phone; otherwise it is as wide as its labels.
  final bool expand;

  /// Its style, over [MinimalComponentThemes.segmentedButton].
  /// `backgroundColor` for [WidgetState.selected] is the thumb, and a `side`
  /// for it is the thumb's border.
  ///
  /// Doesn't use `tapTargetSize`.
  final MinimalStyle? style;

  @override
  State<MinimalSegmentedButton<T>> createState() =>
      _MinimalSegmentedButtonState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<MinimalButtonSegment<T>>('segments', segments))
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(FlagProperty('small', value: small, ifTrue: 'small'))
      ..add(FlagProperty('expand', value: expand, ifFalse: 'expand: false'))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A segment of a [MinimalSegmentedButton].
///
/// ```dart
/// MinimalButtonSegment('board', Text('Board'), icon: Icon(LucideIcons.kanban))
/// ```
@immutable
class MinimalButtonSegment<T> {
  /// A segment of [value], labelled [label].
  const MinimalButtonSegment(this.value, this.label, {this.icon});

  /// Its value.
  final T value;

  /// The label: one short word.
  final Widget label;

  /// An icon before the label.
  final Widget? icon;
}

class _MinimalSegmentedButtonState<T> extends State<MinimalSegmentedButton<T>> {
  // Focus shows as ui_core's parts show it: after a key, not after a
  // click (on the web, a click that focuses through semantics too).
  late final RawFocusShown _shown = RawFocusShown((shown) {
    if (mounted) setState(() => _focus = shown);
  });

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  bool _focus = false;

  int get _index =>
      widget.segments.indexWhere((segment) => segment.value == widget.value);

  void _select(int i) {
    final onChanged = widget.onChanged;
    if (onChanged == null || i == _index) return;
    HapticFeedback.selectionClick();
    onChanged(widget.segments[i].value);
  }

  void _move(MinimalSeek seek, bool rtl) {
    _select(
      minimalSeekIndex(
        seek,
        index: _index,
        last: widget.segments.length - 1,
        rtl: rtl,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final segments = widget.segments;
    final index = _index;
    assert(segments.length >= 2 && segments.length <= 4, 'two to four views');
    assert(index >= 0 || widget.value == null, 'value is none of the segments');
    final t = context.minimalTheme;
    final enabled = widget.onChanged != null;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final layers = <MinimalStyle?>[widget.style, t.components.segmentedButton];
    final strip = RawStyleOf(
      layers,
      minimalStates(enabled: enabled, focused: _focus),
    );
    // The strip's height: a style's `minimumSize`, held by its
    // `fixedSize` and `maximumSize`; else the control's own.
    final height = strip
        .boxSize(
          Size(
            0,
            strip.minimumSize?.height ??
                minimalGrownHeight(
                  context,
                  t.density.height(
                    widget.small
                        ? MinimalChromeMetrics.controlSm
                        : MinimalChromeMetrics.control,
                  ),
                ),
          ),
        )
        .height;
    const pad = MinimalControlMetrics.segmentInset;
    final band = math.max(height, minimalTapTargetHeight(context));
    final air = (band - height) / 2;
    final outline = strip.outline(t, RawCorner.small);
    // The thumb sits 2 px inside the strip, its corners as much rounder
    // as keeps the two concentric; under a style's own corners it takes
    // the strip's at either end and its own between.
    final held = strip.heldCorners(t, RawCorner.small);
    final n = segments.length;
    final inner = held == null
        ? MinimalShapes.inset(outline, pad)
        : minimalHeldKey(
            t,
            held,
            RawCorner.small,
            index: math.max(index, 0),
            count: n,
            inset: pad,
          );
    final chosen = RawStyleOf(
      layers,
      minimalStates(enabled: enabled, focused: _focus, selected: true),
    );
    // The chosen segment's own line, where the style gives one: another `side`
    // for `selected` than the strip's.
    final line = chosen.side == strip.side
        ? minimalLineSide(
            enabled ? t.foreground : t.mutedForeground,
            t.borderWidth,
          )
        : chosen.side ?? BorderSide.none;
    final ground = minimalBackgroundColor(context);

    final thumb = Positioned.fill(
      child: AnimatedAlign(
        duration: MinimalMotion.of(context).base,
        curve: MinimalMotion.of(context).curve,
        alignment: AlignmentDirectional(
          -1 + 2 * math.max(index, 0) / (n - 1),
          0,
        ),
        child: FractionallySizedBox(
          widthFactor: 1 / n,
          heightFactor: 1,
          child: AnimatedContainer(
            duration: MinimalMotion.of(context).base,
            curve: MinimalMotion.of(context).curve,
            decoration: minimalFrame(
              inner,
              // A choice is said in ink, not a raised or tinted thumb: the
              // chosen segment's hairline turns to the ink, on the ground
              // (the muted ink while the control is disabled).
              fill: chosen.backgroundColor,
              side: line,
            ),
            // The control's one focus stop shows on the choice it moves,
            // past a gap of the ground it sits on.
            foregroundDecoration: _focus && enabled
                ? minimalRingFrame(
                    inner,
                    ring: t.ring,
                    gapColor: ground,
                    width: t.focusWidth,
                  )
                : null,
          ),
        ),
      ),
    );

    Widget segment(int i) {
      final selected = i == index;
      // Disabled, the chosen words keep the rest's ink and weight; the
      // thumb's hairline alone says which it is.
      final strong = selected && enabled;
      final segment = segments[i];
      Widget content(Set<WidgetState> states) {
        final so = RawStyleOf(layers, {
          ...states,
          if (selected) WidgetState.selected,
        });
        final inkTo =
            so.foregroundColor ?? (strong ? t.foreground : t.mutedForeground);
        final icon = segment.icon;
        // The segment's ink lerps to each state (Minimal's short fade).
        return MinimalAnimatedBox(
          foregroundColor: inkTo,
          alignment: Alignment.center,
          padding:
              so.paddingIn(context) ??
              const EdgeInsets.symmetric(
                horizontal: MinimalControlMetrics.segmentPad,
              ),
          builder: (context, lerped) {
            final ink = lerped ?? inkTo;
            final type = widget.small ? t.caption : t.bodySmall;
            final words = minimalSlotText(segment.label);
            // Every name has the room it takes at medium weight, so that the
            // strip is as wide whichever one is chosen.
            final text = ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: words == null
                    ? 0
                    : _widthOf(context, words, so.text(type.medium, ink)),
              ),
              child: minimalCapLabel(
                minimalText(
                  segment.label,
                  // The chosen words at medium weight, the rest regular.
                  style: so.text(strong ? type.medium : type, ink),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            );
            return icon == null
                ? text
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconTheme.merge(
                        data: IconThemeData(
                          size: so.iconSize ?? MinimalIconSize.i16,
                          color: ink,
                        ),
                        child: icon,
                      ),
                      const SizedBox.square(dimension: MinimalSpacing.s4),
                      Flexible(child: text),
                    ],
                  );
          },
        );
      }

      // Disabled, the whole track dims below; a segment only says so.
      if (!enabled) {
        return Semantics(
          container: true,
          enabled: false,
          checked: selected,
          inMutuallyExclusiveGroup: true,
          child: content(const {WidgetState.disabled}),
        );
      }
      // The track is the focus stop, so a segment is a tap and, to a
      // screen reader, a radio of the group (checked or not, one of a group,
      // as ui_core's RawSegmentedButton says a single choice), but never a
      // stop of its own.
      // A segment takes the band's whole height, so a tap anywhere across
      // the track (its inset too) and the room round it lands on a segment;
      // its wash stands where the thumb does.
      return MinimalPressable(
        onPressed: () => _select(i),
        shape: inner,
        outset: EdgeInsets.symmetric(vertical: -(air + pad)),
        style: RawStyleOf(layers, const {}).press,
        checked: selected,
        inMutuallyExclusiveGroup: true,
        focusable: false,
        hovers: false,
        tapTarget: false,
        builder: (context, states) => content(states),
      );
    }

    // At a finger the control is laid out at the tap floor: the track keeps
    // its compact face, centred, and its segments take the band round it.
    Widget track = SizedBox(
      height: band,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: air),
            child: DecoratedBox(
              // The track stands on the ground in its hairline; no well.
              decoration: minimalFrame(
                outline,
                side: strip.borderSide(t.border, t.borderWidth),
                shadows: strip.lift(t, null),
              ),
              child: Padding(
                padding: const EdgeInsets.all(pad),
                child: Stack(
                  fit: StackFit.expand,
                  children: [if (index >= 0) thumb],
                ),
              ),
            ),
          ),
          // With none chosen the focus shows round the strip.
          if (index < 0 && _focus && enabled)
            Padding(
              padding: EdgeInsets.symmetric(vertical: air),
              child: DecoratedBox(
                decoration: minimalRingFrame(
                  outline,
                  ring: t.ring,
                  gapColor: ground,
                  width: t.focusWidth,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: pad),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < n; i++) Expanded(child: segment(i)),
              ],
            ),
          ),
        ],
      ),
    );
    if (!widget.expand) track = IntrinsicWidth(child: track);
    track = strip.sizedAcross(track);
    // Filling its column on a phone; from the compact width up it stops at
    // a control's measure on its start, in a form field as anywhere.
    if (widget.expand) {
      track = MinimalLayout.capControl(context, track);
    }
    if (!enabled) track = Opacity(opacity: t.disabledOpacity, child: track);

    return Semantics(
      container: true,
      role: SemanticsRole.radioGroup,
      label: widget.semanticLabel,
      explicitChildNodes: true,
      child: RawArrowKeyControl(
        axis: Axis.horizontal,
        child: FocusableActionDetector(
          enabled: enabled,
          onFocusChange: _shown.onFocusChange,
          shortcuts: minimalSeekShortcuts,
          actions: <Type, Action<Intent>>{
            MinimalSeekIntent: CallbackAction<MinimalSeekIntent>(
              onInvoke: (intent) {
                _move(intent.seek, rtl);
                return null;
              },
            ),
          },
          child: track,
        ),
      ),
    );
  }
}

// How wide [words] are on one line at the reader's text size.
double _widthOf(BuildContext context, String words, TextStyle style) {
  final ambient = DefaultTextStyle.of(context);
  final painter = TextPainter(
    text: TextSpan(text: words, style: ambient.style.merge(style)),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width.ceilToDouble();
  painter.dispose();
  return width;
}
