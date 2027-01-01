/// A field in which the user collects several values as tags.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'anchored_overlay.dart' show RawPopoverSide, RawPopoverTapRegion;
import 'combobox.dart';
import 'internal/field_words.dart';
import 'internal/focus_visible.dart';
import 'internal/key_owner.dart';
import 'internal/list_going.dart';
import 'internal/list_open.dart';
import 'internal/list_side.dart';
import 'internal/list_words.dart';
import 'internal/menu_scope.dart';
import 'internal/option_list.dart';
import 'internal/overlay_order.dart';
import 'internal/flutter_portal.dart';
import 'localizations.dart';
import 'motion.dart' show RawMotion;
import 'tap_target.dart';

// A search's view while a search that found nothing closes the list: no
// suggestions show.
const Widget _nothing = SizedBox.shrink();

/// What [RawTagInput.tagBuilder] gets.
///
/// {@category Forms & fields}
@immutable
class RawTagDetails {
  /// Made by the tag input.
  const RawTagDetails({
    required this.focused,
    required this.onDeleted,
    required this.index,
  });

  /// Whether it has the keyboard focus, for a focus ring.
  final bool focused;

  /// Removes the tag, for its remove button.
  final VoidCallback onDeleted;

  /// Its place among the tags, from 0.
  final int index;

  /// Gives the small remove button at the end of [tag] a larger area for a
  /// press.
  ///
  /// The end of the tag then removes it, over the size that the nearest
  /// [RawTapTargetScope] asks for, or over [minSize]. The area reaches above and
  /// below the tag as far as the field does, but never closer to another tag than
  /// to this one, and not into the area of the text. The tag looks the same and takes no more
  /// space.
  Widget withRemoveTarget(Widget tag, {Size? minSize}) =>
      _RemoveTarget(onPressed: onDeleted, minSize: minSize, tag: tag);
}

// A tag whose end removes it.
class _RemoveTarget extends StatelessWidget {
  const _RemoveTarget({
    required this.onPressed,
    required this.minSize,
    required this.tag,
  });

  final VoidCallback onPressed;
  final Size? minSize;
  final Widget tag;

  @override
  Widget build(BuildContext context) {
    final size = minSize ?? RawTapTargets.of(context).sizeOn();
    return RawFieldWordsRemove(
      size: size,
      child: _RemoveStack(
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: [
          PositionedDirectional(
            end: 0,
            top: 0,
            bottom: 0,
            width: size.width,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                // A screen reader removes the tag with the tag's own action.
                excludeFromSemantics: true,
                onTap: onPressed,
              ),
            ),
          ),
          tag,
        ],
      ),
    );
  }
}

// A stack in which a press meets the tag and the target under it. The button in
// the tag comes first, so it keeps its own states.
class _RemoveStack extends Stack {
  const _RemoveStack({super.fit, super.clipBehavior, super.children});

  @override
  RenderStack createRenderObject(BuildContext context) => _RenderRemoveStack(
    alignment: alignment,
    textDirection: Directionality.maybeOf(context),
    fit: fit,
    clipBehavior: clipBehavior,
  );
}

class _RenderRemoveStack extends RenderStack {
  _RenderRemoveStack({
    super.alignment,
    super.textDirection,
    super.fit,
    super.clipBehavior,
  });

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    var met = false;
    for (var child = lastChild; child != null; child = childBefore(child)) {
      final tested = child;
      final at = (tested.parentData! as StackParentData).offset;
      met =
          result.addWithPaintOffset(
            offset: at,
            position: position,
            hitTest: (result, position) =>
                tested.hitTest(result, position: position),
          ) ||
          met;
    }
    return met;
  }
}

/// Builds a tag.
///
/// {@category Forms & fields}
typedef RawTagBuilder<T> = Widget Function(
  BuildContext context,
  T value,
  RawTagDetails tag,
);

/// Lays out the tags and the text field.
///
/// {@category Forms & fields}
typedef RawTagLayoutBuilder = Widget Function(
  BuildContext context,
  List<Widget> tags,
  Widget field,
);

