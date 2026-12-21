// Entry rows whose behaviour is ui_core's and whose every pixel is the look's: the password field, the input group,
// the combobox, the multi-select, the form row, the range slider and the colour picker.
import 'package:flutter/foundation.dart';

import 'dart:math' as math;

import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'actions.dart' show NeumorphicButtonGroup, NeumorphicToggleGroup;
import 'chrome_metrics.dart';
import 'controls.dart';
import 'component_themes.dart';
import 'editing.dart';
import 'entries.dart'
    show
        NeumorphicCheckRow,
        NeumorphicRadioGroup,
        NeumorphicRating,
        NeumorphicSegmentedButton;
import 'frames.dart';
import 'helpers/cap_label.dart';
import 'helpers/eased_lines.dart';
import 'helpers/error_line.dart';
import 'helpers/field_hooks.dart';
import 'helpers/geometry.dart' show neumorphicLinearGradient;
import 'helpers/field_list.dart' show NeumorphicFieldListOwner;
import 'helpers/panel.dart';
import 'helpers/pointer_depth.dart';
import 'helpers/reach.dart';
import 'helpers/text_entry.dart';
import 'localizations.dart';
import 'shapes.dart';
import 'tell.dart' show NeumorphicCircularProgressIndicator;
import 'theme.dart';
import 'wheel_picker.dart' show NeumorphicWheelPicker;
import 'helpers/out_of_use.dart';
import 'helpers/moulded.dart';
import 'helpers/corners.dart';
import 'helpers/relief.dart';
import 'styled.dart';
import 'helpers/icon_slot.dart';

import 'helpers/slot.dart';

/// A field's label above it: the text a text field draws, silent because the input speaks them itself.
class _Label extends StatelessWidget {
  const _Label(this.label, {this.lit = false});

  /// The label: a [Text] drawn in the field's lettering, or any widget.
  final Widget label;

  /// Whether its field has focus: it names itself in the pigment's colour, as a text field's label does.
  final bool lit;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: NeumorphicFieldLabel(
      focused: lit,
      style: NeumorphicTheme.of(context).textTheme.caption
          .copyWith(fontWeight: FontWeight.w700),
      child: ExcludeSemantics(child: label),
    ),
  );
}

/// A field's failure, or else its help, under it: the lines a text field draws.
/// The help or the error under a field whose node says them (ui_core's decorator put them there): drawn out of the
/// tree, but for the error where the platform takes no announcements, which stays a live region, as the decorator's
/// own line does.
class _Under extends StatelessWidget {
  const _Under({this.error, this.helper});
  final String? error, helper;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final error = this.error;
    final helper = this.helper;
    // It eases in and out under the field.
    return NeumorphicHintSlot(
      child: error == null
          ? helper == null
                ? null
                : ExcludeSemantics(
                    key: const ValueKey<bool>(false),
                    child: Text(helper, style: t.textTheme.caption),
                  )
          : MediaQuery.supportsAnnounceOf(context)
          ? ExcludeSemantics(
              key: const ValueKey<bool>(true),
              child: NeumorphicErrorLine(live: false, child: Text(error)),
            )
          : NeumorphicErrorLine(child: Text(error)),
    );
  }
}

/// The text a field holds, with no frame of its own: the one line a group's or a tag field's frame stands around.
class _BareEditor extends StatelessWidget {
  const _BareEditor({
    required this.controller,
    required this.focusNode,
    this.hint,
    this.enabled = true,
    this.keyboardType,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.semanticLabel,
    this.style,
    this.node = true,
    this.expanded,
  });

  /// Whether its seat is the field's semantics node; false where the node is a reach round the whole box.
  final bool node;

