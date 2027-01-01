/// A field that suggests options while you type, and one that takes several as
/// tags.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../glyphs.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/field.dart';
import '../helpers/kit_paint.dart';
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../helpers/text_entry.dart';
import '../localizations.dart';
import '../shapes.dart';
import '../theme.dart';
import '../helpers/message_reveal.dart';
import '../helpers/searching.dart';
import 'input.dart';
import 'pressable.dart';

String _text(Object option) => option.toString();

/// The padding of the open list.
EdgeInsets _cardInset(BuildContext context, MinimalStyle? style) {
  final t = context.minimalTheme;
  final rim = RawStyleOf([
    style,
    t.components.menu,
  ], const {}).borderSide(t.border, t.borderWidth);
  return EdgeInsets.all(rim.width + MinimalSpacing.s4);
}

/// The padding around the tags in the field.
const double _tagBoxInset = MinimalSpacing.s4;

/// The padding before a tag's text.
const double _tagWords = MinimalSpacing.s8;

/// The panel of the open list.
Widget _surface(BuildContext context, Widget list, MinimalStyle? style) =>
    Padding(
      padding: const EdgeInsets.symmetric(vertical: MinimalSpacing.s4),
      child: minimalKitArrival(
        context,
        RawCombobox.animationOf(context),
        RawCombobox.sideOf(context) ?? RawPopoverSide.below,
        MinimalKitPanel(
          style: style,
          padding: _cardInset(context, style),
          child: list,
        ),
      ),
    );

// As the list of a MinimalSelect.
const RawMotion _listMotion = RawMotion.spring(
  dampingRatio: 1,
  stiffness: 1400,
);

/// The shape of an option's highlight.
OutlinedBorder _rowShape(BuildContext context, MinimalStyle? style) {
  final t = context.minimalTheme;
  final card = RawStyleOf([style, t.components.menu], const {});
  final rim = card.borderSide(t.border, t.borderWidth);
  final room = card.paddingIn(context);
  return MinimalShapes.inset(
    card.outline(t, RawCorner.medium),
    rim.width +
        (room == null
            ? MinimalSpacing.s4
            : _startOf(room, Directionality.of(context))),
  );
}

/// The start side of [padding] in [direction].
double _startOf(EdgeInsetsGeometry padding, TextDirection direction) {
  final p = padding.resolve(direction);
  return direction == TextDirection.ltr ? p.left : p.right;
}

/// The space before the options in the panel.
double _cardStart(BuildContext context, MinimalStyle? style) {
  final t = context.minimalTheme;
  final card = RawStyleOf([
    style,
    t.components.menu,
  ], const {}).paddingIn(context);
  return _startOf(
    card ?? _cardInset(context, style),
    Directionality.of(context),
  );
}

/// The padding that lines an option up with the field's text.
double _rowStart(BuildContext context, double value, MinimalStyle? style) =>
    math.max(0, value - _cardStart(context, style));

/// A text field that suggests [options] while you type, such as a city or a
/// person.
///
/// With [requireSelection] it can only hold one of the options. Use [search] to
/// look them up on a server; the list then shows that it is loading, and a
/// button to try again after an error.
///
/// ```dart
/// MinimalCombobox<String>(labelText: 'City', options: const ['Lisbon', 'London', 'Lyon'], value: city, onSelected: setCity)
/// ```
class MinimalCombobox<T extends Object> extends StatelessWidget {
  /// A field that suggests [options], or what [search] finds.
  const MinimalCombobox({
    super.key,
    this.options = const [],
    this.search,
    this.debounceDuration,
    this.displayStringForOption = _text,
    this.value,
    this.onSelected,
    this.requireSelection = false,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.icon,
    this.enabled = true,
    this.controller,
    this.focusNode,
    this.style,
    this.listStyle,
    this.autofocus = false,
  });

  /// The options, filtered by what is typed. Capitals make no difference.
  final Iterable<T> options;

  /// Finds the options for the text, in place of [options]. It can take time
  /// and fail.
  final RawOptionSearch<T>? search;

  /// How long to wait after the last letter before calling [search]; null
  /// doesn't wait.
  final Duration? debounceDuration;

