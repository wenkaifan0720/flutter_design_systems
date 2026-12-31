import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/fading.dart';
import '../icons/icons.dart';
import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';
import 'route_theme.dart';
import 'select.dart';
import 'text_field.dart';

/// An action of a [OneCommandPalette].
///
/// {@category Navigation}
@immutable
class OneCommand {
  /// A command called [label].
  const OneCommand({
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

/// A list of an app's actions with a search field. [showOneCommandPalette]
/// opens one; call it from a shortcut and from a button.
///
/// {@category Navigation}
class OneCommandPalette extends StatelessWidget {
  /// A list of [commands] with a search field.
  const OneCommandPalette({
    super.key,
    required this.commands,
    this.hintText,
    this.onSelected,
    this.style,
  });

  /// The commands.
  final List<OneCommand> commands;

  /// Shown while the field is empty; null is "Search" in the app's language.
  final String? hintText;

  /// Called with the chosen command, in place of its [OneCommand.onPressed].
  final ValueChanged<OneCommand>? onSelected;

  /// Its style, over [OneThemeData.commandPaletteStyle]: the background, the
  /// text of the rows, the corners and the space inside.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) => _build(context, null);

  Widget _build(BuildContext context, Animation<double>? animation) {
    final theme = OneTheme.of(context);
    final layers = [style, theme.commandPaletteStyle];
    final part = OnePart(context, layers, const {});
    final c = part.colors;
    final raws = [for (final command in commands) command._raw];
    final chosen = onSelected;
    final icons = commands.any((command) => command.icon != null);
    final phone =
        RawTapTargets.of(context).inputOn() == RawInput.touch &&
        MediaQuery.sizeOf(context).shortestSide < 600;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: OneOpening(
        part: part,
        animation: animation,
        face: OneFace(
          fill: c.menu,
          radius: 28,
          smooth: OneFace.running,
          through: OneFace.barThrough,
          lift: OneLift.high,
        ),
        cuts: true,
        child: Padding(
          // The rows go from side to side.
          padding: part.padding(const EdgeInsets.symmetric(vertical: 12)),
          child: RawCommandPalette(
            commands: raws,
            autofocus: true,
            focusedByKeysOnly: true,
            maxHeight: 360,
            onSelected: chosen == null
                ? null
                : (raw) => chosen(commands[raws.indexOf(raw)]),
            fieldBuilder: (context, field) => Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 6),
              child: OneTextField(
                controller: field.controller,
                focusNode: field.focusNode,
                style: part.feel.asStyle(),
                hintText:
                    hintText ??
                    RawWidgetsLocalizations.of(context).searchFieldLabel,
                leading: const OneIcon(OneIcons.search),
                onEditingComplete: field.submit,
              ),
            ),
            groupBuilder: (context, group) => Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 24, 6),
              child: Text(
                group,
                style: theme.textTheme.caption.copyWith(color: c.inkMuted),
              ),
            ),
            itemBuilder: (context, command, states) => OneMenuRow(
              label: Text(command.label),
              states: states,
              leading:
                  command.leading ?? (icons ? const SizedBox(width: 20) : null),
              // A phone has no keys to press.
              trailing: command.shortcut == null || phone
                  ? null
                  : Text(command.shortcut!),
              style: style == null ? null : oneItemStyle(style),
            ),
            emptyBuilder: (context) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

/// Opens a [OneCommandPalette] above the page. The chosen command is called
/// after it has closed.
///
/// ```dart
/// showOneCommandPalette(
///   context,
///   commands: [OneCommand(label: 'New task', onPressed: addTask)],
/// );
/// ```
///
/// {@category Navigation}
Future<void> showOneCommandPalette(
  BuildContext context, {
  required List<OneCommand> commands,
  String? hintText,
  OneStyle? style,
}) async {
  final theme = OneTheme.of(context);
  final dressed = oneRouteTheme(context);
  final chosen = await Navigator.of(context, rootNavigator: true)
      .push<OneCommand>(
        OneDialogRoute<OneCommand>(
          motion: oneOpeningMotion,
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
                      builder: (context) => OneCommandPalette(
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
