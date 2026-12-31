import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';
import 'route_theme.dart';
import 'select.dart';
import 'text_field.dart';

/// An action of a [NothingCommandPalette].
///
/// {@category Navigation}
@immutable
class NothingCommand {
  /// A command called [label].
  const NothingCommand({
    required this.label,
    required this.onPressed,
    this.icon,
    this.group,
    this.keywords = const [],
    this.shortcut,
  });

  /// Its label.
  final String label;

  /// Called when it is chosen; null disables it.
  final VoidCallback? onPressed;

  /// The icon before its label.
  final Widget? icon;

  /// The title of the group it is in.
  final String? group;

  /// Other words that find it.
  final List<String> keywords;

  /// Its keyboard shortcut, shown at the end of the row.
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

/// A list of an app's actions with a search field. [showNothingCommandPalette] opens one; call it from a shortcut and
/// from a button.
///
/// {@category Navigation}
class NothingCommandPalette extends StatelessWidget {
  /// A list of [commands] with a search field.
  const NothingCommandPalette({
    super.key,
    required this.commands,
    this.hintText,
    this.onSelected,
    this.style,
  });

  /// The commands.
  final List<NothingCommand> commands;

  /// Shown while the field is empty; null is "Search" in the app's language.
  final String? hintText;

  /// Called with the chosen command, in place of its [NothingCommand.onPressed].
  final ValueChanged<NothingCommand>? onSelected;

  /// Its style, over [NothingThemeData.commandPaletteStyle]: the background, the text of the rows, the corners and the
  /// space inside.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) => _build(context, null);

  Widget _build(BuildContext context, Animation<double>? animation) {
    final theme = NothingTheme.of(context);
    final layers = [style, theme.commandPaletteStyle];
    final part = NothingPart(context, layers, const {});
    final c = part.colors;
    final row = nothingInnerStyle(layers);
    final raws = [for (final command in commands) command._raw];
    final chosen = onSelected;
    final icons = commands.any((command) => command.icon != null);
    // A tablet may have keys to press; a phone has none.
    final phone = !part.isCompact && MediaQuery.sizeOf(context).width < 600;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: NothingOpening(
        part: part,
        animation: animation,
        face: NothingFace(fill: c.panel, radius: part.corners.dialog, lift: 32),
        child: Padding(
          padding: part.padding(const EdgeInsets.fromLTRB(0, 8, 0, 6)),
          child: RawCommandPalette(
            commands: raws,
            autofocus: true,
            focusedByKeysOnly: true,
            maxHeight: 360,
            onSelected: chosen == null
                ? null
                : (raw) => chosen(commands[raws.indexOf(raw)]),
            fieldBuilder: (context, field) => Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
              child: NothingTextField(
                controller: field.controller,
                focusNode: field.focusNode,
                style: NothingStyle(
                  // A step lighter than the panel.
                  backgroundColor: WidgetStatePropertyAll(
                    c.isDark ? Color.lerp(c.panel, c.ink, 0.08) : c.card,
                  ),
                  sideColor: WidgetStatePropertyAll(c.ink.withValues(alpha: 0)),
                  // Its corner runs along the panel's.
                  borderRadius: WidgetStatePropertyAll(
                    BorderRadius.circular(
                      math.max(part.corners.dialog - 8, part.corners.field),
                    ),
                  ),
                ),
                hintText:
                    hintText ??
                    RawWidgetsLocalizations.of(context).searchFieldLabel,
                leading: const NothingIcon(NothingIcons.search),
                onEditingComplete: field.submit,
              ),
            ),
            groupBuilder: (context, group) => Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 5),
              child: Text(
                group,
                style: theme.textTheme.caption.copyWith(color: c.inkMuted),
              ),
            ),
            itemBuilder: (context, command, states) => NothingMenuRow(
              label: Text(command.label),
              // The row that Enter takes; a phone has no Enter to see it for.
              states: phone ? states.difference({WidgetState.focused}) : states,
              leading:
                  command.leading ?? (icons ? const SizedBox(width: 22) : null),
              // A phone has no keys to press.
              trailing: command.shortcut == null || phone
                  ? null
                  : Text(command.shortcut!),
              // As far in as the field over it.
              inset: 8,
              style: row,
            ),
            emptyBuilder: (context) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: Text(
                RawWidgetsLocalizations.of(context).noResultsLabel,
                style: theme.textTheme.body.copyWith(color: c.inkMuted),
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
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

/// Opens a [NothingCommandPalette] above the page. The chosen command is called after it has closed.
///
/// ```dart
/// showNothingCommandPalette(
///   context,
///   commands: [NothingCommand(label: 'New task', onPressed: addTask)],
/// );
/// ```
///
/// {@category Navigation}
Future<void> showNothingCommandPalette(
  BuildContext context, {
  required List<NothingCommand> commands,
  String? hintText,
  NothingStyle? style,
}) async {
  final theme = NothingOverPage.themeOf(context);
  final dressed = nothingRouteTheme(context);
  final chosen = await Navigator.of(context, rootNavigator: true)
      .push<NothingCommand>(
        RawModalDialogRoute<NothingCommand>(
          motion: nothingOpeningMotion,
          semanticLabel: RawWidgetsLocalizations.of(context)
              .commandPaletteLabel,
          barrierColor: theme.colors.scrim,
          builder: (context, details) => dressed(
            RawAboveKeyboard(
              child: SafeArea(
                child: _PalettePlace(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Builder(
                      builder: (context) => NothingCommandPalette(
                        commands: commands,
                        hintText: hintText,
                        style: style,
                        onSelected: (command) =>
                            Navigator.of(context).pop(command),
                      )._build(context, details.animation),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
  chosen?.onPressed?.call();
}

/// Places an open command palette.
class _PalettePlace extends SingleChildRenderObjectWidget {
  const _PalettePlace({required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPalettePlace();
}

class _RenderPalettePlace extends RenderShiftedBox {
  _RenderPalettePlace() : super(null);

  // As tall as the list has been, which it is before anything is typed.
  double _tallest = 0;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void performLayout() {
    size = constraints.biggest;
    final list = child;
    if (list == null) return;
    list.layout(constraints.loosen(), parentUsesSize: true);
    _tallest = math.max(_tallest, list.size.height);
    (list.parentData! as BoxParentData).offset = Offset(
      (size.width - list.size.width) / 2,
      math.max(0, size.height - _tallest) * 0.2,
    );
  }
}
