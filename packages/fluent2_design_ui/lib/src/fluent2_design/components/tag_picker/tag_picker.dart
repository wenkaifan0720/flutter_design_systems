import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../styled.dart';
import '../../icons.dart';
import '../../localizations.dart';
import '../../parts/cap_label.dart';
import '../../parts/keys_shown.dart';
import '../../parts/search_states.dart';
import '../../parts/well.dart';
import '../../theme.dart';
import '../dropdown/dropdown.dart';
import '../input/field_core.dart';
import '../pressable/pressable.dart';
import '../../parts/words.dart';

/// A chosen tag's space at its start, and after its dismiss glyph: Fluent's
/// TagPicker tag (5), so its text and glyph sit on the field's own
/// 6-in keyline with the tag's 1 px stroke; off the 4-pt grid on purpose.
const double _tagStart = 5;

/// A tag picker's size: 32 tall empty, 34 with its tags (20), or 40 and
/// 42 (its tags 24).
enum Fluent2MultiSelectSize {
  /// The medium size.
  medium,

  /// The large size.
  large,
}

/// Fluent 2's TagPicker: a field-styled control (32 tall, 12 in at each
/// side, the brand underline while it holds focus) holding the chosen
/// [options] as filled tags (20 tall, Fluent's grey, caption1 in
/// the second text colour, a 12 dismiss glyph that turns brand under the
/// pointer; a press on a tag takes it away), then a text input that
/// filters the options not yet chosen into a listbox under the field (the
/// list closes when nothing matches); the arrows move the active option
/// round the list, past an option out of use. Enter or a press adds the
/// active option; a comma adds what was typed when it names an option; Backspace
/// or Left in an empty input moves to the last tag, where Backspace or
/// Delete takes it away and the arrows walk the tags; Escape closes the
/// list. An app's [search] can find the options instead, the list saying
/// "Loading" while it runs and offering "Try again" when it fails. Null
/// [onChanged] draws it disabled. Read as a text field named
/// [semanticLabel], each tag a button "Remove …" with a Remove action. The
/// behaviour is ui_core's RawTagInput; Fluent 2 paints the
/// field, the tags and the list.
///
/// ```dart
/// Fluent2MultiSelect(semanticLabel: 'Invite', options: people, selected: invited, onChanged: (v) => setState(() => invited = v))
/// ```
class Fluent2MultiSelect<T> extends StatefulWidget {
  /// A select of [options] that takes several, shown as tags.
  const Fluent2MultiSelect({
    required this.options,
    required this.selected,
    required this.onChanged,
    this.semanticLabel,
    this.hintText,
    this.hint,
    this.appearance = Fluent2InputAppearance.outline,
    this.size = Fluent2MultiSelectSize.medium,
    this.invalid = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.search,
    this.debounceDuration,
    super.key,
  });

  /// This field's own look, slot by slot, over the text field theme
  /// ([Fluent2ThemeData.textFieldTheme]): the slots [Fluent2FieldFrame]
  /// names.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize`, `depth` and `shadows`.
  final Fluent2Style? style;

  /// The options, in order.
  final List<Fluent2Option<T>> options;

  /// The chosen options' values, in the order chosen.
  final List<T> selected;

  /// Called with the values chosen after each change; null puts it out of use.
  final ValueChanged<List<T>>? onChanged;

  /// What a screen reader calls the field; null reads the surrounding form
  /// field's label.
  final String? semanticLabel;

  /// The input's empty words; null is "Add people" in the app's language.
  final String? hintText;

  /// [hintText] as a widget of the app's own, drawn in its place in the
  /// placeholder's type and text colour; [hintText] (or a [Text]'s words) still names
  /// the field to a screen reader.
  final Widget? hint;

  /// {@macro fluent2.appearance}
  final Fluent2InputAppearance appearance;

  /// Fluent's `size`: how large it is drawn.
  final Fluent2MultiSelectSize size;

  /// {@macro fluent2.invalid}
  final bool invalid;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// Finds the options for the typed words, in place of filtering
  /// [options]: an app's own search, at once or on its way. Only the latest
  /// words' answer shows. While it is on its way the list shows a spinner and
  /// "Loading"; when it throws, the list says the search failed and offers
  /// "Try again", which Down reaches, the input keeping the focus.
  final FutureOr<Iterable<Fluent2Option<T>>> Function(String query)? search;

  /// How long typing rests before [search] runs: one search a pause, not
  /// one a letter. Null runs it at every change.
  final Duration? debounceDuration;