  /// Whether the list the field opens is showing; null for a field that opens none.
  final bool? expanded;
  final TextEditingController controller;
  final FocusNode focusNode;
  final String? hint;
  final bool enabled;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Enter in a field that keeps the focus after it (never with [onSubmitted]).
  final VoidCallback? onEditingComplete;
  final String? semanticLabel;
  final NeumorphicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf(
      [style, t.textFieldStyle],
      {if (!enabled) WidgetState.disabled},
    );
    final text = neumorphicEntryStyle(
      t.textTheme.body
          .merge(look.textStyle)
          .copyWith(color: look.foregroundColor),
    );
    // The frame around it is the group's or the tag field's; the seat is a target tall, its line centred.
    return NeumorphicEntrySeat(
      height: NeumorphicChromeMetrics.targetOf(context).height,
      focusNode: focusNode,
      enabled: enabled,
      label: semanticLabel,
      node: node,
      expanded: expanded,
      // One line, on the seat's middle by its capitals, as the text field's.
      child: neumorphicLabel(
        RawTextField(
          controller: controller,
          focusNode: focusNode,
          enabled: enabled,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          keyboardType: keyboardType,
          // What Material's field laid under the look's words, the words winning.
          style: _materialBody.merge(text),
          cursorColor: t.colors.text,
          cursorWidth: 1.5,
          hintText: hint,
          builder: (context, field) => field.hintText == null
              ? field.editableText
              : RawTextFieldHint(
                  field: field,
                  hint: Text(
                    field.hintText!,
                    style: text.copyWith(
                      color: look.foregroundColor ?? t.colors.textTertiary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
          keyboardAppearance: NeumorphicTheme.of(context).colors.dark
              ? Brightness.dark
              : Brightness.light,
          contextMenuBuilder: NeumorphicTextContextMenu.editable,
          selectionControls: NeumorphicTextSelectionControls.of(
            defaultTargetPlatform,
          ),
          magnifierConfiguration: NeumorphicTextMagnifier.configuration,
        ),
      ),
    );
  }
}

/// A password's field: the text field with its eye, hidden until asked, and autofill told what it holds.
///
/// ```dart
/// NeumorphicPasswordField(labelText: 'Password', onChanged: setPassword)
/// ```
class NeumorphicPasswordField extends StatelessWidget {
  /// Creates a [NeumorphicPasswordField].
  const NeumorphicPasswordField({
    super.key,
    this.controller,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.focusNode,
    this.autofocus = false,
    this.enabled = true,
    this.newPassword = false,
    this.style,
  });

  /// An optional caller-owned controller.
  final TextEditingController? controller;

  /// The text above the field, and its spoken name.
  final String? labelText;

  /// Placeholder text.
  final String? hintText;

  /// Supporting text under the field.
  final String? helperText;

  /// Validation text; non-null marks the field invalid.
  final String? errorText;

  /// Receives each edit.
  final ValueChanged<String>? onChanged;

  /// Receives the text when the keyboard submits it.
  final ValueChanged<String>? onSubmitted;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// An optional caller-owned focus node.
  final FocusNode? focusNode;

  /// Whether it asks for focus when first shown.
  final bool autofocus;

  /// Whether the field takes input.
  final bool enabled;

  /// Whether this is a new password (autofill offers to make one) rather than the current one.
  final bool newPassword;

  /// Visual slots before the text-field component theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final NeumorphicStyle? style;

  @override
  Widget build(BuildContext context) => NeumorphicTextField(
    controller: controller,
    labelText: labelText,
    hintText: hintText,
    helperText: helperText,
    errorText: errorText,
    onChanged: onChanged,
    onSubmitted: onSubmitted,
    textInputAction: textInputAction,
    focusNode: focusNode,
    autofocus: autofocus,
    enabled: enabled,
    obscureText: true,
    keyboardType: TextInputType.visiblePassword,
    autofillHints: [
      newPassword ? AutofillHints.newPassword : AutofillHints.password,
    ],
    style: style,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        EnumProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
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
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      )
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(
        DiagnosticsProperty<bool>(
          'newPassword',
          newPassword,
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// A text field with add-ons joined to it in one groove: text before or after the value ("https://", ".com", "€"),
/// each behind an engraved line, and small parts at its ends. A press anywhere on the groove puts the caret in it, and
/// the whole groove rings while the field has focus.
///
/// ```dart
/// NeumorphicInputGroup(labelText: 'Website', prefix: 'https://', suffix: '.com', controller: site)
/// ```
class NeumorphicInputGroup extends StatefulWidget {
  /// Creates a [NeumorphicInputGroup].
  const NeumorphicInputGroup({
    super.key,
    this.labelText,
    this.controller,
    this.hintText,
    this.prefix,
    this.suffix,
    this.leading,
    this.trailing,
    this.onChanged,
    this.onSubmitted,
    this.errorText,
    this.helperText,
    this.enabled = true,
    this.keyboardType,
    this.focusNode,
    this.style,
  });

  /// The text above the groove, and the field's spoken name.
  final String? labelText;

  /// An optional caller-owned controller.
  final TextEditingController? controller;

  /// Placeholder text.
  final String? hintText;

  /// Text before the value.
  final String? prefix;

  /// Text after the value.
  final String? suffix;

  /// A glyph or small part at the groove's start.
  final Widget? leading;

  /// An action at the groove's end.
  final Widget? trailing;

  /// Receives each edit.
  final ValueChanged<String>? onChanged;

  /// Receives the text when the keyboard submits it.
  final ValueChanged<String>? onSubmitted;

  /// Validation text; non-null marks the field invalid.
  final String? errorText;

  /// Supporting text under the groove.
  final String? helperText;

  /// Whether the field takes input.
  final bool enabled;

  /// The keyboard the platform shows.
  final TextInputType? keyboardType;

  /// An optional caller-owned focus node.
  final FocusNode? focusNode;

  /// Visual slots before the text-field component theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final NeumorphicStyle? style;

  @override
  State<NeumorphicInputGroup> createState() => _NeumorphicInputGroupState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('prefix', prefix, defaultValue: null))
      ..add(StringProperty('suffix', suffix, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(
        DiagnosticsProperty<TextInputType>(
          'keyboardType',
          keyboardType,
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
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _NeumorphicInputGroupState extends State<NeumorphicInputGroup> {
  TextEditingController? _ownText;
  FocusNode? _ownFocus;

  TextEditingController get _text =>
      widget.controller ?? (_ownText ??= TextEditingController());
  FocusNode get _focus =>
      widget.focusNode ?? (_ownFocus ??= FocusNode(debugLabel: 'InputGroup'));

  @override
  void dispose() {
    _ownText?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final flat = NeumorphicFlatScope.of(context);
    // An add-on gives up width before the editor does: its words are cut rather than run past the groove.
    Widget addOn(String words, double most) => ExcludeSemantics(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: most),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Center(
            widthFactor: 1,
            child: Text(
              words,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              // The fixed words are part of the value, in the secondary ink: in the hint's own grey they read as a hint.
              style: t.textTheme.body.copyWith(color: c.textSecondary),
            ),
          ),
        ),
      ),
    );
    final line = Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 1,
            child: ColoredBox(color: flat ? c.quiet : c.crease),
          ),
          if (!flat)
            SizedBox(width: 1, child: ColoredBox(color: c.innerHighlight)),
        ],
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.labelText != null)
          ListenableBuilder(
            listenable: _focus,
            builder: (context, _) =>
                _Label(Text(widget.labelText!), lit: _focus.hasFocus),
          ),
        // The face keeps the density's height and the reach round it the platform's target, as a text field's: the
        // reach is the field's one node, and a press in it off the face reaches the line (in a 40-tall face the seat
        // alone would be a 40-tall target).
        // The help and the error join the group's node, from ui_core's decorator; the lines are drawn under the field.
        RawInputDecorator(
          helperText: widget.helperText,
          errorText: widget.errorText,
          enabled: widget.enabled,
          focusNode: _focus,
          builder: (context, parts) => parts.control,
          child: Semantics(
            container: true,
            label: [
              widget.labelText,
              widget.prefix,
              widget.suffix,
            ].whereType<String>().join(', '),
            child: NeumorphicReach(
              height: NeumorphicChromeMetrics.targetOf(context).height,
              child: RawInputGroup(
                focusNode: _focus,
                enabled: widget.enabled,
                isError: widget.errorText != null,
                builder: (context, states, child) => NeumorphicOutOfUse(
                  off: !widget.enabled,
                  // The field box's own groove, as a text field's: a shape
                  // given here took its corner's inset round the line.
                  child: NeumorphicFieldBox(
                    style: widget.style,
                    states: states,
                    padding: EdgeInsets.zero,
                    child: child,
                  ),
                ),
                child: LayoutBuilder(
                  builder: (context, box) {
                    // The add-ons keep their whole words while the editor keeps 80 px; narrower, the shorter keeps its whole
                    // words if they fit in half of what is left, and the longer takes the rest: shared in the measure of
                    // their words, twice the text cut both (http… and .c…).
                    double natural(String? words) {
                      if (words == null) return 0;
                      final painter = TextPainter(
                        text: TextSpan(text: words, style: t.textTheme.body),
                        textDirection: TextDirection.ltr,
                        textScaler: MediaQuery.textScalerOf(context),
                        maxLines: 1,
                      )..layout();
                      final w = painter.width + 24;
                      painter.dispose();
                      return w;
                    }

                    final wants = (
                      natural(widget.prefix),
                      natural(widget.suffix),
                    );
                    final room = box.maxWidth - 108;
                    double most(double want) {
                      if (!box.hasBoundedWidth || wants.$1 + wants.$2 <= room) {
                        return double.infinity;
                      }
                      final other = want == wants.$1 ? wants.$2 : wants.$1;
                      final whole = math.min(want, other) <= room / 2
                          ? math.min(want, other)
                          : room / 2;
                      // This one is the shorter (or the two are equal): its whole words, or half.
                      final floor = NeumorphicChromeMetrics.targetOf(context)
                          .width;
                      if (want <= other) return math.max(floor, whole);
                      return math.max(floor, room - whole);
                    }

                    // A text field's height: the density's control, or a line and its floor when the words are larger. Its
                    // own editor's intrinsic height would stand the group 54 tall among 40-tall fields.
                    final control = math.max(
                      t.density.height(48),
                      neumorphicLineHeight(context, t.textTheme.body) + 16,
                    );
                    // A link, an address or a number is written left to right in any page, its add-ons with it: set in a
                    // right-to-left page's direction, https:// your-home .com read ".com your-home //:https".
                    final leftToRight = const [
                      TextInputType.number,
                      TextInputType.phone,
                      TextInputType.datetime,
                      TextInputType.emailAddress,
                      TextInputType.url,
                    ].any((kind) => kind.index == widget.keyboardType?.index);
                    final group = SizedBox(
                      height: control,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (widget.prefix != null) ...[
                            addOn(widget.prefix!, most(wants.$1)),
                            line,
                          ],
                          if (widget.leading != null)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: 12,
                              ),
                              child: Center(child: widget.leading),
                            ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              child: Center(
                                child: _BareEditor(
                                  controller: _text,
                                  focusNode: _focus,
                                  hint: widget.hintText,
                                  enabled: widget.enabled,
                                  keyboardType: widget.keyboardType,
                                  onChanged: widget.onChanged,
                                  onSubmitted: widget.onSubmitted,
                                  style: widget.style,
                                  node: false,
                                  semanticLabel: [
                                    widget.labelText,
                                    widget.prefix,
                                    widget.suffix,
                                  ].whereType<String>().join(', '),
                                ),
                              ),
                            ),
                          ),
                          if (widget.trailing != null)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(end: 6),
                              child: Center(child: widget.trailing),
                            ),
                          if (widget.suffix != null) ...[
                            line,
                            addOn(widget.suffix!, most(wants.$2)),
                          ],
                        ],
                      ),
                    );
                    return leftToRight
                        ? Directionality(
                            textDirection: TextDirection.ltr,
                            child: group,
                          )
                        : group;
                  },
                ),
              ),
            ),
          ),
        ),
        _Under(error: widget.errorText, helper: widget.helperText),
      ],
    );
  }
}

/// A text field that suggests as one types and keeps one of [options]: the look's menu rises under it with the matches,
/// the arrows and the pointer move one lifted row (one place, as in a native menu), Enter takes it. With [requireSelection] text that match nothing go back to the last
/// choice when focus leaves.
///
/// ```dart
/// NeumorphicCombobox<String>(labelText: 'Town', options: towns, onSelected: setTown)
/// ```
class NeumorphicCombobox<T extends Object> extends StatelessWidget {
  /// Creates a [NeumorphicCombobox].
  const NeumorphicCombobox({
    super.key,
    required this.options,
    this.search,
    this.debounceDuration,
    this.labelText,
    this.hintText,
    this.value,
    this.onSelected,
    this.displayStringForOption,
    this.isOptionEnabled,
    this.requireSelection = false,
    this.errorText,
    this.helperText,
    this.enabled = true,
    this.style,
  });

