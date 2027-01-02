import 'dart:async' show unawaited;
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawActionBar,
        RawAlertDialog,
        RawButton,
        RawDialogAction,
        RawModalDialogRoute,
        RawMotion,
        RawWidgetsLocalizations,
        rawFocusInView;

import 'built_in_words.dart';
import 'change.dart' show GlassPanel;
import 'dim.dart';
import 'fields.dart' show GlassCheckbox;
import 'glass.dart';
import 'hover.dart' show hoverShown;
import 'menu_panels.dart' show wideMenus;
import 'motion.dart';
import 'nav.dart' show PlainPress, offWordsAt;
import 'enter.dart' show NeverFirst, firstField;
import 'over_all.dart' show navigatorOver;
import 'own_keyboard.dart';
import 'popover.dart';
import 'press_reach.dart';
import 'return_presses.dart';
import 'ring.dart';
import 'run.dart';
import 'scaled.dart' show MacScaled;
import 'sizes.dart';
import 'tone.dart';
import 'tones.dart';
import 'squircle.dart';
import 'too_soon.dart';

// The alert and the confirmation dialog. Every number is measured on Apple's, iOS 27.2.

/// One answer an alert or a confirmation dialog offers.
///
/// ```dart
/// GlassAlertAction(label: 'Delete', isDestructiveAction: true, onPressed: () => photos.remove(photo))
/// ```
@immutable
class GlassAlertAction {
  /// An answer [label]led, that [onPressed] runs once the alert or dialog has been put away.
  const GlassAlertAction({
    required this.label,
    required this.onPressed,
    this.isDestructiveAction = false,
    this.cancel = false,
    this.isDefaultAction = false,
    this.value,
  });

  /// Its words, and what a screen reader calls it.
  final String label;

  /// What it does; off when null.
  final VoidCallback? onPressed;

  /// Whether it destroys or removes something: its words are red.
  final bool isDestructiveAction;

  /// Whether it puts the question away without doing anything. It stands first in the row, last when the answers are stacked, and Escape
  /// chooses it. Without one, Escape closes the alert only if no answer is enabled. A confirmation dialog leaves it out: a tap beside
  /// the dialog does the same.
  final bool cancel;

  // Apple's on a Mac (SwiftUI, macOS 26): the first that is neither red nor Cancel is the blue one, in a choice of actions too.
  /// Whether it is the answer an alert suggests, as Save once a name is typed: filled with the accent, its words white, and Return chooses
  /// it wherever the keyboard is in the alert. One answer at most.
  ///
  /// With a Mac's sizes Return chooses this answer, in a [GlassConfirmationDialog] too, and also where it is an [isDestructiveAction]: leave it
  /// out there unless Return may delete.
  /// Without a default, an alert or dialog suggests the first answer that is neither [isDestructiveAction] nor [cancel], if there is one.
  /// On a phone and a tablet a confirmation dialog shows the default as it does the others.
  final bool isDefaultAction;

  /// What [showGlassAlert] hands back when it is chosen, for an app that would rather wait for the answer than give each something to do:
  ///
  /// ```dart
  /// final sure = await showGlassAlert(
  ///   context,
  ///   title: 'Delete this photograph?',
  ///   actions: [
  ///     GlassAlertAction(label: 'Cancel', cancel: true, onPressed: () {}),
  ///     GlassAlertAction(label: 'Delete', isDestructiveAction: true, value: true, onPressed: () {}),
  ///   ],
  /// );
  /// if (sure == true) photos.remove(photo);
  /// ```
  final Object? value;
}

// The words of an answer: black or white, red for one that destroys; off at .3 as in a menu.
const _ink = Tones(
  Color(0xFF000000),
  Color(0xFFFFFFFF),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
);
// The words of an answer that destroys: the system red, whose hue they keep while their shade follows the glass, as on Apple's answers (235
// to 242, 42 to 47, 45 to 50 over a white page and 206, 17, 21 over a photograph in the light; 254, 96, 99 over a black page and 255, 146, 151
// over the photograph in the dark); with more contrast as Apple's shows them (218 to 222, 12 to 14, 35 to 38 and 255, 121, 125).
const _red = Tones(
  Color(0xFFFF383C),
  Color(0xFFFF4245),
  Color(0xFFDC0D24),
  Color(0xFFFF797D),
);
// What fills an answer that destroys where it is the one suggested: the red of its words over a white page in the light and a black one in the dark.
const _redFill = Tones(
  Color(0xFFEE2C2F),
  Color(0xFFFE6063),
  Color(0xFFDC0D24),
  Color(0xFFFF797D),
);

// What lies under an answer that destroys on a Mac, at a quarter: the system's red (AppKit's own button, drawn off screen, macOS 27.3).
const _redWash = Tones(
  Color(0xFFFF383C),
  Color(0xFFFF4448),
  Color(0xFFFF383C),
  Color(0xFFFF4448),
);

// The message is in the secondary tone on a phone: see _Message.

// What dims the page under an alert: white goes to 204, a photo to .51 of itself in the dark (against the same photograph
// where nothing dims it).
/// The dim over the page under an alert or a lifted context menu, light and dark: white to 204, and to about half.
const glassDimLight = Color(0x33000000), glassDimDark = Color(0x7D000000);

/// That dim over a page, as [animation] brings an alert or a command palette of [brightness] over it.
class PageDim extends StatelessWidget {
  /// Creates it.
  const PageDim({super.key, required this.animation, this.brightness});

  /// How far that has come.
  final Animation<double> animation;

