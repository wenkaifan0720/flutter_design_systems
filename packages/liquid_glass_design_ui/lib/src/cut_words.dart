import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'over_all.dart' show maybeOverlayOver, sameLook;
import 'sizes.dart' show GlassSizes;
import 'tooltip.dart' show GlassTooltip, TipPlate;

// What AppKit leaves on either side of the words, asked of its text field.
const double _side = 2;
const double _margin = 4;

/// Words on one line that may be cut off. With a Mac's sizes a pointer that rests on them brings all of them, in their place and their letters,
/// as in a Mac's lists and column headings. Not where a tooltip tells of them already.
///
/// Until a pointer rests nothing is measured: whether the words were cut the layout has found out anyway.
class CutWords extends StatefulWidget {
  /// Creates it round the words in [child], a [Text] or something that holds one.
  const CutWords({super.key, this.spacing, required this.child});

  /// How far apart the letters stand where all of them have room, if the cut ones are set closer.
  final double? spacing;

  /// The words.
  final Widget child;

  @override
  State<CutWords> createState() => _CutWordsState();
}

class _CutWordsState extends State<CutWords> {
  // While a pointer is on the words, and the one before it while that fades.
  _Rest? _rest, _old;

  void _comes(PointerEvent e) {
    if (_rest case final rest?) {
      rest
        ..at = e.position
        ..over = true;
      return;
    }
    final open = _Rest.open;
    // On words that are shown whole over these.
    if (open != null && open.holds(e.position)) return;
    final next = open?.shows ?? false;
    open?.end();
    _rest = _Rest(this, e.position);
    // A drag is no rest.
    if (e.down) {
      _rest!.stop();
    } else if (next) {
      _rest!.look();
    }
  }

  void _leaves(PointerExitEvent e) {
    final rest = _rest;
    if (rest == null) return;
    rest.over = false;
    // One that hasn't moved had the words taken from under it.
    if (e.position == rest.at || !rest.holds(e.position)) rest.end();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!GlassSizes.isDesktopOf(context)) _rest?.end(atOnce: true);
  }

  @override
  void dispose() {
    _rest?.end(atOnce: true);
    _old?.end(atOnce: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final desk = GlassSizes.isDesktopOf(context);
    return MouseRegion(
      // Where the words take a pointer, and no further.
      hitTestBehavior: HitTestBehavior.deferToChild,
      onEnter: desk ? _comes : null,
      onHover: desk ? _comes : null,
      onExit: desk ? _leaves : null,
      child: widget.child,
    );
  }
}

// One rest of the pointer on the words of [_words], until it has left them and what came over them.
class _Rest {
  _Rest(this._words, this.at) {
    open = this;
    _wait = Timer(GlassTooltip.wait, look);
    GestureBinding.instance.pointerRouter.addGlobalRoute(_follow);
  }

  // There is one pointer.
  static _Rest? open;

  final _CutWordsState _words;

  // Where the pointer is in the window, and whether that is on the words.
  Offset at;
  bool over = true;

  Timer? _wait;
  OverlayEntry? _entry;
  final _plate = GlobalKey(debugLabel: 'CutWords'),
      _fade = GlobalKey<_FadeState>();

  bool get shows => _entry != null && open == this;

  // Whether the whole words lie at [place] in the window.
  bool holds(Offset place) {
    final box = _plate.currentContext?.findRenderObject();
    return box is RenderBox &&
        box.hasSize &&
        MatrixUtils.transformRect(
          box.getTransformTo(null),
          Offset.zero & box.size,
        ).contains(place);
  }

  // Nothing more comes before the pointer has left.
  void stop() {
    _wait?.cancel();
    _hide();
  }

  void _follow(PointerEvent e) {
    if (e is PointerDownEvent) return stop();
    if (e is PointerSignalEvent ||
        e is PointerPanZoomStartEvent ||
        e is PointerRemovedEvent ||
        e is PointerHoverEvent && !over && !holds(e.position)) {
      end();
    }
  }

