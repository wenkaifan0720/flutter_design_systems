/// A text that is hidden, for VoiceOver on a Mac. Not exported.
library;

// In 3.47.0 and 3.50.3 VoiceOver reads a password there as it is typed. It asks
// the view that holds the text (FlutterTextInputPlugin.mm), and that isn't told
// that the text is secret; AppKit's own ways to say so don't keep it from being
// read. So while a field hides its text it is no text field there: it is heard
// by its name, by what the system calls a field for a password and by its
// length, and the view is kept out of VoiceOver's sight. While VoiceOver is off
// the field is Flutter's own, for another program that looks for it. It can go
// once the engine has a field of its own for a hidden text.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'mac_reader.dart';

// What a screen reader gets: the text field itself; a text field that is empty,
// and one with bullets in it that takes the keyboard by that; or words.
enum _As { itself, empty, taken, words }

/// What an [EditableText] edits, and who hears of it.
typedef EditedText = ({
  TextEditingController controller,
  UndoHistoryController? undoController,
  List<TextInputFormatter>? formatters,
  ValueChanged<String>? onChanged,
  ValueChanged<String>? onSubmitted,
});

/// The text field that [builder] makes, in words while it hides its text and
/// VoiceOver reads the page. Elsewhere it is as it was made.
class HiddenText extends StatefulWidget {
  /// Hides the text of [controller] while it [isHidden].
  const HiddenText({
    super.key,
    required this.isHidden,
    required this.controller,
    this.undoController,
    required this.focusNode,
    required this.obscuringCharacter,
    required this.showKeyboard,
    this.formatters,
    this.onChanged,
    this.onSubmitted,
    required this.builder,
  });

  /// Whether the text is hidden.
  final bool isHidden;

  /// Holds the text.
  final TextEditingController controller;

  /// Undoes and redoes what was typed.
  final UndoHistoryController? undoController;

  /// Has the keyboard.
  final FocusNode focusNode;

  /// What is shown for a letter.
  final String obscuringCharacter;

  /// Lets the system type in it once more: another element of a Mac's has the
  /// keyboard with it.
  final VoidCallback showKeyboard;

  /// Changes what is typed.
  final List<TextInputFormatter>? formatters;

  /// Hears of each change that is typed.
  final ValueChanged<String>? onChanged;

  /// Hears of the text as it is handed in.
  final ValueChanged<String>? onSubmitted;

  /// Makes the [EditableText], with what it edits.
  final EditableText Function(BuildContext context, EditedText edited) builder;

  /// What is typed is read by VoiceOver again, as in an app that has just begun.
  @visibleForTesting
  static void reset() => _HiddenTextState._isEditorHidden = false;

  @override
  State<HiddenText> createState() => _HiddenTextState();
}

class _HiddenTextState extends State<HiddenText> {
  // One view holds what is typed in all of the app's fields.
  static bool _isEditorHidden = false;

  late final _life = AppLifecycleListener(
    onHide: _lookAgain,
    onShow: _lookAgain,
  );

  _As _as = _As.itself, _next = _As.itself;

  // What the system edits in the place of the text, from the moment VoiceOver
  // is there: nothing can read there what it was never given.
  _StandIn? _standIn;

  // A new element has the keyboard only after it has come: that is a change
  // VoiceOver is told of.
  bool _hasCome = true;

  List<_As> _steps = const [];
  Timer? _trying, _resting, _asking;
  late String _text = widget.controller.text;

  @override
  void initState() {
    super.initState();
    _life;
    SemanticsBinding.instance.addSemanticsEnabledListener(_lookAgain);
    widget.controller.addListener(_type);
    widget.focusNode.addListener(_takeKeyboard);
    _look();
  }