  /// The text of an option, in the list and in the field.
  final String Function(T option) displayStringForOption;

  /// The selected option.
  final T? value;

  /// Called with the option that is selected.
  final ValueChanged<T>? onSelected;

  /// Whether it can only hold an option: other text goes back to [value]'s when
  /// the field loses the focus.
  final bool requireSelection;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// An icon at the start.
  final Widget? icon;

  /// Whether it can be used.
  final bool enabled;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [MinimalComponentThemes.textField].
  ///
  /// Doesn't use `foregroundColor`, `overlayColor` and `tapTargetSize`.
  final MinimalStyle? style;

  /// The style of its list, over [MinimalComponentThemes.menu].
  final MinimalStyle? listStyle;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    // The options' words start on the field's value.
    final start = _rowStart(
      context,
      minimalFieldTextStart(context, style, icon: icon != null),
      listStyle,
    );
    return RawCombobox<T>(
      options: options,
      search: search,
      debounceDuration: debounceDuration,
      displayStringForOption: displayStringForOption,
      value: value,
      onSelected: onSelected,
      // One place, which the pointer and the keys move, as in a native menu;
      // the keys' has the ring, as a select's.
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      requireSelection: requireSelection,
      controller: controller,
      focusNode: focusNode,
      semanticLabel: labelText,
      fieldBuilder: (context, field) => MinimalFieldOpenScope(
        open: field.isOpen,
        child: MinimalTextField(
          labelText: labelText,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          icon: icon,
          enabled: enabled,
          controller: field.controller,
          focusNode: field.focusNode,
          autofocus: autofocus,
          // Enter in onEditingComplete, with no onSubmitted: the field keeps the
          // focus, and Flutter restarts the text input of a field told of a submit
          // that still holds it, which in a browser then takes no typing.
          onEditingComplete: field.submit,
          style: style,
          trailing: Padding(
            padding: const EdgeInsetsDirectional.only(end: MinimalSpacing.s8),
            child: MinimalGlyph(
              RawGlyph.dropdown,
              size: MinimalIconSize.i16,
              color: t.textTertiary,
            ),
          ),
        ),
      ),
      optionBuilder: (context, option, states) => MinimalKitRow(
        states: states,
        label: Text(displayStringForOption(option)),
        checked: states.chosen,
        choosing: value != null,
        start: start,
        style: listStyle,
        shape: _rowShape(context, listStyle),
        ring: true,
      ),
      motion: _listMotion,
      surfaceBuilder: (context, list) => _surface(context, list, listStyle),
      // Words no option fits say so where the rows would stand, quiet.
      // (Its height is the row's: the overlay offers the whole room below.)
      emptyBuilder: (context) => Container(
        constraints: const BoxConstraints(minHeight: 32),
        padding: EdgeInsetsDirectional.only(
          start: start,
          end: MinimalSpacing.s8,
          top: MinimalSpacing.s4,
          bottom: MinimalSpacing.s4,
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: Text(
            MinimalLocalizations.of(context).results(0),
            style: t.bodySmall.c(t.mutedForeground),
          ),
        ),
      ),
      loadingBuilder: (context) => minimalSearching(context, start: start),
      errorBuilder: (context, failed) =>
          minimalSearchFailed(context, failed, start: start, style: listStyle),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(ObjectFlagProperty<RawOptionSearch<T>>.has('search', search))
      ..add(
        DiagnosticsProperty<Duration>(
          'debounceDuration',
          debounceDuration,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<String Function(T option)>.has(
          'displayStringForOption',
          displayStringForOption,
        ),
      )
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onSelected', onSelected))
      ..add(
        FlagProperty(
          'requireSelection',
          value: requireSelection,
          ifTrue: 'requireSelection',
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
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
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>(
          'listStyle',
          listStyle,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// A field that holds several values as tags, such as labels or recipients.
/// While you type it suggests [options]; with [onCreate] it also takes other
/// text, on Enter or a comma.
///
/// Backspace in the empty field goes to the last tag, and once more removes it.
///
/// ```dart
/// MinimalMultiSelect<String>(labelText: 'Labels', values: labels, options: const ['Bug', 'Design', 'Docs'], onChanged: setLabels)
/// ```
class MinimalMultiSelect<T extends Object> extends StatefulWidget {
  /// A field with the tags [values].
  const MinimalMultiSelect({
    super.key,
    required this.values,
    this.onChanged,
    this.options = const [],
    this.search,
    this.debounceDuration,
    this.displayStringForOption = _text,
    this.onCreate,
    this.maxTags,
    this.labelText,
    this.semanticLabel,
    this.hintText,
    this.helperText,
    this.errorText,
    this.style,
    this.listStyle,
    this.focusNode,
    this.autofocus = false,
  });

  /// The selected values.
  final List<T> values;

  /// Called with the new values; null disables it.
  final ValueChanged<List<T>>? onChanged;

  /// The options it suggests, without those already selected.
  final Iterable<T> options;

  /// Finds the options for the text, in place of [options]. It can take time
  /// and fail.
  final RawOptionSearch<T>? search;

  /// How long to wait after the last letter before calling [search]; null
  /// doesn't wait.
  final Duration? debounceDuration;

  /// The text of a value.
  final String Function(T value) displayStringForOption;

  /// Makes a value from text that isn't an option; return null to refuse it.
  /// When this is null, only options can be selected.
  final T? Function(String text)? onCreate;

  /// The most tags it takes; null for no limit.
  final int? maxTags;

  /// The label above it.
  final String? labelText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Its style, over [MinimalComponentThemes.textField].
  ///
  /// Uses only `backgroundColor`, `sideColor`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding` and `minimumSize`.
  final MinimalStyle? style;

  /// The style of its list, over [MinimalComponentThemes.menu].
  final MinimalStyle? listStyle;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  @override
  State<MinimalMultiSelect<T>> createState() => _MinimalMultiSelectState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(
        ObjectFlagProperty<ValueChanged<List<T>>>.has('onChanged', onChanged),
      )
      ..add(IterableProperty<T>('options', options))
      ..add(ObjectFlagProperty<RawOptionSearch<T>>.has('search', search))
      ..add(
        DiagnosticsProperty<Duration>(
          'debounceDuration',
          debounceDuration,
          defaultValue: null,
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
      ..add(IntProperty('maxTags', maxTags, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>(
          'listStyle',
          listStyle,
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
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

class _MinimalMultiSelectState<T extends Object>
    extends State<MinimalMultiSelect<T>> {
  FocusNode? _owned;

  /// The focus node that was given, or else its own.
  FocusNode get _focus =>
      widget.focusNode ??
      (_owned ??= FocusNode(debugLabel: 'MinimalMultiSelect'));

  /// Whether it can be used.
  bool get _enabled => widget.onChanged != null;

  void _changed(List<T> values) {
    if (_enabled) widget.onChanged?.call(values);
  }

  @override
  void dispose() {
    _owned?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final words = MinimalLocalizations.of(context);
    final label = widget.labelText;
    final name = label ?? widget.semanticLabel;
    // The suggestions open on the box's edges (ui_core opens them from the
    // layout, which draws the box); their words start on the tags' words:
    // the box's rim and inset, a tag's hairline and its leading air.
    final tagBox = RawStyleOf([widget.style, t.components.textField], const {});
    final height =
        tagBox.minimumSize?.height ??
        minimalGrownHeight(
          context,
          t.density.height(MinimalChromeMetrics.control),
        );
    // A run can grow to the editable line before the nominal control height,
    // especially at 200% text or compact density. Its chips fill that line.
    final entryLine = minimalLineHeight(context, t.body);
    final least = math.max(entryLine, MinimalIconSize.i14 + 2 * t.hairline);
    final rim = tagBox.borderSide(t.border, t.borderWidth).width;
    // Less room round them in a field too low for it, so it is no higher.
    final room =
        tagBox.paddingIn(context) ??
        EdgeInsets.all(
          ((height - 2 * rim - least) / 2)
              .clamp(0.0, _tagBoxInset)
              .floorToDouble(),
        );
    final inset = rim + room.resolve(Directionality.of(context)).top;
    final tagHeight = math.max(least, height - 2 * inset);
    // The tap floor where the field stands: inside it the field's own parts
    // read none, so its runs of tags space themselves by this one.
    final tapFloor = minimalTapTargetHeight(context);
    final fieldStart = minimalFieldTextStart(context, widget.style);
    final textStart = math.max(
      0.0,
      fieldStart - rim - _startOf(room, Directionality.of(context)),
    );
    // The same with and without tags: the open list doesn't move with the
    // first one.
    final start = _rowStart(context, fieldStart, widget.listStyle);

    Widget tag(T value, RawTagDetails tag) {
      final name = widget.displayStringForOption(value);
      // Concentric inside the field's own outline, whatever radius a style
      // gives it.
      final shape = MinimalShapes.inset(
        tagBox.outline(t, RawCorner.small),
        inset,
      );
      return Container(
        height: tagHeight,
        padding: const EdgeInsetsDirectional.only(
          start: _tagWords,
          end: MinimalSpacing.s2,
        ),
        decoration: minimalFrame(
          shape,
          fill: t.muted,
          side: minimalLineSide(t.border, t.hairline),
        ),
        foregroundDecoration: minimalStateLayer(t, shape, {
          if (tag.focused) WidgetState.focused,
        }, gapColor: minimalBackgroundColor(context)),
        // A tap on the tag's rim lands inside, on the part under it: the
        // rim is the remove key's too, not a pixel no tap reaches.
        child: MinimalTapReach(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  name,
                  style: t.caption.medium.c(t.foreground),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox.square(dimension: MinimalSpacing.s2),
              // The remove key stands the tag's whole height, so the box's
              // air above and below the tag reaches it.
              if (_enabled)
                SizedBox(
                  height: tagHeight - 2 * t.hairline,
                  child: MinimalPressable(
                    onPressed: tag.onDeleted,
                    focusable: false,
                    semanticLabel: words.removeItem(name),
                    shape: MinimalShapes.inset(shape, MinimalSpacing.s2),
                    child: SizedBox.square(
                      dimension: MinimalIconSize.i16,
                      child: MinimalGlyph(
                        RawGlyph.close,
                        size: MinimalIconSize.i14,
                        color: t.mutedForeground,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    Widget group(Widget child) => RawInputGroup(
      focusNode: _focus,
      enabled: _enabled,
      isError: widget.errorText != null,
      child: child,
      builder: (context, states, child) {
        final so = RawStyleOf([widget.style, t.components.textField], states);
        final shape = so.outline(t, RawCorner.small);
        final within = states.contains(WidgetState.focused);
        return Container(
          constraints: BoxConstraints(
            minHeight:
                so.minimumSize?.height ??
                minimalGrownHeight(
                  context,
                  t.density.height(MinimalChromeMetrics.control),
                ),
          ),
          decoration: minimalFrame(
            shape,
            fill: so.backgroundColor ?? (states.off ? t.sunken : t.card),
            side: so.borderSide(
              states.wrong
                  ? t.destructive
                  : within
                  ? t.ring
                  : t.border,
              t.borderWidth,
            ),
          ),
          foregroundDecoration: minimalFocusEdge(
            t,
            shown: within,
            invalid: states.wrong,
            shape: shape,
          ),
          child: MinimalTapReach(
            child: Padding(
              padding: so.paddingIn(context) ?? room,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: child,
              ),
            ),
          ),
        );
      },
    );

    final input = RawTagInput<T>(
      values: widget.values,
      onChanged: _changed,
      // One place, as the combobox's.
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      options: widget.options,
      search: widget.search,
      debounceDuration: widget.debounceDuration,
      displayStringForOption: widget.displayStringForOption,
      onCreate: widget.onCreate,
      maxTags: widget.maxTags,
      focusNode: _focus,
      semanticLabel: name,
      deleteLabel: words.remove,
      fieldBuilder: (context, field) {
        Widget text = MinimalBareTextField(
          controller: field.controller,
          focusNode: field.focusNode,
          autofocus: widget.autofocus,
          enabled: _enabled,
          // Enter in onEditingComplete, with no onSubmitted: the field keeps the
          // focus, and Flutter restarts the text input of a field told of a submit
          // that still holds it, which in a browser then takes no typing.
          onEditingComplete: field.submit,
          style: t.body.c(t.foreground),
          hint: widget.values.isEmpty ? widget.hintText : null,
          hintStyle: t.body.c(t.mutedForeground),
        );
        // The line by its capitals, level with the tags' words beside it.
        text = minimalCapLabel(text);
        // Without tags the text starts where a text field's does. The padding
        // stays, at none, when there is a tag: a wrapper that came and went
        // would build the field again with the first tag and after the last,
        // and the user could not go on typing.
        text = Padding(
          padding: EdgeInsetsDirectional.only(
            start: widget.values.isEmpty ? textStart : 0,
          ),
          child: text,
        );
        // The input says whether the suggestions are showing.
        text = Semantics(label: name, expanded: field.isOpen, child: text);
        return text;
      },
      optionBuilder: (context, option, states) => MinimalKitRow(
        states: states,
        label: Text(widget.displayStringForOption(option)),
        start: start,
        style: widget.listStyle,
        shape: _rowShape(context, widget.listStyle),
        ring: true,
      ),
      tagBuilder: (context, value, d) => tag(value, d),
      motion: _listMotion,
      surfaceBuilder: (context, list) =>
          _surface(context, list, widget.listStyle),
      loadingBuilder: (context) => minimalSearching(context, start: start),
      errorBuilder: (context, failed) => minimalSearchFailed(
        context,
        failed,
        start: start,
        style: widget.listStyle,
      ),
      // The box round the tags and the entry: the suggestions open from it.
      // A tap in the box's air above or below the tags reaches the one
      // under it.
      layoutBuilder: (context, tags, field) => group(
        MinimalTapReach(
          // The tags' targets take the air between them.
          // On touch the runs stand far enough apart that each remove key
          // (its tag and half the air either side) keeps the tap floor.
          child: RawChipGroup(
            spacing: MinimalSpacing.s4,
            runSpacing: math.max(MinimalSpacing.s4, tapFloor - tagHeight),
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ...tags,
              // The entry's node reaches as far as its outline: a tap past
              // its line lands on it.
              MinimalFieldTarget(
                child: ConstrainedBox(
                  // Alone, it is as wide as the box, for the hint to stand in.
                  constraints: widget.values.isEmpty
                      ? const BoxConstraints(minWidth: double.infinity)
                      : const BoxConstraints(minWidth: 72, maxWidth: 240),
                  child: IntrinsicWidth(child: field),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    // ui_core's decorator names the field by the label and gives it the
    // error and the help as its hint; Minimal draws the words.
    final column = RawInputDecorator(
      labelText: label,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: _enabled,
      focusNode: _focus,
      // For a finger there is space above and below the field, also with
      // several rows of tags: those at its edges need it as one row does.
      child: MinimalTapBand(
        childHeight: tagHeight + 2 * inset,
        child: minimalInlineTargets(context, input),
      ),
      builder: (context, parts) {
        final name = parts.label;
        final message = parts.error ?? parts.helper;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (name != null) ...[
              DefaultTextStyle.merge(
                style: t.caption.medium.c(t.foreground),
                child: name,
              ),
              const SizedBox.square(dimension: MinimalChromeMetrics.iconGap),
            ],
            parts.control,
            // The line grows open and fades in (and out), never jumps.
            MinimalMessageReveal(
              id: parts.errorText,
              child: !(message != null)
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(
                        top: MinimalChromeMetrics.iconGap,
                      ),
                      child: DefaultTextStyle.merge(
                        style: t.caption.c(
                          parts.errorText != null
                              ? t.destructiveText
                              : t.mutedForeground,
                        ),
                        child: message,
                      ),
                    ),
            ),
          ],
        );
      },
    );
    // Disabled, the field says so round its glyphs and words alike.
    return _enabled
        ? column
        : Semantics(
            enabled: false,
            child: Opacity(opacity: t.disabledOpacity, child: column),
          );
  }
}