  KeyEventResult _key(KeyEvent e) {
    if (e is! KeyDownEvent || e.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    stop();
    return KeyEventResult.handled;
  }

  void look() {
    _wait?.cancel();
    final context = _words.context,
        box = context.findRenderObject()! as RenderBox,
        found = BoxHitTestResult(),
        overlay = maybeOverlayOver(context);
    box.hitTest(found, position: box.globalToLocal(at));
    final words = found.path
        .map((entry) => entry.target)
        .whereType<RenderParagraph>()
        .where(_cut)
        .firstOrNull;
    final room = overlay?.context.findRenderObject();
    if (words == null || room == null || _told(context as Element, words)) {
      // The pointer may go on to others.
      return end();
    }
    Offset place() =>
        MatrixUtils.transformPoint(words.getTransformTo(room), Offset.zero);
    final here = place(), text = words.text;
    final first = words
        .getBoxesForSelection(
          TextSelection(
            baseOffset: 0,
            extentOffset: text.toPlainText().characters.first.length,
          ),
        )
        .firstOrNull;
    final look = sameLook(context, overlay!.context);
    _entry = OverlayEntry(
      builder: (_) => look(
        IgnorePointer(
          child: ExcludeSemantics(
            child: Builder(
              builder: (context) => CustomSingleChildLayout(
                delegate: _Over(
                  first: here + Offset(first?.start ?? 0, 0),
                  rtl: first?.direction == TextDirection.rtl,
                  safe: MediaQuery.paddingOf(context),
                ),
                child: _Fade(
                  key: _fade,
                  onGone: _remove,
                  child: TipPlate(
                    key: _plate,
                    side: _side,
                    builder: (context, ink) => RichText(
                      text: _inked(text, ink, _words.widget.spacing),
                      textDirection: words.textDirection,
                      textScaler: words.textScaler,
                      textWidthBasis: TextWidthBasis.longestLine,
                      textHeightBehavior: words.textHeightBehavior,
                      strutStyle: words.strutStyle,
                      locale: words.locale,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    overlay.insert(_entry!);
    FocusManager.instance.addEarlyKeyEventHandler(_key);
    // Gone as the words move under it, others come in their place or they have room.
    void watch(Duration _) {
      if (!shows) return;
      if (!words.attached ||
          words.text.compareTo(text) == RenderComparison.layout ||
          place() != here ||
          !_cut(words)) {
        end(atOnce: true);
      } else {
        WidgetsBinding.instance.addPostFrameCallback(watch);
      }
    }

    WidgetsBinding.instance.addPostFrameCallback(watch);
  }

  // Whether the layout has cut words that were to stand on one line.
  static bool _cut(RenderParagraph words) =>
      words.maxLines == 1 &&
      (words.didExceedMaxLines ||
          !words.softWrap &&
              words.getMaxIntrinsicWidth(double.infinity) >
                  words.size.width + .5) &&
      // A picture among them can't be there twice.
      words.text.visitChildren((span) => span is! PlaceholderSpan);

  // Whether a tooltip lies round the words, the app's or another part's: between them and [context], or round that. One round a button that has
  // opened what they stand on isn't: that lies in another place.
  static bool _told(Element context, RenderParagraph words) {
    final round = <RenderObject>{
      for (RenderObject? up = words; up != null; up = up.parent) up,
    };
    bool tells(Element e) =>
        e.widget is RawTooltip && round.contains(e.renderObject);
    var told = false;
    void below(Element e) {
      if (told |= tells(e)) return;
      e.visitChildren(below);
    }

    context.visitAncestorElements((e) => !(told |= tells(e)));
    if (!told) context.visitChildren(below);
    return told;
  }

  // The words in the colour that a tooltip has them, whatever they lie on. What has a colour of its own among them keeps it.
  static InlineSpan _inked(InlineSpan text, Color ink, double? spacing) =>
      text is TextSpan
      ? TextSpan(
          text: text.text,
          style: (text.style ?? const TextStyle()).copyWith(
            color: ink,
            letterSpacing: spacing,
          ),
          locale: text.locale,
          children: text.children,
        )
      : text;

  void end({bool atOnce = false}) {
    if (open == this) {
      open = null;
      _wait?.cancel();
      GestureBinding.instance.pointerRouter.removeGlobalRoute(_follow);
    }
    if (_words._rest == this) _words._rest = null;
    atOnce ? _remove() : _hide();
  }

  void _hide() {
    if (_entry == null) return;
    FocusManager.instance.removeEarlyKeyEventHandler(_key);
    final fade = _fade.currentState;
    if (fade == null) return _remove();
    if (_words._old != this) {
      _words._old?._remove();
      _words._old = this;
    }
    fade.go();
  }

  void _remove() {
    if (_words._old == this) _words._old = null;
    if (_entry == null) return;
    FocusManager.instance.removeEarlyKeyEventHandler(_key);
    _entry!
      ..remove()
      ..dispose();
    _entry = null;
  }
}

// As a tooltip comes and goes.
class _Fade extends StatefulWidget {
  const _Fade({super.key, required this.onGone, required this.child});

  final VoidCallback onGone;
  final Widget child;

  @override
  State<_Fade> createState() => _FadeState();
}

class _FadeState extends State<_Fade> with SingleTickerProviderStateMixin {
  late final _there = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 100),
  )..forward();

  void go() => _there.reverse().whenComplete(widget.onGone);

  @override
  void dispose() {
    _there.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: _there, child: widget.child);
}

// The words with their first letter on the first letter of the cut ones, and inside the window.
class _Over extends SingleChildLayoutDelegate {
  const _Over({required this.first, required this.rtl, required this.safe});

  // The upper corner of the first letter where the words begin.
  final Offset first;
  final bool rtl;
  final EdgeInsets safe;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen().deflate(safe + const EdgeInsets.all(_margin));

  @override
  Offset getPositionForChild(Size size, Size child) {
    final x = rtl ? first.dx + _side - child.width : first.dx - _side,
        y = first.dy - TipPlate.over;
    double inside(double at, double low, double high) =>
        math.max(low, math.min(at, high));
    return Offset(
      inside(
        x,
        safe.left + _margin,
        size.width - safe.right - _margin - child.width,
      ),
      inside(
        y,
        safe.top + _margin,
        size.height - safe.bottom - _margin - child.height,
      ),
    );
  }

  @override
  bool shouldRelayout(_Over old) =>
      first != old.first || rtl != old.rtl || safe != old.safe;
}
