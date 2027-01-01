import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawButton,
        RawButtonRole,
        RawChatMessage,
        RawChatMessageDetails,
        RawChatRunPosition,
        RawChatSide,
        RawChatStatus,
        RawTapTargetPadding,
        RawWidgetsLocalizations;

import 'faint.dart';
import 'float.dart';
import 'glass.dart';
import 'ground.dart';
import 'hover.dart';
import 'menu_item.dart';
import 'press_reach.dart';
import 'ring.dart';
import 'run.dart';
import 'sizes.dart';
import 'tones.dart';
import 'unmarked.dart';

const _second = Tones(
  Color(0x993C3C43),
  Color(0x99EBEBF5),
  Color(0xCC3C3C43),
  Color(0xB3EBEBF5),
);
const _red = Tones(
  Color(0xFFFF383C),
  Color(0xFFFF4245),
  Color(0xFFE9152D),
  Color(0xFFFF6165),
);

// Under the white "!": with more contrast Apple's darker red of the light in the dark too, on which it reads well.
const _redUnderWhite = Tones(
  Color(0xFFFF383C),
  Color(0xFFFF4245),
  Color(0xFFE9152D),
  Color(0xFFE9152D),
);
// What comes in: the system's secondary fill laid on a white or a black page.
const _theirs = Tones(
  Color(0xFFE9E9EB),
  Color(0xFF262629),
  Color(0xFFDFDFE1),
  Color(0xFF303033),
);

// In the dark at least a step lighter than what it lies on, which on a Mac's card is as light as the bubble itself.
Color _over(Color? ground, Color fill, double dark) {
  if (ground == null || dark == 0) return fill;
  double lift(double fill, double ground) =>
      math.max(fill, math.min(1, ground + 8 / 255));
  return Color.lerp(
    fill,
    fill.withValues(
      red: lift(fill.r, ground.r),
      green: lift(fill.g, ground.g),
      blue: lift(fill.b, ground.b),
    ),
    dark,
  )!;
}

/// A message of a conversation on a filled bubble with corners of 18: what the app's user sends in the accent with white words, at the end;
/// what comes in grey with words in the page's ink, at the start. The last of a run has a tighter corner at its foot on the sender's side,
/// and under the last of mine its [status] ("Delivered").
///
/// It is read, so it has no glass and doesn't change its shape. With [onPressed] or [menu] a pointer over it on a desktop tints it, darker in the light and
/// lighter in the dark, a press shades it more, and the keyboard's ring goes round it; [menu] opens on a long press, a right click, Shift+F10 and a
/// screen reader's "Show menu", as a [GlassContextMenu]. One that couldn't be sent has a red mark beside it, which sends it again with [onRetry].
///
/// It stands in a column as wide as the conversation, three quarters of that at most. Leave 3 points between messages of a run and 9
/// between runs; [RawChatMessage.runPositionsOf] tells each one's [position]. A screen reader hears it as one sentence: the sender, the
/// words, the time and the status.
///
/// ```dart
/// GlassChatBubble(
///   side: RawChatSide.outgoing,
///   text: 'See you at the lookout.',
///   position: RawChatRunPosition.last,
///   status: RawChatStatus.delivered,
///   menu: [GlassMenuItem(label: 'Copy', onPressed: copy)],
/// )
/// ```
class GlassChatBubble extends StatelessWidget {
  /// Creates a message reading [text], sent from [side].
  const GlassChatBubble({
    super.key,
    required this.side,
    required this.text,
    this.child,
    this.position = RawChatRunPosition.single,
    this.sender,
    this.time,
    this.status,
    this.onRetry,
    this.onPressed,
    this.menu,
    this.semanticLabel,
    this.brightness,
  });

  /// Who sent it: someone else, or the app's user.
  final RawChatSide side;

  /// Its words, shown in 15 points unless there is a [child], and what a screen reader says of it.
  final String text;

  /// What the bubble holds instead of [text], such as a photograph's description with a picture.
  final Widget? child;

  /// Where it sits in a run of one sender's messages.
  final RawChatRunPosition position;

  /// Who sent a message that came in, for a screen reader.
  final String? sender;

  /// When it was sent, for a screen reader.
  final DateTime? time;

