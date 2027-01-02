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

/// Where the label of a field is on a desktop. On a phone it is always above.
///
/// {@category Inputs}
enum AntLabelPosition {
  /// Above the field.
  top,

  /// Before the field, with a colon after it.
  side,
}

/// How a field looks on a desktop.
///
/// {@category Inputs}
enum AntFieldVariant {
  /// A white box with a border; the default.
  outlined,

  /// A grey box without a border until it has the focus.
  filled,

  /// No background, border, shadow or space at the edge, also when the style in
  /// the theme sets them.
  borderless,

  /// A line below it and no box.
  underlined,
}

/// Fields below each other that share one size, one look and one place for
/// their labels.
///
/// On a phone they are the rows of a list.
///
/// ```dart
/// AntForm(
///   children: [
///     AntInput(labelText: 'Name', controller: name),
///     AntInput(labelText: 'Client', controller: client),
///   ],
/// )
/// ```
///
/// To check and save the fields, put Flutter's [Form] with a key around it.
///
/// {@category Inputs}
class AntForm extends StatelessWidget {
  /// A form with [children].
  const AntForm({
    super.key,
    required this.children,
    this.size = AntSize.middle,
    this.variant = AntFieldVariant.outlined,
    this.labelPosition = AntLabelPosition.top,
    this.labelWidth = 120,
  });

  /// The fields, and anything between them.
  final List<Widget> children;

  /// The size of the fields.
  final AntSize size;

  /// How the fields look on a desktop.
  final AntFieldVariant variant;

  /// Where the labels are.
  final AntLabelPosition labelPosition;

  /// The width of the labels when they are before the fields.
  final double labelWidth;

  @override
  Widget build(BuildContext context) {
    final theme = AntTheme.of(context);
    final c = theme.colors;
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed)
          if (theme.isMobile && i > 0)
            // From where the names begin, as between the rows of a list.
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsetsDirectional.only(start: 16),
                  child: AntHairline(),
                ),
                child,
              ],
            )
          else
            child,
      ],
    );
    return AntFormScope(
      size: size,
      variant: variant,
      labelPosition: labelPosition,
      labelWidth: labelWidth,
      child: theme.isMobile
          ? DecoratedBox(
              decoration: BoxDecoration(
                color: c.container,
                border: Border.symmetric(
                  horizontal: BorderSide(color: c.border),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 1),
                child: column,
              ),
            )
          : column,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(EnumProperty<AntSize>('size', size))
      ..add(EnumProperty<AntFieldVariant>('variant', variant))
      ..add(EnumProperty<AntLabelPosition>('labelPosition', labelPosition));
  }
}

/// Tells the fields in an [AntForm] its settings.
class AntFormScope extends InheritedWidget {
  /// Tells the fields in [child].
  const AntFormScope({
    super.key,
    required this.size,
    required this.variant,
    required this.labelPosition,
    required this.labelWidth,
    required super.child,
  });

  /// The size of the fields.
  final AntSize size;

  /// How the fields look on a desktop.
  final AntFieldVariant variant;

  /// Where the labels are.
  final AntLabelPosition labelPosition;

  /// The width of the labels when they are before the fields.
  final double labelWidth;

  /// The form above [context]; null without one.
  static AntFormScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AntFormScope>();

  /// [own], or else the size of the form around [context], or [AntSize.middle].
  static AntSize sizeOf(BuildContext context, AntSize? own) =>
      own ?? maybeOf(context)?.size ?? AntSize.middle;

  /// [own], or else the variant of the form around [context], or
  /// [AntFieldVariant.outlined].
  static AntFieldVariant variantOf(
    BuildContext context,
    AntFieldVariant? own,
  ) => own ?? maybeOf(context)?.variant ?? AntFieldVariant.outlined;

  @override
  bool updateShouldNotify(AntFormScope old) =>
      old.size != size ||
      old.variant != variant ||
      old.labelPosition != labelPosition ||
      old.labelWidth != labelWidth;
}

