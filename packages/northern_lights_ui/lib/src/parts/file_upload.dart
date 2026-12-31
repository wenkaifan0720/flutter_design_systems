import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'field.dart';
import 'well.dart';

/// A field for files, with a button and the names of the chosen ones.
///
/// It doesn't open a file dialog: do that in [onPressed], and give the names to
/// [files]. For files that are dropped, use a plugin and set [dragging] while
/// one is over it.
///
/// ```dart
/// AuroraFileUpload(
///   labelText: 'Receipts',
///   message: 'Drop files here, or',
///   buttonLabel: 'Choose files',
///   files: [for (final file in files) file.name],
///   onPressed: choose,
///   onRemoved: (index) => setState(() => files.removeAt(index)),
/// )
/// ```
///
/// {@category Inputs}
class AuroraFileUpload extends StatelessWidget {
  /// A field for files with a button called [buttonLabel].
  const AuroraFileUpload({
    super.key,
    required this.onPressed,
    required this.buttonLabel,
    this.files = const [],
    this.onRemoved,
    this.labelText,
    this.message,
    this.helperText,
    this.errorText,
    this.required = false,
    this.dragging = false,
    this.style,
  });

  /// Called when the button is pressed, to open a file dialog; null disables
  /// it.
  final VoidCallback? onPressed;

  /// The label of the button.
  final String buttonLabel;

  /// The names of the chosen files.
  final List<String> files;

  /// Called with the index of the file whose remove button is pressed; null
  /// shows no such buttons.
  final ValueChanged<int>? onRemoved;

  /// The label above it.
  final String? labelText;

  /// The text before the button.
  final String? message;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// Whether a file is being dragged over it.
  final bool dragging;

  /// Its style, over [AuroraThemeData.fileUploadStyle]: the light while a file
  /// is over it, the background, the corners, the space inside and the smallest
  /// size.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = AuroraTheme.of(context);
    final layers = [style, theme.fileUploadStyle];
    final enabled = onPressed != null;
    final c = theme.colors;
    final quiet = enabled ? c.inkMuted : c.inkOff;
    final remove = RawWidgetsLocalizations.of(context).deleteButtonTooltip;
    final effects = AuroraPart(context, layers, const {}).effects;
    return auroraField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: labelText,
        child: AuroraWell(
          layers: layers,
          enabled: enabled,
          isError: errorText != null,
          active: dragging && enabled,
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  AuroraIcon(AuroraIcons.upload, size: 20, color: quiet),
                  if (message case final words?)
                    Text(
                      words,
                      style: theme.textTheme.body.copyWith(color: quiet),
                    ),
                  AuroraButton(
                    onPressed: onPressed,
                    style: effects.asStyle(),
                    child: Text(buttonLabel),
                  ),
                ],
              ),
              for (final (index, name) in files.indexed) ...[
                if (index == 0)
                  const SizedBox(height: 12)
                else
                  SizedBox(height: 1, child: ColoredBox(color: c.rule)),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 40),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            name,
                            style: theme.textTheme.body.copyWith(
                              color: enabled ? c.ink : c.inkOff,
                            ),
                          ),
                        ),
                      ),
                      if (onRemoved case final taken?) ...[
                        const SizedBox(width: 8),
                        AuroraFieldButton(
                          icon: const AuroraIcon(AuroraIcons.close),
                          semanticLabel: '$remove $name',
                          onPressed: () => taken(index),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(IntProperty('files', files.length))
      ..add(FlagProperty('dragging', value: dragging, ifTrue: 'file over it'))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
