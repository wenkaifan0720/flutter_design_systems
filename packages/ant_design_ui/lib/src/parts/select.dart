import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'compact.dart';
import 'dropdown.dart';
import 'field.dart';
import 'opening.dart';
import 'picker.dart';

/// An option of an [AntSelect].
///
/// {@category Inputs}
@immutable
class AntSelectOption<T> {
  /// An option with [label] that stands for [value].
  const AntSelectOption({
    required this.value,
    required this.label,
    this.description,
    this.icon,
    this.enabled = true,
  });

  /// The value it stands for.
  final T value;

  /// The label.
  final String label;

  /// A second line below the label in the list.
  final String? description;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it can be selected.
  final bool enabled;
}

/// A field that opens a list of options and shows the selected one.
///
/// On a phone, a wheel opens at the bottom of the screen instead.
///
/// ```dart
/// AntSelect<Role>(
///   labelText: 'Role',
///   options: [
///     for (final role in Role.values)
///       AntSelectOption(value: role, label: role.name),
///   ],
///   value: role,
///   onChanged: (value) => setState(() => role = value),
/// )
/// ```
///
/// {@category Inputs}
class AntSelect<T extends Object> extends StatelessWidget {
  /// A select with [options].
  const AntSelect({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.prefix,
    this.size,
    this.variant,
    this.popupMatchesWidth = true,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
    this.popupStyle,
  });

  /// The options, in order.
  final List<AntSelectOption<T>> options;

  /// The selected value; null for none.
  final T? value;

  /// Called with the new value; null disables it.
  final ValueChanged<T>? onChanged;

  /// The label.
  final String? labelText;

  /// Shown while nothing is selected.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// What is before the selected option, such as an icon.
  final Widget? prefix;

  /// The size; when null, that of its form, or [AntSize.middle] without one.
  final AntSize? size;

  /// How the field looks; when null, as in its form.
  final AntFieldVariant? variant;

  /// Whether the list is as wide as the field; when false, it is as wide as its
  /// longest option.
  final bool popupMatchesWidth;

  /// The name for a screen reader; [labelText] when null.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// The style of the field, over [AntThemeData.selectStyle].
  final AntStyle? style;

  /// The style of the list, over [AntThemeData.dropdownStyle].
  final AntStyle? popupStyle;