  @override
  State<Fluent2MultiSelect<T>> createState() => _Fluent2MultiSelectState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<Fluent2Option<T>>('options', options))
      ..add(IterableProperty<T>('selected', selected))
      ..add(
        ObjectFlagProperty<ValueChanged<List<T>>?>.has('onChanged', onChanged),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(fluent2WidgetProperty('hint', hint, defaultValue: null))
      ..add(
        EnumProperty<Fluent2InputAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2InputAppearance.outline,
        ),
      )
      ..add(
        EnumProperty<Fluent2MultiSelectSize>(
          'size',
          size,
          defaultValue: Fluent2MultiSelectSize.medium,
        ),
      )
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        ObjectFlagProperty<
          FutureOr<Iterable<Fluent2Option<T>>> Function(String query)?
        >.has('search', search),
      )
      ..add(
        DiagnosticsProperty<Duration>(
          'debounceDuration',
          debounceDuration,
          defaultValue: null,
        ),
      );
  }
}

class _Fluent2MultiSelectState<T> extends State<Fluent2MultiSelect<T>> {
  FocusNode? _ownFocus;
  FocusNode get _focus =>
      widget.focusNode ?? (_ownFocus ??= FocusNode(debugLabel: 'tag picker'));
  final _text = TextEditingController();

  // Focus anywhere in the control, the input or a tag: the frame's
  // underline.
  bool _within = false;

  bool get _live => widget.onChanged != null;

  @override
  void initState() {
    super.initState();
    Fluent2KeysShown.addListener(_keysShown);
  }

