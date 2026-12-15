import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../icons.dart';
import '../../localizations.dart';
import '../../parts/measure.dart';
import '../../theme.dart';
import '../date/date_picker.dart' show Fluent2DatePicker;
import '../dropdown/dropdown.dart' show Fluent2Select;
import '../input/editor_reach.dart';
import '../input/field_core.dart';
import '../pressable/pressable.dart';

import '../../parts/message_reveal.dart';
import '../../styled.dart';
import '../../parts/words.dart';

/// What a field's validation says, Fluent's `validationState`: [error]
/// the red diamond and red words (and the control's red stroke),
/// [warning] the orange warning, [success] the green check, [none] the
/// words alone in the third text colour.
enum Fluent2ValidationState {
  /// No validation message.
  none,

  /// An error: the message and its glyph in the danger colour.
  error,

  /// A warning: its glyph in the warning colour.
  warning,

  /// A success: its glyph in the success colour.
  success,
}

/// How a field lays out, Fluent's `orientation`: [vertical] the label
/// over the control, [horizontal] the label in the start third beside it
/// (vertical again once the field is under 400 wide).
enum Fluent2FieldOrientation {
  /// The label above the control.
  vertical,

  /// The label before the control.
  horizontal,
}

/// A label's weight, Fluent's Label `weight`.
enum Fluent2LabelWeight {
  /// A regular label.
  regular,

  /// A semibold label.
  semibold,
}

/// Fluent 2's Label: [text] in body1 (caption1 small, 16/22 semibold
/// large) in the first text colour, and, when [required], the asterisk 4 after it
/// in `paletteRedForeground1` (Fluent's `paletteRedForeground3` reads
/// faintly on the light presets' background); the disabled text colour when not
/// [enabled].
///
/// ```dart
/// Fluent2Label(Text('Display name'), required: true)
/// ```
class Fluent2Label extends StatelessWidget {
  /// A label reading [text].
  const Fluent2Label(
    this.text, {
    this.required = false,
    this.size = Fluent2InputSize.medium,
    this.weight = Fluent2LabelWeight.regular,
    this.enabled = true,
    this.style,
    super.key,
  });

  /// The label's words.
  final Widget text;

  /// Whether the field must be filled (a red asterisk follows).
  final bool required;

  /// Fluent's `size`: small, medium or large type.
  final Fluent2InputSize size;

  /// Fluent's `weight`: regular or semibold.
  final Fluent2LabelWeight weight;

  /// False draws it in the disabled text colour.
  final bool enabled;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.label]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.label],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    var style = switch (size) {
      Fluent2InputSize.small => t.caption1,
      Fluent2InputSize.medium => t.body1,
      Fluent2InputSize.large => t.subtitle2,
    };
    if (weight == Fluent2LabelWeight.semibold) style = style.strong;
    return Semantics(
      label: required
          ? Fluent2Localizations.of(context)
                .requiredLabel(fluent2PlainText(text) ?? '')
          : fluent2PlainText(text),
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          children: [
            fluent2Span(context, text, widgetStyle: style),
            if (required)
              TextSpan(
                text: ' *',
                style: TextStyle(
                  color: enabled
                      ? t.sharedColors.paletteRedForeground1
                      : t.colors.neutralForegroundDisabled,
                ),
              ),
          ],
        ),
        style: style.c(
          enabled
              ? t.colors.neutralForeground1
              : t.colors.neutralForegroundDisabled,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(fluent2WidgetProperty('text', text))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(
        EnumProperty<Fluent2InputSize>(
          'size',
          size,
          defaultValue: Fluent2InputSize.medium,
        ),
      )
      ..add(
        EnumProperty<Fluent2LabelWeight>(
          'weight',
          weight,
          defaultValue: Fluent2LabelWeight.regular,
        ),
      )
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'));
  }
}

/// Fluent 2's InfoLabel: a [Fluent2Label] with the info button after it
/// (the 16 info glyph, 12 small and 20 large, in the second text colour, its
/// filled design and the brand text colour under the pointer, 4 round it) that
/// opens a popover (at most 264 wide, 12 round its text in caption1,
/// body1 large) saying [info]. Read as the label, then a button named
/// "Information about" the label.
///
/// ```dart
/// Fluent2InfoLabel(Text('Retention'), info: Text('Files in the bin are deleted after 30 days.'))
/// ```
class Fluent2InfoLabel extends StatefulWidget {
  /// A label reading [text], an info button after it.
  const Fluent2InfoLabel(
    this.text, {
    required this.info,
    this.required = false,
    this.size = Fluent2InputSize.medium,
    this.enabled = true,
    this.style,
    super.key,
  }) : _says = true;