  /// Light or dark; the page's when null.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    final dark =
            (brightness ?? MediaQuery.platformBrightnessOf(context)) ==
            Brightness.dark,
        dim = dark ? glassDimDark : glassDimLight;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        // Apple's dim leads the spring a little at first: .31 of it in 34 ms, .57 in 67.
        final way = 1 - math.pow(1 - animation.value.clamp(0.0, 1.0), 1.3);
        return ColoredBox(
          color: dim.withValues(alpha: dim.a * way),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

// Measured on Apple's.
/// The outline of the alert and of the confirmation dialog: 35 at the corners (fit over 14 rows).
const glassAlertShape = GlassShape.rounded(35);

// What an alert and a confirmation dialog measure: Apple's on a phone, and with a Mac's sizes what AppKit gives its own alert (260 wide,
// answers 28 high and 6 apart, 16 from the sides, the words 22 from them and 10 between the title and the message). The corners there,
// and the room over the title, which stands under an icon in AppKit's, are ours.
class _Measures {
  const _Measures._({
    required this.shape,
    required this.wide,
    required this.large,
    required this.answer,
    required this.between,
    required this.words,
    required this.top,
    required this.apart,
    required this.under,
  });

  static const _touch = _Measures._(
    shape: glassAlertShape,
    wide: 320,
    large: 402,
    answer: 48,
    between: 8,
    words: 30,
    top: 21.2,
    apart: 5.75,
    under: 19.15,
  );
  static const _desktop = _Measures._(
    shape: GlassShape.rounded(26),
    wide: 260,
    large: 340,
    answer: 28,
    between: 6,
    words: 22,
    top: 20,
    apart: 10,
    under: 16,
  );

  static _Measures of(BuildContext context) =>
      macSizesAt(context) ? _desktop : _touch;

  final GlassShape shape;

  // How wide an alert is, and one with text at an accessibility size; how high an answer is at the least and how far apart two are; how
  // far the words are from the sides, the title from the top and the message from the title; and the answers from the words.
  final double wide, large, answer, between, words, top, apart, under;
}

// The size the reader sees the page's words at, and what a phone's would be there, by which the room round them grows.
({double shown, double phone}) _sizeAt(BuildContext context) {
  final body = Sizes.of(context).body,
      shown = MediaQuery.textScalerOf(context).scale(body);
  return (shown: shown, phone: body == 17 ? shown : shown * 17 / body);
}

// An answer: a capsule 48 high, 31 levels darker than the glass in the light and 28 lighter in the dark, whatever lies behind it (223 on
// 254, 172 on 203, 105 on 136; 60 on 32, 144 on 116); held, a third of that (225 on 235 within 70 ms). With larger text it grows with its words, .6 of their size above and below them (80 high at accessibility size 2, 125 at 5), its
// corners no rounder than 32.5. The answer an alert suggests is [filled] with the accent, its words white and of the same weight (0, 131,
// 248 on the light glass and 19, 164, 255 on the dark for the system blue); held, ours, at three quarters.
class _Answer extends StatelessWidget {
  const _Answer({
    required this.action,
    required this.states,
    this.least = 0,
    this.pad = .6,
    this.filled = false,
  });

  final GlassAlertAction action;
  final Set<WidgetState> states;
  final double least;
  final bool filled;

  // How much of black or white lies on the glass: less under a pointer, least held.
  static double fillOf(BuildContext context, Set<WidgetState> states) =>
      states.contains(WidgetState.pressed)
      ? .04
      : hoverShown(context, states)
      ? .08
      : .12;

  // Above and below the words, as a share of their size: .6 in an alert, .43 in a confirmation dialog (an alert's answers 80 and
  // 125 high at accessibility sizes 2 and 5, a dialog's 68 and 108); never under 48 high.
  final double pad;

  // How pale the red is in the dark with more contrast, to have 4.5 to 1 on the fill (ours): of 58 to 82 in an alert, which dims the page, and of up to
  // 103 in a confirmation dialog, which doesn't.
  double get _white => pad < .6 ? .85 : .74;

  @override
  Widget build(BuildContext context) {
    final off = action.onPressed == null,
        held = states.contains(WidgetState.pressed);
    final calm = Moves.of(context) == Moves.none,
        measures = _Measures.of(context),
        desk = macSizesAt(context),
        size = _sizeAt(context).shown;
    return TonesChange(
      brightness: null,
      builder: (context, dark, strong) {
        final filled = this.filled && !off,
            // On a Mac an answer's words are a push button's, softer than the alert's own.
            tone = (action.isDestructiveAction ? _redFill : pageInk(context))
                .at(dark, strong);
        final words = filled ? const Color(0xFFFFFFFF) : tone;
        final washed = desk && !filled && !off && action.isDestructiveAction,
            rest = washed ? .25 : .12;
        final fill = washed
            ? _redWash.at(dark, strong)
            : filled
            ? (action.isDestructiveAction
                  ? tone
                  : accentTone(context, dark, strong))
            : Color.lerp(
                const Color(0xFF000000),
                const Color(0xFFFFFFFF),
                dark,
              )!;
        return TweenAnimationBuilder<double>(
          tween: Tween(
            end: filled
                ? (held ? .75 : 1)
                : fillOf(context, states) * rest / .12,
          ),
          duration: calm
              ? Duration.zero
              : Duration(milliseconds: held ? 70 : 220),
          curve: Curves.easeOut,
          builder: (context, a, child) => GlassStepFill(
            toned: !filled && !desk,
            painter: _AnswerFill(
              fill.withValues(alpha: a),
              filled || desk ? null : lerpDouble(-31, 28, dark)! * a / .12,
            ),
            child: child,
          ),
          child: Ring(
            shown: states.contains(WidgetState.focused),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: measures.answer,
                minWidth: least,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: desk ? 12 : 16,
                  vertical: desk ? 6 : pad * size,
                ),
                child: Center(
                  widthFactor: 1,
                  child: action.isDestructiveAction && !filled
                      ? ColourOnGlass(
                          colour: _red,
                          reads: _white,
                          opacity: off ? .3 : 1,
                          // At rest, its fill is at its strongest: on a style's pane the step comes to this share.
                          over: fill.withValues(
                            alpha: desk ? rest : lerpDouble(.15, .14, dark)!,
                          ),
                          builder: (ink) => Text(
                            action.label,
                            textAlign: TextAlign.center,
                            style: _answerStyle(context, ink),
                          ),
                        )
                      : Text(
                          action.label,
                          textAlign: TextAlign.center,
                          style: _answerStyle(
                            context,
                            off ? words.withValues(alpha: .3) : words,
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

// What fills an answer: a step of so many [levels] from the glass under it, or [tint] where it is no step.
class _AnswerFill extends GlassStep {
  const _AnswerFill(this.tint, this.levels, [this.strength = 1]);

  final Color tint;
  final double? levels;
  final double strength;

  @override
  _AnswerFill at(double strength) =>
      _AnswerFill(tint, levels, this.strength * strength);

  @override
  _AnswerFill get apart => _AnswerFill(tint, null, strength);

  @override
  void paint(Canvas canvas, Size size) {
    final by = (levels ?? 0) * strength;
    canvas.drawPath(
      const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(32.5)),
      ).getOuterPath(Offset.zero & size),
      levels == null
          ? (Paint()..color = tint.withValues(alpha: tint.a * strength))
          : glassStepPaint((by, by, by, by), 0, 0),
    );
  }

  @override
  bool shouldRepaint(_AnswerFill old) =>
      old.tint != tint || old.levels != levels || old.strength != strength;
}

// Holds the answers. A finger that went down on one of them may slide on to another, which lights up and is chosen where the finger lifts; lifted
// beside them it chooses none (Apple's alert and confirmation dialog on an iPhone, iOS 27.2). Where there are more than fit, a finger that moves
// scrolls them and chooses none, as in a menu. A mouse on an iPad does as a finger; with a Mac's sizes it chooses only what it pressed.
class _Answers extends StatefulWidget {
  const _Answers({required this.child});

  final Widget child;

  @override
  State<_Answers> createState() => _AnswersState();
}

class _AnswersState extends State<_Answers> {
  final _all = <_AnswerButtonState>{};
  final _over = ValueNotifier<_AnswerButtonState?>(null);
  _AnswerButtonState? _pressed;
  int? _finger;
  Offset _from = Offset.zero;

  // Whether there are more answers than fit.
  bool get _scrolls {
    final list = Scrollable.maybeOf(context)?.position;
    return list != null &&
        list.hasContentDimensions &&
        list.maxScrollExtent > 0;
  }

  @override
  void dispose() {
    _over.dispose();
    super.dispose();
  }

  _AnswerButtonState? _at(Offset at) {
    for (final answer in _all) {
      final box = answer.context.findRenderObject();
      if (answer._chosen != null &&
          box is RenderBox &&
          box.hasSize &&
          (Offset.zero & box.size).contains(box.globalToLocal(at))) {
        return answer;
      }
    }
    return null;
  }

  void _down(PointerDownEvent event) {
    if (_finger != null ||
        event.kind == PointerDeviceKind.mouse &&
            (macSizesAt(context) || MacScaled.isOver(context))) {
      return;
    }
    _pressed = _at(event.position);
    if (_pressed == null) return;
    _finger = event.pointer;
    _from = event.position;
  }

  void _move(PointerMoveEvent event) {
    if (event.pointer != _finger) return;
    if ((event.position - _from).distance > 10 && _scrolls) return _leave();
    _over.value = _at(event.position);
  }

  void _up(PointerUpEvent event) {
    if (event.pointer != _finger) return;
    final over = _over.value, pressed = _pressed;
    _leave();
    // The one it went down on answers by itself.
    if (over != null && over != pressed) over._chosen?.call();
  }

  void _leave() {
    _finger = _pressed = null;
    if (mounted) _over.value = null;
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: _down,
    onPointerMove: _move,
    onPointerUp: _up,
    onPointerCancel: (event) => event.pointer == _finger ? _leave() : null,
    child: _AnswersIn(answers: this, child: widget.child),
  );
}

class _AnswersIn extends InheritedWidget {
  const _AnswersIn({required this.answers, required super.child});

  final _AnswersState answers;

  @override
  bool updateShouldNotify(_AnswersIn old) => answers != old.answers;
}

// One of the [_Answers].
class _AnswerButton extends StatefulWidget {
  const _AnswerButton({
    required this.action,
    required this.onChosen,
    this.least = 0,
    this.pad = .6,
    this.filled = false,
  });

  final GlassAlertAction action;
  final VoidCallback onChosen;
  final double least, pad;
  final bool filled;

  @override
  State<_AnswerButton> createState() => _AnswerButtonState();
}

class _AnswerButtonState extends State<_AnswerButton> {
  late _AnswersState _in;

  // What a finger that lifts on it does.
  VoidCallback? get _chosen =>
      widget.action.onPressed == null ? null : widget.onChosen;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _in = context.dependOnInheritedWidgetOfExactType<_AnswersIn>()!.answers
      .._all.add(this);
  }

  @override
  void deactivate() {
    _in._all.remove(this);
    super.deactivate();
  }

  @override
  void activate() {
    super.activate();
    _in._all.add(this);
  }

  @override
  Widget build(BuildContext context) => RawButton(
    reach: rowReach,
    onPressed: _chosen,
    semanticLabel: widget.action.label,
    excludeSemantics: true,
    builder: (context, states, _) => ValueListenableBuilder(
      valueListenable: _in._over,
      builder: (context, over, _) => _Answer(
        action: widget.action,
        states: {...states, if (over == this) WidgetState.pressed},
        least: widget.least,
        pad: widget.pad,
        filled: widget.filled,
      ),
    ),
  );
}

// Lines as far apart as Apple's at every text size: 22 for a title of 17, 40 at 33, 62 at 53; 20 for a message of 15, 36 at 30, 58 at
// 49: 1.115 times the size the reader sees, and 3.2; on a Mac 16 for 13. The space is shared above and below the words.
TextStyle _lines(BuildContext context, double base, TextStyle style) {
  final shown = MediaQuery.textScalerOf(context).scale(base);
  return style.copyWith(
    fontSize: base,
    height: macSizesAt(context) ? macLineHeight : (1.115 * shown + 3.2) / shown,
    leadingDistribution: TextLeadingDistribution.even,
    decoration: TextDecoration.none,
  );
}

// Semibold, and regular with nothing under it but the answers ([alone]), as the title of Apple's alert and confirmation dialog is; on a
// Mac AppKit's bold.
TextStyle _titleStyle(BuildContext context, Color ink, {required bool alone}) =>
    _lines(
      context,
      Sizes.of(context).body,
      TextStyle(
        fontWeight: macSizesAt(context)
            ? FontWeight.w700
            : (alone ? FontWeight.w400 : FontWeight.w600),
        color: ink,
      ),
    );

TextStyle _messageStyle(BuildContext context, [Color? ink]) => _lines(
  context,
  Sizes.of(context).words,
  TextStyle(fontWeight: FontWeight.w400, color: ink),
);

// Medium: Apple's strokes are .93 to .95 of its semibold title's at the usual size and at accessibility size 2, where regular's
// are .67; in Arabic, whose font has no weight between, they are regular.
TextStyle _answerStyle(BuildContext context, Color ink) => _lines(
  context,
  Sizes.of(context).body,
  TextStyle(fontWeight: FontWeight.w500, color: ink),
);

// Whether [text] takes no more than one line in [room].
bool _isLine(BuildContext context, String text, TextStyle style, double room) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: DefaultTextStyle.of(context).style.merge(style),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    locale: Localizations.maybeLocaleOf(context),
  )..layout(maxWidth: room);
  final lines = painter.computeLineMetrics().length;
  painter.dispose();
  return lines <= 1;
}

// What an alert or a dialog says under its title, in the [middle] or from the side.
//
// On a Mac it is in the ink of its title, as Apple's (35 on a glass of 232 and 238, title and message alike, macOS 27.3). On an iPhone and an iPad
// Apple's is grey, 135 on 236 and 109 on 32, which comes to 3 to 1: ours is a step darker in the light and lighter in the dark, as with more
// contrast, and comes to 4.5 and more.
class _Message extends StatelessWidget {
  const _Message(this.message, {this.middle = false});

  final String message;
  final bool middle;

  @override
  Widget build(BuildContext context) {
    final align = middle ? TextAlign.center : TextAlign.start;
    return macSizesAt(context)
        ? TonesChange(
            brightness: GlassWords.of(context)?.brightness,
            builder: (context, dark, strong) => Text(
              message,
              textAlign: align,
              style: _messageStyle(context, pageInk(context).at(dark, strong)),
            ),
          )
        : SoftGlassTextTone(
            tone: GlassTextTone.secondary,
            reads: true,
            child: Text(
              message,
              textAlign: align,
              style: _messageStyle(context),
            ),
          );
  }
}

// The widest word of [text] as it is drawn: the narrowest it can be laid out without breaking one.
double _widestWord(BuildContext context, String text, TextStyle style) {
  var shown = DefaultTextStyle.of(context).style.merge(style);
  if (MediaQuery.boldTextOf(context)) {
    shown = shown.merge(const TextStyle(fontWeight: FontWeight.bold));
  }
  final painter = TextPainter(
    text: TextSpan(text: text, style: shown),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    locale: Localizations.maybeLocaleOf(context),
  )..layout();
  final widest = painter.minIntrinsicWidth;
  painter.dispose();
  return widest;
}

// At accessibility sizes Apple's alert leaves room above its title, the more the larger the text (from the glass's top to the title's ink:
// 25 at the usual size, 80 at accessibility size 2, 190 at 5), and gives it up, before its words scroll, once it fills the screen (at size
// 5: 140, 96; none). Fit from the two sizes: 5.3 for each point of title over 23.2.
double _room(double title) => math.max(0, 5.3 * (title - 23.2));

// And more room between the title and the message: at accessibility size 2 the message starts 81 under the title's top line where it is
// 47 with no more room. Taken as the same share of the room above, .64. It goes first once the alert fills the screen: at size 5 two of
// Apple's keep room above the title and none between.
double _apart(double title) => .64 * _room(title);

// A confirmation dialog's title starts 21.5 under the glass's top at the usual size and 37.5 at accessibility size 2, .93 of its line's
// height there; at size 5, where the dialog fills the screen, it gives some up first (48). What is over 21.5.
double _dialogRoom(double title) => math.max(0, .99 * (title - 17));

// The space between an alert's title and its message, which the room above the title sets as it lays out (see _RenderRoom).
class _Apart {
  _RenderApart? _box;
}

class _ApartBox extends LeafRenderObjectWidget {
  const _ApartBox({required this.height, required this.link});

  final double height;
  final _Apart link;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderApart(height, link);

  @override
  void updateRenderObject(BuildContext context, _RenderApart renderObject) =>
      renderObject
        ..height = height
        ..link = link;
}

class _RenderApart extends RenderBox {
  _RenderApart(this._height, this._link) {
    _link._box = this;
  }

  double _height;
  set height(double value) {
    if (value == _height) return;
    _height = value;
    markNeedsLayout();
  }

  _Apart _link;
  set link(_Apart value) {
    if (identical(value, _link)) return;
    if (_link._box == this) _link._box = null;
    _link = value.._box = this;
  }

  // What the room leaves it: all of it when null.
  double? _given;
  set given(double? value) {
    if (value == _given) return;
    _given = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicHeight(double width) => _height;

  @override
  double computeMaxIntrinsicHeight(double width) => _height;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(Size(0, _height));

  @override
  void performLayout() =>
      size = constraints.constrain(Size(0, _given ?? _height));

  @override
  void dispose() {
    if (_link._box == this) _link._box = null;
    super.dispose();
  }
}

// Room above the title, and the space between the title and the message in [apart], given up as the screen runs out: the space first, then
// the room, then the words scroll.
class _Room extends SingleChildRenderObjectWidget {
  const _Room({required this.room, this.apart, super.child});

  final double room;
  final _Apart? apart;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderRoom(room, apart);

  @override
  void updateRenderObject(BuildContext context, _RenderRoom renderObject) =>
      renderObject
        ..room = room
        ..apart = apart;
}

class _RenderRoom extends RenderShiftedBox {
  _RenderRoom(this._room, this._apart) : super(null);

  double _room;
  set room(double value) {
    if (value == _room) return;
    _room = value;
    markNeedsLayout();
  }

  _Apart? _apart;
  set apart(_Apart? value) {
    if (identical(value, _apart)) return;
    _apart = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      (child?.getMinIntrinsicHeight(width) ?? 0) + _room;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      (child?.getMaxIntrinsicHeight(width) ?? 0) + _room;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    final width = child.getDryLayout(constraints).width;
    return constraints.constrain(
      Size(width, child.getMaxIntrinsicHeight(width) + _room),
    );
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    final apart = _apart?._box,
        full = apart?._height ?? 0,
        tall = constraints.maxHeight;
    // All it holds but the two spaces: its words and answers.
    final rest = child.getMaxIntrinsicHeight(constraints.maxWidth) - full;
    final between = (tall - _room - rest).clamp(0.0, full),
        top = (tall - rest - between).clamp(0.0, _room);
    if (apart != null) {
      invokeLayoutCallback<BoxConstraints>((_) => apart.given = between);
    }
    child.layout(
      BoxConstraints(
        minWidth: constraints.minWidth,
        maxWidth: constraints.maxWidth,
        maxHeight: tall - top,
      ),
      parentUsesSize: true,
    );
    (child.parentData! as BoxParentData).offset = Offset(0, top);
    size = constraints.constrain(
      Size(child.size.width, child.size.height + top),
    );
  }
}

// Measured on Apple's.
/// An alert's glass and what lies on it: a title, a message, perhaps a field, and its answers, as iOS lays them out.
///
/// It is 320 wide in the middle of the room the screen leaves (60 to 380 of 440, in the middle between the notch and the
/// home indicator). The title is 22 from the top and 30 from the sides, in the middle when there is no message; the message is 7 under it;
/// the answers are 20 under that and 16 from the sides and the foot, two side by side and three or more stacked, 8 apart.
///
/// [showGlassAlert] lays it over a page, dimmed, and takes it away when an answer is chosen; build it alone to put it in a route of your own.
///
/// ```dart
/// Navigator.of(context).push(
///   RawDialogRoute<void>(
///     pageBuilder: (context, _, _) => GlassAlert(
///       title: 'Delete this photo?',
///       message: 'It will be gone from all your devices.',
///       actions: [
///         GlassAlertAction(label: 'Cancel', cancel: true, onPressed: () => Navigator.pop(context)),
///         GlassAlertAction(label: 'Delete', isDestructiveAction: true, onPressed: () => photos.remove(photo)),
///       ],
///     ),
///   ),
/// );
/// ```
class GlassAlert extends StatelessWidget {
  /// Creates it.
  const GlassAlert({
    super.key,
    required this.title,
    this.message,
    this.content,
    this.onDontAskAgainChanged,
    this.dontAskAgainLabel,
    this.onHelp,
    required this.actions,
    this.brightness,
  });

  /// What it asks or tells. A screen reader hears it first, as a heading, and the alert is called by it.
  final String title;

  /// More about it, in grey.
  final String? message;

  // Measured on Apple's.
  /// What lies under the message, such as a field to type a name in: 16 under it and 15 from the sides (a field: 290 wide, 48 high).
  final Widget? content;

  // Apple's on a Mac: 22 from the side, 16 under the words or the field and 16 above the answers. An iPhone's and an iPad's are ours.
  /// Hears whether "Don't ask again" is ticked, each time that changes. With it the alert has that checkbox above its answers.
  ///
  /// It is clear as the alert opens, and the alert keeps the tick by itself. Keep it for later only once an answer is given, so that Cancel leaves
  /// everything as it was:
  ///
  /// ```dart
  /// var never = false;
  /// showGlassAlert(
  ///   context,
  ///   title: 'Delete this photograph?',
  ///   onDontAskAgainChanged: (ticked) => never = ticked,
  ///   actions: [
  ///     GlassAlertAction(label: 'Cancel', cancel: true, onPressed: () {}),
  ///     GlassAlertAction(
  ///       label: 'Delete',
  ///       isDestructiveAction: true,
  ///       onPressed: () {
  ///         if (never) settings.askBeforeDeleting = false;
  ///         delete();
  ///       },
  ///     ),
  ///   ],
  /// );
  /// ```
  final ValueChanged<bool>? onDontAskAgainChanged;

  /// Other words for that checkbox, as "Don't warn me about this list again". When null, "Don't ask again" in the app's language.
  final String? dontAskAgainLabel;

  // Apple's: 28 wide, 12 from the top and the side; the title keeps 58 from the side then.
  /// Opens help on what the alert asks. With it an alert with a Mac's sizes has a round question mark in its top corner, at the end of the line. An
  /// iPhone's and an iPad's alerts have none, so it isn't shown there.
  final VoidCallback? onHelp;

  /// Its answers, in any order: those that [GlassAlertAction.cancel] stand first in a row and last when stacked.
  final List<GlassAlertAction> actions;

  /// Light or dark glass; the platform's when null.
  final Brightness? brightness;

  // Apple's alert stacks three or more answers, even short ones; two share the row while they fit. ui_core's bar stacks them once the
  // widest no longer fits its share: three or more are made too wide to share it.
  static const _stack = 100.0;

  // From accessibility size 1 (28 points of body text for 17) the alert widens.
  static const _large = 28 / 17;

  // In the middle of the window whatever the keyboard of the page does, which goes; a field of its own takes it up above its keyboard.
  @override
  Widget build(BuildContext context) => OwnKeyboard(builder: _build);

  Widget _build(BuildContext context) {
    final cancel = [
          for (final a in actions)
            if (a.cancel) a,
        ],
        rest = [
          for (final a in actions)
            if (!a.cancel) a,
        ];
    // ui_core reads them dismissive first and stacks them from the last up: what is not Cancel keeps its order from the top.
    final order = actions.length > 2
        ? [...cancel, ...rest.reversed]
        : [...cancel, ...rest];
    final (shown: size, phone: size17) = _sizeAt(context);
    final measures = _Measures.of(context),
        desk = macSizesAt(context),
        help = desk ? onHelp : null,
        ticked = onDontAskAgainChanged,
        // What a click reaches of a Mac's checkbox is 24 high, 4 more than its words above and below them.
        spare = desk
            ? 4.0
            : 0.0,
        quiet =
            message == null &&
            content == null &&
            ticked == null &&
            help == null,
        large = size17 >= 17 * _large,
        room = (large ? measures.large : measures.wide) - 2 * measures.words;
    // Apple's on a Mac: where the title and the message take a line each and nothing else is under them, they stand in the middle; on an iPhone
    // and an iPad only a title without a message does.
    final middle = desk
        ? content == null &&
              ticked == null &&
              help == null &&
              _isLine(
                context,
                title,
                _titleStyle(context, _ink.at(0, 0), alone: quiet),
                room,
              ) &&
              (message == null ||
                  _isLine(context, message!, _messageStyle(context), room))
        : quiet;
    // At accessibility sizes it may reach the safe area's edges (62 to 922 of 956).
    final inset = EdgeInsets.symmetric(
      horizontal: large ? 19 : 16,
      vertical: large ? 0 : 24,
    );
    // Answers that would take more than half the height there is scroll with the words, as Apple's five do at accessibility size
    // 5; fewer stay put under the words while those scroll. Counted one line and one to a row each.
    final tall =
        MediaQuery.sizeOf(context).height -
        (MediaQuery.paddingOf(context) +
                MediaQuery.viewInsetsOf(context) +
                inset)
            .vertical;
    final answer = math.max(
      measures.answer,
      desk ? size * 16 / 13 + 12 : (1.115 + 2 * .6) * size + 3.2,
    );
    final together =
        measures.under +
            16 +
            order.length * (answer + measures.between) -
            measures.between >
        tall / 2;
    final apart = _Apart(),
        suggested =
            actions.where((a) => a.isDefaultAction).firstOrNull ??
            (desk
                ? actions
                      .where((a) => !a.isDestructiveAction && !a.cancel)
                      .firstOrNull
                : null);
    assert(
      actions.where((a) => a.isDefaultAction).length <= 1,
      'One answer at most is the one the alert suggests.',
    );
    final alert = TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) {
        // The answers in a bar of our own, ui_core's RawActionBar as RawAlertDialog lays them out, so that the keyboard starts where Apple's
        // does: in a field the alert holds, else on no answer until Tab reaches the first. On an iPhone none of the answers of Apple's alert
        // or dialog takes focus, with Full Keyboard Access on or off, and a field's caret is in it as the alert opens. Escape still cancels.
        final answers = Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            measures.under - (ticked == null ? 0 : spare),
            16,
            16,
          ),
          child: _Answers(
            child: RawActionBar(
              expanded: true,
              spacing: measures.between,
              overflowSpacing: measures.between,
              children: [
                for (final a in order)
                  _AnswerButton(
                    action: a,
                    onChosen: () => a.onPressed?.call(),
                    least: order.length > 2 ? _stack : 0,
                    filled: a == suggested,
                  ),
              ],
            ),
          ),
        );
        return RawAlertDialog(
          // A choice of actions may have none.
          title: title.isEmpty ? null : title,
          titleBuilder: (context, title) => Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              measures.words,
              measures.top,
              help == null ? measures.words : 58,
              0,
            ),
            child: Text(
              title,
              textAlign: middle ? TextAlign.center : TextAlign.start,
              style: _titleStyle(
                context,
                (desk ? pageInk(context) : _ink).at(dark, strong),
                alone: quiet,
              ),
            ),
          ),
          content: quiet && !together
              ? null
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (message case final message?) ...[
                      _ApartBox(height: _apart(size17), link: apart),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          measures.words,
                          title.isEmpty ? measures.top : measures.apart,
                          measures.words,
                          0,
                        ),
                        child: _Message(message, middle: middle),
                      ),
                    ],
                    if (content case final content?)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(15, 16, 15, 0),
                        child: _FieldFirst(child: content),
                      ),
                    if (ticked != null)
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          measures.words,
                          16 - spare,
                          measures.words,
                          0,
                        ),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: _DontAsk(
                            label:
                                dontAskAgainLabel ??
                                BuiltInWords.of(context).dontAskAgain,
                            onChanged: ticked,
                          ),
                        ),
                      ),
                    if (together) answers,
                  ],
                ),
          actions: [
            if (!together)
              for (final a in order)
                RawDialogAction(
                  label: a.label,
                  onPressed: a.onPressed,
                  isDestructiveAction: a.isDestructiveAction,
                ),
          ],
          actionBuilder: (context, action, details) => const SizedBox.shrink(),
          actionsBuilder: (context, details, _) => answers,
          frameBuilder: (context, details, child) => _Grows(
            child: GlassPanel(
              thin: 1,
              child: Glass(
                shape: measures.shape,
                brightness: brightness,
                touch: fingerTouch,
                child: _withHelp(
                  help,
                  _Room(room: _room(size17), apart: apart, child: child),
                ),
              ),
            ),
          ),
          insetPadding: inset,
          // Always 320, a title alone too; narrower only where the screen is. With text at an accessibility size it widens to 402, 19 from
          // the sides of a phone's screen (two of Apple's at accessibility size 2, set for the whole system).
          constraints: BoxConstraints.tightFor(
            width: large ? measures.large : measures.wide,
          ),
        );
      },
    );
    final choose = suggested?.onPressed;
    // Space presses the answer the keyboard is on.
    return choose == null && !desk
        ? alert
        : ReturnPresses(press: choose, only: desk, name: title, child: alert);
  }
}