/// A label above a control, with a help text or an error text below it.
///
/// [AntInput] and [AntSelect] have their own; use this one around other
/// controls, which get red with an [errorText].
///
/// {@category Inputs}
class AntField extends StatelessWidget {
  /// A label and texts for [child].
  const AntField({
    super.key,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
    this.focusNode,
    this.mergeSemantics,
    required this.child,
  });

  /// The label.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]. An empty text makes only
  /// the control red.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node of the control. A press on the label then gives it the
  /// focus.
  final FocusNode? focusNode;

  /// Whether a screen reader reads the label, the control and the help text as
  /// one; when null, the control decides.
  final bool? mergeSemantics;

  /// The control.
  final Widget child;

  @override
  Widget build(BuildContext context) => antField(
    group: true,
    labelText: labelText,
    helperText: helperText,
    errorText: errorText,
    required: required,
    enabled: enabled,
    focusNode: focusNode,
    mergeSemantics: mergeSemantics,
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'));
  }
}

/// [child] with the label and the texts of a field.
///
/// Without [showsLabel], only a screen reader gets the label. A [group] is as
/// wide as its options. On a phone, a [bare] field has no background of its
/// own, and [arrow] shows an arrow at the end. The [helperText] has the mark of a
/// warning with [isWarning].
Widget antField({
  AntSize size = AntSize.middle,
  String? labelText,
  String? helperText,
  String? errorText,
  bool required = false,
  bool enabled = true,
  FocusNode? focusNode,
  bool? mergeSemantics,
  bool showsLabel = true,
  bool group = false,
  bool bare = false,
  bool arrow = false,
  bool isWarning = false,
  required Widget child,
}) => RawInputDecorator(
  labelText: labelText,
  helperText: helperText,
  errorText: errorText == '' ? null : errorText,
  isError: errorText == '',
  required: required,
  enabled: enabled,
  focusNode: focusNode,
  mergeSemantics: mergeSemantics,
  builder: (context, parts) {
    final part = AntPart(context, const [], {
      if (!parts.enabled) WidgetState.disabled,
    }, size: size);
    final frame = part.isMobile ? _phoneFrame : _frame;
    return frame(
      part,
      parts,
      form: AntFormScope.maybeOf(context),
      name: showsLabel ? parts.label : null,
      group: group,
      bare: bare || AntBareFields.isOn(context),
      arrow: arrow,
      isWarning: isWarning,
    );
  },
  child: child,
);

/// The fields in [child] have no background of their own on a phone: they stand
/// on one that is round them.
class AntBareFields extends InheritedWidget {
  /// Takes the backgrounds away in [child].
  const AntBareFields({super.key, required super.child});

  /// Whether a field at [context] has none.
  static bool isOn(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AntBareFields>() != null;

  @override
  bool updateShouldNotify(AntBareFields oldWidget) => false;
}

// The error, or the help.
Widget? _message(
  AntPart part,
  RawInputDecoratorDetails parts,
  TextStyle style, {
  required bool isWarning,
}) {
  final c = part.colors;
  final error = parts.errorText;
  final helper = parts.isError ? null : parts.helperText;
  final words = error ?? helper;
  if (words == null) return null;
  final size = MediaQuery.textScalerOf(part.context).scale(style.fontSize!);
  final text = Text(
    words,
    style: style.copyWith(
      color: error != null
          ? c.error.base
          : isWarning
          ? c.textSecondary
          : c.textTertiary,
    ),
  );
  return ExcludeSemantics(
    child: error != null || !isWarning
        ? text
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              // In the middle of the first line.
              SizedBox(
                height: size * style.height!,
                child: Center(
                  widthFactor: 1,
                  child: AntIcon(
                    AntIcons.exclamationCircleFilled,
                    size: size,
                    color: c.warning.base,
                  ),
                ),
              ),
              Expanded(child: text),
            ],
          ),
  );
}

// The star of a field that has to be filled in.
Widget _star(AntPart part) => ExcludeSemantics(
  child: Text(
    '*',
    style: part.type.base.copyWith(color: part.colors.error.base, height: 1),
  ),
);

