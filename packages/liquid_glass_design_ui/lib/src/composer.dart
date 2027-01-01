import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawButton,
        RawTapTargetPadding,
        RawTapTargets,
        RawWidgetsLocalizations,
        rawReduceMotionOf;

import 'bar.dart' show GlassBarPlace;
import 'built_in_words.dart';
import 'button.dart';
import 'faint.dart';
import 'fields.dart' show ComposerField, GlassTextField, GlassTextFieldStyle;
import 'glass.dart';
import 'margin.dart';
import 'ring.dart';
import 'sizes.dart';
import 'tones.dart';
import 'squircle.dart';

/// Where a message is written, at the foot of a conversation, as Messages' is: a round glass key that adds something to it ([onAdd]), and a
/// capsule of glass to write in that grows upwards line by line as the words do, its corners staying as round as a line's, until its top
/// comes 8 points under the bar at the top of the screen ([maxLines] stops it sooner). Once there are words a send key in the accent lies
/// inside its end, at the foot, level with the last line. What goes with the words, a photo, lies over them in the same glass
/// ([attachments]).
///
/// The send key, and on a hardware keyboard Return, hand the words to [onSend] and empty the field; Shift-Return and Option-Return begin a
/// new line, and so does the Return of a keyboard on the screen. On a phone and an iPad it stands 28 points from the sides of the screen, and while
/// the keyboard is up as far as a page's cards do, 16 points on a screen under 414 wide and 20 from there, as Messages' does; with a Mac's sizes it keeps
/// 12 from its sides and the ring's width above and below, so that the ring round its keys and its field lies within it. On a page whose
/// conversation has a margin of its own, set [margin] to [EdgeInsets.zero], and the two begin and end on the same lines. Messages' stands
/// 16 over the keyboard and 28 over the foot of the screen: the page puts it there. A screen reader hears the field, "Add" and "Send".
///
/// A click or tap on its keys or on a photo's leaves the cursor in the words, as a Mac's buttons leave a field its keys and a phone's
/// keyboard stays up; once something has been attached the cursor is in the words, and a press on the glass beside a photo goes into them.
/// Right to left it mirrors, as the package's other parts do; Messages keeps its composer in the same order. Needs a [GlassScope] above it.
///
/// ```dart
/// GlassComposer(
///   hintText: 'Message',
///   onAdd: chooseAPhoto,
///   onSend: (words) => setState(() => messages.add(words)),
/// )
/// ```
class GlassComposer extends StatefulWidget {
  /// Creates a composer.
  const GlassComposer({
    super.key,
    required this.onSend,
    this.onAdd,
    this.attachments = const [],
    this.controller,
    this.focusNode,
    this.hintText,
    this.maxLines,
    this.enabled = true,
    this.autofocus = false,
    this.addLabel,
    this.sendLabel,
    this.semanticLabel,
    this.suggestion,
    this.margin,
    this.brightness,
  });

  /// Called with the words when they are sent; the field is emptied after. With [attachments] they may be sent with no words, and then
  /// the words are empty. Null: they can be written but not sent.
  final ValueChanged<String>? onSend;

  /// What the round key before the field does; it isn't there when null.
  final VoidCallback? onAdd;

  /// What goes with the words, usually [GlassComposerAttachment]s: over them inside the field, as Messages shows a photo before it is sent,
  /// in a row 6 points inside the glass that scrolls sideways when they are wider than it, and a hairline under them. While there are any
  /// the send key shows, with words or without; the app takes them away again in [onSend].
  final List<Widget> attachments;

  /// The words; the composer keeps its own when null.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Words shown while it is empty, on one line, cut short where it is too long.
  final String? hintText;

  /// The most lines it grows to before its words scroll. When null, as Messages': until its top comes 8 points under the bar at the top of
  /// the screen ([GlassBarPlace.top]), standing 16 over the keyboard or 28 over the foot of the screen.
  final int? maxLines;

  /// Whether it can be used.
  final bool enabled;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// What a screen reader calls the key before the field; "Add" in the app's language when null.
  final String? addLabel;

  /// What a screen reader calls the send key; "Send" in the app's language when null.
  final String? sendLabel;

  /// What a screen reader calls the field; it hears the [hintText] as its hint.
  final String? semanticLabel;

  /// How the message could read, with what is written so far; Tab takes it. See [GlassTextField.suggestion].
  final String? suggestion;