  /// Everything it may suggest.
  final List<T> options;

  /// Finds the options for what is typed, in place of filtering [options]: a search over the network or a database.
  /// While it runs the list says it is loading; when it fails, the list says so and offers Try again (Down moves the
  /// keys there, Enter runs it), and the focus stays in the field.
  final RawOptionSearch<T>? search;

  /// How long typing rests before [search] runs; null runs it at every change.
  final Duration? debounceDuration;

  /// The text above the field, and its spoken name.
  final String? labelText;

  /// Placeholder text.
  final String? hintText;

  /// The current choice.
  final T? value;

  /// Receives a choice.
  final ValueChanged<T>? onSelected;

  /// An option's text; `toString` by default.
  final String Function(T option)? displayStringForOption;

  /// Whether an option can be taken; one that cannot is shown out of use, and the keys pass over it. All by default.
  final bool Function(T option)? isOptionEnabled;

  /// Whether the field must hold one of [options] when focus leaves it.
  final bool requireSelection;

  /// Validation text; non-null marks the field invalid.
  final String? errorText;

  /// Supporting text under the field.
  final String? helperText;

  /// Whether the field takes input.
  final bool enabled;

  /// Visual slots before the text-field component theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final NeumorphicStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = displayStringForOption ?? (T option) => option.toString();
    final t = NeumorphicTheme.of(context);
    // Its open list starts its options' words where the field starts its value.
    final list = neumorphicFieldPanelInsets(context);
    // The list hangs from the groove, so the label and the words under it stand outside what it is anchored to. It
    // stands clear of the groove, and while it is up the groove rests.
    return NeumorphicFieldListOwner(
      builder: (context, open, surface) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (labelText != null) _Label(Text(labelText!)),
          RawCombobox<T>(
            options: options,
            search: search,
            debounceDuration: debounceDuration,
            loadingBuilder: _searching,
            errorBuilder: (context, failure) =>
                _SearchFailed(failure: failure, list: list),
            value: value,
            onSelected: onSelected,
            displayStringForOption: words,
            isOptionEnabled: isOptionEnabled,
            // The pointer's row and the keys' place both stand up off the panel, so they are one place, as in a
            // native menu: the pointer moves the keys' place, and two rows never read as two current options.
            highlightFollowsPointer: true,
            requireSelection: requireSelection,
            semanticLabel: labelText,
            // The input says the label, the help and the error; the label stands above and the lines under the
            // whole, so the list opens at the groove.
            fieldBuilder: (context, field) => NeumorphicFieldHooks(
              nameOnly: true,
              lines: false,
              expanded: field.isOpen,
              child: NeumorphicTextField(
                labelText: labelText,
                hintText: hintText,
                helperText: helperText,
                errorText: errorText,
                enabled: enabled,
                style: style,
                controller: field.controller,
                focusNode: field.focusNode,
                // Enter keeps the focus here, so it comes in onEditingComplete with no onSubmitted: a submit that keeps the
                // focus restarts the text input, and in a browser the restarted input takes no typing.
                onEditingComplete: field.submit,
                trailing: ExcludeSemantics(
                  child: neumorphicGlyph(
                    context,
                    RawGlyph.sortable,
                    size: 18,
                    color: t.colors.textTertiary,
                  ),
                ),
              ),
            ),
            optionBuilder: (context, option, states) => NeumorphicPanelRow(
              label: Text(words(option)),
              states: states,
              checked: states.contains(WidgetState.selected),
              inset: list.row,
              panelInset: list.panel,
              checkAtEnd: true,
            ),
            surfaceBuilder: (context, rows) => surface(
              NeumorphicPanel(padding: EdgeInsets.all(list.panel), child: rows),
            ),
            emptyBuilder: (context) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Text(
                NeumorphicLocalizations.of(context).noResults,
                style: t.textTheme.caption,
              ),
            ),
          ),
          _Under(error: errorText, helper: helperText),
        ],
      ),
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
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onSelected', onSelected))
      ..add(
        ObjectFlagProperty<String Function(T option)>.has(
          'displayStringForOption',
          displayStringForOption,
        ),
      )
      ..add(
        ObjectFlagProperty<bool Function(T option)>.has(
          'isOptionEnabled',
          isOptionEnabled,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'requireSelection',
          requireSelection,
          defaultValue: false,
        ),
      )
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// Several choices in one groove, each a chip with its own ✕: type to find more among [options] (or, with [onCreate], to
/// add new ones), Backspace on an empty field takes the last chip, the arrows walk the chips. With no [onChanged] it is
/// out of use: its chips show without a ✕ and its field takes no typing.
///
/// ```dart
/// NeumorphicMultiSelect<String>(labelText: 'Guests', values: guests, onChanged: setGuests, options: people)
/// ```
class NeumorphicMultiSelect<T extends Object> extends StatefulWidget {
  /// Creates a [NeumorphicMultiSelect].
  const NeumorphicMultiSelect({
    super.key,
    required this.values,
    required this.onChanged,
    this.options = const [],
    this.search,
    this.debounceDuration,
    this.labelText,
    this.hintText,
    this.displayStringForOption,
    this.isOptionEnabled,
    this.onCreate,
    this.maxTags,
    this.errorText,
    this.helperText,
    this.style,
  }) : assert((maxTags ?? 1) > 0);

  /// The chosen values, in order.
  final List<T> values;

  /// Receives the new list; null puts the field out of use.
  final ValueChanged<List<T>>? onChanged;

  /// What it may suggest.
  final List<T> options;

  /// Finds the options for what is typed, in place of filtering [options]: a search over the network or a database.
  /// While it runs the list says it is loading; when it fails, the list says so and offers Try again (Down moves the
  /// keys there, Enter runs it), and the focus stays in the field.
  final RawOptionSearch<T>? search;

  /// How long typing rests before [search] runs; null runs it at every change.
  final Duration? debounceDuration;

  /// The text above the groove, and its spoken name.
  final String? labelText;

  /// Placeholder text.
  final String? hintText;

  /// A value's text; `toString` by default.
  final String Function(T value)? displayStringForOption;

  /// Whether an option can be taken; one that cannot is shown out of use, and the keys pass over it. All by default.
  final bool Function(T option)? isOptionEnabled;

  /// Makes a value from typed text (Enter or a comma); null allows only [options].
  final T? Function(String text)? onCreate;

  /// The most it holds.
  final int? maxTags;

  /// Validation text; non-null marks the field invalid.
  final String? errorText;

  /// Supporting text under the groove.
  final String? helperText;

  /// Visual slots before the text-field component theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final NeumorphicStyle? style;

