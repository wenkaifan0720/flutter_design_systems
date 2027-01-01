import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart'
    show HardwareKeyboard, KeyDownEvent, LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'faint.dart';
import 'press_reach.dart';
import 'run.dart';
import 'sizes.dart';

/// Builds the heading of a [FoldSection]: [turn] is how far it is open, and [chevron] whether its chevron shows.
typedef FoldHeadingBuilder = Widget Function(
  BuildContext context, {
  required Animation<double> turn,
  required bool chevron,
  required bool focused,
});

/// A heading that folds what is under it, in a list and in a sidebar.
///
/// Read off Apple's sidebar list (iOS and iPadOS 27.2, macOS 27.3). A press anywhere on the heading folds it, on letting go; held, it is at .76
/// of its strength. The [body] fades where it stands while what comes after it moves up over it, on a disclosure's spring. On a Mac it goes
/// under what comes after it instead, in .25 s, and the chevron shows for the pointer, the keyboard and the finger that tapped it alone.
class FoldSection extends StatefulWidget {
  /// Creates it.
  const FoldSection({
    super.key,
    required this.expanded,
    required this.onExpansionChanged,
    this.above = 0,
    required this.heading,
    required this.body,
  });

  /// Whether the [body] shows.
  final bool expanded;

  /// Called with what the person asks for.
  final ValueChanged<bool> onExpansionChanged;

  /// The room over the heading, which no press reaches.
  final double above;

  /// Builds the heading, without semantics of its own.
  final FoldHeadingBuilder heading;

  /// What folds.
  final Widget body;

  // A Mac's, off by .4 point of 128 on the way (the rows of an outline view in 120 frames a second, open and shut).
  static const _desk = RawMotion.timed(
    duration: Duration(milliseconds: 250),
    curve: Curves.ease,
    // Backwards it is run through from its end, so this is the same way there.
    reverseCurve: FlippedCurve(Curves.ease),
    exact: true,
  );

  @override
  State<FoldSection> createState() => _FoldSectionState();
}

class _FoldSectionState extends State<FoldSection> {
  // On a Mac a finger's tap shows the chevron, until another press somewhere else (Apple's guidelines, Pointing devices).
  bool _finger = false;

  void _touched(bool on) {
    if (on != _finger) setState(() => _finger = on);
  }

  @override
  Widget build(BuildContext context) {
    final desk = GlassSizes.isDesktopOf(context),
        still = Moves.of(context) == Moves.none;
    return RawDisclosure(
      expanded: widget.expanded,
      onExpansionChanged: widget.onExpansionChanged,
      heading: true,
      motion: still
          ? RawMotion.none
          : desk
          ? FoldSection._desk
          : foldSpring,
      headerBuilder: (context, details) => Padding(
        padding: EdgeInsets.only(top: widget.above),
        child: TapRegion(
          onTapOutside: (_) => _touched(false),
          child: Listener(
            onPointerDown: (event) =>
                _touched(event.kind == PointerDeviceKind.touch),
            child: RawButton(
              reach: rowReach,
              onPressed: details.toggle,
              onKeyEvent: (_, event) => foldByArrow(context, event, details),
              builder: (context, states, _) {
                final held = states.contains(WidgetState.pressed),
                    focused = states.contains(WidgetState.focused);
                return Eased(
                  to: held ? .76 : 1,
                  seconds: held || still ? 0 : .35,
                  curve: Curves.easeOut,
                  builder: (context, share, child) =>
                      Strength(strength: share, child: child),
                  child: widget.heading(
                    context,
                    turn: details.animation,
                    chevron:
                        !desk ||
                        _finger ||
                        focused ||
                        states.contains(WidgetState.hovered),
                    focused: focused,
                  ),
                );
              },
            ),
          ),
        ),
      ),
      bodyBuilder: (context, details) => AnimatedBuilder(
        animation: details.animation,
        builder: (context, child) {
          final shown = details.animation.value.clamp(0.0, 1.0);
          return ClipRect(
            clipBehavior: desk && shown < 1 ? Clip.hardEdge : Clip.none,
            child: Align(
              alignment: Alignment.topCenter,
              heightFactor: shown,
              child: Strength(strength: desk ? 1 : shown, child: child),
            ),
          );
        },
        child: widget.body,
      ),
    );
  }
}

/// Apple's spring for what folds in a list: critically damped with a response of 0.30 s (a disclosure in four runs, open and shut, light and
/// dark, rms 0.005 to 0.02; a section 0.26 to 0.29).
const foldSpring = RawMotion.spring(dampingRatio: 1, stiffness: foldStiffness);

/// The stiffness of [foldSpring].
const foldStiffness = (2 * math.pi / .3) * (2 * math.pi / .3);

/// The arrow towards the end opens what [details] is about, the one towards the start shuts it, as in an outline of a Mac's.
KeyEventResult foldByArrow(
  BuildContext context,
  KeyEvent event,
  RawDisclosureDetails details,
) {
  final toggle = details.toggle,
      rtl = Directionality.of(context) == TextDirection.rtl,
      turns = details.isExpanded == rtl
          ? LogicalKeyboardKey.arrowRight
          : LogicalKeyboardKey.arrowLeft,
      held = HardwareKeyboard.instance;
  if (toggle == null ||
      event is! KeyDownEvent ||
      event.logicalKey != turns ||
      held.isMetaPressed ||
      held.isControlPressed ||
      held.isAltPressed) {
    return KeyEventResult.ignored;
  }
  toggle();
  return KeyEventResult.handled;
}
