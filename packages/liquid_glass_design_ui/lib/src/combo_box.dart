import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawCombobox, RawComboboxField, rawReduceMotionOf;

import 'field_error.dart';
import 'field_keys.dart';
import 'fields.dart' show GlassTextField, GlassTextFieldStyle, fieldStyleOf;
import 'float.dart' show MenuChevron;
import 'hover.dart' show presentsAsDesktop;
import 'return_presses.dart';
import 'sizes.dart';
import 'suggestions.dart';
import 'tones.dart';
import 'squircle.dart';

String _words(Object value) => value.toString();

/// A text field with a list of options to choose from, or to narrow by typing, as AppKit's combo box.
///
/// With a Mac's sizes ([GlassSizes]) the field is AppKit's white box with a line, 26 high, with the accent's ring while it has the keyboard,
/// and the list drops from its bottom edge, its rows 18 high, the one the keys or the pointer are on filled with the accent, as AppKit's. iOS has no combo box: on an iPad the list is a pop-up of glass under the field, as iPadOS's search
/// suggestions, and on a phone a list of glass with the options in the accent between hairlines, as iOS's. The chevron at the field's end,
/// a tap in the field or Down opens the list with every option; typing narrows it to the options whose words contain what is typed. Up and
/// Down go through it, Enter or a tap takes one, and Escape or the chevron close it. A screen reader hears whether the list is open. Needs a
/// [GlassScope] above it.
///
/// ```dart
/// GlassComboBox<String>(
///   options: const ['Lisbon', 'Lagos', 'Porto'],
///   value: city,
///   onSelected: (value) => setState(() => city = value),
///   hintText: 'City',
/// )
/// ```
class GlassComboBox<T extends Object> extends StatefulWidget {
  /// Creates a combo box.
  const GlassComboBox({
    super.key,
    required this.options,
    this.value,
    this.onSelected,
    this.labelOf = _words,
    this.iconOf,
    this.hintText,
    this.requireSelection = false,
    this.fieldStyle,
    this.semanticLabel,
    this.errorText,
    this.brightness,
  });

  /// What the list offers.
  final Iterable<T> options;

  /// The option chosen; its words stand in the field while nothing else is typed.
  final T? value;

  /// Called with the option taken; null: it can't be used, and is faint.
  final ValueChanged<T>? onSelected;

  /// An option's words, in the field and in the list.
  final String Function(T value) labelOf;

  /// A small mark before an option's words in the list; null: none.
  final Widget? Function(T value)? iconOf;

  /// Shown while it is empty.
  final String? hintText;

  /// Whether only an option can stand in the field: words that are none go back to the chosen option's when the field loses the keys.
  final bool requireSelection;

  /// The field: a white box with a line with a Mac's sizes and a soft grey capsule elsewhere when null; or as asked, also a capsule of glass
  /// or no box.
  final GlassTextFieldStyle? fieldStyle;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// What is wrong with the choice, in words under it, or null. A screen reader hears them as they come, and the field as invalid.
  final String? errorText;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  State<GlassComboBox<T>> createState() => _GlassComboBoxState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onSelected != null, ifFalse: 'disabled'),
      )
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(
        FlagProperty(
          'requireSelection',
          value: requireSelection,
          ifTrue: 'require selection',
        ),
      )
      ..add(EnumProperty('fieldStyle', fieldStyle, defaultValue: null));
  }
}

class _GlassComboBoxState<T extends Object> extends State<GlassComboBox<T>> {
  // The options the list shows now: a phone's list draws a hairline above each but the first.
  List<T> _shown = const [];

  @override
  Widget build(BuildContext context) {
    final on = widget.onSelected != null, kind = SuggestionKind.of(context);
    final icons =
        widget.iconOf != null &&
        widget.options.any((o) => widget.iconOf!(o) != null);
    return FieldWithError(
      errorText: widget.errorText,
      enabled: on,
      start: FieldWithError.startOf(
        context,
        fieldStyleOf(context, widget.fieldStyle),
      ),
      brightness: widget.brightness,
      child: RawCombobox<T>(
        options: widget.options,
        search: (query) {
          final q = query.trim().toLowerCase();
          return _shown = [
            for (final o in widget.options)
              if (q.isEmpty || widget.labelOf(o).toLowerCase().contains(q)) o,
          ];
        },
        displayStringForOption: widget.labelOf,
        value: widget.value,
        onSelected: widget.onSelected,
        requireSelection: widget.requireSelection,
        // A pointer moves the list's mark as in a menu; a finger marks only the row it presses.
        highlightFollowsPointer: presentsAsDesktop(context),
        semanticLabel: widget.semanticLabel,
        fieldBuilder: (context, field) => _Field(
          field: field,
          hintText: widget.hintText,
          enabled: on,
          fieldStyle: fieldStyleOf(context, widget.fieldStyle),
          semanticLabel: widget.semanticLabel,
          brightness: widget.brightness,
        ),
        optionBuilder: (context, option, states) => SuggestionRow(
          kind: kind,
          label: widget.labelOf(option),
          icon: widget.iconOf?.call(option),
          icons: icons,
          states: states,
          first: _shown.isNotEmpty && identical(_shown.first, option),
          brightness: widget.brightness,
        ),
        surfaceBuilder: (context, list) => SuggestionPanel(
          kind: kind,
          list: list,
          brightness: widget.brightness,
        ),
      ),
    );
  }
}

