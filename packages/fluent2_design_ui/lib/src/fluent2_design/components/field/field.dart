import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../icons.dart';
import '../../internal/control_message.dart';
import '../../localizations.dart';
import '../../parts/measure.dart';
import '../../theme.dart';
import '../date/date_picker.dart' show Fluent2DatePicker;
import '../dropdown/dropdown.dart' show Fluent2Select;
import '../entries.dart' show Fluent2TimePicker;
import '../input/editor_reach.dart';
import '../input/field_core.dart';
import '../input/input.dart';
import '../money_field.dart' show Fluent2MoneyField;
import '../phone_field.dart' show Fluent2PhoneField;
import '../pressable/pressable.dart';
import '../spin_button/spin_button.dart';
import '../time_range_picker.dart' show Fluent2TimeRangePicker;

import '../../parts/message_reveal.dart';
import '../../parts/mobile.dart';
import '../../styled.dart';
import '../../parts/words.dart';

/// What the message under a field says by its colour and icon.
enum Fluent2ValidationState {
  /// Only the message, in grey.
  none,

  /// Something is wrong: a red message, and the field gets a red border.
  error,

  /// A warning, with an orange icon.
  warning,

  /// All is well, with a green icon.
  success,
}

/// Where a field's label is.
enum Fluent2FieldOrientation {
  /// Above the field.
  vertical,

  /// Beside the field, in the first third of the width. Under 400 wide it is above it.
  horizontal,
}

/// How bold a label is.
enum Fluent2LabelWeight {
  /// Regular.
  regular,

  /// Semibold.
  semibold,
}

/// The label of a field. [Fluent2FormField] adds one to its field by itself.
///
/// ```dart
/// Fluent2Label(Text('Display name'), required: true)
/// ```
class Fluent2Label extends StatelessWidget {
  /// A label with [text].
  const Fluent2Label(
    this.text, {
    this.required = false,
    this.size = Fluent2InputSize.medium,
    this.weight = Fluent2LabelWeight.regular,
    this.enabled = true,
    this.style,
    super.key,
  }) : _ink = null;

  // A form field's label on a phone, in the smallest text and [_ink].
  const Fluent2Label._small(
    this.text, {
    required this.required,
    required this.enabled,
    required this._ink,
  }) : size = Fluent2InputSize.small,
       weight = Fluent2LabelWeight.regular,
       style = null;

  /// The text.
  final Widget text;

  final Color? _ink;

  /// Whether a red asterisk shows that the field is required.
  final bool required;

  /// The size of the text.
  final Fluent2InputSize size;

  /// How bold it is.
  final Fluent2LabelWeight weight;

  /// Whether it can be used; false shows it as disabled.
  final bool enabled;

  /// Its style, over [Fluent2ComponentThemes.label], around the whole component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.label],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    var style = switch (size) {
      _ when _ink != null => t.caption2,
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
              ? _ink ?? t.colors.neutralForeground1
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

/// A label with an info button that opens a small popover.
///
/// ```dart
/// Fluent2InfoLabel(Text('Retention'), info: Text('Files in the bin are deleted after 30 days.'))
/// ```
class Fluent2InfoLabel extends StatefulWidget {
  /// A label with [text] and an info button.
  const Fluent2InfoLabel(
    this.text, {
    required this.info,
    this.required = false,
    this.size = Fluent2InputSize.medium,
    this.enabled = true,
    this.style,
    super.key,
  }) : _ink = null,
       _says = true;

  // A form field's label: the field's own node says the words, so only the
  // info button is read here.
  const Fluent2InfoLabel._inField(
    this.text, {
    required this.info,
    required this.required,
    required this.size,
    this._ink,
  }) : style = null,
       enabled = true,
       _says = false;

  /// The text.
  final Widget text;

  final bool _says;
  final Color? _ink;

  /// The content of the popover.
  final Widget info;

  /// Whether a red asterisk shows that the field is required.
  final bool required;

  /// The size of the text.
  final Fluent2InputSize size;

  /// Whether it can be used; false disables the info button too.
  final bool enabled;

  /// Its style, over [Fluent2ComponentThemes.label], around the whole component; see [Fluent2Styled].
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
  final _button = FocusNode(debugLabel: 'info button');