  // A form field's label: the field's own node says the words, so only the
  // info button is read here.
  const Fluent2InfoLabel._inField(
    this.text, {
    required this.info,
    required this.required,
    required this.size,
  }) : style = null,
       enabled = true,
       _says = false;

  /// The label's words.
  final Widget text;

  final bool _says;

  /// What the popover says.
  final Widget info;

  /// Whether the field must be filled (a red asterisk follows).
  final bool required;

  /// Fluent's `size`: small, medium or large type.
  final Fluent2InputSize size;

  /// False draws it in the disabled text colour.
  final bool enabled;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.label]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  State<Fluent2InfoLabel> createState() => _Fluent2InfoLabelState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(fluent2WidgetProperty('text', text))
      ..add(fluent2WidgetProperty('info', info))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(
        EnumProperty<Fluent2InputSize>(
          'size',
          size,
          defaultValue: Fluent2InputSize.medium,
        ),
      )
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'));
  }
}

class _Fluent2InfoLabelState extends State<Fluent2InfoLabel> {
  final _portal = OverlayPortalController();

  void _toggle() => setState(_portal.isShowing ? _portal.hide : _portal.show);

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [widget.style, context.fluent2Theme.components.label],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final (glyph, filled, size) = switch (widget.size) {
      Fluent2InputSize.small => (
        Fluent2Icons.info16,
        Fluent2Icons.info16Filled,
        12.0,
      ),
      Fluent2InputSize.medium => (
        Fluent2Icons.info16,
        Fluent2Icons.info16Filled,
        16.0,
      ),
      Fluent2InputSize.large => (
        Fluent2Icons.info,
        Fluent2Icons.infoFilled,
        20.0,
      ),
    };
    final open = _portal.isShowing;
    final button = Fluent2FieldPopover(
      controller: _portal,
      width: 264,
      minWidth: 120,
      onDismiss: () => setState(_portal.hide),
      popover: (context) => Fluent2PopoverSurface(
        padding: EdgeInsets.all(t.spacing.m),
        child: Semantics(
          liveRegion: true,
          child: fluent2Text(
            widget.info,
            style:
                (widget.size == Fluent2InputSize.large ? t.body1 : t.caption1)
                    .c(c.neutralForeground1),
          ),
        ),
      ),
      child: Fluent2Pressable(
        onPressed: widget.enabled ? _toggle : null,
        semanticLabel: Fluent2Localizations.of(context)
            .informationAbout(fluent2PlainText(widget.text) ?? ''),
        selected: open,
        builder: (context, states) {
          final press = states.press;
          final lit =
              open ||
              press == Fluent2Press.hover ||
              press == Fluent2Press.pressed;
          return Container(
            padding: EdgeInsets.all(
              widget.size == Fluent2InputSize.large
                  ? t.spacing.xxs
                  : t.spacing.xs,
            ),
            decoration: BoxDecoration(
              color: open
                  ? c.transparentBackgroundSelected
                  : press.pick(
                      c.transparentBackground,
                      c.transparentBackgroundHover,
                      c.transparentBackgroundPressed,
                    ),
              borderRadius: BorderRadius.circular(t.radiusMedium),
            ),
            child: Icon(
              lit ? filled : glyph,
              size: size,
              color: open
                  ? c.neutralForeground2BrandSelected
                  : press.pick(
                      c.neutralForeground2,
                      c.neutralForeground2BrandHover,
                      c.neutralForeground2BrandPressed,
                      c.neutralForegroundDisabled,
                    ),
            ),
          );
        },
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: ExcludeSemantics(
            excluding: !widget._says,
            child: Fluent2Label(
              widget.text,
              required: widget.required,
              size: widget.size,
              enabled: widget.enabled,
            ),
          ),
        ),
        button,
      ],
    );
  }
}

/// The validation line under a control: the 12 state glyph 4 before its
/// words in caption1, the text red for an error and in the third text colour
/// otherwise; an error is announced as it appears.
class _Validation extends StatelessWidget {
  const _Validation(this.state, this.message);

