import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'ground.dart';
import 'opening.dart';
import 'page.dart';
import 'route_theme.dart';
import 'select.dart';
import 'search_field.dart';

/// A command of a [WeCommandPalette].
///
/// {@category Navigation}
@immutable
class WeCommand {
  /// A command with [label].
  const WeCommand({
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
/// To open it over the page, call [showWeCommandPalette] from a button and a
/// keyboard shortcut.
///
/// {@category Navigation}
class WeCommandPalette extends StatefulWidget {
  /// A list of [commands] with a search field.
  const WeCommandPalette({
    super.key,
    required this.commands,
    this.hintText,
    this.onSelected,
    this.style,
  });

  /// The commands, in order.
  final List<WeCommand> commands;

  /// Shown while the field is empty; "Search" in the app's language when null.
  final String? hintText;

  /// Called with the chosen command, instead of its [WeCommand.onPressed].
  final ValueChanged<WeCommand>? onSelected;

  /// Its style, over [WeThemeData.commandPaletteStyle].
  ///
  /// Uses only `backgroundColor`, the border, `borderRadius`, `shadows`,
  /// `padding`, and `foregroundColor`, `textStyle`, `iconColor` and `iconSize`
  /// for the rows.
  final WeStyle? style;

  @override
  State<WeCommandPalette> createState() => _WeCommandPaletteState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('commands', commands.length))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

class _WeCommandPaletteState extends State<WeCommandPalette> {
  final TextEditingController _typed = TextEditingController();

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = WeTheme.of(context);
    final layers = [widget.style, theme.commandPaletteStyle];
    final part = WePart(context, layers, const {});
    final words = RawWidgetsLocalizations.of(context);
    final raws = [for (final command in widget.commands) command._raw];
    final chosen = widget.onSelected;
    final icons = widget.commands.any((command) => command.icon != null);
    final phone = weIsPhone(context);
    final open = _OpenPalette.maybeOf(context);
    final radius = open == null
        ? part.corners.card
        : phone
        ? 0.0
        : part.corners.dialog;
    return WeGround.card(
      child: WeOpening(
        animation: open?.animation,
        face: part.face(WeFace(fill: theme.colors.card, radius: radius)),
        child: RawClipRRect(
          borderRadius:
              part.look.borderRadius?.resolve(part.direction) ??
              BorderRadius.circular(radius),
          child: Padding(
            padding: part.padding(EdgeInsets.zero),
            child: RawCommandPalette(
              commands: raws,
              controller: _typed,
              autofocus: true,
              focusedByKeysOnly: true,
              // The whole page on a phone.
              maxHeight: phone && open != null ? double.maxFinite : 400,
              layoutBuilder: phone && open != null
                  ? (context, field, results) => Column(
                      children: [
                        field,
                        Expanded(child: results),
                      ],
                    )
                  : null,
              onSelected: chosen == null
                  ? null
                  : (raw) => chosen(widget.commands[raws.indexOf(raw)]),
              fieldBuilder: (context, field) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: WeSearchBox(
                        controller: field.controller,
                        focusNode: field.focusNode,
                        hintText: widget.hintText ?? words.searchFieldLabel,
                        onSubmitted: (_) => field.submit(),
                        outlined: false,
                      ),
                    ),
                    if (phone && open != null)
                      WeButton.text(
                        style: const WeStyle(
                          padding: WidgetStatePropertyAll(
                            EdgeInsets.symmetric(horizontal: 12),
                          ),
                          minimumSize: WidgetStatePropertyAll(Size(0, 36)),
                          textStyle: WidgetStatePropertyAll(
                            TextStyle(fontWeight: FontWeight.w400),
                          ),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: Text(words.cancelButtonLabel),
                      ),
                  ],
                ),
              ),
              groupBuilder: (context, group) => Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  weSide,
                  12,
                  weSide,
                  3,
                ),
                child: Text(group, style: theme.textTheme.secondary),
              ),
              itemBuilder: (context, command, states) => _row(
                part,
                command,
                // The row that Enter takes; a finger has no Enter to see it for.
                // One an arrow key moved to is marked everywhere.
                RawTapTargets.of(context).inputOn() == RawInput.touch
                    ? states.difference(const {WidgetState.hovered})
                    : states,
                icons: icons,
                keys: !phone,
                layers: layers,
              ),
              emptyBuilder: (context) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  heightFactor: 1,
                  child: Text(
                    words.noResultsLabel,
                    style: theme.textTheme.secondary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(
    WePart part,
    RawCommand command,
    Set<WidgetState> states, {
    required bool icons,
    required bool keys,
    required List<WeStyle?> layers,
  }) => WeMenuRow(
    label: _matched(part, command.label, enabled: command.enabled),
    states: states,
    // The words begin on one line, whatever stands before them.
    leading: icons
        ? ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 24),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: command.leading,
            ),
          )
        : null,
    trailing: command.shortcut == null || !keys
        ? null
        : Text(
            command.shortcut!,
            style: TextStyle(color: part.colors.inkFaint),
          ),
    style: weInnerStyle(layers),
  );

  // The letters typed stand out in the words they are found in.
  Widget _matched(WePart part, String label, {required bool enabled}) {
    final typed = _typed.text.trim().toLowerCase();
    final at = typed.isEmpty ? -1 : label.toLowerCase().indexOf(typed);
    if (at < 0 || !enabled) return Text(label);
    final end = math.min(label.length, at + typed.length);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: label.substring(0, at)),
          TextSpan(
            text: label.substring(at, end),
            style: TextStyle(
              color: part.colors.accent,
              fontWeight: FontWeight.w500,
            ),
          ),
          TextSpan(text: label.substring(end)),
        ],
      ),
    );
  }
}