  @override
  void dispose() {
    _button.dispose();
    super.dispose();
  }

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
      opener: _button,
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
        focusNode: _button,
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
            child: widget._ink == null
                ? Fluent2Label(
                    widget.text,
                    required: widget.required,
                    size: widget.size,
                    enabled: widget.enabled,
                  )
                : Fluent2Label._small(
                    widget.text,
                    required: widget.required,
                    enabled: widget.enabled,
                    ink: widget._ink!,
                  ),
          ),
        ),
        button,
      ],
    );
  }
}

// The text under a field: the kits' `caption2` on a phone.
TextStyle _under(Fluent2ThemeData t) =>
    fluent2OnMobile(t) ? t.caption2 : t.caption1;

/// The message under a field.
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
        padding: EdgeInsets.only(
          top: fluent2OnMobile(t) ? t.spacing.xs : t.spacing.xxs,
        ),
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
            Expanded(child: fluent2Text(message, style: _under(t).c(words))),
          ],
        ),
      ),
    );
  }
}

/// A field with its label above it and its help or error text below. Put the control in [child]; it gets the label as
/// its name and a red border when there is an error.
///
/// ```dart
/// Fluent2FormField(labelText: 'Email', required: true, helperText: 'We send the invite here.', child: Fluent2TextField(value: email, onChanged: (v) => setState(() => email = v)))
/// ```
class Fluent2FormField extends StatelessWidget {
  /// A field with [labelText] around [child].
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

  /// The control, such as a [Fluent2TextField].
  final Widget child;

  /// The label above it.
  final String? labelText;

  /// Shown instead of [labelText], which still names the control for a screen reader.
  final Widget? label;

  /// Whether a red asterisk after the label shows that the field is required.
  final bool required;

  /// The help text under it.
  final String? helperText;

  /// Shown instead of [helperText].
  final Widget? helper;

  /// The message under the control, usually what is wrong. See [validationState].
  final String? validationMessage;

  /// Shown instead of [validationMessage].
  final Widget? validation;

  /// What the message says; when null, an error if there is a [validationMessage] or a [validation].
  final Fluent2ValidationState? validationState;

  /// The content of an info button's popover beside the label; null shows no button.
  final Widget? info;

  /// Whether the label is above the control or beside it.
  final Fluent2FieldOrientation orientation;

  /// The size of the text.
  final Fluent2InputSize size;

  /// Whether a screen reader gets the label and the control as one item. When null, a single control is one item with
  /// its label, and several controls stay separate under it.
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