// The field with its chevron at the end; a screen reader hears on it whether the list is open.
class _Field extends StatelessWidget {
  const _Field({
    required this.field,
    required this.hintText,
    required this.enabled,
    required this.fieldStyle,
    required this.semanticLabel,
    required this.brightness,
  });

  final RawComboboxField field;
  final String? hintText;
  final bool enabled;
  final GlassTextFieldStyle fieldStyle;
  final String? semanticLabel;
  final Brightness? brightness;

  // Opens the list, or closes it when it is open. Taking the keys opens it; giving them up closes it.
  void _toggle() {
    final node = field.focusNode;
    if (field.isOpen) {
      node.unfocus();
    } else if (node.hasFocus) {
      node.unfocus();
      WidgetsBinding.instance.addPostFrameCallback((_) => node.requestFocus());
    } else {
      node.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    // AppKit's box round a combo box is 26 high, 2 more than a text field's.
    final tall =
        GlassSizes.isDesktopOf(context) &&
        fieldStyle == GlassTextFieldStyle.bordered;
    return MergeSemantics(
      child: Semantics(
        expanded: enabled ? field.isOpen : null,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: tall ? 26 : 0),
          // The list closes as the field gives up the keyboard. A click beside it that leaves it the keyboard closes it as Escape does.
          child: FieldKeys(
            beside: () {
              if (field.isOpen) {
                Actions.maybeInvoke<Intent>(context, const DismissIntent());
              }
            },
            // With its list open Return takes the line that is marked.
            child: ReturnField(
              keeps: field.isOpen,
              child: GlassTextField(
                controller: field.controller,
                focusNode: field.focusNode,
                onEditingComplete: field.submit,
                hintText: hintText,
                enabled: enabled,
                fieldStyle: fieldStyle,
                semanticLabel: semanticLabel,
                brightness: brightness,
                trailing: ExcludeSemantics(
                  child: _Chevron(
                    open: field.isOpen,
                    enabled: enabled,
                    brightness: brightness,
                    onTap: _toggle,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// With a Mac's sizes AppKit's: a small grey key with a chevron, 20 by 16. On a phone or an iPad, where iOS has none, ours: a chevron in
// the field's quiet ink that turns up while the list is open.
class _Chevron extends StatelessWidget {
  const _Chevron({
    required this.open,
    required this.enabled,
    required this.brightness,
    required this.onTap,
  });

  final bool open, enabled;
  final Brightness? brightness;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final desk = GlassSizes.isDesktopOf(context),
        still = rawReduceMotionOf(context);
    return TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) {
        final ink = Color.lerp(
          const Color(0xFF000000),
          const Color(0xFFFFFFFF),
          dark,
        )!;
        final Widget mark;
        if (desk) {
          mark = DecoratedBox(
            decoration: ShapeDecoration(
              color: ink.withValues(alpha: dark > .5 ? .14 : .07),
              shape: GlassRoundedSuperellipseBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            child: SizedBox(
              width: 20,
              height: 16,
              child: Center(
                child: MenuChevron(
                  way: AxisDirection.down,
                  color: ink.withValues(alpha: enabled ? .85 : .25),
                  height: 7,
                  weight: 1.5,
                ),
              ),
            ),
          );
        } else {
          mark = SizedBox(
            width: 24,
            height: 24,
            child: Center(
              child: AnimatedRotation(
                turns: open ? .5 : 0,
                duration: still
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                child: MenuChevron(
                  way: AxisDirection.down,
                  color: ink.withValues(alpha: enabled ? .55 : .2),
                  height: 11,
                ),
              ),
            ),
          );
        }
        return MouseRegion(
          cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? onTap : null,
            child: mark,
          ),
        );
      },
    );
  }
}