  @override
  State<NeumorphicMultiSelect<T>> createState() =>
      _NeumorphicMultiSelectState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(
        ObjectFlagProperty<ValueChanged<List<T>>>.has('onChanged', onChanged),
      )
      ..add(
        IterableProperty<T>('options', options, defaultValue: const <Never>[]),
      )
      ..add(ObjectFlagProperty<RawOptionSearch<T>>.has('search', search))
      ..add(
        DiagnosticsProperty<Duration>(
          'debounceDuration',
          debounceDuration,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(T value)>.has(
          'displayStringForOption',
          displayStringForOption,
        ),
      )
      ..add(
        ObjectFlagProperty<bool Function(T option)>.has(
          'isOptionEnabled',
          isOptionEnabled,
        ),
      )
      ..add(
        ObjectFlagProperty<T? Function(String text)>.has('onCreate', onCreate),
      )
      ..add(IntProperty('maxTags', maxTags, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _NeumorphicMultiSelectState<T extends Object>
    extends State<NeumorphicMultiSelect<T>> {
  // The field's well deepens while its editor has the keys and its list is shut; a chip with the keys lifts itself, so
  // one thing at a time shows focus.
  bool _editing = false;

  // Out of use, the list never changes: the editor takes no focus, so no key reaches a tag.
  void _unchanged(List<T> _) {}

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    // Its open list starts its options' words where the field starts its value.
    final list = neumorphicFieldPanelInsets(context);
    final local = NeumorphicLocalizations.of(context);
    final words =
        widget.displayStringForOption ?? (T value) => value.toString();
    final shape = t.shapes.corner(t.shapes.well);
    final off = widget.onChanged == null;
    Widget chip(T value, VoidCallback? onDeleted) => NeumorphicChip(
      label: Text(words(value)),
      dense: true,
      isEnabled: !off,
      onDeleted: onDeleted,
      deleteLabel: local.remove(words(value)),
    );
    // Its list stands clear of the well, and while it is up the well rests.
    return NeumorphicFieldListOwner(
      builder: (context, open, surface) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.labelText != null) _Label(Text(widget.labelText!)),
          // The entry says the help and the error, from ui_core's decorator; the lines are drawn under the field.
          RawInputDecorator(
            helperText: widget.helperText,
            errorText: widget.errorText,
            enabled: !off,
            builder: (context, parts) => parts.control,
            child: RawTagInput<T>(
              values: widget.values,
              onChanged: widget.onChanged ?? _unchanged,
              options: widget.options,
              search: widget.search,
              debounceDuration: widget.debounceDuration,
              loadingBuilder: _searching,
              errorBuilder: (context, failure) =>
                  _SearchFailed(failure: failure, list: list),
              displayStringForOption: words,
              isOptionEnabled: widget.isOptionEnabled,
              // One place for the pointer and the keys, as the combobox's.
              highlightFollowsPointer: true,
              onCreate: widget.onCreate,
              maxTags: widget.maxTags,
              semanticLabel: widget.labelText,
              deleteLabel: local.remove('').trim(),
              fieldBuilder: (context, field) => Focus(
                canRequestFocus: false,
                skipTraversal: true,
                includeSemantics: false,
                onFocusChange: (on) => setState(() => _editing = on),
                child: _BareEditor(
                  controller: field.controller,
                  focusNode: field.focusNode,
                  enabled: !off,
                  // The hint stays under the chips: without it the words line read as an empty well under them.
                  hint: widget.hintText,
                  // Enter keeps the focus here, so it comes in onEditingComplete with no onSubmitted: a submit that keeps the
                  // focus restarts the text input, and in a browser the restarted input takes no typing.
                  onEditingComplete: field.submit,
                  style: widget.style,
                  semanticLabel: widget.labelText ?? widget.hintText,
                  expanded: field.isOpen,
                ),
              ),
              layoutBuilder: (context, tags, field) => NeumorphicOutOfUse(
                off: off,
                child: NeumorphicFieldBox(
                  style: widget.style,
                  multiline: true,
                  shape: shape,
                  states: {
                    if (_editing && !open) WidgetState.focused,
                    if (widget.errorText != null ||
                        RawInputDecorator.isErrorOf(context))
                      WidgetState.error,
                    if (off) WidgetState.disabled,
                  },
                  // The chips start where the words of any field start, and the words line goes on after the last chip,
                  // on its line while there is room, as one flow. With chips the flow stands further in above and
                  // below, 9 less the air its line leaves above a chip's face, so the first chip's face stands as far
                  // in from the well's top as from its side, square in its corner.
                  padding: EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: tags.isEmpty
                        ? 0
                        : math.max(0, 9 - _chipAir(context)),
                  ),
                  // Out of use, each chip is shown alone: no ✕, and no remove action for a screen reader.
                  child: _TagFlow(
                    line: NeumorphicChromeMetrics.lineOf(context),
                    children: [
                      if (off) ...[
                        for (final value in widget.values)
                          KeyedSubtree(
                            key: ValueKey<Object>(value),
                            child: chip(value, null),
                          ),
                      ] else
                        ...tags,
                      field,
                    ],
                  ),
                ),
              ),
              tagBuilder: (context, value, tag) {
                final face = chip(value, tag.onDeleted);
                if (!tag.focused) return face;
                return CustomPaint(
                  foregroundPainter: neumorphicFocusLift(t, t.shapes.capsule),
                  child: face,
                );
              },
              optionBuilder: (context, option, states) => NeumorphicPanelRow(
                label: Text(words(option)),
                states: states,
                checked: widget.values.contains(option),
                inset: list.row,
                panelInset: list.panel,
                checkAtEnd: true,
              ),
              surfaceBuilder: (context, rows) => surface(
                NeumorphicPanel(
                  padding: EdgeInsets.all(list.panel),
                  child: rows,
                ),
              ),
            ),
          ),
          _Under(error: widget.errorText, helper: widget.helperText),
        ],
      ),
    );
  }
}

// A search on its way, in the list's panel: the look's turning ring and its word. ui_core announces it as it
// appears.
Widget _searching(BuildContext context) => Padding(
  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  child: Row(
    children: [
      const ExcludeSemantics(
        child: NeumorphicCircularProgressIndicator(size: 18),
      ),
      const SizedBox(width: 10),
      Flexible(
        child: Text(
          NeumorphicLocalizations.of(context).loading,
          style: NeumorphicTheme.of(context).textTheme.caption,
        ),
      ),
    ],
  ),
);

// A search that failed, in the list's panel: what happened, and Try again as the list's one row. The keys light it from
// the field (ui_core's [RawSearchError.focused]) and it never takes the focus itself, as an option row does not; the
// pointer raises it and a press runs the search again.
class _SearchFailed extends StatefulWidget {
  const _SearchFailed({required this.failure, required this.list});

  final RawSearchError failure;
  final ({double panel, double row}) list;

  @override
  State<_SearchFailed> createState() => _SearchFailedState();
}

class _SearchFailedState extends State<_SearchFailed> {
  final _unfocusable = FocusNode(
    debugLabel: 'Try again',
    canRequestFocus: false,
    skipTraversal: true,
  );

  @override
  void dispose() {
    _unfocusable.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final label = NeumorphicLocalizations.of(context).tryAgain;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Text(
            RawWidgetsLocalizations.of(context).searchFailedMessage,
            style: t.textTheme.caption,
          ),
        ),
        RawButton(
          onPressed: widget.failure.retry,
          focusNode: _unfocusable,
          semanticLabel: label,
          builder: (context, states, _) => NeumorphicPanelRow(
            label: Text(label),
            states: {
              ...states,
              if (widget.failure.focused) WidgetState.focused,
            },
            inset: widget.list.row,
            panelInset: widget.list.panel,
          ),
        ),
      ],
    );
  }
}

/// A form row around any control: its label (with a required mark), the control, and its help or failure under it. A
/// single control speaks the label, help and failure itself, so it needs no name of its own (a slider's
/// `semanticLabel` can be left out), and one that names itself in the label's text is heard once; a group of controls ([group]: a segmented button, radios,
/// choices, chips in a wrap) is named by them, each control keeping its own node, so every one takes a tap from a screen
/// reader or a browser with semantics on. The drawn text is silent. In a `RawForm`, a `RawFormField` validates it
/// and the form focuses the first wrong field on submit.
///
/// ```dart
/// NeumorphicFormField(labelText: 'Email', helperText: 'The receipt goes here', required: true, child: NeumorphicTextField(controller: email))
/// ```
class NeumorphicFormField extends StatelessWidget {
  /// Creates a [NeumorphicFormField].
  const NeumorphicFormField({
    super.key,
    this.style,
    required this.child,
    this.label,
    this.labelText,
    this.helper,
    this.helperText,
    this.error,
    this.errorText,
    this.required = false,
    this.enabled = true,
    this.group,
  }) : _fieldset = false;

  // A fieldset round several controls: the label names them as a group, each keeps its node, and the group's node says
  // the error (ui_core's own choice for several controls).
  const NeumorphicFormField._fieldset({
    required this.child,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
  }) : style = null,
       label = null,
       helper = null,
       error = null,
       group = true,
       _fieldset = true;

  final bool _fieldset;

  /// The control.
  final Widget child;

  /// The label drawn above it, in place of [labelText]'s text; a screen reader reads [labelText], or the label's
  /// text when it is a [Text].
  final Widget? label;

  /// The text above it.
  final String? labelText;

  /// The help drawn under it, in place of [helperText]'s text.
  final Widget? helper;

  /// Supporting text under it.
  final String? helperText;

