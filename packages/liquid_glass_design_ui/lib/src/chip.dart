import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'faint.dart';
import 'glass.dart';
import 'hover.dart';
import 'motion.dart';
import 'ring.dart';
import 'run.dart';
import 'tones.dart';

/// A filter that is on or off. Off it lies plain on the page; chosen it becomes glass in its own place, dyed in [tint], so that what is on is
/// seen at a glance. Nothing around it moves.
///
/// Put chips in [GlassChips]. Needs a [GlassScope] above it.
///
/// ```dart
/// GlassChips(
///   children: [
///     for (final place in places)
///       GlassChip(label: Text(place), selected: chosen.contains(place), onSelected: (on) => setState(() => on ? chosen.add(place) : chosen.remove(place))),
///   ],
/// )
/// ```
class GlassChip extends StatefulWidget {
  /// Creates a chip.
  const GlassChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
    this.tint,
    this.brightness,
    this.focusNode,
    this.autofocus = false,
  });

  /// Its words.
  final Widget label;

  /// Comes before the [label].
  final Widget? icon;

  /// Whether it is chosen.
  final bool selected;

  /// Called with the other of [selected] after a tap, Enter or Space. It is faint and doesn't answer when null.
  final ValueChanged<bool>? onSelected;

  /// The colour of the glass when it is chosen; the page's accent ([GlassScope.accentOf]) when null.
  final Color? tint;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  @override
  State<GlassChip> createState() => _GlassChipState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(
        FlagProperty('enabled', value: onSelected != null, ifFalse: 'disabled'),
      )
      ..add(ColorProperty('tint', tint, defaultValue: null));
  }
}

class _GlassChipState extends State<GlassChip>
    with TickerProviderStateMixin, Hovers {
  Set<WidgetState> _states = const {};

  void _changed(Set<WidgetState> states) {
    follow(states);
    if (!setEquals(states, _states)) setState(() => _states = {...states});
  }

  Widget _face(BuildContext context) {
    final choose = widget.onSelected,
        on = widget.selected,
        dark =
            (widget.brightness ?? MediaQuery.platformBrightnessOf(context)) ==
            Brightness.dark;
    final tint = widget.tint ?? GlassScope.accentOf(context),
        ink = dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
            // White, or black where a colour that lets light through leaves the glass too light for it.
            onTint =
            wordsOn(
                  tint,
                  dark ? Brightness.dark : Brightness.light,
                  white: 1,
                ) ==
                Brightness.dark
            ? const Color(0xFFFFFFFF)
            : const Color(0xFF000000),
        calm = Moves.of(context) == Moves.none;
    final pressed = _states.contains(WidgetState.pressed),
        hovered = hoverShown(context, _states);
    const shape = GlassShape.capsule(), time = Duration(milliseconds: 200);
    // Off it is a faint capsule on the page, a little darker under a pointer and a finger.
    final plain = DecoratedBox(
      decoration: ShapeDecoration(
        shape: StadiumBorder(
          side: BorderSide(color: ink.withValues(alpha: dark ? .22 : .16)),
        ),
        color: ink.withValues(
          alpha:
              (dark ? .08 : .04) +
              (pressed
                  ? .08
                  : hovered
                  ? .04
                  : 0),
        ),
      ),
    );
    final icon = widget.icon;
    return Faint(
      off: choose == null,
      child: Ring(
        shown: _states.contains(WidgetState.focused),
        shape: shape,
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedOpacity(
                opacity: on ? 0 : 1,
                duration: calm ? Duration.zero : time,
                child: plain,
              ),
            ),
            Positioned.fill(
              child: Glass(
                shape: shape,
                brightness: widget.brightness,
                tint: tint,
                shown: on,
                touch: on && choose != null ? const GlassTouch() : null,
                child: const SizedBox.expand(),
              ),
            ),
            // The words let a finger through to the glass, which answers it. They turn white and semibold at the middle of the glass's
            // fade, never grey on half a tint, and keep the room of their semibold self all along, so nothing in the row moves.
            IgnorePointer(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 32),
                child: Padding(
                  // Room above and below too, for large text to grow the capsule rather than reach its rim.
                  padding: EdgeInsetsDirectional.only(
                    start: icon == null ? 14 : 10,
                    end: 14,
                    top: 4,
                    bottom: 4,
                  ),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: on ? 1 : 0),
                    duration: calm
                        ? Duration.zero
                        : const Duration(milliseconds: 320),
                    curve: const Interval(.4, .6),
                    builder: (context, t, _) {
                      final words = Color.lerp(ink, onTint, t)!;
                      TextStyle style(FontWeight weight) => TextStyle(
                        fontSize: 15,
                        height: 1.2,
                        fontWeight: weight,
                        color: words,
                        decoration: TextDecoration.none,
                      );
                      return IconTheme.merge(
                        data: IconThemeData(
                          size: 17,
                          color: words,
                          applyTextScaling: true,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 6,
                          children: [
                            ?icon,
                            Flexible(
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Visibility(
                                    visible: false,
                                    maintainSize: true,
                                    maintainAnimation: true,
                                    maintainState: true,
                                    child: DefaultTextStyle.merge(
                                      style: style(FontWeight.w600),
                                      child: widget.label,
                                    ),
                                  ),
                                  DefaultTextStyle.merge(
                                    style: style(
                                      t < .5
                                          ? FontWeight.w400
                                          : FontWeight.w600,
                                    ),
                                    child: widget.label,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final choose = widget.onSelected;
    return RawTapTargetPadding(
      child: RawButton(
        onPressed: choose == null ? null : () => choose(!widget.selected),
        selected: widget.selected,
        semanticSelected: widget.selected,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        onStatesChanged: _changed,
        builder: (context, states, _) => _face(context),
      ),
    );
  }
}

/// Chips in rows that wrap, 8 points apart, each with room for a finger.
///
/// ```dart
/// GlassChips(
///   children: [
///     for (final topic in topics)
///       GlassChip(label: Text(topic), selected: chosen.contains(topic), onSelected: (on) => setState(() => on ? chosen.add(topic) : chosen.remove(topic))),
///   ],
/// )
/// ```
class GlassChips extends StatelessWidget {
  /// Creates a group of [children].
  const GlassChips({
    super.key,
    required this.children,
    this.spacing = 8,
    this.runSpacing = 8,
    this.alignment = WrapAlignment.start,
  });

  /// The chips.
  final List<Widget> children;

  /// The room between two chips in a row, and between rows.
  final double spacing, runSpacing;

  /// How the chips of a row are placed along it.
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context) => RawChipGroup(
    spacing: spacing,
    runSpacing: runSpacing,
    alignment: alignment,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: children,
  );
}