/// A field that shows its [values] as tags beside a text field, which suggests
/// [options] while the user types.
///
/// It doesn't store the values: [onChanged] gives you the new list. With
/// [onCreate] the user can also make a tag of any text, with Enter or a comma.
/// Backspace in the empty field goes to the tags, and once more removes one.
///
/// ```dart
/// RawTagInput<String>(
///   values: const ['red'],
///   onChanged: (values) {},
///   onCreate: (text) => text,
///   fieldBuilder: (context, field) => EditableText(
///     controller: field.controller,
///     focusNode: field.focusNode,
///     style: const TextStyle(),
///     cursorColor: const Color(0xFF000000),
///     backgroundCursorColor: const Color(0xFF808080),
///     onEditingComplete: field.submit,
///   ),
///   optionBuilder: (context, option, states) => Text(option),
///   tagBuilder: (context, value, tag) => Text(value),
/// )
/// ```
///
/// {@category Forms & fields}
class RawTagInput<T extends Object> extends StatefulWidget {
  /// A tag input with [values].
  const RawTagInput({
    super.key,
    required this.values,
    required this.onChanged,
    required this.fieldBuilder,
    required this.optionBuilder,
    required this.tagBuilder,
    this.options = const [],
    this.search,
    this.isOptionEnabled,
    this.highlightFollowsPointer = false,
    this.focusedByKeysOnly = false,
    this.displayStringForOption = RawAutocomplete.defaultStringForOption,
    this.onCreate,
    this.layoutBuilder,
    this.surfaceBuilder,
    this.maxTags,
    this.separators = const [','],
    this.controller,
    this.focusNode,
    this.optionsMaxHeight = 300,
    this.optionsPadding = EdgeInsets.zero,
    this.semanticLabel,
    this.deleteLabel,
    this.debounceDuration,
    this.loadingBuilder,
    this.errorBuilder,
    this.motion,
    this.closeMotion,
  }) : assert(maxTags == null || maxTags > 0),
       assert(optionsMaxHeight > 0);

  /// The selected values, in order.
  final List<T> values;

  /// Called with the new list when a tag is added or removed.
  ///
  /// {@macro design.nullDisables} Then also disable the text field that
  /// [fieldBuilder] builds.
  final ValueChanged<List<T>>? onChanged;

  /// Builds the text field.
  final RawComboboxFieldBuilder fieldBuilder;

  /// Builds a suggestion.
  final RawOptionBuilder<T> optionBuilder;

  /// Builds a tag.
  final RawTagBuilder<T> tagBuilder;

  /// The suggestions, without those already selected; not used with a [search].
  final Iterable<T> options;

  /// Finds the suggestions for the typed text, in place of [options].
  final RawOptionSearch<T>? search;

  /// Whether a suggestion can be selected; null allows all.
  final bool Function(T option)? isOptionEnabled;

  /// Whether the pointer moves the highlight, as
  /// [RawCombobox.highlightFollowsPointer].
  final bool highlightFollowsPointer;

  /// Whether a suggestion is [WidgetState.focused] only after an arrow key was
  /// pressed, as [RawCombobox.focusedByKeysOnly].
  final bool focusedByKeysOnly;

  /// The text of a value. `toString()` by default.
  final String Function(T value) displayStringForOption;

  /// Makes a value of the typed text, or returns null to refuse it. When this
  /// is null, only suggestions can be selected.
  final T? Function(String text)? onCreate;

  /// Lays out the tags and the text field; null puts them in a `Wrap`. The
  /// suggestions open below the whole of it.
  final RawTagLayoutBuilder? layoutBuilder;

  /// Builds the surface round the suggestions. [RawCombobox.sideOf] says on
  /// which side of the field they are.
  final RawOptionsSurfaceBuilder? surfaceBuilder;

  /// The most tags it takes; null for no limit.
  final int? maxTags;

  /// The characters that end a tag when they are typed or pasted; a comma by
  /// default.
  final List<String> separators;