  /// What became of a message I sent; shown under the last of a run.
  final RawChatStatus? status;

  /// Sends a message that failed again, from the red mark beside it.
  final VoidCallback? onRetry;

  /// Called after a tap, Enter or Space.
  final VoidCallback? onPressed;

  /// What can be done with it, in a [GlassContextMenu].
  final List<GlassMenuItem>? menu;

  /// The sentence a screen reader hears instead of the one made of the sender, [text], the time and the status.
  final String? semanticLabel;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) => RawChatMessage(
    side: side,
    text: text,
    position: position,
    sender: sender,
    time: time,
    status: status,
    onRetry: onRetry,
    semanticLabel: semanticLabel,
    builder: (context, details) => _Message(
      details: details,
      onPressed: onPressed,
      menu: menu,
      brightness: brightness,
      child: child ?? Text(text),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RawChatSide>('side', side))
      ..add(StringProperty('text', text))
      ..add(
        EnumProperty<RawChatRunPosition>(
          'position',
          position,
          defaultValue: RawChatRunPosition.single,
        ),
      )
      ..add(EnumProperty<RawChatStatus>('status', status, defaultValue: null));
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.details,
    required this.onPressed,
    required this.menu,
    required this.brightness,
    required this.child,
  });
  final RawChatMessageDetails details;
  final VoidCallback? onPressed;
  final List<GlassMenuItem>? menu;
  final Brightness? brightness;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final d = details, mine = d.isOutgoing, failed = d.isFailed;
    final menu = this.menu;
    Widget bubble = _Bubble(
      details: d,
      onPressed: onPressed,
      answers: onPressed != null || (menu != null && menu.isNotEmpty),
      brightness: brightness,
      child: child,
    );
    if (menu != null && menu.isNotEmpty) {
      bubble = GlassContextMenu(
        items: menu,
        brightness: brightness,
        previewShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(_round(context)),
        ),
        child: bubble,
      );
    }
    final status = d.statusLabel;
    return LayoutBuilder(
      builder: (context, box) => Align(
        alignment: d.alignment,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: box.maxWidth.isFinite ? box.maxWidth * .8 : 320,
          ),
          child: TonesChange(
            brightness: brightness,
            builder: (context, dark, strong) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: mine
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    Flexible(child: bubble),
                    if (failed)
                      _Failed(
                        retry: d.retry,
                        red: _redUnderWhite.at(dark, strong),
                      ),
                  ],
                ),
                if (mine && d.closesRun && status != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      status,
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.3,
                        leadingDistribution: TextLeadingDistribution.even,
                        color: failed
                            ? _red.at(dark, strong)
                            : _second.at(dark, strong),
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// A bubble's corners: half its height with one line.
Radius _round(BuildContext context) =>
    Radius.circular(GlassSizes.isDesktopOf(context) ? 13.5 : 18);

class _Bubble extends StatefulWidget {
  const _Bubble({
    required this.details,
    required this.onPressed,
    required this.answers,
    required this.brightness,
    required this.child,
  });
  final RawChatMessageDetails details;
  final VoidCallback? onPressed;
  final bool answers;
  final Brightness? brightness;
  final Widget child;

  @override
  State<_Bubble> createState() => _BubbleState();
}

class _BubbleState extends State<_Bubble>
    with TickerProviderStateMixin, Hovers {
  Set<WidgetState> _states = const {};

  void _changed(Set<WidgetState> states) {
    follow(states);
    if (!setEquals(states, _states)) setState(() => _states = {...states});
  }

  // Corners of 18 (13.5 on a Mac); the last of a run, a third of it at its foot on the sender's side.
  BorderRadius _corners(BuildContext context) {
    final round = _round(context), tight = round / 3;
    final d = widget.details,
        rtl = Directionality.of(context) == TextDirection.rtl;
    final foot = d.closesRun ? (d.isOutgoing != rtl ? 'right' : 'left') : null;
    return BorderRadius.only(
      topLeft: round,
      topRight: round,
      bottomLeft: foot == 'left' ? tight : round,
      bottomRight: foot == 'right' ? tight : round,
    );
  }

  Widget _face(BuildContext context) {
    final mine = widget.details.isOutgoing,
        corners = _corners(context),
        calm = Moves.of(context) == Moves.none;
    return TonesChange(
      brightness: widget.brightness,
      builder: (context, dark, strong) {
        // What I send, with white words: the accent, deeper where more contrast is asked for, also in dark.
        final fill = mine
            ? pageAccent(context).underWhite.at(dark, strong)
            : _over(Ground.of(context), _theirs.at(dark, strong), dark);
        final words = mine
            ? const Color(0xFFFFFFFF)
            : pageInk(context).at(dark, strong);
        return Eased(
          to: _states.contains(WidgetState.pressed) ? 1 : 0,
          seconds: calm ? 0 : .1,
          curve: Curves.easeOut,
          builder: (context, press, child) => AnimatedBuilder(
            animation: hover,
            builder: (context, child) => CustomPaint(
              painter: _Fill(
                fill,
                corners,
                Color.alphaBlend(
                  const Color(0xFF000000).withValues(alpha: .12 * press),
                  pointed(dark, hover.value),
                ),
              ),
              child: child,
            ),
            child: Ring.along(
              shown: _states.contains(WidgetState.focused),
              outline: (size, {required round}) =>
                  Path()..addRRect(corners.toRRect(Offset.zero & size)),
              child: child,
            ),
          ),
          child: Padding(
            padding: GlassSizes.isDesktopOf(context)
                ? const EdgeInsets.symmetric(horizontal: 10, vertical: 5)
                : const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            child: DefaultTextStyle.merge(
              style: TextStyle(
                fontSize: Sizes.of(context).words,
                height: wordsLineHeight,
                leadingDistribution: TextLeadingDistribution.even,
                color: words,
                decoration: TextDecoration.none,
              ),
              // On the accent a wash of it wouldn't show what is marked.
              child: DefaultSelectionStyle.merge(
                selectionColor: mine ? words.withValues(alpha: .35) : null,
                child: IconTheme.merge(
                  data: IconThemeData(color: words),
                  child: widget.child,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.answers) return _face(context);
    return RawButton(
      reach: rowReach,
      // The message is one sentence to a screen reader; the bubble adds no node of its own.
      role: RawButtonRole.none,
      excludeSemantics: true,
      enabled: true,
      onPressed: widget.onPressed,
      onStatesChanged: _changed,
      builder: (context, states, _) => _face(context),
    );
  }
}

class _Fill extends CustomPainter {
  const _Fill(this.color, this.corners, this.shade);
  final Color color, shade;
  final BorderRadius corners;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = corners.toRRect(Offset.zero & size);
    canvas.drawRRect(shape, Paint()..color = color);
    if (shade.a > 0) canvas.drawRRect(shape, Paint()..color = shade);
  }

  @override
  bool shouldRepaint(_Fill old) =>
      old.color != color || old.corners != corners || old.shade != shade;
}

// A red mark beside a message that couldn't be sent; with [retry] it is the button that sends it again.
class _Failed extends StatefulWidget {
  const _Failed({required this.retry, required this.red});
  final VoidCallback? retry;
  final Color red;

  @override
  State<_Failed> createState() => _FailedState();
}

class _FailedState extends State<_Failed> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final mark = Container(
      width: 18,
      height: 18,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: widget.red),
      child: const Text(
        '!',
        textScaler: TextScaler.noScaling,
        textDirection: TextDirection.ltr,
        style: TextStyle(
          fontSize: 13,
          height: 1.2,
          leadingDistribution: TextLeadingDistribution.even,
          fontWeight: FontWeight.w700,
          color: Color(0xFFFFFFFF),
          decoration: TextDecoration.none,
        ),
      ),
    );
    final retry = widget.retry;
    if (retry == null) return ExcludeSemantics(child: unmarked(context, mark));
    return RawTapTargetPadding(
      child: RawButton(
        onPressed: retry,
        semanticLabel: RawWidgetsLocalizations.of(context).retryButtonLabel,
        excludeSemantics: true,
        onStatesChanged: (states) {
          final focused = states.contains(WidgetState.focused);
          if (focused != _focused) setState(() => _focused = focused);
        },
        builder: (context, states, _) => Strength(
          strength: states.contains(WidgetState.pressed) ? .6 : 1,
          child: Ring(shown: _focused, child: unmarked(context, mark)),
        ),
      ),
    );
  }
}