  @override
  void didUpdateWidget(HiddenText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      _resting?.cancel();
      oldWidget.controller.removeListener(_type);
      widget.controller.addListener(_type);
      _text = widget.controller.text;
    }
    if (widget.focusNode != oldWidget.focusNode) {
      _resting?.cancel();
      oldWidget.focusNode.removeListener(_takeKeyboard);
      widget.focusNode.addListener(_takeKeyboard);
    }
    if (widget.controller != oldWidget.controller ||
        widget.obscuringCharacter != oldWidget.obscuringCharacter) {
      _standIn?.follow(widget.controller, widget.obscuringCharacter);
    }
    _look();
  }

  @override
  void dispose() {
    SemanticsBinding.instance.removeSemanticsEnabledListener(_lookAgain);
    widget.controller.removeListener(_type);
    widget.focusNode.removeListener(_takeKeyboard);
    _trying?.cancel();
    _resting?.cancel();
    _asking?.cancel();
    _life.dispose();
    _listen(null, null);
    _editor?.dispose();
    _standIn?.dispose();
    super.dispose();
  }

  void _lookAgain() => setState(_look);

  void _look() {
    final mayBeHeard =
        widget.isHidden &&
        SemanticsBinding.instance.semanticsEnabled &&
        defaultTargetPlatform == TargetPlatform.macOS &&
        MacReader.system != null;
    // Nobody reads what is hidden, and as it comes back it is asked at once.
    if (!mayBeHeard || !SchedulerBinding.instance.framesEnabled) {
      _asking?.cancel();
      _asking = null;
    } else {
      _asking ??= Timer.periodic(
        const Duration(milliseconds: 250),
        (_) => _ask(),
      );
    }
    final isOn = mayBeHeard && MacReader.hasVoiceOver;
    final next = isOn ? _As.words : _As.itself;
    if (next == _next) return;
    _next = next;
    _trying?.cancel();
    _resting?.cancel();
    if (isOn) {
      _standIn = _StandIn(
        widget.controller,
        widget.obscuringCharacter,
        _change,
      );
      if (!_isEditorHidden) {
        _as = _As.empty;
        return _hide(1);
      }
    } else if (_standIn case final standIn?) {
      standIn.uncover();
      _standIn = null;
      SchedulerBinding.instance.addPostFrameCallback((_) => standIn.dispose());
    }
    _become();
  }

  // Another program may have the semantics on already, and then nothing tells of
  // VoiceOver as it begins: FlutterEngine.mm says nothing twice.
  void _ask() {
    if (MacReader.hasVoiceOver != (_next == _As.words)) setState(_look);
  }

  // The system has the text field a moment after its node, so it is tried for two
  // seconds at most.
  void _hide(int milliseconds) {
    _trying = Timer(Duration(milliseconds: milliseconds), () {
      _isEditorHidden =
          _isEditorHidden || (MacReader.system?.hideEditor() ?? true);
      if (!_isEditorHidden && milliseconds < 1024) {
        return _hide(milliseconds * 2);
      }
      setState(_become);
    });
  }

  // To be called in a build, or in [setState]. The system writes into the text
  // field that had the keyboard last, and words are none. So with the keyboard
  // there is a text field of our own first, which takes it as its text comes.
  void _become() => _go([
    if (widget.focusNode.hasFocus) ...[
      _As.empty,
      if (_next == _As.words) _As.taken,
    ],
    _next,
  ]);

  // There is a frame for each step.
  void _go(List<_As> steps) {
    _trying?.cancel();
    _steps = steps;
    _as = steps.first;
    _hasCome = false;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || steps != _steps) return;
      if (steps.length > 1) return setState(() => _go(steps.sublist(1)));
      setState(() => _hasCome = true);
      _showKeyboard();
      _trying = Timer(const Duration(milliseconds: 128), _showKeyboard);
    });
  }

  void _takeKeyboard() {
    if (_asking != null) _ask();
    if (!widget.focusNode.hasFocus) _resting?.cancel();
    if (_as == _As.words && widget.focusNode.hasFocus) setState(_become);
  }

  // Finds what was typed in the bullets, and puts it into the text.
  TextEditingValue _takeOver(TextEditingValue before, TextEditingValue after) {
    var value = _typed(before, after);
    for (final formatter in widget.formatters ?? const <TextInputFormatter>[]) {
      value = formatter.formatEditUpdate(widget.controller.value, value);
    }
    _change(value);
    return _standIn!.covered;
  }

  void _change(TextEditingValue value) {
    final isChanged = value.text != widget.controller.text;
    widget.controller.value = value;
    if (isChanged) widget.onChanged?.call(value.text);
  }

  TextEditingValue _typed(TextEditingValue before, TextEditingValue after) {
    final length = after.text.length;
    // It ends at the caret, or with the letter that is still put together.
    var to = math.max(after.selection.end, after.composing.end);
    if (to < 0) to = length;
    final rest = math.min(length - to, before.text.length);
    var most = math.min(before.text.length, length) - rest;
    // A bullet in the selection may itself have been typed.
    for (final range in [before.selection, before.composing]) {
      if (range.isValid) most = math.min(most, range.start);
    }
    var from = 0;
    while (from < most && before.text[from] == after.text[from]) {
      from++;
    }
    final letters = widget.controller.text.characters;
    final left = letters.take(from).string;
    final typed = after.text.substring(from, length - rest);
    return _withText(
      after,
      left + typed + letters.takeLast(rest).string,
      (at) =>
          at < from ? letters.take(at).string.length : left.length + at - from,
    );
  }

  void _showKeyboard() {
    if (widget.focusNode.hasFocus) widget.showKeyboard();
  }

  // How long the text is now is said once the typing rests.
  void _type() {
    _standIn?.cover();
    final text = widget.controller.text;
    if (text == _text) return;
    _text = text;
    _resting?.cancel();
    if (_as != _As.words || !widget.focusNode.hasFocus) return;
    _resting = Timer(const Duration(milliseconds: 300), () {
      final window = View.of(context);
      if (_text.isEmpty ||
          !window.platformDispatcher.accessibilityFeatures.supportsAnnounce) {
        return;
      }
      unawaited(
        SemanticsService.sendAnnouncement(
          window,
          _lengthOf(_text, widget.obscuringCharacter),
          Directionality.of(context),
        ),
      );
    });
  }

  // Flutter keeps listening to its undo controller when the text is hidden.
  // Give it one of its own, so the app never undoes a change to the bullets.
  UndoHistoryController? _editor, _inside, _outside;

  void _listen(UndoHistoryController? outside, UndoHistoryController? inside) {
    if (outside == _outside && inside == _inside) return;
    _outside?.onUndo.removeListener(_inside!.undo);
    _outside?.onRedo.removeListener(_inside!.redo);
    _inside?.removeListener(_tell);
    _outside = outside;
    _inside = inside;
    if (outside == null || inside == null) return;
    outside.onUndo.addListener(inside.undo);
    outside.onRedo.addListener(inside.redo);
    inside.addListener(_tell);
    _tell();
  }

  void _tell() {
    // The app's undo button may be in the middle of a build.
    final scheduler = SchedulerBinding.instance;
    if (scheduler.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      scheduler.addPostFrameCallback((_) => _tell());
      return;
    }
    _outside?.value = _inside!.value;
  }

  @override
  Widget build(BuildContext context) {
    final past = _standIn?.past;
    var undo = widget.undoController;
    if (defaultTargetPlatform == TargetPlatform.macOS) {
      if (undo != null) _editor ??= UndoHistoryController();
      _listen(undo, undo == null ? null : past ?? _editor);
      undo = _editor;
    } else {
      _listen(null, null);
    }
    final field = widget.builder(context, switch (_standIn) {
      null => (
        controller: widget.controller,
        undoController: undo,
        formatters: widget.formatters,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
      ),
      final standIn => (
        controller: standIn,
        undoController: undo,
        formatters: [TextInputFormatter.withFunction(_takeOver)],
        onChanged: null,
        onSubmitted: (_) => widget.onSubmitted?.call(widget.controller.text),
      ),
    });
    past?.readOnly = field.readOnly;
    return _Words(
      as: _as,
      hasCome: _hasCome,
      controller: widget.controller,
      focusNode: widget.focusNode,
      obscuringCharacter: widget.obscuringCharacter,
      textDirection: Directionality.of(context),
      child: Actions(
        actions: {
          if (past != null) ...{
            UndoTextIntent: CallbackAction<UndoTextIntent>(
              onInvoke: (_) => past.undo(),
            ),
            RedoTextIntent: CallbackAction<RedoTextIntent>(
              onInvoke: (_) => past.redo(),
            ),
          },
        },
        child: field,
      ),
    );
  }
}

