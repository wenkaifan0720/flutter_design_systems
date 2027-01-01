/// A text that is hidden, for VoiceOver on a Mac. Not exported.
library;

// In 3.47.0 and 3.50.3 VoiceOver reads a password there as it is typed. It asks
// the view that holds the text (FlutterTextInputPlugin.mm), and that isn't told
// that the text is secret; AppKit's own ways to say so don't keep it from being
// read. So while a field hides its text it is no text field there: it is heard
// by its name, by what the system calls a field for a password and by its
// length, and the view is kept out of VoiceOver's sight. It can go once the
// engine has a field of its own for a hidden text.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'mac_reader.dart';

// What a screen reader gets: the text field itself; a text field that is empty
// and hasn't the keyboard; or words.
enum _As { itself, empty, words }

/// What an [EditableText] edits, and who hears of it.
typedef EditedText = ({
  TextEditingController controller,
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
  final Widget Function(BuildContext context, EditedText edited) builder;

  /// What is typed is read by VoiceOver again, as in an app that has just begun.
  @visibleForTesting
  static void reset() => _HiddenTextState._isEditorHidden = false;

  @override
  State<HiddenText> createState() => _HiddenTextState();
}

class _HiddenTextState extends State<HiddenText> {
  // One view holds what is typed in all of the app's fields.
  static bool _isEditorHidden = false;

  _As _as = _As.itself, _next = _As.itself;

  // The system is given the text with the keyboard. Until VoiceOver can't read
  // it there, it gets a bullet for each letter. What is typed meanwhile goes
  // into the text.
  TextEditingController? _standIn;

  // A new element has the keyboard only after it has come: that is a change
  // VoiceOver is told of.
  bool _hasCome = true;

  Timer? _trying, _resting;
  late String _text = widget.controller.text;

  @override
  void initState() {
    super.initState();
    SemanticsBinding.instance.addSemanticsEnabledListener(_semanticsChange);
    widget.controller.addListener(_type);
    _look();
  }

  @override
  void didUpdateWidget(HiddenText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller.removeListener(_type);
      widget.controller.addListener(_type);
      _text = widget.controller.text;
      _standIn?.value = _covered;
    }
    _look();
  }

  @override
  void dispose() {
    SemanticsBinding.instance.removeSemanticsEnabledListener(_semanticsChange);
    widget.controller.removeListener(_type);
    _trying?.cancel();
    _resting?.cancel();
    _standIn?.dispose();
    super.dispose();
  }

  void _semanticsChange() => setState(_look);

  void _look() {
    final isOn =
        widget.isHidden &&
        SemanticsBinding.instance.semanticsEnabled &&
        defaultTargetPlatform == TargetPlatform.macOS &&
        MacReader.system != null;
    final next = isOn ? _As.words : _As.itself;
    if (next == _next) return;
    _next = next;
    _trying?.cancel();
    _dropStandIn();
    if (!isOn || _isEditorHidden) return _become();
    _standIn = TextEditingController.fromValue(_covered)
      ..addListener(_moveCaret);
    _as = _As.empty;
    _hide(1);
  }

  // The system has the text field a moment after its node, so it is tried for two
  // seconds at most.
  void _hide(int milliseconds) {
    _trying = Timer(Duration(milliseconds: milliseconds), () {
      _isEditorHidden =
          _isEditorHidden || (MacReader.system?.hideEditor() ?? true);
      final isComposing = !_standIn!.value.composing.isCollapsed;
      if (isComposing || !_isEditorHidden && milliseconds < 1024) {
        return _hide(math.min(milliseconds * 2, 1024));
      }
      // Before the change: the field keeps this value to undo to.
      _standIn!.value = widget.controller.value;
      setState(() {
        _dropStandIn();
        _become();
      });
    });
  }

  TextEditingValue get _covered => widget.controller.value.copyWith(
    text: widget.obscuringCharacter * widget.controller.text.length,
  );

  void _moveCaret() {
    final standIn = _standIn!.value;
    if (standIn.text.length != widget.controller.text.length) return;
    widget.controller.value = widget.controller.value.copyWith(
      selection: standIn.selection,
      composing: standIn.composing,
    );
  }

  // Finds what was typed in the bullets, and puts it into the text.
  TextEditingValue _takeOver(TextEditingValue before, TextEditingValue after) {
    final controller = widget.controller;
    final length = after.text.length;
    var typedTo = math.max(after.selection.end, after.composing.end);
    if (typedTo < 0) typedTo = length;
    final rest = math.min(length - typedTo, before.text.length);
    final most = math.min(before.text.length, length) - rest;
    var from = 0;
    while (from < most && before.text[from] == after.text[from]) {
      from++;
    }
    var value = after.copyWith(
      text: controller.text.replaceRange(
        from,
        before.text.length - rest,
        after.text.substring(from, length - rest),
      ),
    );
    for (final formatter in widget.formatters ?? const <TextInputFormatter>[]) {
      value = formatter.formatEditUpdate(controller.value, value);
    }
    final isChanged = value.text != controller.text;
    controller.value = value;
    if (isChanged) widget.onChanged?.call(value.text);
    return _covered;
  }

  // To be called in a build, or in [setState].
  void _become() {
    final next = _next;
    // A text field takes the keyboard as its text comes: it is empty before.
    _as = next == _As.itself && _as == _As.words ? _As.empty : next;
    _hasCome = false;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || next != _next || _standIn != null) return;
      setState(() {
        _as = next;
        _hasCome = true;
      });
      _showKeyboard();
      _trying = Timer(const Duration(milliseconds: 128), _showKeyboard);
    });
  }

  void _dropStandIn() {
    final standIn = _standIn;
    if (standIn == null) return;
    _standIn = null;
    SchedulerBinding.instance.addPostFrameCallback((_) => standIn.dispose());
  }

  void _showKeyboard() {
    if (widget.focusNode.hasFocus) widget.showKeyboard();
  }

  // How long the text is now is said once the typing rests.
  void _type() {
    _standIn?.value = _covered;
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

  @override
  Widget build(BuildContext context) => _Words(
    as: _as,
    hasCome: _hasCome,
    controller: widget.controller,
    focusNode: widget.focusNode,
    obscuringCharacter: widget.obscuringCharacter,
    textDirection: Directionality.of(context),
    child: Actions(
      // To go back to would be bullets.
      actions: {
        if (_standIn != null) ...{
          UndoTextIntent: DoNothingAction(),
          RedoTextIntent: DoNothingAction(),
        },
      },
      child: widget.builder(context, switch (_standIn) {
        null => (
          controller: widget.controller,
          formatters: widget.formatters,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
        ),
        final standIn => (
          controller: standIn,
          formatters: [TextInputFormatter.withFunction(_takeOver)],
          onChanged: null,
          onSubmitted: (_) => widget.onSubmitted?.call(widget.controller.text),
        ),
      }),
    ),
  );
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
    if (before?.as == _As.itself && value.as == _As.itself) return;
    if (attached) {
      before?._changes?.removeListener(markNeedsSemanticsUpdate);
      value._changes?.addListener(markNeedsSemanticsUpdate);
    }
    markNeedsSemanticsUpdate();
  }

  /// Whether the text is in words now.
  bool get isInWords => _said?.as == _As.words;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _said?._changes?.addListener(markNeedsSemanticsUpdate);
  }

  @override
  void detach() {
    _said?._changes?.removeListener(markNeedsSemanticsUpdate);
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
    if (said.as == _As.empty) {
      config
        ..isTextField = true
        ..isReadOnly = false
        ..isObscured = true
        ..isFocused = false;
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