  final Fluent2ValidationState state;
  final Widget message;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final s = t.sharedColors;
    final (IconData? glyph, Color ink) = switch (state) {
      Fluent2ValidationState.error => (
        Fluent2Icons.diamondDismissFilled,
        s.paletteRedForeground1,
      ),
      Fluent2ValidationState.warning => (
        Fluent2Icons.warningFilled,
        s.paletteDarkOrangeForeground1,
      ),
      Fluent2ValidationState.success => (
        Fluent2Icons.checkmarkCircleFilled,
        s.paletteGreenForeground1,
      ),
      Fluent2ValidationState.none => (null, t.colors.neutralForeground3),
    };
    final words = state == Fluent2ValidationState.error
        ? s.paletteRedForeground1
        : t.colors.neutralForeground3;
    return Semantics(
      liveRegion: state == Fluent2ValidationState.error,
      child: Padding(
        padding: EdgeInsets.only(top: t.spacing.xxs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (glyph != null)
              Padding(
                padding: EdgeInsetsDirectional.only(
                  top: t.spacing.xxs,
                  end: t.spacing.xs,
                ),
                child: Icon(glyph, size: 12, color: ink),
              ),
            Expanded(child: fluent2Text(message, style: t.caption1.c(words))),
          ],
        ),
      ),
    );
  }
}

/// Fluent 2's Field: its [labelText] (a [Fluent2Label], or a [Fluent2InfoLabel]
/// when [info] is given; the asterisk when [required]) 4 over the
/// [child] control, then the validation line ([validationMessage] with its
/// [validationState]'s glyph: an error by default) and the [helperText] in
/// caption1 in the third text colour, 2 apart. The control takes the field's label
/// as its spoken name and, for an error, its red stroke.
/// [Fluent2FieldOrientation.horizontal] stands the label in the start third.
/// A single control (a text field, a select, a switch, a slider) takes the
/// label, hint and validity into its own node; a child of several controls
/// (a spin button's steppers round its entry, a radio group, a segmented
/// control, toolbar toggles, tags) is named by the label as a group, each
/// control keeping its own node a screen reader's tap reaches; the label is
/// read once ([mergeSemantics]), a select or a date picker whose
/// `semanticLabel` is the label's words too.
///
/// ```dart
/// Fluent2FormField(labelText: 'Email', required: true, helperText: 'We send the invite here.', child: Fluent2TextField(value: email, onChanged: (v) => setState(() => email = v)))
/// ```
class Fluent2FormField extends StatelessWidget {
  /// A form field: [labelText] over [child], with its hint and validation under.
  const Fluent2FormField({
    required this.child,
    this.labelText,
    this.label,
    this.required = false,
    this.helperText,
    this.helper,
    this.validationMessage,
    this.validation,
    this.validationState,
    this.info,
    this.orientation = Fluent2FieldOrientation.vertical,
    this.size = Fluent2InputSize.medium,
    this.mergeSemantics,
    this.style,
    super.key,
  });

  /// The control the field labels.
  final Widget child;

  /// The label's words; null shows none.
  final String? labelText;

  /// [labelText] as a widget of the app's own, drawn in its place in the
  /// label's type and text colour; [labelText] (or a [Text]'s words) still names
  /// the control to a screen reader.
  final Widget? label;

  /// Whether the field must be filled (a red asterisk follows its label).
  final bool required;

  /// A hint under the control; null shows none.
  final String? helperText;

  /// [helperText] as a widget of the app's own, drawn in its place in the
  /// helper's type and text colour; a [Text]'s words are what a screen reader hears.
  final Widget? helper;

  /// The validation message under the control; null shows none.
  final String? validationMessage;

  /// [validationMessage] as a widget of the app's own, drawn in its place
  /// in the message's type and text colour; a [Text]'s words are what a screen
  /// reader hears.
  final Widget? validation;

  /// Null is an error once there is a [validationMessage], else none.
  final Fluent2ValidationState? validationState;

  /// What the label's info button says; null draws a plain label.
  final Widget? info;

  /// The label above the control, or before it.
  final Fluent2FieldOrientation orientation;

  /// Fluent's `size`: the label's type.
  final Fluent2InputSize size;

  /// Whether the label, hint and validity join the control's own node:
  /// true always (one node for the whole child), false never (the label
  /// names the child as a group, each control keeping its node), null as
  /// the child's controls say: one control is one node with the label,
  /// several keep their own (the shared [RawInputDecorator]).
  final bool? mergeSemantics;