// That the list round here is open over the page.
class _OpenPalette extends InheritedWidget {
  const _OpenPalette({this.animation, required super.child});

  /// How visible it is; null where all of the page fades.
  final Animation<double>? animation;

  static _OpenPalette? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OpenPalette>();

  @override
  bool updateShouldNotify(_OpenPalette old) => animation != old.animation;
}

/// Opens a [WeCommandPalette] over the page; on a phone it fills the screen.
///
/// The chosen command is called after it has closed.
///
/// ```dart
/// showWeCommandPalette(
///   context,
///   commands: [WeCommand(label: 'New task', onPressed: addTask)],
/// );
/// ```
///
/// {@category Navigation}
Future<void> showWeCommandPalette(
  BuildContext context, {
  required List<WeCommand> commands,
  String? hintText,
  WeStyle? style,
}) async {
  final theme = WeOverPage.themeOf(context);
  final dressed = weRouteTheme(context);
  final chosen = await Navigator.of(context, rootNavigator: true)
      .push<WeCommand>(
        RawModalDialogRoute<WeCommand>(
          motion: weOpeningMotion,
          semanticLabel: RawWidgetsLocalizations.of(context)
              .commandPaletteLabel,
          // On a phone the list is a page of its own.
          barrierColor: weIsPhone(context)
              ? const Color(0x00000000)
              : theme.colors.scrim,
          builder: (context, details) => dressed(
            RawAboveKeyboard(
              child: _OpenPalette(
                animation: weIsPhone(context) ? null : details.animation,
                child: Builder(
                  builder: (context) {
                    final list = WeCommandPalette(
                      commands: commands,
                      hintText: hintText,
                      style: style,
                      onSelected: (command) =>
                          Navigator.of(context).pop(command),
                    );
                    return weIsPhone(context)
                        ? FadeTransition(
                            opacity: details.animation,
                            child: ColoredBox(
                              color:
                                  WePart(context, [
                                    style,
                                    theme.commandPaletteStyle,
                                  ], const {}).look.backgroundColor ??
                                  theme.colors.card,
                              child: SafeArea(child: list),
                            ),
                          )
                        : SafeArea(
                            child: _PalettePlace(
                              child: Padding(
                                padding: const EdgeInsets.all(weSide),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 560,
                                  ),
                                  child: list,
                                ),
                              ),
                            ),
                          );
                  },
                ),
              ),
            ),
          ),
        ),
      );
  chosen?.onPressed?.call();
}

/// Puts an open [WeCommandPalette] near the top of the window.
class _PalettePlace extends SingleChildRenderObjectWidget {
  const _PalettePlace({required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPalettePlace();
}

class _RenderPalettePlace extends RenderShiftedBox {
  _RenderPalettePlace() : super(null);

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void performLayout() {
    size = constraints.biggest;
    final list = child;
    if (list == null) return;
    list.layout(constraints.loosen(), parentUsesSize: true);
    (list.parentData! as BoxParentData).offset = Offset(
      (size.width - list.size.width) / 2,
      math.min(96 - weSide, math.max(0, size.height - list.size.height) / 2),
    );
  }
}