  /// The room round it. When null it keeps its own from the sides of the screen, as Messages' does; [EdgeInsets.zero] for a page that has
  /// its margin already.
  ///
  /// ```dart
  /// Padding(
  ///   padding: GlassListSection.marginOf(context),
  ///   child: GlassComposer(margin: EdgeInsets.zero, onSend: send),
  /// )
  /// ```
  final EdgeInsetsGeometry? margin;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  State<GlassComposer> createState() => _GlassComposerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(IntProperty('maxLines', maxLines, defaultValue: null))
      ..add(IterableProperty<Widget>('attachments', attachments))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'margin',
          margin,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onAdd', onAdd));
  }
}

/// Whether a browser shows the composer. The library exports it not.
@visibleForTesting
var composerInBrowser = kIsWeb;

class _GlassComposerState extends State<GlassComposer> {
  TextEditingController? _own;
  TextEditingController get _words =>
      widget.controller ?? (_own ??= TextEditingController());
  FocusNode? _ownNode;
  FocusNode get _node =>
      widget.focusNode ?? (_ownNode ??= FocusNode(debugLabel: 'GlassComposer'));

  // The composer's own box: a press on its keys, its photos or its glass is no press outside its field.
  final _box = GlobalKey();
  late final _keep = _KeepWords(_inside);

  bool _inside(Offset position) {
    final box = _box.currentContext?.findRenderObject();
    return box is RenderBox &&
        box.hasSize &&
        (Offset.zero & box.size).contains(box.globalToLocal(position));
  }

  void _write() {
    if (widget.enabled) _node.requestFocus();
  }

  // Whether there are words to send: more than spaces.
  bool _any = false;

  @override
  void initState() {
    super.initState();
    _words.addListener(_reword);
    _any = _words.text.trim().isNotEmpty;
  }

  @override
  void didUpdateWidget(GlassComposer old) {
    super.didUpdateWidget(old);
    // Once something has been attached the cursor is in the words, as Messages' is after a photo is chosen; where it already was, the
    // keyboard stays up.
    if (widget.attachments.length > old.attachments.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_node.hasFocus) _write();
      });
    }
    final was = old.controller ?? _own;
    if (was == _words) return;
    was?.removeListener(_reword);
    _words.addListener(_reword);
    _reword();
  }

  @override
  void dispose() {
    _words.removeListener(_reword);
    _own?.dispose();
    _ownNode?.dispose();
    super.dispose();
  }

  void _reword() {
    final any = _words.text.trim().isNotEmpty;
    if (any != _any) setState(() => _any = any);
  }

  bool get _sends =>
      widget.enabled &&
      widget.onSend != null &&
      (_any || widget.attachments.isNotEmpty);

  void _send() {
    if (!_sends) return;
    widget.onSend!(_any ? _words.text : '');
    _words.clear();
  }

  // Return on a hardware keyboard sends; with Shift or Option it is a new line, as in Messages, and while an input method is still
  // composing it is the input method's. A browser on a phone tells of the Return on its screen as of a key's: there it stays a new line.
  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent ||
        (event.logicalKey != LogicalKeyboardKey.enter &&
            event.logicalKey != LogicalKeyboardKey.numpadEnter)) {
      return KeyEventResult.ignored;
    }
    final keys = HardwareKeyboard.instance;
    if (composerInBrowser &&
            (defaultTargetPlatform == TargetPlatform.iOS ||
                defaultTargetPlatform == TargetPlatform.android) ||
        keys.isShiftPressed ||
        keys.isAltPressed ||
        keys.isControlPressed ||
        keys.isMetaPressed ||
        _words.value.composing.isValid) {
      return KeyEventResult.ignored;
    }
    // A held Return sends once.
    if (event is KeyDownEvent) _send();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final desk = GlassSizes.isDesktopOf(context),
        words = BuiltInWords.of(context),
        still = rawReduceMotionOf(context);
    // A phone's: 28 points from the sides of the screen, inside its corners, and while the keyboard is up as far as a page's cards, 16 on a
    // screen under 414 points wide and 20 from there; an iPad's the same (ours: not measured). A Mac's: its inset at the sides, and room above
    // and below for the ring that lies round its keys and its field.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom,
        screen = MediaQuery.sizeOf(context),
        low = keyboard == 0;
    // Messages' grows until its top is 8 points under the bar at the top, up from 16 over the keyboard or 28 over the foot of the screen.
    final room = widget.maxLines != null
        ? double.infinity
        : screen.height -
              MediaQuery.paddingOf(context).top -
              GlassBarPlace.top.height -
              8 -
              (keyboard > 0 ? keyboard + 16 : 28);
    final field = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _key,
      child: Actions(
        actions: {EditableTextTapOutsideIntent: _keep},
        child: ComposerField(
          maxHeight: math.max(room, desk ? 28 : 40.67),
          above: widget.attachments.isEmpty
              ? null
              : _Attached(widget.attachments, widget.brightness, onTap: _write),
          child: GlassTextField(
            controller: _words,
            focusNode: _node,
            hintText: widget.hintText,
            fieldStyle: GlassTextFieldStyle.glass,
            enabled: widget.enabled,
            autofocus: widget.autofocus,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            textCapitalization: TextCapitalization.sentences,
            maxLines: widget.maxLines,
            minLines: 1,
            semanticLabel: widget.semanticLabel,
            suggestion: widget.suggestion,
            brightness: widget.brightness,
            trailing: _sends
                ? _SendKey(
                    onPressed: _send,
                    label: widget.sendLabel ?? words.send,
                    brightness: widget.brightness,
                  )
                : null,
          ),
        ),
      ),
    );
    final add = widget.onAdd;
    return AnimatedPadding(
      duration: still ? Duration.zero : const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      padding:
          widget.margin ??
          (desk
              ? EdgeInsets.symmetric(
                  horizontal: Sizes.desktop.inset,
                  vertical: Ring.wide,
                )
              : EdgeInsets.symmetric(
                  horizontal: low ? 28 : sideMargin(context),
                )),
      child: Row(
        key: _box,
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: desk ? 8 : 11,
        children: [
          if (add != null)
            // In the middle of the last line, as the send key, and as Messages' 40 across at every size of text.
            Padding(
              padding: EdgeInsets.only(
                bottom: math.max(
                  0,
                  (_lastLine(context) - (desk ? 28 : 40.67)) / 2,
                ),
              ),
              child: MediaQuery.withNoTextScaling(
                child: GlassButton.round(
                  onPressed: widget.enabled ? add : null,
                  diameter: desk ? 28 : 40.67,
                  semanticLabel: widget.addLabel ?? words.add,
                  brightness: widget.brightness,
                  icon: const _Plus(),
                ),
              ),
            ),
          Expanded(child: field),
        ],
      ),
    );
  }
}