  /// The text field's controller, which you dispose; null creates one.
  final TextEditingController? controller;

  /// The text field's focus node, which you dispose; null creates one.
  final FocusNode? focusNode;

  /// The greatest height of the suggestions.
  final double optionsMaxHeight;

  /// The space round the suggestions, inside the scroll view. It counts towards
  /// [optionsMaxHeight].
  final EdgeInsetsGeometry optionsPadding;

  /// The name of the suggestions for a screen reader.
  final String? semanticLabel;

  /// The name of a screen reader's action that removes a tag; null uses
  /// [RawWidgetsLocalizations.tagInputDeleteLabel].
  final String? deleteLabel;

  /// How long the user must stop typing before [search] runs; null searches at
  /// every change. Not used for [options].
  final Duration? debounceDuration;

  /// Builds the message that [search] is running. Null keeps the last
  /// suggestions until the new ones arrive.
  final WidgetBuilder? loadingBuilder;

  /// Builds the message that [search] failed, with a button that calls
  /// [RawSearchError.retry]. Null closes the list and reports the error with
  /// [FlutterError.reportError].
  final RawSearchErrorBuilder? errorBuilder;

  /// How the list opens and closes; null shows and hides it at once.
  ///
  /// [surfaceBuilder] draws the movement, with [RawCombobox.animationOf]. The
  /// field has the focus and the chosen option as soon as the list begins to
  /// close, and what still shows of the list takes no press and no key.
  final RawMotion? motion;

  /// How the list closes; null uses [motion].
  final RawMotion? closeMotion;

  @override
  State<RawTagInput<T>> createState() => _RawTagInputState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(
        ObjectFlagProperty<ValueChanged<List<T>>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<RawComboboxFieldBuilder>.has(
          'fieldBuilder',
          fieldBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawOptionBuilder<T>>.has(
          'optionBuilder',
          optionBuilder,
        ),
      )
      ..add(ObjectFlagProperty<RawTagBuilder<T>>.has('tagBuilder', tagBuilder))
      ..add(
        IterableProperty<T>('options', options, defaultValue: const <Never>[]),
      )
      ..add(ObjectFlagProperty<RawOptionSearch<T>>.has('search', search))
      ..add(
        ObjectFlagProperty<bool Function(T option)>.has(
          'isOptionEnabled',
          isOptionEnabled,
        ),
      )
      ..add(
        FlagProperty(
          'highlightFollowsPointer',
          value: highlightFollowsPointer,
          ifTrue: 'highlightFollowsPointer',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'focusedByKeysOnly',
          value: focusedByKeysOnly,
          ifTrue: 'focusedByKeysOnly',
          defaultValue: false,
        ),
      )
      ..add(
        ObjectFlagProperty<String Function(T value)>.has(
          'displayStringForOption',
          displayStringForOption,
        ),
      )
      ..add(
        ObjectFlagProperty<T? Function(String text)>.has('onCreate', onCreate),
      )
      ..add(
        ObjectFlagProperty<RawTagLayoutBuilder>.has(
          'layoutBuilder',
          layoutBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawOptionsSurfaceBuilder>.has(
          'surfaceBuilder',
          surfaceBuilder,
        ),
      )
      ..add(IntProperty('maxTags', maxTags, defaultValue: null))
      ..add(
        IterableProperty<String>(
          'separators',
          separators,
          defaultValue: const [','],
        ),
      )
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DoubleProperty('optionsMaxHeight', optionsMaxHeight, defaultValue: 300),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'optionsPadding',
          optionsPadding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('deleteLabel', deleteLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<Duration>(
          'debounceDuration',
          debounceDuration,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<WidgetBuilder>.has('loadingBuilder', loadingBuilder),
      )
      ..add(
        ObjectFlagProperty<RawSearchErrorBuilder>.has(
          'errorBuilder',
          errorBuilder,
        ),
      )
      ..add(
        DiagnosticsProperty<RawMotion>('motion', motion, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<RawMotion>(
          'closeMotion',
          closeMotion,
          defaultValue: null,
        ),
      );
  }
}

/// Stands for a search that is running, has failed or has ended.
class _Searching {
  const _Searching();
}

const Object _searching = _Searching();

class _RawTagInputState<T extends Object> extends State<RawTagInput<T>> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;
  final List<FocusNode> _tagNodes = [];
  final RawListKeys _keys = RawListKeys();
  // The input, heard while it stands: focus given back to the field opens
  // no list.
  final RawFocusHearing _hearing = RawFocusVisible.hold();
  int? _focusedTag;
  bool _picked = false;
  // The search's states, when the list shows them.
  final RawSearchRun<T> _run = RawSearchRun<T>();
  final FoundWords _words = FoundWords();
  // Whether the suggestions open above, below having too little room for
  // them (RawListSide).
  bool _above = false;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _field =>
      widget.focusNode ?? (_ownFocus ??= FocusNode(debugLabel: 'RawTagInput'));

  bool get _full =>
      widget.maxTags != null && widget.values.length >= widget.maxTags!;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_textChanged);
    _run.addListener(_searched);
    _syncNodes();
  }