// [alert] with [help]'s button in its corner, which Tab comes to after all that the alert asks (ours: AppKit's order wasn't to be had).
Widget _withHelp(VoidCallback? help, Widget alert) => help == null
    ? alert
    : FocusTraversalGroup(
        policy: OrderedTraversalPolicy(requestFocusCallback: rawFocusInView),
        child: Stack(
          // As wide as the alert, however short its words are.
          fit: StackFit.passthrough,
          children: [
            FocusTraversalOrder(
              order: const NumericFocusOrder(0),
              child: FocusTraversalGroup(child: alert),
            ),
            PositionedDirectional(
              top: 12,
              end: 12,
              child: FocusTraversalOrder(
                order: const NumericFocusOrder(1),
                child: _Help(onPressed: help),
              ),
            ),
          ],
        ),
      );

// An alert's checkbox, which keeps its tick: nobody builds an alert that showGlassAlert shows anew.
class _DontAsk extends StatefulWidget {
  const _DontAsk({required this.label, required this.onChanged});

  final String label;
  final ValueChanged<bool> onChanged;

  @override
  State<_DontAsk> createState() => _DontAskState();
}

class _DontAskState extends State<_DontAsk> {
  bool _ticked = false;

  @override
  Widget build(BuildContext context) => GlassCheckbox(
    value: _ticked,
    label: Text(widget.label),
    onChanged: (ticked) {
      setState(() => _ticked = ticked);
      widget.onChanged(ticked);
    },
  );
}