// A press on the composer's own keys, its photos or its glass leaves the cursor in the words, as a Mac's buttons leave a field its keys and
// a phone's keyboard stays up; a press anywhere else does what it does for any field.
class _KeepWords extends ContextAction<EditableTextTapOutsideIntent> {
  _KeepWords(this.inside);

  final bool Function(Offset position) inside;

  @override
  Object? invoke(EditableTextTapOutsideIntent intent, [BuildContext? context]) {
    if (inside(intent.pointerDownEvent.position)) return null;
    final fallback = callingAction;
    return fallback is ContextAction<EditableTextTapOutsideIntent>
        ? fallback.invoke(intent, context)
        : fallback?.invoke(intent);
  }
}

// The height of the field's last line with the room above and below its words: 10.3 and lines 20 apart at 17 on a phone, 6 and 16 apart at
// 13 on a Mac, so 40.7 and 28 at the usual size of text.
double _lastLine(BuildContext context) {
  final desk = GlassSizes.isDesktopOf(context),
      size = MediaQuery.textScalerOf(context).scale(Sizes.of(context).body);
  return desk ? 12 + size * 16 / 13 : 20.67 + size * 20 / 17;
}

// A plus of two strokes, 15.3 points across at 17 with a stroke of 2, in the ink of what is on glass.
class _Plus extends StatelessWidget {
  const _Plus();

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme.of(context),
        size = MediaQuery.textScalerOf(context).scale(Sizes.of(context).body);
    return CustomPaint(
      size: Size.square(size * .9),
      painter: _PlusPainter(icon.color ?? const Color(0xFF000000), size / 8.5),
    );
  }
}