  void _keysShown() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    Fluent2KeysShown.removeListener(_keysShown);
    _ownFocus?.dispose();
    _text.dispose();
    super.dispose();
  }

  // The options taken so far, which a search may have found outside
  // [Fluent2MultiSelect.options].
  final Map<T, Fluent2Option<T>> _taken = {};

  List<Fluent2Option<T>> get _chosen => [
    for (final v in widget.selected)
      widget.options.firstWhere(
        (o) => o.value == v,
        orElse: () => _taken[v] ?? Fluent2Option<T>(v, '$v'),
      ),
  ];

  // RawTagInput hands back the tags it now holds. Its list and Enter pass over an
  // option out of use; a comma takes the option the words name without
  // asking: keep a disabled one out.
  void _change(List<Fluent2Option<T>> next) {
    final change = widget.onChanged;
    if (change == null) return;
    for (final o in next) {
      _taken[o.value] = o;
    }
    final kept = [
      for (final o in next)
        if (o.enabled || widget.selected.contains(o.value)) o.value,
    ];
    if (listEquals(kept, widget.selected)) return;
    change(kept);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final scope = Fluent2FieldScope.maybeOf(context);
    final live = _live;
    final large = widget.size == Fluent2MultiSelectSize.large;
    final look = Fluent2StyleOf([widget.style, t.textFieldTheme], const {});
    final type = t.body1.merge(look.textStyle);
    final vertical = large ? t.spacing.s : t.spacing.sNudge;
    final gap = large ? t.spacing.sNudge : t.spacing.xs;
    final name = widget.semanticLabel ?? scope?.label;
    final words = Fluent2Localizations.of(context);
    return RawTagInput<Fluent2Option<T>>(
      values: _chosen,
      options: widget.options,
      onChanged: _change,
      isOptionEnabled: (o) => o.enabled,
      // Fluent paints the pointer's row (a neutral fill) and the keys' (the
      // focus ring) apart, and neither looks like the chosen option, so each
      // keeps its own.
      highlightFollowsPointer: false,
      displayStringForOption: (o) => o.label,
      search: widget.search,
      debounceDuration: widget.debounceDuration,
      loadingBuilder: widget.search == null ? null : fluent2SearchLoading,
      errorBuilder: widget.search == null ? null : fluent2SearchFailed,
      controller: _text,
      focusNode: _focus,
      semanticLabel: name,
      deleteLabel: words.removeAction,
      fieldBuilder: (context, field) => Semantics(
        label: name,
        expanded: field.isOpen,
        child: Fluent2FieldEditor(
          isError: widget.invalid || (scope?.invalid ?? false),
          autofocus: widget.autofocus,
          controller: field.controller,
          focusNode: field.focusNode,
          enabled: live,
          // Enter adds the active option and the field keeps the focus and
          // its text input, for the next name (no onSubmitted: see
          // onEditingComplete).
          onEditingComplete: field.submit,
          style: type.c(
            live ? c.neutralForeground1 : c.neutralForegroundDisabled,
          ),
          hint: widget.selected.isEmpty
              ? (widget.hintText ?? words.addPeople)
              : null,
          hintWidget: widget.selected.isEmpty ? widget.hint : null,
          hintStyle: type.c(
            live
                ? fluent2PlaceholderColor(t, widget.appearance)
                : c.neutralForegroundDisabled,
          ),
        ),
      ),
      optionBuilder: (context, o, states) => Fluent2OptionSurface(
        content: o.labelWidget,
        label: o.label,
        icon: o.icon,
        secondary: o.secondary,
        selected: false,
        // The keys' ring shows after a key, not on a list a press opened.
        highlighted:
            states.contains(WidgetState.focused) && Fluent2KeysShown.shown,
        states: states,
      ),
      surfaceBuilder: (context, list) => Padding(
        padding: EdgeInsets.only(top: t.spacing.xs),
        child: Fluent2PopoverSurface(child: list),
      ),
      tagBuilder: (context, o, tag) => LayoutBuilder(
        builder: (context, box) => _Tag(
          label: o.label,
          removeLabel: words.remove(o.label),
          large: large,
          maxWidth: box.maxWidth,
          focused: tag.focused,
          onRemove: live ? tag.onDeleted : null,
        ),
      ),
      layoutBuilder: (context, tags, field) => Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onFocusChange: (inside) => setState(() => _within = inside),
        child: Fluent2FieldFrame(
          appearance: widget.appearance,
          style: widget.style,
          focused: _within,
          enabled: live,
          invalid: widget.invalid || (scope?.invalid ?? false),
          textNode: true,
          minHeight: large ? 40 : 32,
          cursor: SystemMouseCursors.text,
          padding: EdgeInsetsDirectional.only(
            start: t.spacing.m,
            end: t.spacing.s,
          ),
          child: Row(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final room = box.maxWidth;
                    // Fluent's TagPickerGroup: 6 (8 large) over and under its
                    // tags inside the stroke, so the field stands 34 (42)
                    // tall with a row of tags. The input stays the group's
                    // last child, so it keeps its place (and its focus) as
                    // tags come and go.
                    return Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: tags.isEmpty ? 0 : vertical,
                      ),
                      child: RawChipGroup(
                        spacing: gap,
                        runSpacing: gap,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          ...tags,
                          SizedBox(
                            width: tags.isEmpty
                                ? room
                                : (room < 120 ? room : 120),
                            // Beside tags the words are their own node:
                            // under a finger as tall as the tags' targets
                            // (the floor), so the line grows no taller.
                            height: tags.isEmpty
                                ? null
                                : Fluent2Layout.controlExtent(
                                    context,
                                    large ? 24 : 20,
                                  ),
                            // The whole box is the words' target, not
                            // only their line.
                            child: Fluent2EditorTaps(child: field),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              SizedBox(width: t.spacing.xxs),
              // The pointer's way to the list: the field holds the keyboard
              // and speaks for it, so the chevron is no tab stop or node.
              ExcludeFocus(
                child: ExcludeSemantics(
                  child: Fluent2Pressable(
                    semantics: false,
                    onPressed: live
                        ? () => _focus.hasFocus
                              ? _focus.unfocus()
                              : _focus.requestFocus()
                        : null,
                    child: Icon(
                      Fluent2Icons.chevronDown,
                      size: look.iconSize ?? 20,
                      color: live
                          ? c.neutralStrokeAccessible
                          : c.neutralForegroundDisabled,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A chosen option: Fluent's filled Tag at extra-small (20 tall, 5 in,
/// caption1) or small (24, body1), the whole tag a button that takes it
/// away. The keyboard reaches it through RawTagInput's arrows, not Tab, so the
/// press takes no focus of its own and the ring follows [focused].
class _Tag extends StatelessWidget {
  const _Tag({
    required this.label,
    required this.removeLabel,
    required this.large,
    required this.maxWidth,
    required this.focused,
    required this.onRemove,
  });

  final String label;
  final String removeLabel;
  final bool large;
  final double maxWidth;
  final bool focused;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final face = _face(context);
    if (!focused) return face;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        face,
        const Positioned.fill(child: IgnorePointer(child: Fluent2FocusRing())),
      ],
    );
  }

  Widget _face(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final live = onRemove != null;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: ExcludeFocus(
        child: Fluent2Pressable(
          onPressed: onRemove,
          semanticLabel: removeLabel,
          ring: false,
          builder: (context, states) => Container(
            // Fluent's 24 (20), and taller with a large text size, so the
            // words are never sliced.
            constraints: BoxConstraints(minHeight: large ? 24 : 20),
            padding: const EdgeInsetsDirectional.only(start: _tagStart),
            decoration: BoxDecoration(
              color: live ? fluent2Well(t) : fluent2WellDisabled(t),
              borderRadius: BorderRadius.circular(t.radiusMedium),
              border: live
                  ? null
                  : Border.all(color: fluent2Step(t, c.neutralStrokeDisabled)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Fluent's picker tags are its small (24) and extra-small
                // (20) Tags: caption1, the words 2 in from each side, their
                // capitals on the tag's middle (Fluent's 2 of room under
                // its line box, `primaryText`'s padding, aims at the same).
                Flexible(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: t.spacing.xxs),
                    child: fluent2CapCentred(
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.caption1.c(
                          live
                              ? c.neutralForeground2
                              : c.neutralForegroundDisabled,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: t.spacing.xxs,
                    end: _tagStart,
                  ),
                  child: Icon(
                    large ? Fluent2Icons.dismiss16 : Fluent2Icons.dismiss12,
                    size: large ? 16 : 12,
                    color: !live
                        ? c.neutralForegroundDisabled
                        : states.press.pick(
                            c.neutralForeground2,
                            c.compoundBrandForeground1Hover,
                            c.compoundBrandForeground1Pressed,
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