  /// The failure drawn under it, in place of [errorText]'s text; the field is in error while either is given.
  final Widget? error;

  /// Validation text; they replace the help.
  final String? errorText;

  /// Whether it must be filled: a mark after the label, "required" spoken.
  final bool required;

  /// Whether the control takes input.
  final bool enabled;

  /// Whether [child] is a group of controls, which the label names as a group while each control keeps its own node;
  /// false, one control, which takes the label as its own name. Null decides by [child]: the look's segmented button,
  /// radio group, choices, toggle, button and latch groups, and several parts in a row, column or wrap (chips, say), are
  /// a group, seen through an [Align], [Padding], [SizedBox] or [ConstrainedBox]. A group or a control that names itself
  /// in the label's text (a segmented button labelled as its field, a slider's `semanticLabel`) is heard once: the
  /// field adds no name of its own.
  final bool? group;

  // Merged into one node, a group's controls would give a tap on any of them to the first, so the controls after it
  // could not be reached by a tap.
  static bool _isGroup(Widget w) => switch (w) {
    NeumorphicSegmentedButton() ||
    NeumorphicRadioGroup() ||
    NeumorphicChoices() ||
    NeumorphicToggleGroup() ||
    NeumorphicButtonGroup() ||
    NeumorphicLatchGroup() ||
    Flex() ||
    Wrap() => true,
    Align(:final child?) ||
    Padding(:final child?) ||
    SizedBox(:final child?) ||
    ConstrainedBox(:final child?) => _isGroup(child),
    _ => false,
  };

  // The name a group or a control gives its own node, seen through the same wrappers.
  static String? _ownName(Widget w) => switch (w) {
    NeumorphicSegmentedButton(:final semanticLabel) ||
    NeumorphicRadioGroup(:final semanticLabel) ||
    NeumorphicToggleGroup(:final semanticLabel) ||
    NeumorphicButtonGroup(:final semanticLabel) => semanticLabel,
    NeumorphicSlider(:final semanticLabel) => semanticLabel,
    NeumorphicSwitch(:final semanticLabel) => semanticLabel,
    NeumorphicRating(:final semanticLabel) ||
    NeumorphicWheelPicker(:final semanticLabel) => semanticLabel,
    Align(:final child?) ||
    Padding(:final child?) ||
    SizedBox(:final child?) ||
    ConstrainedBox(:final child?) => _ownName(child),
    _ => null,
  };

