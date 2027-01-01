import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';
import 'common.dart';
import 'name_beside.dart';
import 'row_ground.dart';
import 'row_place.dart';

/// A label, a help text and an error text for a control that has none, such as
/// a slider or your own.
///
/// Text fields and pickers have their own. With an [errorText], the control in
/// it is red too.
///
/// {@category Inputs}
class WeField extends StatelessWidget {
  /// A label and texts for [child].
  const WeField({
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
  Widget build(BuildContext context) => weField(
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
/// Without [showsLabel] only a screen reader reads the label. With [inside],
/// [child] shows the label itself with [weNamed].
Widget weField({
  String? labelText,
  String? helperText,
  String? errorText,
  bool required = false,
  bool enabled = true,
  FocusNode? focusNode,
  bool? mergeSemantics,
  bool showsLabel = true,
  bool inside = false,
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
  builder: (context, parts) =>
      _frame(context, parts, showsLabel: showsLabel, inside: inside),
  child: child,
);

Widget _frame(
  BuildContext context,
  RawInputDecoratorDetails parts, {
  required bool showsLabel,
  required bool inside,
}) {
  final theme = WeTheme.of(context);
  final c = theme.colors;
  final name = showsLabel ? parts.label : null;
  final label = name == null
      ? null
      : parts.required
      ? Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: name),
            const ExcludeSemantics(child: Text(' *')),
          ],
        )
      : name;
  final error = parts.errorText;
  final helper = parts.helperText;
  final quiet = theme.textTheme.secondary.copyWith(
    color: parts.enabled ? c.inkMuted : c.inkFaint,
  );
  final note = error != null
      ? weWords(Text(error), style: quiet.copyWith(color: c.danger))
      : helper != null && !parts.isError
      ? weWords(Text(helper), style: quiet.copyWith(color: c.inkFaint))
      : null;
  final row = inside ? WeRowPlace.of(context) : null;
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (label != null && !inside)
        Padding(
          padding: const EdgeInsets.fromLTRB(weSide, 0, weSide, 3),
          child: weWords(label, style: quiet),
        ),
      if (inside)
        _FieldName(
          name: label,
          text: parts.labelText ?? '',
          isError: parts.isError,
          child: parts.control,
        )
      else
        parts.control,
      if (note != null) _under(row, ExcludeSemantics(child: note)),
    ],
  );
}

// [note] under a field, on the page: a group has no ground there. A long list's
// rows keep it on theirs.
Widget _under(WeRowPlace? row, Widget note) => switch (row) {
  null => Padding(
    padding: const EdgeInsets.fromLTRB(weSide, 8, weSide, 0),
    child: note,
  ),
  WeRowPlace(apart: true, :final last) => WeRowNote(
    child: Padding(
      padding: EdgeInsets.fromLTRB(weSide, 8, weSide, last ? 0 : 8),
      child: note,
    ),
  ),
  _ => Padding(
    padding: const EdgeInsets.fromLTRB(weSide, 0, weSide, weSide),
    child: note,
  ),
};

// Hands a field's name to the ground it stands on.
class _FieldName extends InheritedWidget {
  const _FieldName({
    required this.name,
    required this.text,
    required this.isError,
    required super.child,
  });

  final Widget? name;
  final String text;
  final bool isError;

  @override
  bool updateShouldNotify(_FieldName old) =>
      name != old.name || text != old.text || isError != old.isError;
}

/// Whether the label of the field around [context] is above its content: with
/// [over], with large text, or when the label is too long.
bool weNameIsOver(BuildContext context, {bool over = false}) {
  final field = context.dependOnInheritedWidgetOfExactType<_FieldName>();
  return field?.name != null &&
      (over ||
          MediaQuery.textScalerOf(context).scale(17) > 21 ||
          !_fitsBeside(context, field!.text));
}

/// [child] with the label of its field before it, or above it when there is no
/// space.
///
/// [lead] is the space before the text of [child]; [top] and [beside] are the
/// space above and below the label. With [whole], [child] stays on one line.
/// [firstRow] is the height of its first row.
Widget weNamed(
  BuildContext context, {
  bool over = false,
  double? top,
  double? beside,
  double lead = 0,
  bool whole = false,
  double tuck = 0,
  double? firstRow,
  required Widget child,
}) {
  final field = context.dependOnInheritedWidgetOfExactType<_FieldName>();
  final name = field?.name;
  if (field == null || name == null) return child;
  final above = top ?? WePart(context, const [], const {}).fieldRoom;
  final c = WeTheme.of(context).colors;
  final words = weWords(
    name,
    style: WeTheme.of(context).textTheme.body
        .copyWith(color: field.isError ? c.danger : c.ink),
  );
  return weNameIsOver(context, over: over)
      ? Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsetsDirectional.only(start: lead, top: above),
              child: words,
            ),
            child,
          ],
        )
      : whole
      ? WeNameBeside(
          column: weNameWidth,
          lead: lead,
          top: above,
          beside: beside ?? above,
          tuck: tuck,
          name: words,
          value: child,
        )
      : Row(
          crossAxisAlignment: firstRow == null
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          children: [
            SizedBox(width: lead),
            ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: weNameWidth - lead,
                maxWidth: weNameWidth - lead,
                minHeight: firstRow ?? 0,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                heightFactor: 1,
                // A name on two lines keeps its room in the cell.
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: beside ?? above),
                  // Just up to the first word of [child].
                  child: OverflowBox(
                    maxWidth: weNameWidth - weNameGap,
                    alignment: AlignmentDirectional.centerStart,
                    fit: OverflowBoxFit.deferToChild,
                    child: words,
                  ),
                ),
              ),
            ),
            Expanded(child: child),
          ],
        );
}

/// The width of the column with the labels of the fields.
const double weNameWidth = 109;

// Whether [name] stands in that column on two lines at most, its words whole.
bool _fitsBeside(BuildContext context, String name) {
  if (name.length < 10) return true;
  final painter = TextPainter(
    text: TextSpan(text: name, style: WeTheme.of(context).textTheme.body),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  // Read with no limit on the width: once a word is broken, it is that of a
  // piece.
  final word = painter.minIntrinsicWidth;
  painter.layout(maxWidth: weNameWidth - weNameGap);
  final fits =
      word <= weNameWidth - weNameGap &&
      painter.computeLineMetrics().length <= 2;
  painter.dispose();
  return fits;
}