  /// Its style, over [Fluent2ComponentThemes.formField], around the whole component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.formField],
    child: Fluent2ControlHears(builder: _buildPart),
  );

  // [said] is what the control says of itself, which stands where the field has
  // no message of its own.
  Widget _buildPart(BuildContext context, Fluent2ControlMessage? said) {
    final t = context.fluent2Theme;
    final told = _hasValidation ? null : said;
    final state = told != null
        ? told.isError
              ? Fluent2ValidationState.error
              : Fluent2ValidationState.warning
        : validationState ??
              (_hasValidation
                  ? Fluent2ValidationState.error
                  : Fluent2ValidationState.none);
    final words = _labelWords;
    final shown = label ?? (labelText == null ? null : Text(labelText!));
    final phone = fluent2OnMobile(t);
    final error = state == Fluent2ValidationState.error;
    final Widget? head = shown == null
        ? null
        : phone
        ? _PhoneHead(
            error: error,
            builder: (context, ink) => info != null
                ? Fluent2InfoLabel._inField(
                    shown,
                    info: info!,
                    required: required,
                    size: size,
                    ink: ink,
                  )
                : ExcludeSemantics(
                    child: Fluent2Label._small(
                      shown,
                      required: required,
                      enabled: true,
                      ink: ink,
                    ),
                  ),
          )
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
    final message = told?.text ?? _validationWords;
    final shownMessage = validation ?? (message == null ? null : Text(message));
    final helperWords = _helperWords;
    final shownHelper =
        helper ?? (helperText == null ? null : Text(helperText!));
    // The lines under the control are drawn for the eye; a screen reader
    // hears them as the control's hint (ui_core's RawInputDecorator).
    final under = [
      if (shownMessage != null)
        ExcludeSemantics(child: _Validation(state, shownMessage)),
      if (shownHelper != null)
        ExcludeSemantics(
          child: Padding(
            padding: EdgeInsets.only(top: phone ? t.spacing.xs : t.spacing.xxs),
            child: fluent2Text(
              shownHelper,
              style: _under(t).c(t.colors.neutralForeground3),
            ),
          ),
        ),
    ];
    // A warning or a success is said as help; only an error marks the
    // control invalid.
    final help = [if (message != null && !error) message, ?helperWords];
    final field = RawInputDecorator(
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
      builder: (context, parts) => _layout(
        context,
        head: head,
        control: parts.control,
        under: under,
        messageId: message ?? validation,
      ),
    );
    return phone ? _FocusWithin(child: field) : field;
  }

  // Whether the control is a line on a phone, which has room over its text.
  bool _isLine(Fluent2ThemeData t) => switch (child) {
    Fluent2TextField(:final appearance) ||
    Fluent2TextArea(:final appearance) ||
    Fluent2Select(:final appearance) ||
    Fluent2DatePicker(:final appearance) ||
    Fluent2TimePicker(:final appearance) ||
    Fluent2TimeRangePicker(:final appearance) ||
    Fluent2PhoneField(:final appearance) ||
    Fluent2MoneyField(:final appearance) ||
    Fluent2SpinButton(
      :final appearance,
    ) => fluent2OnMobile(t) && fluent2FieldIsLine(t, appearance),
    _ => false,
  };

  Widget _layout(
    BuildContext context, {
    required Widget? head,
    required Widget control,
    required List<Widget> under,
    required Object? messageId,
  }) {
    final line = _isLine(context.fluent2Theme);
    // The label and the lines under the control are the field's: a tap on them
    // reaches a text editor in the control (its caret where the press is
    // nearest its words), as on Flutter's text field's decoration, and a press
    // there keeps a focused editor's focus.
    Widget reach(Widget child) => TextFieldTapRegion(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapUp: (details) =>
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
              padding: line
                  ? EdgeInsets.zero
                  : size == Fluent2InputSize.large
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
            id: messageId,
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
                      id: messageId,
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

// Tells a form field's label on a phone whether its control has the focus.
class _FocusWithin extends StatefulWidget {
  const _FocusWithin({required this.child});

  final Widget child;

  @override
  State<_FocusWithin> createState() => _FocusWithinState();
}

class _FocusWithinState extends State<_FocusWithin> {
  bool _within = false;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onFocusChange: (within) => setState(() => _within = within),
    child: _FocusWithinScope(within: _within, child: widget.child),
  );
}

class _FocusWithinScope extends InheritedWidget {
  const _FocusWithinScope({required this.within, required super.child});

  final bool within;

  @override
  bool updateShouldNotify(_FocusWithinScope old) => old.within != within;
}

// A form field's label on a phone: in the brand colour while its control has
// the focus and red in error (TextFieldTokenSet.swift, TextFieldTokens.kt).
class _PhoneHead extends StatelessWidget {
  const _PhoneHead({required this.error, required this.builder});

  final bool error;
  final Widget Function(BuildContext context, Color ink) builder;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final within =
        context
            .dependOnInheritedWidgetOfExactType<_FocusWithinScope>()
            ?.within ??
        false;
    return builder(
      context,
      error
          ? t.sharedColors.paletteRedForeground1
          : within
          ? t.colors.compoundBrandForeground1
          : t.colors.neutralForeground2,
    );
  }
}

/// A group of fields with an optional heading, at most 560 wide.
///
/// ```dart
/// Fluent2FormSection(title: Text('Notifications'), description: Text('How Northwind reaches you.'), children: [Fluent2FormField(labelText: 'Email', child: Fluent2TextField(value: email, onChanged: setEmail)), Fluent2Switch(value: push, label: Text('Push notifications'), onChanged: setPush)])
/// ```
class Fluent2FormSection extends StatelessWidget {
  /// A section with [children].
  const Fluent2FormSection({
    required this.children,
    this.title,
    this.description,
    this.footnote,
    this.style,
    super.key,
  });

  /// The fields, in order.
  final List<Widget> children;

  /// The heading.
  final Widget? title;

  /// A line under the heading.
  final Widget? description;

  /// A small line under the last field.
  final Widget? footnote;

  /// Its style, over [Fluent2ComponentThemes.formField], around the whole component; see [Fluent2Styled].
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
                  fluent2InContents(
                    head,
                    Semantics(
                      header: true,
                      child: fluent2Text(head, style: t.subtitle2),
                    ),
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