class _PlusPainter extends CustomPainter {
  const _PlusPainter(this.color, this.stroke);

  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = color
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    final c = size.center(Offset.zero), r = size.width / 2 - stroke / 2;
    canvas
      ..drawLine(c - Offset(r, 0), c + Offset(r, 0), line)
      ..drawLine(c - Offset(0, r), c + Offset(0, r), line);
  }

  @override
  bool shouldRepaint(_PlusPainter old) =>
      old.color != color || old.stroke != stroke;
}

// The send key: a capsule in the accent, 38 by 28 on a phone and 26 by 20 on a Mac, with a white arrow up. It comes in from a little smaller
// as the first word is written.
class _SendKey extends StatefulWidget {
  const _SendKey({
    required this.onPressed,
    required this.label,
    required this.brightness,
  });

  final VoidCallback onPressed;
  final String label;
  final Brightness? brightness;

  @override
  State<_SendKey> createState() => _SendKeyState();
}

class _SendKeyState extends State<_SendKey>
    with SingleTickerProviderStateMixin {
  late final _in = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
  );
  bool _focused = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_in.isDismissed) return;
    if (rawReduceMotionOf(context)) {
      _in.value = 1;
    } else {
      _in.forward();
    }
  }

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final desk = GlassSizes.isDesktopOf(context);
    final key = desk ? const Size(26, 20) : const Size(38, 28);
    // It stands in the middle of the field's last line, 40.7 high with the words at 17 (a Mac's 28 at 13), so 6.3 inside its foot (4), and
    // keeps its size at every size of text, as Messages' does (38 by 28 at the largest); what a finger or a pointer reaches grows away from
    // the field's end and stays within that line, so the field is no taller for it.
    final line = _lastLine(context), least = RawTapTargets.of(context).sizeOn();
    return SizedBox(
      height: line,
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        widthFactor: 1,
        child: RawTapTargetPadding(
          minSize: Size(least.width, math.min(least.height, line)),
          alignment: AlignmentDirectional.centerEnd,
          child: RawButton(
            onPressed: widget.onPressed,
            semanticLabel: widget.label,
            excludeSemantics: true,
            mouseCursor: SystemMouseCursors.click,
            onStatesChanged: (states) {
              final focused = states.contains(WidgetState.focused);
              if (focused != _focused) setState(() => _focused = focused);
            },
            builder: (context, states, _) => TonesChange(
              brightness: widget.brightness,
              builder: (context, dark, strong) {
                final fill = accentUnderWhite(context, dark, strong);
                return ScaleTransition(
                  scale: CurvedAnimation(
                    parent: _in,
                    curve: Curves.easeOutBack,
                  ).drive(Tween(begin: .6, end: 1)),
                  child: FadeTransition(
                    opacity: _in,
                    child: Strength(
                      strength: states.contains(WidgetState.pressed) ? .6 : 1,
                      child: Ring(
                        shown: _focused,
                        child: SizedBox.fromSize(
                          size: key,
                          child: CustomPaint(
                            painter: _SendPainter(fill, desk ? 1.6 : 2.4),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _SendPainter extends CustomPainter {
  const _SendPainter(this.fill, this.stroke);

  final Color fill;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(h / 2)),
      Paint()..color = fill,
    );
    final line = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // An arrow up, 57 % of the key's height, its head a quarter of that either side.
    final x = size.width / 2, top = h * .215, foot = h * .785, wing = h * .25;
    canvas
      ..drawLine(Offset(x, top), Offset(x, foot), line)
      ..drawPath(
        Path()
          ..moveTo(x - wing, top + wing)
          ..lineTo(x, top)
          ..lineTo(x + wing, top + wing),
        line,
      );
  }

  @override
  bool shouldRepaint(_SendPainter old) =>
      old.fill != fill || old.stroke != stroke;
}

// What goes with the words, in the field's glass over them, as Messages' photo: a row 6 points inside the glass that scrolls sideways when
// it is wider, and 6 under it a hairline 16 in from the sides, 222 on Messages' white (an eighth of black). In the dark the separators of a
// card on glass.
class _Attached extends StatelessWidget {
  const _Attached(this.children, this.brightness, {required this.onTap});

  final List<Widget> children;
  final Brightness? brightness;

  // A press on the glass beside the photos or above the words goes into the words: the whole glass is the field, but for what is attached
  // and its keys.
  final VoidCallback onTap;

  static const _rule = Tones(
    Color(0x20000000),
    Color(0x1CFFFFFF),
    Color(0x24000000),
    Color(0x24FFFFFF),
  );

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    onTap: onTap,
    child: MouseRegion(
      cursor: SystemMouseCursors.text,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(6),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 6,
                  children: [
                    for (final child in children)
                      // A press on what is attached is its own: it doesn't go into the words.
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        excludeFromSemantics: true,
                        onTap: () {},
                        child: MouseRegion(
                          cursor: SystemMouseCursors.basic,
                          child: child,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          TonesChange(
            brightness: brightness,
            builder: (context, dark, strong) => Container(
              height: 1,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              color: _rule.at(dark, strong),
            ),
          ),
        ],
      ),
    ),
  );
}

/// A photo, or anything else, that goes with a message in a [GlassComposer], as Messages shows a photo before it is sent: [child] with its
/// corners rounded by 12, no higher than 155 points, and at its top end a round grey key with a white cross that takes it away again
/// ([onRemove]). [child] takes its own width: a picture as wide as its shape is at 155 high.
///
/// A screen reader hears [semanticLabel], and the key as a button, "Remove" in the app's language ([removeLabel]).
///
/// ```dart
/// GlassComposer(
///   onSend: send,
///   attachments: [
///     if (photo != null)
///       GlassComposerAttachment(
///         semanticLabel: 'Photo',
///         onRemove: () => setState(() => photo = null),
///         child: Image.file(photo!, height: 155),
///       ),
///   ],
/// )
/// ```
class GlassComposerAttachment extends StatelessWidget {
  /// Creates an attachment.
  const GlassComposerAttachment({
    super.key,
    required this.child,
    this.onRemove,
    this.removeLabel,
    this.semanticLabel,
  });

  /// What is attached, as an [Image]; no higher than 155 points.
  final Widget child;

  /// What the key at its top end does; there is no key when null.
  final VoidCallback? onRemove;

  /// What a screen reader calls the key; "Remove" in the app's language when null.
  final String? removeLabel;

  /// What a screen reader calls what is attached.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final remove = onRemove;
    return Semantics(
      container: true,
      label: semanticLabel,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 155),
        child: Stack(
          children: [
            GlassClipRSuperellipse(
              borderRadius: BorderRadius.circular(12),
              child: child,
            ),
            if (remove != null)
              PositionedDirectional(
                top: 4,
                end: 4,
                child: _Remove(
                  onPressed: remove,
                  label:
                      removeLabel ??
                      RawWidgetsLocalizations.of(context).tagInputDeleteLabel,
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onRemove', onRemove));
  }
}

// Messages' key on a photo: a disc 20 across in a grey of 83 in light and dark mode, as it lies on the photo, with a white cross 7.5 across in
// strokes of 1.6.
class _Remove extends StatefulWidget {
  const _Remove({required this.onPressed, required this.label});

  final VoidCallback onPressed;
  final String label;

  @override
  State<_Remove> createState() => _RemoveState();
}

class _RemoveState extends State<_Remove> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) => RawTapTargetPadding(
    child: RawButton(
      onPressed: widget.onPressed,
      semanticLabel: widget.label,
      excludeSemantics: true,
      mouseCursor: SystemMouseCursors.click,
      onStatesChanged: (states) {
        final focused = states.contains(WidgetState.focused);
        if (focused != _focused) setState(() => _focused = focused);
      },
      builder: (context, states, _) => Strength(
        strength: states.contains(WidgetState.pressed) ? .6 : 1,
        child: Ring(
          shown: _focused,
          shape: const GlassShape.capsule(),
          child: const CustomPaint(
            size: Size.square(20),
            painter: _RemovePainter(),
          ),
        ),
      ),
    ),
  );
}

class _RemovePainter extends CustomPainter {
  const _RemovePainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Its strokes end 4.5 from the middle along them, 5.3 with their round ends.
    final c = size.center(Offset.zero), arm = 4.5 / math.sqrt2;
    canvas
      ..drawCircle(c, size.width / 2, Paint()..color = const Color(0xFF535354))
      ..drawLine(c + Offset(-arm, -arm), c + Offset(arm, arm), _cross)
      ..drawLine(c + Offset(arm, -arm), c + Offset(-arm, arm), _cross);
  }

  static final _cross = Paint()
    ..color = const Color(0xFFFFFFFF)
    ..strokeWidth = 1.6
    ..strokeCap = StrokeCap.round;

  @override
  bool shouldRepaint(_RemovePainter old) => false;
}
