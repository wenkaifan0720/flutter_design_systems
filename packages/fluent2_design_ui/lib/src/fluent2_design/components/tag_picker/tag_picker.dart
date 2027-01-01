import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../styled.dart';
import '../../icons.dart';
import '../../localizations.dart';
import '../../parts/cap_label.dart';
import '../../parts/keys_shown.dart';
import '../../parts/mobile.dart';
import '../../parts/search_states.dart';
import '../../parts/well.dart';
import '../../theme.dart';
import '../dropdown/dropdown.dart';
import '../input/field_core.dart';
import '../pressable/pressable.dart';
import '../../parts/words.dart';

/// The space at the start and at the end of a tag.
const double _tagStart = 5;

/// The size of a [Fluent2MultiSelect].
enum Fluent2MultiSelectSize {
  /// 32 tall while it is empty.
  medium,

  /// 40 tall while it is empty.
  large,
}

/// A field to choose several options, which it shows as tags. Typing filters
/// the list; a press on a tag removes it. For one option, use
/// [Fluent2Combobox].
///
/// Set [search] to find the options elsewhere, such as on a server.
///
/// ```dart
/// Fluent2MultiSelect(semanticLabel: 'Invite', options: people, selected: invited, onChanged: (v) => setState(() => invited = v))
/// ```
class Fluent2MultiSelect<T> extends StatefulWidget {
  /// A field with [options], of which [selected] are chosen.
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

  /// Its style, over [Fluent2ThemeData.textFieldTheme].
  ///
  /// Doesn't use `foreground` and `tapTargetSize`. Also uses `depth` and
  /// `shadows`.
  final Fluent2Style? style;

  /// The options, in order.
  final List<Fluent2Option<T>> options;

  /// The values of the chosen options, in the order they were chosen.
  final List<T> selected;

  /// Called with the new values; null disables the field.
  final ValueChanged<List<T>>? onChanged;

  /// The name for a screen reader; when null, the surrounding form field's
  /// label.
  final String? semanticLabel;

  /// Shown while nothing is chosen; "Add people" in the app's language when
  /// null.
  final String? hintText;

  /// Shown instead of [hintText], which still names the field for a screen
  /// reader.
  final Widget? hint;

  /// {@macro fluent2.appearance}
  final Fluent2InputAppearance appearance;

  /// The size.
  final Fluent2MultiSelectSize size;

  /// {@macro fluent2.invalid}
  final bool invalid;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// Finds the options for the typed text, instead of filtering [options]. The
  /// list shows "Loading" while it runs, and "Try again" when it fails.
  final FutureOr<Iterable<Fluent2Option<T>>> Function(String query)? search;

  /// How long to wait after the last key before [search] runs; null runs it on
  /// every change.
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

  // Whether the list is open, for the chevron: the field is built after it.
  bool _isOpen = false;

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
    final m = Fluent2FieldMetrics.of(
      large ? Fluent2InputSize.large : Fluent2InputSize.medium,
      t,
      widget.appearance,
    );
    final look = Fluent2StyleOf([widget.style, t.textFieldTheme], const {});
    final type = t.body1.merge(look.textStyle);
    // With a mouse a small tag is pressed a little above and below it too, in
    // the space round the tags.
    final tagLine = math.max(
      large ? 24.0 : 20.0,
      MediaQuery.textScalerOf(context).scale(t.caption1.fontSize ?? 12) *
          (t.caption1.height ?? 1),
    );
    final past = Fluent2Layout.padded(context)
        ? 0.0
        : math.max(
            0.0,
            (Fluent2Layout.minTapTargetOf(context).height - tagLine) / 2,
          );
    final vertical = math.max(
      0.0,
      (large ? t.spacing.s : t.spacing.sNudge) - past,
    );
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
        expanded: _isOpen = field.isOpen,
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
      optionBuilder: (context, o, states) => Padding(
        padding: fluent2OptionGap(t),
        child: Fluent2OptionSurface(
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
      ),
      surfaceBuilder: (context, list) => Padding(
        // On both sides: the list may open upwards.
        padding: EdgeInsets.symmetric(vertical: t.spacing.xs),
        child: Fluent2PopoverSurface(
          padding: EdgeInsets.all(t.spacing.xs) - fluent2OptionGap(t),
          child: list,
        ),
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
          minHeight: fluent2OnMobile(t)
              ? m.height
              : large
              ? 40
              : 32,
          cursor: SystemMouseCursors.text,
          padding: EdgeInsetsDirectional.only(
            start: m.combined,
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
                          // As high for a press as the tags beside it. It
                          // is always there, so that the entry keeps its
                          // place and its focus.
                          RawTapTargetPadding(
                            minSize: Size(
                              0,
                              tags.isEmpty ? 0 : tagLine + 2 * past,
                            ),
                            mergeSemantics: false,
                            child: SizedBox(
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
                        ? () =>
                              _isOpen ? _focus.unfocus() : _focus.requestFocus()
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

/// The tag of a chosen option.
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

  // Round the tag as it is drawn, not round what takes the press.
  Widget _ringed(Widget tag) => !focused
      ? tag
      : Stack(
          fit: StackFit.passthrough,
          children: [
            tag,
            const Positioned.fill(
              child: IgnorePointer(child: Fluent2FocusRing()),
            ),
          ],
        );

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final live = onRemove != null;
    final press = Fluent2Pressable(
      onPressed: onRemove,
      semanticLabel: removeLabel,
      ring: false,
      builder: (context, states) => _ringed(
        Container(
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
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: ExcludeFocus(
        // For a finger the pressable has its own room round it.
        child: Fluent2Layout.padded(context)
            ? press
            : RawTapTargetPadding(
                minSize: Size(0, Fluent2Layout.minTapTargetOf(context).height),
                child: press,
              ),
      ),
    );
  }
}