Widget _frame(
  AntPart part,
  RawInputDecoratorDetails parts, {
  required AntFormScope? form,
  required Widget? name,
  required bool group,
  required bool bare,
  required bool arrow,
  required bool isWarning,
}) {
  final type = part.type;
  final beside = form?.labelPosition == AntLabelPosition.side;
  Widget? under = _message(part, parts, type.base, isWarning: isWarning);
  // In a form the help stands in the room between two fields.
  if (form != null || under != null) {
    under = ConstrainedBox(
      constraints: BoxConstraints(minHeight: part.metrics.lg),
      child: under,
    );
  }
  final label = name == null
      ? null
      : DefaultTextStyle.merge(
          style: type.base,
          child: !parts.required && !beside
              ? name
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    if (parts.required) _star(part),
                    Flexible(child: name),
                  ],
                ),
        );
  final control = Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: group
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.stretch,
    children: [
      if (beside && group)
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: part.height),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: parts.control,
          ),
        )
      else
        parts.control,
      ?under,
    ],
  );
  if (label != null && beside) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: form!.labelWidth,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: part.height),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              heightFactor: 1,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(child: label),
                  ExcludeSemantics(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: 2,
                        end: 8,
                      ),
                      child: Text(':', style: type.base),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(child: control),
      ],
    );
  }
  if (label == null) return control;
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: group
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: EdgeInsets.only(bottom: part.metrics.xs),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          widthFactor: group ? 1 : null,
          child: label,
        ),
      ),
      control,
    ],
  );
}

// A row of a phone's form: the name small over the entry, 12 above and below.
// One that stands alone brings the white ground of such a row.
Widget _phoneFrame(
  AntPart part,
  RawInputDecoratorDetails parts, {
  required AntFormScope? form,
  required Widget? name,
  required bool group,
  required bool bare,
  required bool arrow,
  required bool isWarning,
}) {
  final c = part.colors;
  final type = part.type;
  final message = _message(part, parts, type.small, isWarning: isWarning);
  final inner = Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: group
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.stretch,
    children: [
      if (name != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: DefaultTextStyle.merge(
            style: type.base.copyWith(color: c.textSecondary, height: 1.5),
            child: parts.required
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 4,
                    children: [
                      _star(part),
                      Flexible(child: name),
                    ],
                  )
                : name,
          ),
        ),
      parts.control,
      if (message != null)
        Padding(padding: const EdgeInsets.only(top: 4), child: message),
    ],
  );
  if (bare || group && form == null) return inner;
  final row = AntFieldGround(
    corners: form == null ? part.corners.lg : 0,
    child: Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        form == null ? 12 : 16,
        12,
        12,
        12,
      ),
      child: !arrow
          ? inner
          : Row(
              spacing: 4,
              children: [
                Expanded(child: inner),
                AntIcon(AntMarks.right, size: 19, color: c.textQuaternary),
              ],
            ),
    ),
  );
  return form != null
      ? row
      : AntSurface(
          face: AntFace(fill: c.container, radius: part.corners.lg),
          child: row,
        );
}

/// The background of a field on a phone, darker while its control is pressed.
class AntFieldGround extends StatefulWidget {
  /// A background for [child].
  const AntFieldGround({super.key, required this.corners, required this.child});

  /// The radius of the corners.
  final double corners;

  /// The field.
  final Widget child;

  /// Tells the background around [context] whether its control is pressed.
  static void press(BuildContext context, {required bool held}) =>
      context.findAncestorStateOfType<_AntFieldGroundState>()?._hold(held);

  @override
  State<AntFieldGround> createState() => _AntFieldGroundState();
}

class _AntFieldGroundState extends State<AntFieldGround> {
  bool _held = false;

  void _hold(bool held) {
    if (held != _held) setState(() => _held = held);
  }

  @override
  Widget build(BuildContext context) {
    final line = AntTheme.of(context).colors.border;
    return AntSurface(
      face: AntFace(
        fill: line.withValues(alpha: _held ? null : 0),
        radius: widget.corners,
      ),
      child: widget.child,
    );
  }
}