// The system counts bullets. A letter of the text may take more than one unit.
TextEditingValue _withText(
  TextEditingValue value,
  String text,
  int Function(int) offset,
) {
  final selection = value.selection, composing = value.composing;
  return TextEditingValue(
    text: text,
    selection: selection.isValid
        ? selection.copyWith(
            baseOffset: offset(selection.baseOffset),
            extentOffset: offset(selection.extentOffset),
          )
        : selection,
    composing: composing.isValid
        ? TextRange(start: offset(composing.start), end: offset(composing.end))
        : composing,
  );
}

// Shows the system a bullet for each letter of another controller's text, which
// has its caret.
class _StandIn extends TextEditingController {
  _StandIn(
    this._controller,
    this._character,
    ValueChanged<TextEditingValue> change,
  ) : past = _Past(_controller.value, change),
      super.fromValue(_cover(_controller, _character));

  TextEditingController _controller;
  String _character;
  final _Past past;

  TextEditingValue get covered => _cover(_controller, _character);

  static TextEditingValue _cover(
    TextEditingController controller,
    String character,
  ) => _withText(
    controller.value,
    _lengthOf(controller.text, character),
    (at) => controller.text.substring(0, at).characters.length,
  );

  // The field moves the caret. What is typed has come already.
  @override
  set value(TextEditingValue value) {
    if (value == super.value) return;
    _controller.value = _withText(
      value,
      _controller.text,
      (at) => _controller.text.characters.take(at).string.length,
    );
    cover();
  }