// The round question mark in the corner of a Mac's alert, filled as its answers are.
class _Help extends StatelessWidget {
  const _Help({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => RawButton(
    semanticLabel: BuiltInWords.of(context).help,
    onPressed: onPressed,
    builder: (context, states, _) => TonesChange(
      brightness: null,
      builder: (context, dark, strong) => TweenAnimationBuilder<double>(
        tween: Tween(end: _Answer.fillOf(context, states)),
        duration: Moves.of(context) == Moves.none
            ? Duration.zero
            : const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        builder: (context, a, child) => CustomPaint(
          painter: _AnswerFill(
            Color.lerp(
              const Color(0xFF000000),
              const Color(0xFFFFFFFF),
              dark,
            )!.withValues(alpha: a),
            null,
          ),
          child: child,
        ),
        child: Ring(
          shown: states.contains(WidgetState.focused),
          shape: const GlassShape.capsule(),
          child: SizedBox.square(
            dimension: 28,
            child: Center(
              child: ExcludeSemantics(
                child: Text(
                  '?',
                  textScaler: TextScaler.noScaling,
                  style:
                      _answerStyle(
                        context,
                        pageInk(context).at(dark, strong),
                      ).copyWith(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w400,
                        height: 1,
                      ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

// A field in an alert has the keyboard as the alert opens, as Apple's has, whether or not it asks for it (EditableText.autofocus). One that
// asks goes before.
class _FieldFirst extends StatefulWidget {
  const _FieldFirst({required this.child});

  final Widget child;

  @override
  State<_FieldFirst> createState() => _FieldFirstState();
}

class _FieldFirstState extends State<_FieldFirst> {
  final _node = FocusNode(
    debugLabel: 'GlassAlert content',
    canRequestFocus: false,
    skipTraversal: true,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !(ModalRoute.isCurrentOf(context) ?? true)) return;
      FocusManager.instance.applyFocusChangesIfNeeded();
      if (_node.hasFocus) return;
      final first = firstField(_node);
      if (first == null) return;
      first.requestFocus();
      FocusManager.instance.applyFocusChangesIfNeeded();
    });
  }

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Focus(focusNode: _node, child: widget.child);
}

// Measured on Apple's.
/// Shows an alert over the page, in the middle of the screen; an answer puts it away and runs as it goes.
///
/// The page dims as it comes (white to 204; in the dark to half), and the alert comes with it, larger and settling: from 1.16 times its
/// size to its own in about .2 s, as Apple's does. Chosen, it fades where it is as the page brightens, in about .15 s. A tap beside
/// it does nothing. Escape chooses the answer that [GlassAlertAction.cancel]s. Without one, Escape closes the alert only if no answer
/// is enabled. Android's back chooses that answer too, or closes the alert when there is none. Focus
/// starts in a field the alert holds, else on no answer, as on an iPhone: Tab reaches the first. A screen reader hears an alert called by
/// [title].
///
/// It is laid in the [Navigator] of [context], or in the outermost one where that is in a [Navigator] under a tab bar or the like; the future ends
/// as the alert starts to go, with the chosen answer's [GlassAlertAction.value], or null where it closed without one.
///
/// [content] lies under the message, such as a field to type a name in. [brightness] is light or dark glass; the platform's when null.
/// [onDontAskAgainChanged], [dontAskAgainLabel] and [onHelp] are [GlassAlert]'s; help leaves the alert open.
///
/// ```dart
/// showGlassAlert(
///   context,
///   title: 'Delete this photograph?',
///   message: 'It is removed from every album on all your devices.',
///   actions: [
///     GlassAlertAction(label: 'Cancel', cancel: true, onPressed: () {}),
///     GlassAlertAction(label: 'Delete', isDestructiveAction: true, onPressed: delete),
///   ],
/// );
/// ```
Future<Object?> showGlassAlert(
  BuildContext context, {
  required String title,
  String? message,
  Widget? content,
  ValueChanged<bool>? onDontAskAgainChanged,
  String? dontAskAgainLabel,
  VoidCallback? onHelp,
  required List<GlassAlertAction> actions,
  Brightness? brightness,
}) async {
  GlassAlertAction? chosen;
  final (navigator, route) = _alertRoute(
    context,
    title: title,
    brightness: brightness,
    escapes:
        actions.any((a) => a.cancel) ||
        actions.every((a) => a.onPressed == null),
    alert: (close) => GlassAlert(
      title: title,
      message: message,
      content: content,
      onDontAskAgainChanged: onDontAskAgainChanged,
      dontAskAgainLabel: dontAskAgainLabel,
      onHelp: onHelp,
      brightness: brightness,
      actions: _closing(actions, (a) {
        chosen = a;
        close();
      }),
    ),
  );
  await navigator.push(route);
  final answer = chosen ?? actions.where((a) => a.cancel).firstOrNull;
  answer?.onPressed?.call();
  return answer?.value;
}

// The route that shows [alert] over the page of [context], and the navigator it goes in; [alert] is given what puts it away.
(NavigatorState, RawModalDialogRoute<void>) _alertRoute(
  BuildContext context, {
  required String? title,
  required Brightness? brightness,
  bool escapes = true, // whether Escape closes it
  required Widget Function(VoidCallback close) alert,
}) {
  final (navigator, look) = navigatorOver(context);
  // The tint under it greys while it comes and is there, and comes back as it starts to go.
  final dim = TintDimScope.maybeOf(context);
  return (
    navigator,
    RawModalDialogRoute<void>(
      isAlert: true,
      // In a folding phone held like a book Apple's stands in the trailing half, where the phone goes on once it is closed; half open on a
      // table in the upper one.
      anchorPoint: switch (Directionality.of(context)) {
        TextDirection.ltr => const Offset(double.maxFinite, 0),
        TextDirection.rtl => Offset.zero,
      },
      semanticLabel: title,
      closeOnEscape: escapes,
      // Painted by itself: Flutter's own barrier eases its colour, which the spring already does.
      barrierBuilder: (context, animation) =>
          look(PageDim(animation: animation, brightness: brightness)),
      motion: _comes,
      closeMotion: _goes,
      builder: (context, details) => look(
        TintWhile(
          dim: dim,
          animation: details.animation,
          child: _Shown(
            animation: details.animation,
            child: AskedJustNow(
              waits: settlesIn(context),
              child: alert(details.close),
            ),
          ),
        ),
      ),
    ),
  );
}

// [actions] as an alert on a route has them: chosen, each tells [choose], and runs once the alert starts to go.
List<GlassAlertAction> _closing(
  List<GlassAlertAction> actions,
  ValueChanged<GlassAlertAction> choose,
) => [
  for (final a in actions)
    GlassAlertAction(
      label: a.label,
      isDestructiveAction: a.isDestructiveAction,
      cancel: a.cancel,
      isDefaultAction: a.isDefaultAction,
      onPressed: a.onPressed == null ? null : () => choose(a),
    ),
];

// Apple's alert, frame by frame (the panel's edges on a row clear of words, the title's ink against the panel for how much of it shows).
// Opening, the page dims along a critically damped spring of about 25 a second; the panel comes with it from 1.16 of its size, faint: 362
// wide and a third there at 34 ms, 346 and two thirds at 67, 330 at 117, 325 at 150, 320 by 217. Closing, the dim goes back on a spring of
// about 27 a second (half way at 92 ms, gone by 300) and the panel fades where it is, a little behind the dim: two thirds there at 50 ms, a
// quarter at 117.
const _comes = RawMotion.spring(dampingRatio: 1, stiffness: 600);
const _goes = RawMotion.spring(dampingRatio: 1, stiffness: 730);

// It fades as it comes and goes, and tells the panel in it how far it has come.
class _Shown extends StatelessWidget {
  const _Shown({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    builder: (context, child) {
      final t = animation.value.clamp(0.0, 1.0);
      return Opacity(
        opacity: _going(animation)
            ? math.pow(t, .8).toDouble()
            : 1 - (1 - t) * (1 - t),
        child: child,
      );
    },
    child: _Coming(animation: animation, child: child),
  );
}

bool _going(Animation<double> animation) =>
    animation.status == AnimationStatus.reverse ||
    animation.status == AnimationStatus.dismissed;

class _Coming extends InheritedWidget {
  const _Coming({required this.animation, required super.child});

  final Animation<double> animation;

  @override
  bool updateShouldNotify(_Coming old) => animation != old.animation;
}

// The panel, larger as it comes, round its own middle.
class _Grows extends StatelessWidget {
  const _Grows({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final animation = context
        .dependOnInheritedWidgetOfExactType<_Coming>()
        ?.animation;
    if (animation == null) return child;
    final moves = Moves.of(context) == Moves.all;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) => Transform.scale(
        scale: _going(animation) || !moves
            ? 1
            : 1 + .164 * (1 - animation.value.clamp(0.0, 1.0)),
        child: child,
      ),
      child: child,
    );
  }
}

// Measured on Apple's.
/// A question about what was just tapped, with answers, on glass that comes out of [child] and points at it, as iOS shows a confirmation
/// dialog on a phone. From a button in a [GlassNavigationBar] or a [GlassToolbar] it grows out of the button's own glass instead, as a menu
/// does, and lies over it.
///
/// It is 240 wide, and 288 on an iPad: the title 22 from the top and 30 from the sides, the message 7 under it, the answers 20
/// under that (16 from the top when there is neither; a title alone is in the middle), 16 from the sides and the foot, 48 high and 8 apart,
/// one to a line. It comes and goes as a [GlassPopover] does, and so do the keyboard and a screen reader in it. The answer that
/// [GlassAlertAction.cancel]s is not shown: a tap beside it, Escape or the system's back put it away and run that one.
///
/// With a Mac's sizes it is an alert in the middle of the window, as a Mac's is, wherever [child] stands. Cancel is always there: yours, with its own
/// words, or one in the app's language when [actions] has none; beside a single action, and under several. For actions on one thing of the page,
/// shown where that thing is, use a [GlassMenu] or a [GlassContextMenu].
///
/// With a Mac's sizes Return chooses an answer too: see [GlassAlertAction.isDefaultAction].
///
/// ```dart
/// GlassConfirmationDialog(
///   open: asking,
///   onOpenChanged: (open) => setState(() => asking = open),
///   title: 'Delete this photo?',
///   actions: [
///     GlassAlertAction(label: 'Delete Photo', isDestructiveAction: true, onPressed: () => photos.remove(photo)),
///     GlassAlertAction(label: 'Cancel', cancel: true, onPressed: () {}),
///   ],
///   child: GlassButton(onPressed: () => setState(() => asking = true), child: const Icon(Symbols.delete)),
/// )
/// ```
class GlassConfirmationDialog extends StatelessWidget {
  /// Creates it.
  const GlassConfirmationDialog({
    super.key,
    required this.open,
    this.onOpenChanged,
    this.title,
    this.message,
    required this.actions,
    this.brightness,
    required this.child,
  });

  /// Whether it is there.
  final bool open;

  /// Asks to open or close it; an answer, a tap beside it, Escape or the system's back close it.
  final ValueChanged<bool>? onOpenChanged;

  /// What it asks, in bold; none when null.
  final String? title;

  /// More about it, in grey.
  final String? message;

  /// Its answers, from the top.
  final List<GlassAlertAction> actions;

  /// Light or dark glass; the platform's when null.
  final Brightness? brightness;

  /// What it comes out of: the button that asked.
  final Widget child;

  void _close() => onOpenChanged?.call(false);

  // Opened by a key it starts on its first answer that isn't red, or on none: Return twice deletes nothing. Ours on purpose.
  static Widget _started(GlassAlertAction action, Widget answer) =>
      action.isDestructiveAction ? NeverFirst(child: answer) : answer;

  GlassAlertAction? get _cancel => actions.where((a) => a.cancel).firstOrNull;

  @override
  Widget build(BuildContext context) =>
      // An alert is a page of a navigator; in an app without one it is a popover there too.
      macSizesAt(context) && Navigator.maybeOf(context) != null
      ? _Asked(asks: this)
      : _popover(context);

  Widget _popover(BuildContext context) => GlassPopover.internal(
    open: open,
    onOpenChanged: (open) {
      onOpenChanged?.call(open);
      if (!open) _cancel?.onPressed?.call();
    },
    shape: _Measures.of(context).shape,
    brightness: brightness,
    // Apple's: 10 from the side of the screen, where the button that asked is near it.
    margin: 10,
    semanticLabel: title,
    flows: true,
    content: (context) => TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) {
        final measures = _Measures.of(context),
            beside = 2 * measures.words,
            usual = wideMenus(context) && !macSizesAt(context) ? 288.0 : 240.0,
            shown = [
              for (final a in actions)
                if (!a.cancel) a,
            ];
        // As wide as that while every word fits its line; else as wide as an alert at accessibility sizes, 19 from the sides of the screen, so
        // that words stay whole (402, as "Duplicate" no longer fits). Apple's keeps 240 for its title's long words and hyphenates them
        // ("pho-tographs"); Flutter does not hyphenate.
        final ink = _ink.at(dark, strong);
        final wide =
            (title != null &&
                _widestWord(
                      context,
                      title!,
                      _titleStyle(context, ink, alone: message == null),
                    ) >
                    usual - beside) ||
            (message != null &&
                _widestWord(context, message!, _messageStyle(context, ink)) >
                    usual - beside) ||
            shown.any(
              (a) =>
                  _widestWord(context, a.label, _answerStyle(context, ink)) >
                  usual - 64,
            );
        return SizedBox(
          width: wide
              ? math.min(measures.large, MediaQuery.sizeOf(context).width - 38)
              : usual,
          // When it is taller than the screen leaves, all of it scrolls.
          child: _Room(
            room: _dialogRoom(_sizeAt(context).phone),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (title case final title?)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        measures.words,
                        measures.top + .3,
                        measures.words,
                        0,
                      ),
                      child: Semantics(
                        container: true,
                        header: true,
                        child: Text(
                          title,
                          textAlign: message == null
                              ? TextAlign.center
                              : TextAlign.start,
                          style: _titleStyle(
                            context,
                            _ink.at(dark, strong),
                            alone: message == null,
                          ),
                        ),
                      ),
                    ),
                  if (message case final message?)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        measures.words,
                        title == null
                            ? measures.top + .2
                            : measures.apart + .25,
                        measures.words,
                        0,
                      ),
                      child: _Message(message),
                    ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      title == null && message == null ? 16 : measures.under,
                      16,
                      16,
                    ),
                    child: AskedJustNow(
                      open: open,
                      waits: settlesIn(context),
                      child: _Answers(
                        child: Column(
                          spacing: measures.between,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final a in shown)
                              _started(
                                a,
                                _AnswerButton(
                                  action: a,
                                  pad: .43,
                                  onChosen: () {
                                    _close();
                                    a.onPressed?.call();
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
    child: child,
  );
}

// A choice of actions with a Mac's sizes: an alert in the middle of the window, as SwiftUI shows its confirmationDialog on macOS 27.3, with a
// Cancel whether the app gives one or not, beside a single action and under several. SwiftUI's has room for four buttons and leaves out what is
// more, its Cancel too; ours has them all.
class _Asked extends StatefulWidget {
  const _Asked({required this.asks});

  final GlassConfirmationDialog asks;

  @override
  State<_Asked> createState() => _AskedState();
}

class _AskedState extends State<_Asked> {
  late final _asks = ValueNotifier(widget.asks);
  Route<void>? _route;

  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(_Asked old) {
    super.didUpdateWidget(old);
    _follow();
  }

  @override
  void dispose() {
    final route = _route;
    _route = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _take(route);
      _asks.dispose();
    });
    super.dispose();
  }

  // A route can't be pushed or changed while the page is being built.
  void _follow() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    final asks = _asks.value = widget.asks;
    if (asks.open && _route == null) {
      unawaited(_ask());
    } else if (!asks.open && _route != null) {
      final route = _route;
      _route = null;
      _take(route);
    }
  });

  static void _take(Route<void>? route) {
    if (route == null || !route.isActive) return;
    route.isCurrent
        ? route.navigator?.pop()
        : route.navigator?.removeRoute(route);
  }

  Future<void> _ask() async {
    GlassAlertAction? chosen;
    final (navigator, route) = _alertRoute(
      context,
      title: widget.asks.title,
      brightness: widget.asks.brightness,
      alert: (close) => ValueListenableBuilder(
        valueListenable: _asks,
        builder: (context, asks, _) => GlassAlert(
          title: asks.title ?? '',
          message: asks.message,
          brightness: asks.brightness,
          actions: _closing(
            [
              ...asks.actions,
              if (asks._cancel == null)
                GlassAlertAction(
                  label: RawWidgetsLocalizations.of(context).cancelButtonLabel,
                  cancel: true,
                  onPressed: () {},
                ),
            ],
            (a) {
              chosen = a;
              close();
            },
          ),
        ),
      ),
    );
    _route = route;
    await navigator.push(route);
    // The app has put it away by itself.
    if (_route != route) return;
    _route = null;
    final asks = _asks.value;
    asks._close();
    (chosen ?? asks._cancel)?.onPressed?.call();
    if (mounted) _follow();
  }

  @override
  Widget build(BuildContext context) => widget.asks.child;
}

// ---------------------------------------------------------------------------------------------------------------------------------------
// The banner. Apple draws none in glass, so it has none (a design of our own).

const _bannerInk = Tones(
  Color(0xFF000000),
  Color(0xFFFFFFFF),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
);

/// A notice at the top of a page, under its bar, as part of the page: an [icon], a [message], perhaps an action and a close button, on a
/// quiet wash of the accent. No glass: it is the page's own news. It moves what is under it down as it comes, and up again as it goes.
///
/// While [visible] it is there; it grows in from nothing in about .28 s as it fades in, and fades before the page closes up again; with less
/// motion it fades in its place and the page moves at once. A screen reader hears its message as it comes.
///
/// ```dart
/// GlassBanner(
///   visible: update != null,
///   icon: const Icon(Symbols.download),
///   message: const Text('A new version of Places is ready.'),
///   actionLabel: const Text('Update'),
///   onAction: install,
///   onClose: () => setState(() => update = null),
/// )
/// ```
class GlassBanner extends StatelessWidget {
  /// Creates a banner of [message].
  const GlassBanner({
    super.key,
    this.visible = true,
    this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.onClose,
    this.margin = const EdgeInsets.fromLTRB(16, 4, 16, 8),
    this.brightness,
  });

  /// Whether it is there.
  final bool visible;

  /// A picture before the message, 22 points in the accent (17 with a Mac's sizes).
  final Widget? icon;

  /// What it says, in 15 points (13).
  final Widget message;

  /// The words of its one action, after the message in the accent; no action when null.
  final Widget? actionLabel;

  /// Called when its action is chosen.
  final VoidCallback? onAction;

  /// Called by its close button; it has none when null.
  final VoidCallback? onClose;

  /// The room round it: 16 points at the sides, as the page's words have.
  final EdgeInsetsGeometry margin;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    final body = visible
        ? _body(context)
        : const SizedBox(width: double.infinity);
    final moves = Moves.of(context);
    if (moves == Moves.none) return body;
    // It fades in as it grows, so that no line of it is seen cut by its edge; going, it fades and then the page closes up. With less motion
    // nothing grows: it fades in its place, and the page moves at once.
    final faded = AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      layoutBuilder: (current, previous) => Stack(
        alignment: AlignmentDirectional.topStart,
        children: [...previous, ?current],
      ),
      child: KeyedSubtree(key: ValueKey(visible), child: body),
    );
    if (moves == Moves.calm) return faded;
    return AnimatedSize(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      alignment: AlignmentDirectional.topStart,
      child: faded,
    );
  }

  Widget _body(BuildContext context) => TonesChange(
    brightness: brightness,
    builder: (context, dark, strong) {
      final ink = _bannerInk.at(dark, strong),
          accent = accentTone(context, dark, strong),
          words = RawWidgetsLocalizations.of(context);
      // With more contrast the action's words go a quarter of the way to the ink, to read well on the deeper wash.
      final act = Color.lerp(accent, ink, .25 * strong)!;
      final wash = accent.withValues(
        alpha: lerpDouble(
          lerpDouble(.1, .24, dark),
          lerpDouble(.16, .32, dark),
          strong,
        ),
      );
      final icon = this.icon,
          label = actionLabel,
          close = onClose,
          scaler = MediaQuery.textScalerOf(context),
          big = scaler.scale(17) >= 28,
          desk = macSizesAt(context),
          sizes = Sizes.of(context);
      // The glyphs grow with the text, to half again their size.
      double glyph(double size) => math.min(scaler.scale(size), size * 1.5);
      final action = label == null
          ? null
          : PlainPress(
              onPressed: onAction,
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  fontSize: sizes.words,
                  fontWeight: FontWeight.w600,
                  color: onAction == null ? offWordsAt(dark, strong) : act,
                  decoration: TextDecoration.none,
                ),
                child: label,
              ),
            );
      final under = big && action != null;
      return Padding(
        padding: margin,
        child: Semantics(
          container: true,
          liveRegion: true,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: wash,
              shape: GlassRoundedSuperellipseBorder(
                borderRadius: BorderRadius.circular(desk ? sizes.corner : 14),
              ),
            ),
            child: Padding(
              // At the accessibility sizes the action has a line of its own, under the message, its words under the message's: its
              // button stands 6 points toward the start, inside the room the column takes.
              padding: EdgeInsetsDirectional.fromSTEB(
                icon == null && under ? 8 : (desk ? 12 : 14),
                desk ? 5 : 8,
                6,
                desk ? 5 : 8,
              ),
              child: Row(
                crossAxisAlignment: big
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Padding(
                      padding: EdgeInsets.only(top: big ? 4 : 0),
                      child: IconTheme.merge(
                        data: IconThemeData(
                          size: glyph(desk ? 17 : 22),
                          color: accent,
                        ),
                        child: ExcludeSemantics(child: icon),
                      ),
                    ),
                    SizedBox(width: under ? 6 : (desk ? 8 : 12)),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsetsDirectional.only(
                            top: 4,
                            bottom: 4,
                            start: under ? 6 : 0,
                          ),
                          child: DefaultTextStyle.merge(
                            style: TextStyle(
                              fontSize: sizes.words,
                              height: desk ? macLineHeight : 20 / 15,
                              leadingDistribution: TextLeadingDistribution.even,
                              color: ink,
                              decoration: TextDecoration.none,
                            ),
                            child: message,
                          ),
                        ),
                        ?under ? action : null,
                      ],
                    ),
                  ),
                  if (!big && action != null) action,
                  if (close != null)
                    PlainPress(
                      onPressed: close,
                      semanticLabel: words.closeButtonLabel,
                      radius: 14,
                      padding: const EdgeInsets.all(6),
                      child: CustomPaint(
                        size: Size.square(glyph(desk ? 13 : 16)),
                        painter: _Cross(ink.withValues(alpha: .5)),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

// A close button's cross: two strokes of 1.6 corner to corner, 3 in from the edges of its box.
class _Cross extends CustomPainter {
  const _Cross(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final r = (Offset.zero & size).deflate(3);
    canvas
      ..drawLine(r.topLeft, r.bottomRight, paint)
      ..drawLine(r.topRight, r.bottomLeft, paint);
  }

  @override
  bool shouldRepaint(_Cross old) => old.color != color;
}