  @override
  void didUpdateWidget(RawTagInput<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownController)?.removeListener(_textChanged);
      _controller.addListener(_textChanged);
    }
    _syncNodes();
  }

  @override
  void dispose() {
    _hearing.release();
    _keys.dispose();
    _controller.removeListener(_textChanged);
    _run.dispose();
    for (final node in _tagNodes) {
      node.dispose();
    }
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  void _syncNodes() {
    while (_tagNodes.length < widget.values.length) {
      _tagNodes.add(FocusNode(debugLabel: 'RawTagDetails ${_tagNodes.length}'));
    }
    while (_tagNodes.length > widget.values.length) {
      _tagNodes.removeLast().dispose();
    }
  }

  bool get _isEnabled => widget.onChanged != null;

  void _emit(List<T> next) => widget.onChanged?.call(List.unmodifiable(next));

  bool _has(T value) => widget.values.contains(value);

  void _add(T value) {
    if (_has(value) || _full) return;
    _emit([...widget.values, value]);
  }

  void _remove(int index) {
    if (!_isEnabled || index < 0 || index >= widget.values.length) return;
    final hadFocus = _tagNodes[index].hasFocus;
    _emit([...widget.values]..removeAt(index));
    if (hadFocus) {
      // The tag before it, or the field when it was the first.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (index > 0 && index - 1 < _tagNodes.length) {
          _tagNodes[index - 1].requestFocus();
        } else {
          _field.requestFocus();
        }
      });
    }
  }

  /// The value for [text]: the suggestion of that name, or what
  /// [RawTagInput.onCreate] makes. Null for a disabled suggestion.
  T? _valueOf(String text) {
    final t = text.trim();
    if (t.isEmpty) return null;
    for (final option in widget.options) {
      if (widget.displayStringForOption(option).toLowerCase() ==
          t.toLowerCase()) {
        return _enabled(option) ? option : null;
      }
    }
    final made = widget.onCreate?.call(t);
    return made != null && widget.options.contains(made) && !_enabled(made)
        ? null
        : made;
  }

  void _textChanged() {
    final text = _controller.text;
    final separator = widget.separators.where(text.contains);
    if (separator.isEmpty ||
        (widget.onCreate == null && widget.options.isEmpty)) {
      return;
    }
    // One suggestion's whole name is no list of tags: the autocomplete puts
    // "Chen, Mara" in the field as it is picked.
    if (widget.options
        .followedBy(_run.found)
        .any((option) => widget.displayStringForOption(option) == text)) {
      return;
    }
    var parts = [text];
    for (final s in widget.separators) {
      parts = [for (final p in parts) ...p.split(s)];
    }
    // The text after the last separator is still being typed.
    final rest = parts.removeLast();
    final added = <T>[];
    for (final part in parts) {
      final value = _valueOf(part);
      if (value != null && !_has(value) && !added.contains(value)) {
        added.add(value);
      }
    }
    final room = widget.maxTags == null
        ? added.length
        : (widget.maxTags! - widget.values.length).clamp(0, added.length);
    if (room > 0) _emit([...widget.values, ...added.take(room)]);
    _controller.value = TextEditingValue(
      text: rest.trimLeft(),
      selection: TextSelection.collapsed(offset: rest.trimLeft().length),
    );
  }

  void _submit(VoidCallback pick) {
    _picked = false;
    final retries = _run.retries;
    if (!_keys.submit()) pick();
    // An option taken, or a failed search run again: no tag from the words.
    if (_picked || _run.retries != retries) return;
    final value = _valueOf(_controller.text);
    if (value != null && !_has(value) && !_full) {
      _add(value);
      _controller.clear();
    }
  }

  void _focusTag(int index) {
    if (index < 0 || index >= _tagNodes.length) return;
    _tagNodes[index].requestFocus();
  }

  KeyEventResult _fieldKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (isShortcutHeld) return KeyEventResult.ignored;
    final selection = _controller.selection;
    final atStart =
        selection.isCollapsed && selection.baseOffset <= 0 ||
        _controller.text.isEmpty;
    if (!atStart || widget.values.isEmpty) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final back = rtl
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowLeft;
    if (key == LogicalKeyboardKey.backspace && _controller.text.isEmpty ||
        key == back) {
      _focusTag(widget.values.length - 1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  KeyEventResult _tagKey(int index, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (isShortcutHeld) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final before = rtl
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowLeft;
    final after = rtl
        ? LogicalKeyboardKey.arrowLeft
        : LogicalKeyboardKey.arrowRight;
    if (key == LogicalKeyboardKey.backspace ||
        key == LogicalKeyboardKey.delete) {
      _remove(index);
      return KeyEventResult.handled;
    }
    if (key == before) {
      if (index > 0) _focusTag(index - 1);
      return KeyEventResult.handled;
    }
    if (key == after || key == LogicalKeyboardKey.escape) {
      if (key == after && index < widget.values.length - 1) {
        _focusTag(index + 1);
      } else {
        _field.requestFocus();
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Widget _tag(BuildContext context, int index) {
    final value = widget.values[index];
    final node = _tagNodes[index];
    return Focus(
      key: ValueKey<Object>(value),
      focusNode: node,
      canRequestFocus: _isEnabled,
      skipTraversal: true,
      // The tag's own node takes the focus: a screen reader stops once on
      // each tag, never on a blank node round it.
      includeSemantics: false,
      onFocusChange: (focused) => setState(
        () => _focusedTag = focused
            ? index
            : (_focusedTag == index ? null : _focusedTag),
      ),
      onKeyEvent: (node, event) => _tagKey(index, event),
      // The entry's reach stays off each tag.
      child: RawFieldWordsTag(
        child: Semantics(
          container: true,
          focusable: _isEnabled && node.canRequestFocus,
          focused: _focusedTag == index,
          // As Focus does for its own node (not on iOS: flutter/flutter#150030).
          onFocus:
              _isEnabled &&
                  defaultTargetPlatform != TargetPlatform.iOS &&
                  node.canRequestFocus
              ? node.requestFocus
              : null,
          customSemanticsActions: !_isEnabled
              ? null
              : {
                  CustomSemanticsAction(
                    label:
                        widget.deleteLabel ??
                        RawWidgetsLocalizations.of(context).tagInputDeleteLabel,
                  ): () =>
                      _remove(index),
                },
          child: _keys.notPressed(
            widget.tagBuilder(
              context,
              value,
              RawTagDetails(
                focused: _focusedTag == index,
                onDeleted: () => _remove(index),
                index: index,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Whether the list shows the search's states itself: loading or failed.
  bool get _live =>
      widget.search != null &&
      (widget.loadingBuilder != null || widget.errorBuilder != null);

  void _searched() {
    if (!mounted || !_live || _run.loading || _run.dropped) return;
    _run.error == null
        ? _words.told(context, any: _run.found.any((o) => !_has(o)))
        : _words.failed();
  }

  FutureOr<Iterable<Object>> _find(TextEditingValue value) {
    if (_full) return const [];
    final search = widget.search;
    if (search == null) {
      final query = value.text.trim().toLowerCase();
      final found = query.isEmpty
          ? widget.options
          : widget.options.where(
              (o) => widget
                  .displayStringForOption(o)
                  .toLowerCase()
                  .contains(query),
            );
      return found.where((o) => !_has(o));
    }
    final debounce = widget.debounceDuration;
    if (_live) {
      // A failure the list cannot show is reported.
      unawaited(
        _run.run(
          value.text,
          search,
          debounce: debounce,
          report: widget.errorBuilder == null,
        ),
      );
      return const [_searching];
    }
    return _run
        .run(value.text, search, debounce: debounce, report: true)
        .then((found) => (found ?? const []).where((o) => !_has(o)));
  }

  bool _enabled(T option) => widget.isOptionEnabled?.call(option) ?? true;

  RawOptionsSurfaceBuilder? get _surfaceBuilder =>
      rawListSurface(widget.surfaceBuilder, motion: widget.motion);

  @override
  Widget build(BuildContext context) {
    // The words of a RawInputDecorator round it, which the entry carries.
    final words = RawFieldWords.maybeOf(context);
    final field = FlutterPortal(
      // In a menu, its options are no items of the menu.
      child: MenuScope.none(
        child: ListWords(
          isQuiet: _live,
          child: RawAutocomplete<Object>(
            // Below the tags and the field, as a combobox's list, unless only
            // above has room for them.
            optionsViewOpenDirection: rawListDirection(
              OptionsViewOpenDirection.down,
              flipped: _above,
            ),
            textEditingController: _controller,
            focusNode: _field,
            optionsBuilder: _find,
            displayStringForOption: (option) => identical(option, _searching)
                ? _controller.text
                : widget.displayStringForOption(
                    (option is RawPick ? option.option : option) as T,
                  ),
            onSelected: (picked) {
              if (identical(picked, _searching)) return;
              final option = (picked is RawPick ? picked.option : picked) as T;
              if (!_enabled(option)) return;
              _picked = true;
              _add(option);
              // After the autocomplete has set the text to the option's: clear it,
              // so the field is ready for the next tag and suggestions return.
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _controller.clear();
              });
            },
            // The tags and the field together, so the suggestions open from the
            // whole of it.
            fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
              final field = Focus(
                canRequestFocus: false,
                skipTraversal: true,
                includeSemantics: false,
                onKeyEvent: _fieldKey,
                // ui_core's keys over the autocomplete's, as RawCombobox's.
                child: _keys.field(
                  controller,
                  ValueListenableBuilder<bool>(
                    valueListenable: _keys.opened,
                    builder: (context, open, _) => ListOpen(
                      open: open,
                      child: widget.fieldBuilder(
                        context,
                        RawComboboxField(
                          controller: controller,
                          focusNode: focusNode,
                          submit: () => _submit(onSubmitted),
                          isOpen: open,
                        ),
                      ),
                    ),
                  ),
                ),
              );
              // The entry is one node with its text field, and says the name,
              // error and help of a field round it; the tags beside it keep their
              // own, each with its remove action.
              final node = RawFieldWordsEntry(
                isInField: words != null,
                name: words?.name,
                hint: words?.hint,
                invalid: words?.invalid ?? false,
                required: words?.required ?? false,
                child: field,
              );
              // Round it always: the text field would be built anew, without the
              // keyboard, as a field comes round all this to say an error.
              final entry = RawFieldWordsCarried(
                isOn: words != null,
                child: node,
              );
              final tags = [
                for (var i = 0; i < widget.values.length; i++) _tag(context, i),
              ];
              final laid =
                  widget.layoutBuilder?.call(context, tags, entry) ??
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [...tags, entry],
                  );
              // Explicit child nodes, as RawCombobox's: the OverlayPortal's
              // annotation would otherwise stretch the field's node over the tags.
              // The room round the tags and the entry lets the entry's target be as
              // high as the field where no tag stands.
              return ListWords.inside(
                Semantics(
                  explicitChildNodes: true,
                  child: _keys.pressed(RawFieldWordsRoom(child: laid)),
                ),
              );
            },
            // A pick in the list is a press in a popover the field is in, which
            // stays open.
            optionsViewBuilder: (context, onSelected, options) =>
                ListWords.inside(
                  OverlayOrder(
                    child: RawPopoverTapRegion(
                      child: RawListSide(
                        field: this.context,
                        asked: OptionsViewOpenDirection.down,
                        opensUp: _above,
                        onFlip: (above) {
                          if (mounted && above != _above) {
                            setState(() => _above = above);
                          }
                        },
                        child: RawListSideScope(
                          side: _side,
                          child: RawListPlace(
                            child:
                                options.length == 1 &&
                                    identical(options.single, _searching)
                                ? RawSearchScope(
                                    run: _run,
                                    child: ListenableBuilder(
                                      listenable: _run,
                                      builder: (context, _) {
                                        final view = _searchView(
                                          context,
                                          onSelected,
                                        );
                                        return identical(view, _nothing)
                                            ? view
                                            : _keys.surface(view);
                                      },
                                    ),
                                  )
                                : _keys.surface(
                                    _list(
                                      options.cast<T>().toList(),
                                      onSelected,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
          ),
        ),
      ),
    );
    return rawListMoved(
      field,
      motion: widget.motion,
      closeMotion: widget.closeMotion,
      side: _side,
      surfaceBuilder: widget.surfaceBuilder,
    );
  }

  RawPopoverSide get _side =>
      _above ? RawPopoverSide.above : RawPopoverSide.below;

  // A search's states, as the list shows them.
  Widget _searchView(
    BuildContext context,
    AutocompleteOnSelected<Object> onSelected,
  ) {
    // A search the list's closing dropped runs again as it opens: pending.
    final pending = _run.loading || _run.dropped;
    final loading = widget.loadingBuilder;
    if (pending && loading != null) {
      return rawSearchLoading(context, loading, _surfaceBuilder);
    }
    final error = _run.error;
    final failed = widget.errorBuilder;
    if (error != null && failed != null && !pending) {
      return RawSearchFailure(
        keys: _keys,
        error: error,
        stackTrace: _run.stackTrace,
        retry: _run.retry,
        builder: failed,
        surfaceBuilder: _surfaceBuilder,
      );
    }
    final shown = error != null && !pending
        ? <T>[]
        : _run.found.where((o) => !_has(o)).toList();
    if (shown.isEmpty || _full) {
      // Nothing to show: the list closes, after this frame (a failure with
      // no errorBuilder was reported).
      if (!pending) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          // Unless a search started since.
          if (context.mounted && !_run.loading && !_run.dropped) {
            _keys.hide();
          }
        });
      }
      return _nothing;
    }
    return _list(shown, onSelected);
  }

  Widget _list(List<T> shown, AutocompleteOnSelected<Object> onSelected) {
    return RawOptionList<T>(
      keys: _keys,
      options: shown,
      foundFor: widget.search == null ? _controller.text : _run.found,
      start: shown.indexWhere(_enabled),
      onSelected: (option) {
        if (!_enabled(option)) return;
        _keys.closed();
        onSelected(RawPick(option));
      },
      value: null,
      isOptionEnabled: widget.isOptionEnabled,
      highlightFollowsPointer: widget.highlightFollowsPointer,
      focusedByKeysOnly: widget.focusedByKeysOnly,
      typed: _controller.text.isNotEmpty,
      displayStringForOption: widget.displayStringForOption,
      optionBuilder: widget.optionBuilder,
      surfaceBuilder: _surfaceBuilder,
      maxHeight: widget.optionsMaxHeight,
      padding: widget.optionsPadding,
      semanticLabel: widget.semanticLabel,
    );
  }
}