  // The name a select or a date picker gives its own node, seen through the
  // wrappers a form puts round a control.
  static String? _ownName(Widget w) => switch (w) {
    Fluent2Select(:final semanticLabel) ||
    Fluent2DatePicker(:final semanticLabel) => semanticLabel,
    Align(:final child?) ||
    Padding(:final child?) ||
    SizedBox(:final child?) ||
    ConstrainedBox(:final child?) => _ownName(child),
    _ => null,
  };

  // A control whose button already says the label's words: the field draws
  // the label but does not say it, so it is read once, not "Format, Format".
  bool get _labelSaid {
    final own = _ownName(child)?.trim().toLowerCase();
    return own != null &&
        own.isNotEmpty &&
        own == _labelWords?.trim().toLowerCase();
  }

  String? get _labelWords => labelText ?? fluent2PlainText(label);

  String? get _helperWords => helperText ?? fluent2PlainText(helper);

  String? get _validationWords =>
      validationMessage ?? fluent2PlainText(validation);

  bool get _hasValidation {
    return validationMessage != null || validation != null;
  }

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.formField]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.formField],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final state =
        validationState ??
        (_hasValidation
            ? Fluent2ValidationState.error
            : Fluent2ValidationState.none);
    final words = _labelWords;
    final shown = label ?? (labelText == null ? null : Text(labelText!));
    final Widget? head = shown == null
        ? null
        : info != null
        ? Fluent2InfoLabel._inField(
            shown,
            info: info!,
            required: required,
            size: size,
          )
        : ExcludeSemantics(
            child: Fluent2Label(shown, required: required, size: size),
          );
    final message = _validationWords;
    final shownMessage =
        validation ??
        (validationMessage == null ? null : Text(validationMessage!));
    final helperWords = _helperWords;
    final shownHelper =
        helper ?? (helperText == null ? null : Text(helperText!));
    final error = state == Fluent2ValidationState.error;
    // The lines under the control are drawn for the eye; a screen reader
    // hears them as the control's hint (ui_core's RawInputDecorator).
    final under = [
      if (shownMessage != null)
        ExcludeSemantics(child: _Validation(state, shownMessage)),
      if (shownHelper != null)
        ExcludeSemantics(
          child: Padding(
            padding: EdgeInsets.only(top: t.spacing.xxs),
            child: fluent2Text(
              shownHelper,
              style: t.caption1.c(t.colors.neutralForeground3),
            ),
          ),
        ),
    ];
    // A warning or a success is said as help; only an error marks the
    // control invalid.
    final help = [if (message != null && !error) message, ?helperWords];
    return RawInputDecorator(
      mergeSemantics: mergeSemantics,
      labelText: _labelSaid ? null : words,
      helperText: help.isEmpty ? null : help.join(' '),
      errorText: error ? message : null,
      required: required,
      requiredHint: RawWidgetsLocalizations.of(context).requiredHint,
      // The control's own name comes from the field, so the scope gives it
      // none: the field's node says the label once.
      child: Fluent2FieldScope(
        label: null,
        required: required,
        invalid: error,
        child: child,
      ),
      builder: (context, parts) =>
          _layout(context, head: head, control: parts.control, under: under),
    );
  }

  Widget _layout(
    BuildContext context, {
    required Widget? head,
    required Widget control,
    required List<Widget> under,
  }) {
    // The label and the lines under the control are the field's: a tap or a
    // long press on them reaches a text editor in the control (its caret where
    // the press is nearest its words), as on Flutter's text field's
    // decoration, and a press there keeps a focused editor's focus.
    Widget reach(Widget child) => TextFieldTapRegion(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapUp: (details) =>
            fluent2ReachEditor(context, details.globalPosition),
        onLongPressStart: (details) =>
            fluent2ReachEditor(context, details.globalPosition),
        child: child,
      ),
    );
    // From where a select keeps its own width, the control stands at its
    // own width at the start, so the node a screen reader outlines (the
    // field's, which the control joins) is the box a tap reaches, not the
    // column's.
    final placed = fluent2Roomy(context)
        ? Align(alignment: AlignmentDirectional.centerStart, child: control)
        : control;
    Widget vertical() => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (head != null)
          reach(
            Padding(
              // Fluent: 2 over and under the label and 2 after it (large: 1
              // and 4).
              padding: size == Fluent2InputSize.large
                  ? const EdgeInsets.only(
                      top: Fluent2Stroke.thin,
                      bottom: Fluent2Stroke.thin + Fluent2Spacing.xs,
                    )
                  : const EdgeInsets.only(
                      top: Fluent2Spacing.xxs,
                      bottom: Fluent2Spacing.xxs * 2,
                    ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: head,
              ),
            ),
          ),
        placed,
        // The lines under grow open and fade in (and out) as the field's
        // message comes and goes: the fields below move, never jump.
        reach(
          Fluent2MessageReveal(
            id: _validationWords ?? validation,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: under,
            ),
          ),
        ),
      ],
    );
    if (orientation == Fluent2FieldOrientation.vertical) return vertical();
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth < 400) return vertical();
        // The label beside: a third of the width, 6 over it (4 small, 9
        // large) so its line sits on the control's, 12 after it.
        final top = switch (size) {
          Fluent2InputSize.small => Fluent2Spacing.xs,
          Fluent2InputSize.medium => Fluent2Spacing.sNudge,
          Fluent2InputSize.large => 9.0,
        };
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: box.maxWidth / 3,
              child: reach(
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    top: top,
                    end: Fluent2Spacing.m,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: head ?? const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  placed,
                  reach(
                    Fluent2MessageReveal(
                      id: _validationWords ?? validation,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: under,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(fluent2WidgetProperty('label', label, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(fluent2WidgetProperty('helper', helper, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>(
          'mergeSemantics',
          mergeSemantics,
          defaultValue: null,
        ),
      )
      ..add(
        StringProperty(
          'validationMessage',
          validationMessage,
          defaultValue: null,
        ),
      )
      ..add(fluent2WidgetProperty('validation', validation, defaultValue: null))
      ..add(
        EnumProperty<Fluent2ValidationState>(
          'validationState',
          validationState,
          defaultValue: null,
        ),
      )
      ..add(fluent2WidgetProperty('info', info, defaultValue: null))
      ..add(
        EnumProperty<Fluent2FieldOrientation>(
          'orientation',
          orientation,
          defaultValue: Fluent2FieldOrientation.vertical,
        ),
      )
      ..add(
        EnumProperty<Fluent2InputSize>(
          'size',
          size,
          defaultValue: Fluent2InputSize.medium,
        ),
      );
  }
}

/// A titled group of fields, as Fluent's forms and settings pages set
/// them: the [title] in subtitle2 (a header to a screen reader) and its
/// [description] in body1 in the third text colour 4 under it, then the
/// [children] (fields, a checkbox, a switch) 16 apart, 12 under the head,
/// and a [footnote] in caption1 under the last.
///
/// ```dart
/// Fluent2FormSection(title: Text('Notifications'), description: Text('How Northwind reaches you.'), children: [Fluent2FormField(labelText: 'Email', child: Fluent2TextField(value: email, onChanged: setEmail)), Fluent2Switch(value: push, label: Text('Push notifications'), onChanged: setPush)])
/// ```
class Fluent2FormSection extends StatelessWidget {
  /// A section of a form: [title] and [description] over [children].
  const Fluent2FormSection({
    required this.children,
    this.title,
    this.description,
    this.footnote,
    this.style,
    super.key,
  });

  /// The section's fields, in order.
  final List<Widget> children;

  /// The section's heading; null shows none.
  final Widget? title;

  /// A line under the heading; null shows none.
  final Widget? description;

  /// A quiet line under the fields; null shows none.
  final Widget? footnote;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.formField]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.formField],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final head = title;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      // A reading measure: on a wide page the form stops at 560 from its
      // start. The head, the fields and the choices share the section's
      // keylines (the keyline check).
      child: Align(
        alignment: AlignmentDirectional.topStart,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: fluent2FormMeasure),
          child: Fluent2FormColumn(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (head != null)
                  Semantics(
                    header: true,
                    child: fluent2Text(head, style: t.subtitle2),
                  ),
                if (description != null)
                  Padding(
                    padding: EdgeInsets.only(top: t.spacing.xs),
                    child: fluent2Text(
                      description!,
                      style: t.body1.c(t.colors.neutralForeground3),
                    ),
                  ),
                if (head != null || description != null)
                  SizedBox(height: t.spacing.m),
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) SizedBox(height: t.spacing.l),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: null,
                    child: children[i],
                  ),
                ],
                if (footnote != null)
                  Padding(
                    padding: EdgeInsets.only(top: t.spacing.m),
                    child: fluent2Text(
                      footnote!,
                      style: t.caption1.c(t.colors.neutralForeground3),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(fluent2WidgetProperty('title', title, defaultValue: null))
      ..add(
        fluent2WidgetProperty('description', description, defaultValue: null),
      )
      ..add(fluent2WidgetProperty('footnote', footnote, defaultValue: null));
  }
}