  @override
  Widget build(BuildContext context) {
    final own = AntFormScope.sizeOf(context, size);
    final box = AntFormScope.variantOf(context, variant);
    final name = labelText ?? semanticLabel;
    return antField(
      size: own,
      labelText: name,
      showsLabel: labelText != null,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: onChanged != null,
      focusNode: focusNode,
      arrow: true,
      child: AntSelectBox<T>(
        options: options,
        value: value,
        onChanged: onChanged,
        semanticLabel: name,
        title: labelText,
        hintText: hintText,
        prefix: prefix,
        size: own,
        variant: box,
        layers: antFieldLayers(style, AntTheme.of(context).selectStyle, box),
        popupMatchesWidth: popupMatchesWidth,
        focusNode: focusNode,
        statesController: statesController,
        popupStyle: popupStyle,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('options', options.length))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

/// The box of a select, without the label and the texts of a field.
class AntSelectBox<T extends Object> extends StatelessWidget {
  /// A box that opens [options].
  const AntSelectBox({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    required this.title,
    required this.size,
    required this.variant,
    required this.layers,
    this.hintText,
    this.shown,
    this.prefix,
    this.popupMatchesWidth = true,
    this.focusNode,
    this.statesController,
    this.popupStyle,
  });

  /// The options, in order.
  final List<AntSelectOption<T>> options;

  /// The selected value; null for none.
  final T? value;

  /// Called with the new value; null disables it.
  final ValueChanged<T>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The title over the wheel on a phone.
  final String? title;

  /// The size.
  final AntSize size;

  /// How the box looks.
  final AntFieldVariant variant;

  /// The styles; the first one wins.
  final AntLayers layers;

  /// Shown while nothing is selected.
  final String? hintText;

  /// What the box shows instead of the label of the option, such as the sign of
  /// a currency. The box is then only as wide as it needs.
  final String? shown;

  /// What is before the selected option.
  final Widget? prefix;

  /// Whether the list is as wide as the box.
  final bool popupMatchesWidth;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// The style of the list, over [AntThemeData.dropdownStyle].
  final AntStyle? popupStyle;

  AntSelectOption<T>? _of(T? value) {
    for (final option in options) {
      if (option.value == value) return option;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final icons = options.any((option) => option.icon != null);
    return RawSelect<T>(
      options: [for (final option in options) option.value],
      value: value,
      onChanged: onChanged,
      focusNode: focusNode,
      semanticLabel: semanticLabel,
      pointerOpenPlace: RawSelectOpenPlace.chosen,
      displayStringForOption: (option) => _of(option)?.label ?? '$option',
      isOptionEnabled: (option) => _of(option)?.enabled ?? false,
      presentation: AntTheme.of(context).isMobile
          ? RawSelectRoute<T>(_wheel, useRootNavigator: true)
          : RawSelectPopover<T>(
              motion: antPopoverMotion,
              placement: RawPopoverPlacement(
                gap: 4,
                margin: 8,
                matchAnchorWidth: popupMatchesWidth,
              ),
              surfaceBuilder: (context, info, menu) {
                final list = menu.buildList(
                  context,
                  padding: const EdgeInsets.all(4),
                );
                return AntFloating(
                  info: info,
                  layers: [popupStyle, AntTheme.of(context).dropdownStyle],
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: popupMatchesWidth ? 0 : info.anchorRect.width,
                      maxWidth: info.maxSize.width,
                      maxHeight: info.maxSize.height.clamp(0, 256 + 8),
                    ),
                    child: popupMatchesWidth
                        ? list
                        : IntrinsicWidth(child: list),
                  ),
                );
              },
            ),
      fieldBuilder: (context, field) => RawButton(
        focusNode: field.focusNode,
        statesController: statesController,
        onPressed: onChanged == null ? null : field.toggle,
        expanded: field.isOpen,
        semanticLabel: shown == null ? null : semanticLabel,
        semanticValue: field.label,
        isError: RawInputDecorator.isErrorOf(context),
        mouseCursor: AntPart.cursor(layers, enabled: onChanged != null),
        onStatesChanged: shown != null
            ? null
            : (states) => AntFieldGround.press(
                context,
                held: states.contains(WidgetState.pressed),
              ),
        builder: (context, states, _) {
          final chosen = _of(field.value);
          return antSelectFace(
            AntPart(
              context,
              layers,
              states.difference({
                if (field.isOpen) ...{WidgetState.pressed, WidgetState.focused},
              }),
              size: size,
            ),
            variant: variant,
            text: shown ?? chosen?.label ?? hintText ?? '',
            isEmpty: shown == null && chosen == null,
            isOpen: field.isOpen,
            isCompact: shown != null,
            prefix: prefix,
            icon: chosen?.icon,
          );
        },
      ),
      optionBuilder: (context, value, states) {
        final option = _of(value);
        return AntRow(
          label: Text(option?.label ?? '$value'),
          description: option?.description,
          leading: option?.icon,
          chosen: value == this.value,
          strongWhenChosen: true,
          states: antOptionStates(states),
          icons: icons,
          style: popupStyle,
        );
      },
    );
  }

  Route<Object?> _wheel(BuildContext context, RawSelectMenu<T> menu) {
    final title = this.title;
    final at = options.indexWhere((option) => option.value == value);
    final column = AntPickerColumn(
      semanticLabel: semanticLabel,
      itemCount: options.length,
      itemLabel: (i) => options[i].label,
      isItemEnabled: (i) => options[i].enabled,
    );
    return antPickerRoute(
      context,
      columnsAt: (_) => [column],
      selection: [at < 0 ? column.firstEnabled ?? 0 : at],
      title: title == null ? null : Text(title),
      semanticLabel: menu.semanticLabel,
      onConfirm: (rows) => menu.choose(options[rows.first].value),
    );
  }
}

/// What a select looks like: a box with [text] and an arrow on a desktop, and
/// the text alone on a phone.
///
/// A [isCompact] one is beside the text of a field. It is as wide as its text,
/// and has its arrow on a phone too. Without [hasArrow] it can't be opened.
Widget antSelectFace(
  AntPart part, {
  required AntFieldVariant variant,
  required String text,
  required bool isOpen,
  bool isEmpty = false,
  bool isCompact = false,
  bool hasArrow = true,
  Widget? prefix,
  Widget? icon,
}) {
  final c = part.colors;
  final phone = part.isMobile;
  final words = phone ? part.type.large : part.words;
  final Color ink;
  if (isEmpty) {
    ink = c.textQuaternary;
  } else if (part.isDisabled && !phone) {
    ink = c.textQuaternary;
  } else {
    // The choice fades while the list shows it.
    ink = part.ink(isOpen && !phone ? c.textQuaternary : c.text);
  }
  final shown = Text(
    text,
    // A phone's row grows with it.
    maxLines: phone && !isCompact ? null : 1,
    overflow: phone && !isCompact ? null : TextOverflow.ellipsis,
  );
  final row = AntWords(
    style: part.text(words, ink),
    icon: part.iconInk(ink),
    iconSize: part.look.iconSize ?? words.fontSize,
    child: Row(
      mainAxisSize: isCompact ? MainAxisSize.min : MainAxisSize.max,
      children: [
        if (prefix != null) ...[
          DefaultTextStyle.merge(
            style: TextStyle(color: antAside(part)),
            child: prefix,
          ),
          const SizedBox(width: 4),
        ],
        if (icon != null) ...[icon, SizedBox(width: part.metrics.xs)],
        // Its button says what it stands for.
        if (isCompact)
          Flexible(child: ExcludeSemantics(child: shown))
        else
          Expanded(child: shown),
        if (hasArrow && (isCompact || !phone)) ...[
          SizedBox(width: phone ? 4 : part.metrics.xs),
          AntIcon(
            AntIcons.downOutlined,
            size: phone ? 14 : part.type.small.fontSize,
            color: part.iconInk(phone ? ink : c.textQuaternary),
          ),
        ],
      ],
    ),
  );
  if (phone) {
    return antPale(
      part,
      part.surface(
        AntFace(
          fill: c.container.withValues(alpha: 0),
          radius: part.corners.sm,
          focusGap: 3,
        ),
        child: Padding(padding: part.padding(EdgeInsets.zero), child: row),
      ),
    );
  }
  final active = isOpen || part.isFocused;
  final line = words.fontSize! * words.height!;
  final least = part.look.minimumSize;
  return antUnderline(
    part,
    variant: variant,
    active: active,
    child: AntSurface(
      face: AntJoint.faceOf(
        part,
        antFieldFace(part, variant: variant, active: active),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: isCompact ? 0 : least?.width ?? 0,
          minHeight: least?.height ?? part.height,
        ),
        child: Padding(
          padding: part.padding(
            EdgeInsets.symmetric(
              horizontal: antFieldEdge(part, variant),
              vertical: (part.height - line).clamp(0, 99) / 2,
            ),
          ),
          child: row,
        ),
      ),
    ),
  );
}
