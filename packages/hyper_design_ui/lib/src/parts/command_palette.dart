import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';
import 'route_theme.dart';
import 'select.dart';
import 'text_field.dart';

/// An action of a [HyperCommandPalette].
///
/// {@category Navigation}
@immutable
class HyperCommand {
  /// A command called [label].
  const HyperCommand({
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

/// A list of an app's actions with a search field. [showHyperCommandPalette]
/// opens one; call it from a shortcut and from a button.
///
/// {@category Navigation}
class HyperCommandPalette extends StatelessWidget {
  /// A list of [commands] with a search field.
  const HyperCommandPalette({
    super.key,
    required this.commands,
    this.hintText,
    this.onSelected,
    this.style,
  });

  /// The commands.
  final List<HyperCommand> commands;

  /// Shown while the field is empty; null is "Search" in the app's language.
  final String? hintText;

  /// Called with the chosen command, in place of its [HyperCommand.onPressed].
  final ValueChanged<HyperCommand>? onSelected;

  /// Its style, over [HyperThemeData.commandPaletteStyle]: the background, the
  /// text of the rows, the corners and the space inside.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) => _build(context, null);

  Widget _build(BuildContext context, Animation<double>? animation) {
    final theme = HyperTheme.of(context);
    final layers = [style, theme.commandPaletteStyle];
    final part = HyperPart(context, layers, const {});
    final c = part.colors;
    final raws = [for (final command in commands) command._raw];
    final chosen = onSelected;
    final icons = commands.any((command) => command.icon != null);
    final phone =
        RawTapTargets.of(context).inputOn() == RawInput.touch &&
        MediaQuery.sizeOf(context).shortestSide < 600;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: HyperOpening(
        part: part,
        animation: animation,
        face: HyperFace(
          fill: c.float,
          material: HyperMaterial.glass,
          radius: 28,
          smooth: HyperFace.soft,
          lift: HyperLift.modal,
        ),
        child: Padding(
          padding: part.padding(const EdgeInsets.all(12)),
          child: RawCommandPalette(
            commands: raws,
            autofocus: true,
            focusedByKeysOnly: true,
            maxHeight: 360,
            onSelected: chosen == null
                ? null
                : (raw) => chosen(commands[raws.indexOf(raw)]),
            fieldBuilder: (context, field) => Padding(
              // The first row is marked at once, and stands clear of the
              // field's line.
              padding: const EdgeInsets.only(bottom: 8),
              child: HyperTextField(
                controller: field.controller,
                focusNode: field.focusNode,
                style: part.feel.asStyle(),
                hintText:
                    hintText ??
                    RawWidgetsLocalizations.of(context).searchFieldLabel,
                leading: const HyperIcon(HyperIcons.search),
                onEditingComplete: field.submit,
              ),
            ),
            groupBuilder: (context, group) => Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 16, 14, 6),
              child: Text(
                group,
                style: theme.textTheme.caption.copyWith(color: c.inkMuted),
              ),
            ),
            itemBuilder: (context, command, states) => HyperMenuRow(
              label: Text(command.label),
              states: states,
              leading:
                  command.leading ?? (icons ? const SizedBox(width: 20) : null),
              // A phone has no keys to press.
              trailing: command.shortcut == null || phone
                  ? null
                  : Text(command.shortcut!),
              style: style == null ? null : hyperItemStyle(style),
            ),
            emptyBuilder: (context) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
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
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// Opens a [HyperCommandPalette] above the page. The chosen command is called
/// after it has closed.
///
/// ```dart
/// showHyperCommandPalette(
///   context,
///   commands: [HyperCommand(label: 'New task', onPressed: addTask)],
/// );
/// ```
///
/// {@category Navigation}
Future<void> showHyperCommandPalette(
  BuildContext context, {
  required List<HyperCommand> commands,
  String? hintText,
  HyperStyle? style,
}) async {
  final theme = HyperTheme.of(context);
  final dressed = hyperRouteTheme(context);
  final chosen = await Navigator.of(context, rootNavigator: true)
      .push<HyperCommand>(
        RawModalDialogRoute<HyperCommand>(
          motion: hyperOpeningMotion,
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
                      builder: (context) => HyperCommandPalette(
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
