import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'menu.dart';
import 'opening.dart';
import 'route_theme.dart';
import 'text_field.dart';

/// A command of a [SpectrumCommandPalette].
///
/// {@category Navigation}
@immutable
class SpectrumCommand {
  /// A command with [label].
  const SpectrumCommand({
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

  /// The heading above it, shared by the commands of a group.
  final String? group;

  /// Other words that find it.
  final List<String> keywords;

  /// The keyboard shortcut to show at the end. It doesn't create the shortcut.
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

/// A list of an app's commands that is searched by typing.
///
/// To open it over the page, call [showSpectrumCommandPalette] from a button
/// and a keyboard shortcut.
///
/// {@category Navigation}
class SpectrumCommandPalette extends StatelessWidget {
  /// A list of [commands] with a search field.
  const SpectrumCommandPalette({
    super.key,
    required this.commands,
    this.hintText,
    this.onSelected,
    this.style,
  });

  /// The commands, in order.
  final List<SpectrumCommand> commands;

  /// Shown while the field is empty; "Search" in the app's language when null.
  final String? hintText;

  /// Called with the chosen command, instead of its
  /// [SpectrumCommand.onPressed].
  final ValueChanged<SpectrumCommand>? onSelected;

  /// Its style, over [SpectrumThemeData.commandPaletteStyle].
  ///
  /// Doesn't use `minimumSize` and `mouseCursor`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) => _build(context, null);

  Widget _build(BuildContext context, SpectrumDialogRoute<Object?>? route) {
    final theme = SpectrumTheme.of(context);
    final layers = [style, theme.commandPaletteStyle];
    final part = SpectrumPart(context, layers, const {});
    final c = part.colors;
    final row = spectrumInnerStyle(layers);
    final raws = [for (final command in commands) command._raw];
    final chosen = onSelected;
    final icons = commands.any((command) => command.icon != null);
    // A tablet may have keys to press; a phone has none.
    final phone = !part.isMedium && MediaQuery.sizeOf(context).width < 600;
    final columns = SpectrumMenuColumns(icons: icons);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: SpectrumOpening(
        animation: route?.fade,
        rise: route?.rise,
        from: const Offset(0, 8),
        child: SpectrumFloating(
          layers: layers,
          padding: const EdgeInsets.all(8),
          child: RawCommandPalette(
            commands: raws,
            autofocus: true,
            focusedByKeysOnly: true,
            maxHeight: 360,
            onSelected: chosen == null
                ? null
                : (raw) => chosen(commands[raws.indexOf(raw)]),
            fieldBuilder: (context, field) => SpectrumTextField(
              size: SpectrumSize.l,
              controller: field.controller,
              focusNode: field.focusNode,
              hintText:
                  hintText ??
                  RawWidgetsLocalizations.of(context).searchFieldLabel,
              prefix: const SpectrumIcon(SpectrumIcons.search),
              onEditingComplete: field.submit,
            ),
            // The ring round the field stays clear of the first row.
            layoutBuilder: (context, field, results) => RawScrollingBody(
              // A row at least; with less, the field scrolls away with them.
              minChildHeight: part.heightOf(context) + 16,
              childMayScroll: true,
              top: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: field,
              ),
              child: results,
            ),
            groupBuilder: (context, group) => Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 4),
              child: Text(group, style: theme.textTheme.title.s),
            ),
            itemBuilder: (context, command, states) => SpectrumMenuRow(
              label: Text(command.label),
              // The row that Enter takes, which a phone doesn't have.
              states: phone
                  ? states.difference({
                      WidgetState.hovered,
                      WidgetState.focused,
                    })
                  : states,
              isRingInside: true,
              leading: command.leading,
              columns: columns,
              size: SpectrumSize.m,
              // A phone has no keys to press.
              trailing: command.shortcut == null || phone
                  ? null
                  : Text(command.shortcut!),
              style: row,
            ),
            emptyBuilder: (context) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              child: Text(
                RawWidgetsLocalizations.of(context).noResultsLabel,
                style: theme.textTheme.body.s.copyWith(color: c.subdued),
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
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// Opens a [SpectrumCommandPalette] over the page. The chosen command runs
/// after it has closed.
///
/// ```dart
/// showSpectrumCommandPalette(
///   context,
///   commands: [SpectrumCommand(label: 'New task', onPressed: addTask)],
/// );
/// ```
///
/// {@category Navigation}
Future<void> showSpectrumCommandPalette(
  BuildContext context, {
  required List<SpectrumCommand> commands,
  String? hintText,
  SpectrumStyle? style,
}) async {
  final theme = SpectrumTheme.of(context);
  late final SpectrumDialogRoute<SpectrumCommand> route;
  final dressed = spectrumRouteTheme(context);
  route = SpectrumDialogRoute<SpectrumCommand>(
    semanticLabel: RawWidgetsLocalizations.of(context).commandPaletteLabel,
    scrim: theme.colors.scrim,
    waits: false,
    builder: (context, details) => dressed(
      RawAboveKeyboard(
        child: SafeArea(
          child: _PalettePlace(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Builder(
                builder: (context) => SpectrumCommandPalette(
                  commands: commands,
                  hintText: hintText,
                  style: style,
                  onSelected: (command) => Navigator.of(context).pop(command),
                )._build(context, route),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  final chosen = await Navigator.of(
    context,
    rootNavigator: true,
  ).push<SpectrumCommand>(route);
  chosen?.onPressed?.call();
}

/// Keeps the list at the same place while it gets shorter: in the middle, with
/// a fifth of the free space above it.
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