  void follow(TextEditingController controller, String character) {
    _controller = controller;
    _character = character;
    cover();
  }

  void cover() {
    super.value = covered;
    past.keep(_controller.value);
  }

  // To be let go: the field keeps the last value to undo to.
  void uncover() => super.value = _controller.value;

  @override
  void dispose() {
    past.dispose();
    super.dispose();
  }
}

// What the text was, to undo to: the field itself knows only the bullets. As
// with [UndoHistory], what comes within half a second is one step.
class _Past extends UndoHistoryController {
  _Past(TextEditingValue first, this._change) : _values = [first];

  final ValueChanged<TextEditingValue> _change;
  final List<TextEditingValue> _values;
  int _at = 0;
  TextEditingValue? _next;
  Timer? _timer;
  bool _readOnly = false;

  set readOnly(bool readOnly) {
    if (_readOnly == readOnly) return;
    _readOnly = readOnly;
    _tell();
  }

  void _tell() {
    final typing = _next != null && _next!.text != _values[_at].text;
    value = UndoHistoryValue(
      canUndo: !_readOnly && (typing || _at > 0),
      canRedo: !_readOnly && !typing && _at < _values.length - 1,
    );
  }

  void keep(TextEditingValue value) {
    if (!value.composing.isCollapsed) return;
    if (_timer == null && value.text == _values[_at].text) {
      // The first caret comes with the keyboard, after the text.
      if (!_values[_at].selection.isValid) _values[_at] = value;
      return;
    }
    _next = value;
    _timer ??= Timer(const Duration(milliseconds: 500), _save);
    _tell();
  }