/// How the box of a field looks on a desktop. [active] is while it has the
/// focus or is open.
AntFace antFieldFace(
  AntPart part, {
  required AntFieldVariant variant,
  required bool active,
}) {
  final c = part.colors;
  final wrong = part.isError;
  final tone = wrong ? c.error : c.primary;
  final clear = c.container.withValues(alpha: 0);
  final underlined = variant == AntFieldVariant.underlined;
  // Neither has a line round it; the one under a field is antUnderline's.
  if (underlined || variant == AntFieldVariant.borderless) {
    return AntFace(
      fill:
          part.look.backgroundColor ??
          (underlined && part.isDisabled ? c.fillTertiary : clear),
      radius: underlined ? 0 : part.radius,
      corners: underlined
          ? null
          : part.look.borderRadius?.resolve(part.direction),
    );
  }
  final AntFace face;
  if (part.isDisabled) {
    face = AntFace(
      fill: c.fillTertiary,
      line: wrong ? tone.base : c.border,
      radius: part.radius,
    );
  } else if (variant == AntFieldVariant.filled) {
    face = AntFace(
      fill: active
          ? c.container
          : wrong
          ? (part.isHovered ? tone.bgHover : tone.bg)
          : part.isHovered
          ? c.fillSecondary
          : c.fillTertiary,
      line: active ? tone.base : null,
      radius: part.radius,
    );
  } else {
    face = AntFace(
      fill: c.container,
      line: active
          ? tone.base
          : part.isHovered
          ? (wrong ? tone.borderHover : tone.hover)
          : wrong
          ? tone.base
          : c.border,
      radius: part.radius,
      glow: active ? tone.outline : null,
    );
  }
  return part.face(face, ring: false);
}

/// The styles of a field: [own], then that of the [theme]. A borderless field
/// takes only the text and icon styles of the theme.
AntLayers antFieldLayers(
  AntStyle? own,
  AntStyle? theme,
  AntFieldVariant variant,
) => [
  own,
  theme == null || variant != AntFieldVariant.borderless
      ? theme
      : AntStyle(
          foregroundColor: theme.foregroundColor,
          iconColor: theme.iconColor,
          textStyle: theme.textStyle,
          iconSize: theme.iconSize,
          minimumSize: theme.minimumSize,
          mouseCursor: theme.mouseCursor,
        ),
];

/// [child] with the line of an underlined field.
Widget antUnderline(
  AntPart part, {
  required AntFieldVariant variant,
  required bool active,
  required Widget child,
}) {
  if (variant != AntFieldVariant.underlined) return child;
  final c = part.colors;
  final tone = part.isError ? c.error : c.primary;
  final still = rawReduceMotionOf(part.context);
  return AnimatedContainer(
    duration: still ? Duration.zero : antMid,
    curve: antEaseInOut,
    foregroundDecoration: BoxDecoration(
      border: Border(
        bottom: part.rimOr(
          part.isDisabled
              ? c.border
              : active
              ? tone.base
              : part.isHovered
              ? tone.hover
              : part.isError
              ? tone.base
              : c.border,
        ),
      ),
    ),
    child: child,
  );
}

/// The space between the edge of a field and its text.
double antFieldEdge(AntPart part, AntFieldVariant variant) {
  final edge = switch (part.size) {
    AntSize.small => 8.0,
    AntSize.middle => part.metrics.sm,
    AntSize.large => 12.0,
  };
  return switch (variant) {
    // Without the line that would be round it.
    AntFieldVariant.borderless || AntFieldVariant.underlined => edge - 1,
    _ => edge,
  };
}

/// The colour of a text or an icon beside the text of a field.
Color antAside(AntPart part) => part.isDisabled
    ? part.colors.textQuaternary
    : part.isError
    ? part.colors.error.base
    : part.colors.text;

/// The styles of a field; the first one wins.
typedef AntLayers = List<AntStyle?>;
