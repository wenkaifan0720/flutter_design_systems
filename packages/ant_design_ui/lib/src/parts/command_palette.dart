import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/metrics.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'dropdown.dart';
import 'field.dart';
import 'input.dart';
import 'modal.dart';

/// A command in an [AntCommandPalette].
///
/// {@category Overlays}
@immutable
class AntCommand {
  /// A command with [label].
  const AntCommand({
    required this.label,
    required this.onPressed,
    this.icon,
    this.group,
    this.keywords = const [],
    this.shortcut,
  });

  /// The label.
  final String label;

  /// Called when the command is chosen; null disables it.
  final VoidCallback? onPressed;

  /// An icon before the label.
  final Widget? icon;

  /// The heading above it. Commands with the same one are a group.
  final String? group;

  /// Other words that find it.
  final List<String> keywords;

  /// The keyboard shortcut to show beside it on a desktop. It is only a text:
  /// handle the keys yourself.
  final String? shortcut;

  RawCommand get _raw => RawCommand(
    label: label,
    leading: icon,
    onPressed: onPressed,
    group: group,
    keywords: keywords,
    shortcut: shortcut,
    enabled: onPressed != null,
  );
}

/// A list of commands that the user searches by typing.
///
/// [showAntCommandPalette] opens one over the page.
///
/// {@category Overlays}
class AntCommandPalette extends StatelessWidget {
  /// A palette with [commands].
  const AntCommandPalette({
    super.key,
    required this.commands,
    this.hintText,
    this.onSelected,
    this.style,
  });

  /// The commands, in order.
  final List<AntCommand> commands;

  /// Shown while the field is empty; "Search" in the app's language when null.
  final String? hintText;

  /// Called with the chosen command, instead of its [AntCommand.onPressed].
  final ValueChanged<AntCommand>? onSelected;

  /// Its style, over [AntThemeData.modalStyle].
  ///
  /// Uses only `backgroundColor`, the border, `borderRadius` and `shadows`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = AntTheme.of(context);
    final part = AntPart(context, [style, theme.modalStyle], const {});
    final c = part.colors;
    final raws = [for (final command in commands) command._raw];
    final chosen = onSelected;
    final icons = commands.any((command) => command.icon != null);
    final phone = part.isMobile;
    final face = AntFace(
      fill: phone ? c.container : c.elevated,
      corners: phone
          ? BorderRadius.vertical(top: Radius.circular(part.corners.lg))
          : BorderRadius.circular(part.corners.lg),
      shadows: phone
          ? const []
          : AntElevation.floating.shadows(isDark: c.isDark),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: phone ? double.infinity : 520),
      child: part.surface(
        face,
        child: RawClipRRect(
          borderRadius: part.cornersOf(face),
          child: SafeArea(
            top: false,
            minimum: const EdgeInsets.all(4),
            child: RawCommandPalette(
              commands: raws,
              autofocus: true,
              focusedByKeysOnly: true,
              maxHeight: 360,
              onSelected: chosen == null
                  ? null
                  : (raw) => chosen(commands[raws.indexOf(raw)]),
              fieldBuilder: (context, field) => RawTextField(
                controller: field.controller,
                focusNode: field.focusNode,
                hintText:
                    hintText ??
                    RawWidgetsLocalizations.of(context).searchFieldLabel,
                onEditingComplete: field.submit,
                style: part.type.large.copyWith(color: c.text),
                cursorColor: phone ? c.primary.base : c.text,
                cursorWidth: phone ? 2 : 1,
                builder: (context, details) => Container(
                  // As much room under the line as beside the rows.
                  margin: const EdgeInsets.only(bottom: 4),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: c.split)),
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      phone ? 12 : 4,
                      phone ? 12 : 4,
                      phone ? 12 : 4,
                      phone ? 13 : 5,
                    ),
                    child: AntEntryBox(
                      details: details,
                      layers: const [],
                      size: AntSize.large,
                      variant: AntFieldVariant.borderless,
                      hintText:
                          hintText ??
                          RawWidgetsLocalizations.of(context).searchFieldLabel,
                      prefix: AntIcon(
                        AntIcons.searchOutlined,
                        color: c.textQuaternary,
                      ),
                    ),
                  ),
                ),
              ),
              groupBuilder: (context, group) => Padding(
                padding: EdgeInsets.fromLTRB(
                  part.metrics.sm,
                  part.metrics.sm,
                  part.metrics.sm,
                  4,
                ),
                child: Text(
                  group,
                  style: part.type.small.copyWith(color: c.textTertiary),
                ),
              ),
              itemBuilder: (context, command, states) => AntRow(
                label: Text(command.label),
                // The row that Enter takes, which a phone doesn't have.
                states: phone
                    ? states.difference({
                        WidgetState.hovered,
                        WidgetState.focused,
                      })
                    : antOptionStates(states),
                leading: command.leading,
                icons: icons,
                // A phone has no keys to press.
                trailing: command.shortcut == null || phone
                    ? null
                    : Text(command.shortcut!),
              ),
              emptyBuilder: (context) => Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: part.metrics.sm,
                  vertical: part.metrics.lg,
                ),
                child: Text(
                  RawWidgetsLocalizations.of(context).noResultsLabel,
                  textAlign: TextAlign.center,
                  style: part.type.base.copyWith(color: c.textTertiary),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('commands', commands.length))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

/// Opens an [AntCommandPalette] over the page. The chosen command runs after it
/// has closed.
///
/// ```dart
/// showAntCommandPalette(
///   context: context,
///   commands: [AntCommand(label: 'New task', onPressed: create)],
/// );
/// ```
///
/// {@category Overlays}
Future<void> showAntCommandPalette({
  required BuildContext context,
  required List<AntCommand> commands,
  String? hintText,
  AntStyle? style,
}) async {
  final chosen = await showAntModal<AntCommand>(
    context: context,
    semanticLabel: RawWidgetsLocalizations.of(context).commandPaletteLabel,
    builder: (context) => AntCommandPalette(
      commands: commands,
      hintText: hintText,
      style: style,
      onSelected: (command) => Navigator.of(context).pop(command),
    ),
  );
  chosen?.onPressed?.call();
}