  // Undo can come before the typing rests. Keep that step for redo.
  void _save() {
    _timer?.cancel();
    _timer = null;
    final next = _next;
    _next = null;
    if (next == null || next.text == _values[_at].text) return;
    _values
      ..removeRange(++_at, _values.length)
      ..add(next);
  }

  @override
  void undo() {
    if (_readOnly) return;
    _save();
    if (_at == 0) return;
    _change(_values[--_at]);
    _tell();
  }

  @override
  void redo() {
    if (!value.canRedo) return;
    _save();
    _change(_values[++_at]);
    _tell();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

String _lengthOf(String text, String character) =>
    character * text.characters.length;

class _Words extends SingleChildRenderObjectWidget {
  const _Words({
    required this.as,
    required this.hasCome,
    required this.controller,
    required this.focusNode,
    required this.obscuringCharacter,
    required this.textDirection,
    required super.child,
  });

  final _As as;
  final bool hasCome;
  final TextEditingController controller;
  final FocusNode focusNode;
  final String obscuringCharacter;
  final TextDirection textDirection;

  // What the words change with.
  Listenable? get _changes =>
      as == _As.words ? Listenable.merge([controller, focusNode]) : null;

  @override
  RenderHiddenText createRenderObject(BuildContext context) =>
      RenderHiddenText().._words = this;

  @override
  void updateRenderObject(
    BuildContext context,
    RenderHiddenText renderObject,
  ) => renderObject._words = this;
}

/// Whether [part] is where a text is typed, for what a screen reader gets of it:
/// a text that is hidden has nothing in it then.
bool isTextEntry(RenderObject part) =>
    part is RenderEditable || part is RenderHiddenText;

/// Gives a screen reader the words in the place of the text field in it.
class RenderHiddenText extends RenderProxyBox {
  _Words? _said;
  set _words(_Words value) {
    final before = _said;
    _said = value;
    final same =
        before?.as == value.as &&
        before?.controller == value.controller &&
        before?.focusNode == value.focusNode;
    // A route may build again on the way out, after the controller is gone.
    if (attached && !same) {
      before?._changes?.removeListener(_changed);
      value._changes?.addListener(_changed);
    }
    if (same &&
        before?.textDirection == value.textDirection &&
        before?.hasCome == value.hasCome &&
        before?.obscuringCharacter == value.obscuringCharacter) {
      return;
    }
    _changed();
  }

  // Moving the caret leaves the words alone.
  (_As, TextDirection, bool, String)? _last;
  void _changed() {
    final said = _said!;
    final now = said.as == _As.itself
        ? null
        : (
            said.as,
            said.textDirection,
            isInWords && said.hasCome && said.focusNode.hasFocus,
            said.as == _As.empty
                ? ''
                : _lengthOf(said.controller.text, said.obscuringCharacter),
          );
    if (_last == now) return;
    _last = now;
    markNeedsSemanticsUpdate();
  }

  /// Whether the text is in words now.
  bool get isInWords => _said?.as == _As.words;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _said?._changes?.addListener(_changed);
  }

  @override
  void detach() {
    _said?._changes?.removeListener(_changed);
    super.detach();
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    if (_said?.as == _As.itself) super.visitChildrenForSemantics(visitor);
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    final said = _said;
    if (said == null || said.as == _As.itself) return;
    config.textDirection = said.textDirection;
    if (said.as != _As.words) {
      config
        ..isTextField = true
        ..isReadOnly = false
        ..isObscured = true
        ..isFocused = false;
      if (said.as == _As.empty) return;
      final bullets = _lengthOf(said.controller.text, said.obscuringCharacter);
      // Without a text none would come, and the keyboard with it.
      config.value = bullets.isEmpty ? said.obscuringCharacter : bullets;
      return;
    }
    config
      ..isFocused = said.hasCome && said.focusNode.hasFocus
      ..label = [
        MacReader.system?.secureField ?? '',
        _lengthOf(said.controller.text, said.obscuringCharacter),
      ].where((words) => words.isNotEmpty).join(', ');
  }
}
