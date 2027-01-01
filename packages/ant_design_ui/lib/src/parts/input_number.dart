import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'compact.dart';
import 'field.dart';
import 'input.dart';

/// The buttons that change an [AntInputNumber] on a desktop.
///
/// {@category Inputs}
enum AntNumberControls {
  /// Two arrows at the end, shown while the pointer is over it.
  arrows,

  /// A minus before the number and a plus after it.
  sides,

  /// No buttons.
  none,
}

/// A field for a number.
///
/// The arrow keys change it by [step], Page Up and Page Down by [pageStep]. On
/// a phone it has a minus and a plus button.
///
/// ```dart
/// AntInputNumber(
///   labelText: 'Hours',
///   value: hours,
///   min: 0,
///   step: 0.5,
///   onChanged: (value) => setState(() => hours = value ?? 0),
/// )
/// ```
///
/// {@category Inputs}
class AntInputNumber extends StatefulWidget {
  /// A field for a number.
  const AntInputNumber({
    super.key,
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    this.step = 1,
    this.pageStep,
    this.fractionDigits,
    this.prefix,
    this.suffix,
    this.controls = AntNumberControls.arrows,
    this.size,
    this.variant,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The number; null for an empty field.
  final double? value;

  /// Called with the new number, and with null when the field is emptied; null
  /// disables it.
  final ValueChanged<double?>? onChanged;

  /// The lowest number.
  final double? min;

  /// The highest number.
  final double? max;

  /// How much a button or an arrow key changes it.
  final double step;

  /// How much Page Up and Page Down change it; ten times [step] when null.
  final double? pageStep;

  /// How many decimals it shows; as many as [step] has when null.
  final int? fractionDigits;

  /// Something before the number, such as a currency.
  final Widget? prefix;

  /// Something after the number, such as a unit.
  final Widget? suffix;

  /// The buttons on a desktop.
  final AntNumberControls controls;

  /// The size; when null, that of its form, or [AntSize.middle] without one.
  final AntSize? size;

  /// How the field looks; when null, as in its form.
  final AntFieldVariant? variant;

  /// The label.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// The name for a screen reader; [labelText] when null.
  final String? semanticLabel;

  /// Writes the number for a screen reader, such as "12 hours".
  final String Function(double value)? semanticFormatterCallback;

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [AntThemeData.inputStyle].
  final AntStyle? style;

  @override
  State<AntInputNumber> createState() => _AntInputNumberState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: null))
      ..add(DoubleProperty('max', max, defaultValue: null))
      ..add(DoubleProperty('step', step, defaultValue: 1.0))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<double?>>.has('onChanged', onChanged),
      )
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _AntInputNumberState extends State<AntInputNumber> {
  FocusNode? _own;
  bool _over = false;
  // The arrow under the pointer: 1 the upper, -1 the lower.
  int _arrow = 0;

  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'AntInputNumber'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  bool get _enabled => widget.onChanged != null;

  @override
  Widget build(BuildContext context) {
    final size = AntFormScope.sizeOf(context, widget.size);
    final variant = AntFormScope.variantOf(context, widget.variant);
    final layers = antFieldLayers(
      widget.style,
      AntTheme.of(context).inputStyle,
      variant,
    );
    final part = AntPart(context, layers, {
      if (!_enabled) WidgetState.disabled,
    }, size: size);
    final phone = part.isMobile;
    final sides = phone || widget.controls == AntNumberControls.sides;
    return antField(
      group: phone,
      size: size,
      labelText: widget.labelText ?? widget.semanticLabel,
      showsLabel: widget.labelText != null,
      helperText: widget.helperText,
      errorText: widget.errorText,
      required: widget.required,
      enabled: _enabled,
      focusNode: _focus,
      child: RawNumberField(
        value: widget.value,
        onChanged: widget.onChanged,
        min: widget.min,
        max: widget.max,
        step: widget.step,
        pageStep: widget.pageStep,
        fractionDigits: widget.fractionDigits,
        controller: widget.controller,
        focusNode: _focus,
        autofocus: widget.autofocus,
        semanticLabel: widget.semanticLabel,
        semanticFormatterCallback: widget.semanticFormatterCallback,
        fieldBuilder: (context, field) => _entry(field, layers, size, variant),
        buttonBuilder: (context, button) {
          final part = AntPart(context, layers, button.states, size: size);
          return phone
              ? _phoneButton(part, isPlus: button.isIncrement)
              : sides
              ? _side(part, variant, isPlus: button.isIncrement)
              : _half(part, isUp: button.isIncrement);
        },
        layoutBuilder: (context, field, less, more) => phone
            ? _phoneRow(part, field, less, more)
            : _framed(part, variant, field, less, more),
      ),
    );
  }

  Widget _entry(
    RawNumberFieldDetails field,
    AntLayers layers,
    AntSize size,
    AntFieldVariant variant,
  ) {
    final part = AntPart(context, layers, field.states, size: size);
    final phone = part.isMobile;
    final sides = phone || widget.controls == AntNumberControls.sides;
    final style = phone
        ? part.text(part.type.small, part.ink(part.colors.text))
        : antEntryStyle(part);
    return RawTextField(
      controller: field.controller,
      focusNode: field.focusNode,
      keyboardType: field.keyboardType,
      inputFormatters: field.inputFormatters,
      onEditingComplete: field.onEditingComplete,
      enabled: _enabled,
      hintText: widget.hintText,
      textAlign: sides ? TextAlign.center : TextAlign.start,
      style: style,
      cursorColor: phone ? part.colors.primary.base : style.color!,
      cursorWidth: phone ? 2 : 1,
      builder: (context, details) {
        final entry = antEntry(
          details,
          part,
          style,
          hintText: widget.hintText,
          oneLine: true,
        );
        if (phone) return entry;
        Widget? aside(Widget? own, {required bool atEnd}) => own == null
            ? null
            : !atEnd
            ? own
            : ListenableBuilder(
                listenable: _focus,
                // The unit makes room for the arrows.
                builder: (context, child) => AnimatedPadding(
                  duration: rawReduceMotionOf(context) ? Duration.zero : antMid,
                  padding: EdgeInsetsDirectional.only(
                    end: _showsArrows ? 22 : 0,
                  ),
                  child: child,
                ),
                child: own,
              );
        return AntEntryBox(
          details: details,
          layers: layers,
          size: size,
          variant: sides && _enabled ? AntFieldVariant.borderless : variant,
          hintText: widget.hintText,
          prefix: aside(widget.prefix, atEnd: false),
          suffix: aside(widget.suffix, atEnd: true),
          textAlign: sides ? TextAlign.center : TextAlign.start,
        );
      },
    );
  }

  bool get _showsArrows =>
      _enabled && _over && widget.controls == AntNumberControls.arrows;

  Widget _framed(
    AntPart part,
    AntFieldVariant variant,
    Widget field,
    Widget less,
    Widget more,
  ) {
    if (widget.controls == AntNumberControls.none || !_enabled) return field;
    final edge = variant == AntFieldVariant.borderless ? 0.0 : 1.0;
    final round = Radius.circular(
      variant == AntFieldVariant.underlined ? 0 : part.radius - edge,
    );
    Widget clipped(Widget child, {required bool start, required bool end}) =>
        RawClipRRect(
          borderRadius: BorderRadiusDirectional.horizontal(
            start: start ? round : Radius.zero,
            end: end ? round : Radius.zero,
          ).resolve(part.direction),
          child: child,
        );
    if (widget.controls == AntNumberControls.sides) {
      return MouseRegion(
        onEnter: (_) => setState(() => _over = true),
        onExit: (_) => setState(() => _over = false),
        child: ListenableBuilder(
          listenable: _focus,
          builder: (context, _) {
            final active = _focus.hasFocus;
            final own = AntPart(
              context,
              antFieldLayers(
                widget.style,
                AntTheme.of(context).inputStyle,
                variant,
              ),
              {
                ...part.states,
                if (_over) WidgetState.hovered,
                if (RawInputDecorator.isErrorOf(context)) WidgetState.error,
              },
              size: part.asked,
            );
            return antUnderline(
              own,
              variant: variant,
              active: active,
              child: AntSurface(
                face: AntJoint.faceOf(
                  own,
                  antFieldFace(own, variant: variant, active: active),
                ),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          edge,
                          edge,
                          0,
                          edge,
                        ),
                        child: clipped(less, start: true, end: false),
                      ),
                      Expanded(child: field),
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          0,
                          edge,
                          edge,
                          edge,
                        ),
                        child: clipped(more, start: false, end: true),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
    }
    final c = part.colors;
    final time = rawReduceMotionOf(context) ? Duration.zero : antMid;
    return MouseRegion(
      onEnter: (_) => setState(() => _over = true),
      onExit: (_) => setState(() => _over = false),
      child: ListenableBuilder(
        listenable: _focus,
        builder: (context, _) => Stack(
          children: [
            field,
            PositionedDirectional(
              end: edge,
              top: edge,
              bottom: edge,
              child: clipped(
                start: false,
                end: true,
                AnimatedOpacity(
                  duration: time,
                  opacity: _showsArrows ? 1 : 0,
                  child: AnimatedContainer(
                    duration: time,
                    width: _showsArrows ? 22 : 0,
                    decoration: BoxDecoration(
                      color:
                          variant == AntFieldVariant.filled && !_focus.hasFocus
                          ? Color.alphaBlend(c.fillSecondary, c.container)
                          : c.container,
                      border: BorderDirectional(
                        start: BorderSide(color: c.border),
                      ),
                    ),
                    child: TweenAnimationBuilder<double>(
                      duration: time,
                      // The one under the pointer is the larger.
                      tween: Tween(end: 0.5 + _arrow * 0.1),
                      builder: (context, share, _) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: (share * 1000).round(),
                            child: _watched(1, more),
                          ),
                          AntHairline(color: c.border),
                          Expanded(
                            flex: ((1 - share) * 1000).round(),
                            child: _watched(-1, less),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _watched(int which, Widget child) => MouseRegion(
    onEnter: (_) => setState(() => _arrow = which),
    onExit: (_) => setState(() {
      if (_arrow == which) _arrow = 0;
    }),
    child: child,
  );

  Color _signInk(AntPart part, Color rest) => part.isDisabled
      ? part.colors.textQuaternary
      : part.isHovered || part.isPressed
      ? part.colors.primary.base
      : rest;

  Widget _half(AntPart part, {required bool isUp}) => ColoredBox(
    color: part.isPressed && !part.isDisabled
        ? part.colors.fillQuaternary
        : part.colors.fillQuaternary.withValues(alpha: 0),
    child: Center(
      child: AntIcon(
        isUp ? AntIcons.upOutlined : AntIcons.downOutlined,
        size: 7,
        color: _signInk(part, part.colors.textTertiary),
      ),
    ),
  );

  Widget _side(AntPart part, AntFieldVariant variant, {required bool isPlus}) {
    final line = BorderSide(color: part.colors.border);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: part.isPressed && !part.isDisabled
            ? part.colors.fillQuaternary
            : null,
        border: isPlus
            ? BorderDirectional(start: line)
            : BorderDirectional(end: line),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11),
        child: Center(
          widthFactor: 1,
          child: AntIcon(
            isPlus ? AntIcons.plusOutlined : AntIcons.minusOutlined,
            size: part.em,
            color: _signInk(part, part.inkOwn),
          ),
        ),
      ),
    );
  }

  Widget _phoneRow(AntPart part, Widget field, Widget less, Widget more) {
    final scaler = MediaQuery.textScalerOf(context);
    final words = part.type.base;
    Widget aside(Widget child) => DefaultTextStyle.merge(
      style: words.copyWith(color: part.colors.textTertiary),
      child: child,
    );
    final before = widget.prefix, after = widget.suffix;
    return antPale(
      part,
      Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          if (before != null) aside(before),
          AntSurface(
            face: part.face(AntFace(radius: part.corner(2))),
            child: RawClipRRect(
              borderRadius: BorderRadius.circular(part.corner(2)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 2,
                children: [
                  less,
                  // Wider where the number needs it.
                  IntrinsicWidth(
                    child: Container(
                      constraints: BoxConstraints(minWidth: scaler.scale(40)),
                      height: scaler.scale(28),
                      color: part.colors.fillTertiary,
                      child: Center(child: field),
                    ),
                  ),
                  more,
                ],
              ),
            ),
          ),
          if (after != null) aside(after),
        ],
      ),
    );
  }

  Widget _phoneButton(AntPart part, {required bool isPlus}) {
    final c = part.colors;
    final high = MediaQuery.textScalerOf(context).scale(28);
    return SizedBox(
      width: high,
      height: high,
      child: Stack(
        children: [
          Positioned.fill(
            child: ColoredBox(
              color: c.fillTertiary,
              child: Center(
                child: AntIcon(
                  isPlus ? AntMarks.add : AntMarks.minus,
                  size: 15,
                  color: part.isDisabled ? c.textQuaternary : c.primary.base,
                ),
              ),
            ),
          ),
          if (part.isPressed && !part.isDisabled)
            const Positioned.fill(child: ColoredBox(color: antVeil)),
        ],
      ),
    );
  }
}