  /// The part's own style, over the theme's [NeumorphicThemeData.formFieldStyle].
  ///
  /// Reads only `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final look = neumorphicStyleOf([
      style,
      t.formFieldStyle,
    ], NeumorphicStatesScope.of(context));
    final isGroup = group ?? _isGroup(child);
    // A group or a control that already says the label's words on its own node: the field draws the label but does not
    // say it, so it is read once, not "Depth, Depth" (ui_core's rule, which applies when a field decides for itself).
    // The words a screen reader reads; a widget slot draws in their place.
    final labelWords =
        labelText ?? neumorphicStringOf(label) ?? (label == null ? null : '');
    final helperWords =
        helperText ??
        neumorphicStringOf(helper) ??
        (helper == null ? null : '');
    final errorWords =
        errorText ?? neumorphicStringOf(error) ?? (error == null ? null : '');
    final own = _ownName(child)?.trim().toLowerCase();
    final heard =
        own != null &&
        own.isNotEmpty &&
        own == labelWords?.trim().toLowerCase();
    return RawInputDecorator(
      mergeSemantics: _fieldset ? null : !isGroup,
      labelText: heard ? null : labelWords,
      helperText: helperWords,
      errorText: errorWords,
      required: required,
      enabled: enabled,
      requiredHint: NeumorphicLocalizations.of(context).requiredField,
      builder: (context, parts) => neumorphicSized(
        look,
        Padding(
          padding: look.padding(Directionality.of(context)) ?? EdgeInsets.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if ((parts.labelText ?? (heard ? labelWords : null))
                  case final shown?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: DefaultTextStyle.merge(
                    // The one label style every field names itself in: a text field's, a select's, a date field's.
                    style: t.textTheme.caption
                        .copyWith(
                          fontWeight: FontWeight.w700,
                          color: parts.enabled ? null : c.textTertiary,
                        )
                        .merge(look.textStyle)
                        .copyWith(
                          color: parts.enabled ? look.foregroundColor : null,
                        ),
                    child: Row(
                      children: [
                        Flexible(
                          child: label != null
                              ? ExcludeSemantics(child: label!)
                              : parts.label ??
                                    ExcludeSemantics(child: Text(shown)),
                        ),
                        if (parts.required)
                          ExcludeSemantics(
                            child: Text(
                              ' *',
                              style: t.textTheme.caption.copyWith(
                                fontWeight: FontWeight.w700,
                                color: c.pigmentText,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              parts.control,
              // The help or the failure eases in under the field.
              NeumorphicHintSlot(
                child: parts.isError && parts.errorText != null
                    ? NeumorphicErrorLine(
                        live: false,
                        child: error ?? parts.error ?? Text(parts.errorText!),
                      )
                    : parts.helperText != null
                    ? DefaultTextStyle.merge(
                        style: t.textTheme.caption
                            .merge(look.textStyle)
                            .copyWith(color: look.foregroundColor),
                        child: helper != null
                            ? ExcludeSemantics(child: helper!)
                            : parts.helper ?? Text(parts.helperText!),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>('required', required, defaultValue: false),
      )
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(DiagnosticsProperty<bool>('group', group, defaultValue: null));
  }
}

/// How far Neumorphism sets a slider's track in from each side: half its thumb's 44 target, so a thumb's centre reaches
/// each end. A plain slider's groove runs to the column's edges with its thumb kept inside; a range's and a colour
/// strip's stopped this far short of the text above them.
const double _thumbReach = 22;

/// [track] run on by [_thumbReach] past each end of the space the look gives it, to the column's edges.
Widget _reachingEdges(Widget track) => LayoutBuilder(
  builder: (context, box) => OverflowBox(
    fit: OverflowBoxFit.deferToChild,
    minWidth: box.maxWidth + 2 * _thumbReach,
    maxWidth: box.maxWidth + 2 * _thumbReach,
    child: track,
  ),
);

/// A raised round handle, as the slider's thumb is (a colour's carries its colour as a point); it presses in while held.
class _Handle extends StatelessWidget {
  const _Handle({
    required this.states,
    this.size = 26,
    this.point,
    this.style,
    this.themeStyle,
  });
  final Set<WidgetState> states;
  final double size;

  /// The range slider's style and its part style, for its thumbs' fill, edge, shape and relief.
  final NeumorphicStyle? style, themeStyle;

  /// The colour point on the handle (a colour picker's); null: a plain thumb.
  final Color? point;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final circle = t.shapes.circle(size);
    final off = states.contains(WidgetState.disabled);
    return Center(
      child: CustomPaint(
        foregroundPainter: states.contains(WidgetState.focused)
            ? neumorphicFocusLift(t, circle)
            : neumorphicPointerSwell(t, circle, states, reach: .6),
        child: SizedBox.square(
          dimension: size,
          // Half a key's relief, as a slider's thumb has: a key's light cast reached over the fill beside it and
          // faded the pigment out short of the handle.
          child: NeumorphicTheme(
            data: t.copyWith(
              shapeScheme: t.shapeScheme.copyWith(
                depth: (t.shapeScheme.depth ?? 1) * .5,
              ),
            ),
            child: NeumorphicSurface(
              cast: NeumorphicSurfaceLevel.part,
              round: true,
              shape: circle,
              outlined: true,
              style: style,
              themeStyle: themeStyle,
              states: states,
              depression: states.contains(WidgetState.pressed) ? .6 : 0,
              // A plain thumb, as a slider's: the pigment point on a range's handles made two sliders of one kind
              // look apart. Only a colour's handle carries a point, the colour it stands on.
              child: point == null
                  ? const SizedBox.shrink()
                  : Center(
                      child: SizedBox.square(
                        dimension: size * .27,
                        child: DecoratedBox(
                          decoration: ShapeDecoration(
                            color: off ? c.textTertiary : point,
                            shape: t.shapes.circle(size * .27),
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
}

/// Two handles in one groove, choosing a span (a price from and to, nights from and to): the span between them is filled
/// with the pigment, and each handle takes the arrows on its own.
///
/// ```dart
/// NeumorphicRangeSlider(labelText: 'Price', values: const RawRangeValues(60, 140), max: 300, onChanged: setPrice)
/// ```
class NeumorphicRangeSlider extends StatelessWidget {
  /// Creates a [NeumorphicRangeSlider].
  const NeumorphicRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.label,
    this.labelText,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.minGap = 0,
    this.valueLabel,
    this.style,
  }) : assert((divisions ?? 1) > 0),
       assert(minGap >= 0);

  /// The span's two ends.
  final RawRangeValues values;

  /// Receives the new span; null puts it out of use.
  final ValueChanged<RawRangeValues>? onChanged;

  /// What is drawn above it, with the span's ends beside it, in place of [labelText]'s text.
  final Widget? label;

  /// The text above it; a screen reader names the two ends by them (or by [label]'s text when it is a [Text]).
  final String? labelText;

  /// The scale's ends.
  final double min, max;

  /// The steps the handles stop on.
  final int? divisions;

  /// The least the two ends may part by.
  final double minGap;

  /// An end's text; the number by default.
  final String Function(double value)? valueLabel;

  /// Visual overrides before the slider theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final NeumorphicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    // The words a screen reader names the ends by.
    final spoken = labelText ?? neumorphicStringOf(label);
    final local = NeumorphicLocalizations.of(context);
    String say(double v) => valueLabel?.call(v) ?? local.formatNumber(v);
    final live = onChanged != null;
    final look = neumorphicStyleOf(
      [style, t.sliderStyle],
      {if (!live) WidgetState.disabled},
    );
    return NeumorphicOutOfUse(
      off: !live,
      child: neumorphicSized(
        look,
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (label != null || labelText != null)
              ExcludeSemantics(
                child: Row(
                  children: [
                    Expanded(
                      child: neumorphicText(
                        label ?? Text(labelText!),
                        style: t.textTheme.body
                            .merge(look.textStyle)
                            .copyWith(color: look.foregroundColor),
                      ),
                    ),
                    Text(
                      '${say(values.start)} – ${say(values.end)}',
                      style: t.textTheme.caption.tabular
                          .copyWith(fontWeight: FontWeight.w700)
                          .merge(look.textStyle)
                          .copyWith(
                            color: look.foregroundColor ?? t.colors.text,
                          ),
                    ),
                  ],
                ),
              ),
            RawRangeSlider(
              values: values,
              onChanged: onChanged,
              min: min,
              max: max,
              divisions: divisions,
              minGap: minGap,
              semanticFormatterCallback: say,
              startLabel: spoken == null
                  ? local.minimum
                  : '$spoken, ${local.minimum}',
              endLabel: spoken == null
                  ? local.maximum
                  : '$spoken, ${local.maximum}',
              trackBuilder: (context, track) => _reachingEdges(
                SizedBox(
                  height: 8,
                  child: CustomPaint(
                    painter: _RangeTrack(
                      colors: t.colors,
                      elevation: neumorphicElevation(t, look),
                      border: neumorphicCut(context, look, t.shapes.capsule),
                      span: look.backgroundColor,
                      start: track.start,
                      end: track.end,
                      flat: NeumorphicFlatScope.of(context),
                      direction: Directionality.of(context),
                    ),
                  ),
                ),
              ),
              thumbBuilder: (context, index, states) => _Handle(
                states: states,
                style: style,
                themeStyle: t.sliderStyle,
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
      ..add(DiagnosticsProperty<RawRangeValues>('values', values))
      ..add(
        ObjectFlagProperty<ValueChanged<RawRangeValues>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 1))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(DoubleProperty('minGap', minGap, defaultValue: 0))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has(
          'valueLabel',
          valueLabel,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _RangeTrack extends CustomPainter {
  const _RangeTrack({
    required this.colors,
    required this.elevation,
    required this.border,
    this.span,
    required this.start,
    required this.end,
    required this.flat,
    required this.direction,
  });
  final NeumorphicColors colors;
  final NeumorphicReliefDepth elevation;
  final OutlinedBorder border;

  /// The span's colour between the handles; null: the pigment.
  final Color? span;
  final double start, end;
  final bool flat;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = border.getOuterPath(
      (Offset.zero & size).deflate(.75),
      textDirection: direction,
    );
    // By night the narrow groove's floor takes a shade of the quiet ink (the slider's does): its shadow alone vanished
    // on the dark wall.
    final floor = Color.lerp(colors.background, colors.textTertiary, .22)!;
    neumorphicPaintPressed(
      canvas,
      shape,
      colors,
      light: (const Offset(-1, -1), 2),
      dark: (const Offset(1, 1), 2),
      surface: colors.dark
          ? neumorphicLinearGradient(Offset.zero & size, 90, [floor, floor])
          : null,
      flat: flat,
      elevation: elevation,
    );
    // The groove runs to the column's edges; its fill still ends at the handles' centres, a reach in from each end.
    final rtl = direction == TextDirection.rtl;
    final run = math.max(0.0, size.width - 2 * _thumbReach);
    final a = _thumbReach + run * (rtl ? 1 - end : start);
    final b = _thumbReach + run * (rtl ? 1 - start : end);
    if (b - a <= 0) return;
    // The span is the groove's floor between the handles, under the groove's own shade in the pigment's tones: laid
    // over the groove, it would stand fuller than the groove beside it.
    final spanBox = Rect.fromLTRB(a, 0, b, size.height);
    canvas.save();
    canvas.clipRect(spanBox);
    neumorphicPaintPressed(
      canvas,
      shape,
      colors,
      light: (const Offset(-1, -1), 2),
      dark: (const Offset(1, 1), 2),
      tone: span ?? colors.pigment,
      surface: neumorphicLinearGradient(spanBox, 90, [
        span ?? colors.pigment,
        span ?? colors.pigment,
      ]),
      flat: flat,
      elevation: elevation,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RangeTrack o) =>
      o.colors != colors ||
      o.elevation != elevation ||
      o.border != border ||
      o.span != span ||
      o.start != start ||
      o.end != end ||
      o.flat != flat ||
      o.direction != direction;
}

/// A colour chosen on a saturation and brightness field and a hue strip (and an opacity strip with [showAlpha]), with
/// its hex beside a swatch. Every handle takes the arrows.
///
/// A [controller] is the caller's, made once and disposed with its owner. Without one the picker keeps its colour on a
/// controller of its own, starting on [initialColor], and tells [onChanged].
///
/// ```dart
/// NeumorphicColorPicker(controller: colour)
/// ```
///
/// ```dart
/// NeumorphicColorPicker(initialColor: NeumorphicTheme.of(context).colors.accent, onChanged: (colour) {})
/// ```
class NeumorphicColorPicker extends StatefulWidget {
  /// Creates a [NeumorphicColorPicker].
  const NeumorphicColorPicker({
    super.key,
    this.style,
    this.controller,
    this.initialColor = const Color(0xFF000000),
    this.onChanged,
    this.showAlpha = false,
    this.label,
    this.labelText,
  });

  /// The colour, with its hex. The caller keeps it and disposes it; when null, the picker makes its own, starting on
  /// [initialColor], and disposes it with itself.
  final RawColorController? controller;

  /// The colour the picker's own controller starts on, without a [controller]; later changes are not read.
  final Color initialColor;

  /// Called with the colour each time it changes.
  final ValueChanged<Color>? onChanged;

  /// Whether an opacity strip shows.
  final bool showAlpha;

  /// The picker's heading, drawn in place of [labelText]'s text.
  final Widget? label;

  /// The picker's heading text.
  final String? labelText;

  /// The picker's own style, over the theme's [NeumorphicThemeData.colorPickerStyle]: its shape, fill, edge and relief
  /// are the colour area's well, its fixed, least or most height the area's, its padding the space round the picker and
  /// its text the code's.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final NeumorphicStyle? style;
  @override
  State<NeumorphicColorPicker> createState() => _NeumorphicColorPickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(
        DiagnosticsProperty<RawColorController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        ColorProperty(
          'initialColor',
          initialColor,
          defaultValue: const Color(0xFF000000),
        ),
      )
      ..add(ObjectFlagProperty<ValueChanged<Color>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<bool>('showAlpha', showAlpha, defaultValue: false),
      )
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null));
  }
}

class _NeumorphicColorPickerState extends State<NeumorphicColorPicker> {
  // The picker's own controller, while the caller hands in none.
  RawColorController? _own;

  RawColorController get _controller =>
      widget.controller ?? (_own ??= RawColorController(widget.initialColor));

  // The colour last told to onChanged, so a change of hue alone on a grey tells no one.
  late Color _told;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
    _told = _controller.color;
  }

  @override
  void didUpdateWidget(NeumorphicColorPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller == oldWidget.controller) return;
    (oldWidget.controller ?? _own)?.removeListener(_changed);
    // A controller handed in takes over from the picker's own, which goes; one taken away leaves a new own one,
    // starting on the colour the picker showed.
    if (widget.controller != null) {
      _own?.dispose();
      _own = null;
    } else {
      _own = RawColorController(oldWidget.controller!.color);
    }
    _controller.addListener(_changed);
    _told = _controller.color;
  }

  void _changed() {
    final colour = _controller.color;
    if (colour == _told) return;
    _told = colour;
    widget.onChanged?.call(colour);
  }

  @override
  void dispose() {
    _controller.removeListener(_changed);
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final showAlpha = widget.showAlpha;
    final label = widget.label ?? neumorphicTextOf(widget.labelText);
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final look = neumorphicStyleOf([
      widget.style,
      t.colorPickerStyle,
    ], const {});
    final area = neumorphicCut(context, look, t.shapes.corner(t.shapes.well));
    final strip = t.shapes.capsule;
    final picker = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null) _Label(label),
        RawColorPicker(
          controller: controller,
          showAlpha: showAlpha,
          areaHeight: neumorphicSizeConstraints(look).constrainHeight(180),
          areaBuilder: (context, a) => NeumorphicSurface(
            cast: NeumorphicSurfaceLevel.well,
            shape: area,
            style: neumorphicSurfaceStyle([widget.style, t.colorPickerStyle]),
            padding: const EdgeInsets.all(4),
            child: ClipPath(
              clipper: ShapeBorderClipper(
                shape: NeumorphicShapes.inset(area, 4),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFFFFFFF),
                      HSVColor.fromAHSV(1, a.color.hue, 1, 1).toColor(),
                    ],
                  ),
                ),
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00000000), Color(0xFF000000)],
                    ),
                  ),
                  child: SizedBox.expand(),
                ),
              ),
            ),
          ),
          areaThumbBuilder: (context, a) =>
              _Handle(states: a.states, size: 22, point: a.color.toColor()),
          // The strip's colours lie in its groove, not as the groove's content: a capsule keeps content clear of its
          // curve by its radius, which is more than a 12 px strip's height, and the colours vanished in every family
          // but square.
          // The groove runs to the column's edges, as a slider's does; its colours run from start to end as the
          // handle does (right to left, the handle's hue sat over the mirrored one), each stop under the handle's
          // centre at its value.
          trackBuilder: (context, channel, colour) => _reachingEdges(
            SizedBox(
              height: 12,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  NeumorphicSurface(
                    cast: NeumorphicSurfaceLevel.groove,
                    shape: strip,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(2),
                    child: ClipPath(
                      clipper: ShapeBorderClipper(
                        shape: NeumorphicShapes.inset(strip, 2),
                      ),
                      child: LayoutBuilder(
                        builder: (context, box) {
                          final shown = box.maxWidth;
                          final run = shown + 4 - 2 * _thumbReach;
                          double at(double f) => shown <= 0 || run <= 0
                              ? f
                              : ((_thumbReach - 2 + f * run) / shown).clamp(
                                  0.0,
                                  1.0,
                                );
                          final colours = channel == RawColorChannel.alpha
                              ? [
                                  colour.withAlpha(0).toColor(),
                                  colour.withAlpha(1).toColor(),
                                ]
                              : [
                                  for (var h = 0; h <= 360; h += 60)
                                    HSVColor.fromAHSV(
                                      1,
                                      h.toDouble(),
                                      1,
                                      1,
                                    ).toColor(),
                                ];
                          return DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: AlignmentDirectional.centerStart,
                                end: AlignmentDirectional.centerEnd,
                                colors: colours,
                                stops: [
                                  for (var i = 0; i < colours.length; i++)
                                    at(i / (colours.length - 1)),
                                ],
                              ),
                            ),
                            child: const SizedBox.expand(),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          thumbBuilder: (context, states) => _Handle(states: states, size: 24),
          layoutBuilder: (context, parts) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, part) in parts.indexed) ...[
                if (i > 0) const SizedBox(height: 10),
                part,
              ],
              const SizedBox(height: 12),
              ListenableBuilder(
                listenable: controller,
                builder: (context, _) => Row(
                  children: [
                    SizedBox.square(
                      dimension: 32,
                      child: NeumorphicSurface(
                        cast: NeumorphicSurfaceLevel.groove,
                        shape: t.shapes.corner(t.shapes.cap),
                        padding: const EdgeInsets.all(3),
                        child: DecoratedBox(
                          decoration: ShapeDecoration(
                            color: controller.color,
                            // Nested 3 in, round the well's own centres.
                            shape: NeumorphicShapes.nested(
                              t.shapes.corner(t.shapes.cap),
                              3,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        // ui_core's hex carries its own '#'; a code is written left to right in any page (B5624C#).
                        controller.hex,
                        textDirection: TextDirection.ltr,
                        style: t.textTheme.body.tabular
                            .copyWith(color: c.text)
                            .merge(look.textStyle)
                            .copyWith(color: look.foregroundColor),
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
    final room = look.padding(Directionality.of(context));
    return room == null ? picker : Padding(padding: room, child: picker);
  }
}

/// A tag field's chips in lines, [spacing] apart along a line and [runSpacing] between lines, each line's parts on its
/// middle, and its text lines (the last child) after the last chip, taking the rest of that line, or a line of its own
/// when less than [fieldMin] is left. Laid out from the reader's start.
class _TagFlow extends MultiChildRenderObjectWidget {
  const _TagFlow({required this.line, required super.children});

  /// The least height of a line of the flow: the field's own line, so a line of chips stands as tall as the text lines
  /// and a chip's reach is centred in it.
  final double line;

  static const spacing = 6.0, runSpacing = 0.0, fieldMin = 96.0;

  @override
  _RenderTagFlow createRenderObject(BuildContext context) =>
      _RenderTagFlow(Directionality.of(context), line);

  @override
  void updateRenderObject(BuildContext context, _RenderTagFlow renderObject) {
    renderObject
      ..direction = Directionality.of(context)
      ..line = line;
  }
}

class _TagFlowData extends ContainerBoxParentData<RenderBox> {}

class _RenderTagFlow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TagFlowData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TagFlowData> {
  _RenderTagFlow(this._direction, this._line);

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  double _line;
  set line(double value) {
    if (value == _line) return;
    _line = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TagFlowData) child.parentData = _TagFlowData();
  }

  // Lines the children into [width] and returns the flow's size; [place] is told each child's offset.
  Size _flow(
    double width,
    Size Function(RenderBox child, BoxConstraints constraints) measure, [
    void Function(RenderBox child, Offset offset)? place,
  ]) {
    final lines = <List<(RenderBox, Size)>>[];
    var line = <(RenderBox, Size)>[];
    var x = 0.0;
    final field = lastChild;
    for (
      var child = firstChild;
      child != null && child != field;
      child = childAfter(child)
    ) {
      final size = measure(child, BoxConstraints(maxWidth: width));
      if (line.isNotEmpty && x + _TagFlow.spacing + size.width > width) {
        lines.add(line);
        line = [];
        x = 0;
      }
      x += (line.isEmpty ? 0 : _TagFlow.spacing) + size.width;
      line.add((child, size));
    }
    if (field != null) {
      var left = width - x - (line.isEmpty ? 0 : _TagFlow.spacing);
      if (line.isNotEmpty && left < math.min(_TagFlow.fieldMin, width)) {
        lines.add(line);
        line = [];
        left = width;
      }
      line.add((
        field,
        measure(field, BoxConstraints.tightFor(width: math.max(0, left))),
      ));
    }
    if (line.isNotEmpty) lines.add(line);
    var y = 0.0;
    for (final (i, parts) in lines.indexed) {
      if (i > 0) y += _TagFlow.runSpacing;
      // A line that holds a chip stands at least at the field's line; the words line alone keeps its own height.
      final height = parts.fold(
        parts.any((p) => p.$1 != field) ? _line : 0.0,
        (h, p) => math.max(h, p.$2.height),
      );
      var at = 0.0;
      for (final (child, size) in parts) {
        final dx = _direction == TextDirection.ltr
            ? at
            : width - at - size.width;
        place?.call(child, Offset(dx, y + (height - size.height) / 2));
        at += size.width + _TagFlow.spacing;
      }
      y += height;
    }
    return Size(width, y);
  }

  double _width(BoxConstraints constraints) => constraints.hasBoundedWidth
      ? constraints.maxWidth
      : _TagFlow.fieldMin * 3;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    _flow(_width(constraints), (child, c) => child.getDryLayout(c)),
  );

  @override
  void performLayout() {
    size = constraints.constrain(
      _flow(
        _width(constraints),
        (child, c) {
          child.layout(c, parentUsesSize: true);
          return child.size;
        },
        (child, offset) => (child.parentData! as _TagFlowData).offset = offset,
      ),
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) => _TagFlow.fieldMin;

  @override
  double computeMaxIntrinsicWidth(double height) {
    var width = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      width +=
          child.getMaxIntrinsicWidth(height) +
          (child == firstChild ? 0 : _TagFlow.spacing);
    }
    return math.max(width, _TagFlow.fieldMin);
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _flow(width, (child, c) => child.getDryLayout(c)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

/// The space a line of a field's flow leaves above and below a chip's surface: the medium line
/// ([NeumorphicChromeMetrics.lineOf]) less the chip's surface (its 36 at the density), halved; none where the surface is the
/// taller.
double _chipAir(BuildContext context) {
  final face = NeumorphicTheme.of(context).density.height(36);
  return math.max(0.0, NeumorphicChromeMetrics.lineOf(context) - face) / 2;
}

// What Material's text field laid under a style it was given (its theme's
// body text): every value the given style sets wins over it.
const TextStyle _materialBody = TextStyle(
  inherit: false,
  fontSize: 16,
  fontWeight: FontWeight.w400,
  letterSpacing: .5,
  height: 1.5,
  textBaseline: TextBaseline.alphabetic,
  leadingDistribution: TextLeadingDistribution.even,
  decoration: TextDecoration.none,
);

/// Controls that answer one question together, set as a [NeumorphicFormField] sets one: the [labelText] (the legend)
/// over them in the caption's bold, the [children] down a column (or along a row, [direction]), and under them the
/// [helperText], or in its place the [errorText] on the look's error line.
///
/// A screen reader hears the legend as the group's name, the error and help as its hint, and the group invalid while
/// [errorText] is set; each control keeps its own node, and the error sinks every control inside into its error state.
/// Built on ui_core's RawInputDecorator.
///
/// ```dart
/// NeumorphicFieldset(labelText: 'Alerts', children: [NeumorphicCheckRow(label: const Text('Messages'), value: messages, onChanged: setMessages)])
/// ```
class NeumorphicFieldset extends StatelessWidget {
  /// A fieldset round [children].
  const NeumorphicFieldset({
    super.key,
    required this.children,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
    this.direction = Axis.vertical,
  });

  /// The controls.
  final List<Widget> children;

  /// The legend: what the controls answer.
  final String? labelText;

  /// Supporting text under the controls.
  final String? helperText;

  /// What is wrong with the set, in the help's place, or null.
  final String? errorText;

  /// Whether an answer is required: a mark after the legend, "required" spoken.
  final bool required;

  /// Whether the controls take input.
  final bool enabled;

  /// Down (the default) or along, wrapping.
  final Axis direction;

  @override
  Widget build(BuildContext context) => NeumorphicFormField._fieldset(
    labelText: labelText,
    helperText: helperText,
    errorText: errorText,
    required: required,
    enabled: enabled,
    child: direction == Axis.vertical
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          )
        : Wrap(
            spacing: 20,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: children,
          ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        EnumProperty<Axis>('direction', direction, defaultValue: Axis.vertical),
      );
  }
}

/// Checks that answer one question, any number of them on, in a [NeumorphicFieldset]: a [NeumorphicCheckRow] per
/// option (its socketed check and its words, one target), the legend ([labelText]) over them and the help or error
/// under them. With [selectAllLabel], a parent row heads the set, the options indented under it: checked while every
/// option is, clear while none is, and mixed between; a press checks every option that takes one, or clears them once
/// all are checked.
///
/// The options checked are [value], the page's, or the group's own from [initialValue]; [onChanged] hears each change
/// in the options' order, and a null [onChanged] turns every row off ([isEnabled] turns off one). Each row is a tab
/// stop and Space checks it. Built on ui_core's RawCheckboxGroup.
///
/// ```dart
/// NeumorphicCheckboxGroup<String>(labelText: 'Sounds', options: const ['Chimes', 'Clicks'], labelOf: (o) => o, value: sounds, onChanged: setSounds)
/// ```
class NeumorphicCheckboxGroup<T> extends StatelessWidget {
  /// A check row per option in [options], in a fieldset.
  const NeumorphicCheckboxGroup({
    super.key,
    required this.options,
    required this.labelOf,
    this.value,
    this.initialValue = const {},
    this.onChanged,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.isEnabled,
    this.selectAllLabel,
    this.direction = Axis.vertical,
    this.semanticLabel,
  });

  /// The options, in order.
  final List<T> options;

  /// The words on an option's row.
  final String Function(T option) labelOf;

  /// The options checked, the page's; null keeps them here, from [initialValue].
  final Set<T>? value;

  /// The options checked at first while [value] is null.
  final Set<T> initialValue;

  /// Told the options checked, in the options' order; null turns every row off.
  final ValueChanged<Set<T>>? onChanged;

  /// The legend: the question the rows answer.
  final String? labelText;

  /// Supporting text under the rows.
  final String? helperText;

  /// What is wrong with the set, or null: every check sinks into its error state.
  final String? errorText;

  /// Whether an answer is required.
  final bool required;

  /// Whether an option takes a press; null: all do.
  final bool Function(T option)? isEnabled;

  /// The words of a parent row over the options ("Select all"); null: none.
  final String? selectAllLabel;

  /// Down (the default) or along, wrapping.
  final Axis direction;

  /// What a screen reader calls the group when it has no [labelText].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final legend = labelText != null || helperText != null || errorText != null;
    final group = RawCheckboxGroup<T>(
      options: options,
      value: value,
      initialValue: initialValue,
      onChanged: onChanged,
      isEnabled: isEnabled,
      semanticLabel: legend ? null : semanticLabel,
      builder: (context, group) {
        final all = selectAllLabel;
        final rows = [
          for (final item in group.items)
            NeumorphicCheckRow(
              label: Text(labelOf(item.value)),
              value: item.checked,
              isError: group.isError,
              onChanged: item.onChanged,
            ),
        ];
        final set = direction == Axis.vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rows,
              )
            : Wrap(spacing: 20, children: rows);
        if (all == null) return set;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NeumorphicCheckRow(
              label: Text(all),
              value: group.allChecked,
              tristate: true,
              isError: group.isError,
              onChanged: group.onAllChanged,
            ),
            // The options under the parent, their checks under its words (a 28 check and 12 of air).
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 40),
              child: set,
            ),
          ],
        );
      },
    );
    return NeumorphicFieldset(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: onChanged != null,
      children: [group],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(ObjectFlagProperty<String Function(T)>.has('labelOf', labelOf))
      ..add(IterableProperty<T>('value', value, defaultValue: null))
      ..add(
        IterableProperty<T>(
          'initialValue',
          initialValue,
          defaultValue: const <Never>{},
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has('onChanged', onChanged),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(ObjectFlagProperty<bool Function(T)>.has('isEnabled', isEnabled))
      ..add(
        StringProperty('selectAllLabel', selectAllLabel, defaultValue: null),
      )
      ..add(
        EnumProperty<Axis>('direction', direction, defaultValue: Axis.vertical),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
