import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawButton, RawButtonRole, RawTapTargetPadding;

import 'glass.dart';
import 'hover.dart' show hoverShown;
import 'ring.dart';
import 'run.dart';
import 'tones.dart';

const _second = Tones(
  Color(0x993C3C43),
  Color(0x99EBEBF5),
  Color(0xCC3C3C43),
  Color(0xB3EBEBF5),
);

/// Words that go somewhere: in the accent, on a desktop a line under them while a pointer is on them, dimmer while pressed, and the keyboard's ring
/// round them. One that can't be used is in the page's second ink. No glass: it is read in the run of the words around it.
///
/// For a link inside running text, use [GlassLinkSpan] in a [Text.rich].
///
/// ```dart
/// GlassLink(onPressed: openHelp, child: const Text('How glass works'))
/// ```
class GlassLink extends StatefulWidget {
  /// Creates a link.
  const GlassLink({
    super.key,
    required this.onPressed,
    required this.child,
    this.style,
    this.semanticLabel,
    this.brightness,
    this.focusNode,
    this.autofocus = false,
  }) : _inSentence = false;

  const GlassLink._inSentence({
    required this.onPressed,
    required this.child,
    this.style,
    this.semanticLabel,
    this.brightness,
  }) : focusNode = null,
       autofocus = false,
       _inSentence = true;

  // In a line of other words, which it can't make higher: a tap reaches its words alone, as WCAG 2.2's 2.5.8 allows.
  final bool _inSentence;

  /// Called after a tap, Enter or Space. It is in the second ink and doesn't answer when null.
  final VoidCallback? onPressed;

  /// Its words, usually a [Text] with no colour of its own.
  final Widget child;

  /// The style of its words, under the link's colour and line; the [DefaultTextStyle]'s when null.
  final TextStyle? style;

  /// Where it goes, as a screen reader says it; its words when null.
  final String? semanticLabel;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  @override
  State<GlassLink> createState() => _GlassLinkState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
    );
  }
}

class _GlassLinkState extends State<GlassLink> {
  Set<WidgetState> _states = const {};

  void _changed(Set<WidgetState> states) {
    if (!setEquals(states, _states)) setState(() => _states = {...states});
  }

  @override
  Widget build(BuildContext context) {
    return RawButton(
      role: RawButtonRole.link,
      onPressed: widget.onPressed,
      semanticLabel: widget.semanticLabel,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      onStatesChanged: _changed,
      // Named, its words are not read beside the name.
      excludeSemantics: widget.semanticLabel != null,
      // On a line of its own, what a tap or a click reaches is never less than the least the platform's input needs, its words in the middle.
      builder: (context, states, _) => widget._inSentence
          ? _words(context)
          : RawTapTargetPadding(child: _words(context)),
    );
  }

  Widget _words(BuildContext context) {
    final on = widget.onPressed != null, calm = Moves.of(context) == Moves.none;
    return CustomPaint(
      // The ring lies just outside the words, so that they keep the spacing of the text around them.
      foregroundPainter: _states.contains(WidgetState.focused)
          ? _Ring(GlassScope.accentOf(context))
          : null,
      child: TonesChange(
        brightness: widget.brightness,
        builder: (context, dark, strong) => Eased(
          to: _states.contains(WidgetState.pressed) ? 1 : 0,
          seconds: calm ? 0 : .1,
          curve: Curves.easeOut,
          builder: (context, press, _) {
            final colour = on
                ? accentTone(
                    context,
                    dark,
                    strong,
                  ).withValues(alpha: 1 - .45 * press)
                : _second.at(dark, strong);
            return DefaultTextStyle.merge(
              style: widget.style,
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  color: colour,
                  decoration: on && hoverShown(context, _states)
                      ? TextDecoration.underline
                      : TextDecoration.none,
                  decorationColor: colour,
                ),
                child: widget.child,
              ),
            );
          },
        ),
      ),
    );
  }
}

// The keyboard's ring, a little outside the words: beside them by its own width, and over the line's leading above and below.
class _Ring extends CustomPainter {
  const _Ring(this.accent);

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) => RingPainter.draw(
    canvas,
    const GlassShape.rounded(6).path(
      Rect.fromLTRB(
        -2 * RingPainter.width,
        -1,
        size.width + 2 * RingPainter.width,
        size.height + 1,
      ),
    ),
    accent,
  );

  @override
  bool shouldRepaint(_Ring old) => old.accent != accent;
}

/// A [GlassLink] reading [text] inside running text, on its line, at the size of the words around it.
///
/// Its words don't break across lines: a link too long for what is left of a line goes to the next one whole.
///
/// ```dart
/// Text.rich(
///   TextSpan(
///     children: [
///       const TextSpan(text: 'Read the '),
///       GlassLinkSpan(text: 'trail notes', onPressed: openNotes, style: const TextStyle(fontSize: 17)),
///       const TextSpan(text: ' before you go.'),
///     ],
///   ),
///   style: const TextStyle(fontSize: 17),
/// )
/// ```
class GlassLinkSpan extends WidgetSpan {
  /// Creates a link in running text. Give it the [style] of the words around it, where they are not the [DefaultTextStyle].
  GlassLinkSpan({
    required String text,
    required VoidCallback? onPressed,
    super.style,
    String? semanticLabel,
    Brightness? brightness,
  }) : super(
         alignment: PlaceholderAlignment.baseline,
         baseline: TextBaseline.alphabetic,
         // The words around it scale it with them already.
         child: MediaQuery.withNoTextScaling(
           child: GlassLink._inSentence(
             onPressed: onPressed,
             style: style,
             semanticLabel: semanticLabel,
             brightness: brightness,
             child: Text(text),
           ),
         ),
       );
}
