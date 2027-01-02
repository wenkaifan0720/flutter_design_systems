import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'defaults.dart';
import 'search_list.dart';
import 'title_bar.dart';

/// Something that a [Win95CommandPalette] finds.
///
/// {@category Menus}
@immutable
class Win95Command {
  /// Names something the app can do.
  const Win95Command({
    required this.label,
    required this.onPressed,
    this.icon,
    this.group,
    this.keywords = const [],
    this.shortcut,
  });

  /// What it is called.
  final String label;

  /// Does it. Null switches it off.
  final VoidCallback? onPressed;

  /// A picture before the label, 16 pixels wide and high.
  final Widget? icon;

  /// The heading it stands under.
  final String? group;

  /// Other words that find it.
  final List<String> keywords;

  /// The keys that do the same, such as "⌘N".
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

/// A field that finds what the app can do, with the results below it.
///
/// Usually opened with [showWin95CommandPalette].
///
/// {@category Menus}
class Win95CommandPalette extends StatelessWidget {
  /// Finds one of [commands].
  const Win95CommandPalette({
    super.key,
    required this.commands,
    this.hintText,
    this.onSelected,
    this.style,
  });

  /// What can be found.
  final List<Win95Command> commands;

  /// The pale words in the empty field.
  final String? hintText;

  /// Called with the chosen command instead of [Win95Command.onPressed].
  final ValueChanged<Win95Command>? onSelected;

  /// How it looks where it differs from
  /// [Win95ThemeData.commandPaletteStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final grid = Win95Grid.of(context);
    final touched = Win95Theme.isTouched(context);
    final layers = [style, theme.commandPaletteStyle];
    final words = RawWidgetsLocalizations.of(context);
    final raws = [for (final command in commands) command._raw];
    final chosen = onSelected;
    final side = touched ? 12 : 8;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: grid.size(400 * win95TimesOf(context, theme.textTheme.body)),
      ),
      child: Win95Defaults(
        isDialog: true,
        child: Win95Frame(
          title: Text(words.commandPaletteLabel),
          buttons: [
            if (ModalRoute.of(context) is PopupRoute)
              Win95TitleButton.close(
                onPressed: () => Navigator.maybePop(context),
              ),
          ],
          isActive: true,
          border: 3,
          layers: layers,
          namesRoute: true,
          child: win95Padding(
            context,
            Win95SearchList(
              commands: raws,
              hintText: hintText ?? words.searchFieldLabel,
              maxHeight: grid.size(260),
              layers: layers,
              onSelected: chosen == null
                  ? null
                  : (raw) => chosen(commands[raws.indexOf(raw)]),
            ),
            start: side,
            top: side,
            end: side,
            bottom: side,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>('commands', commands.map((one) => one.label)),
      )
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

/// Opens a [Win95CommandPalette] over the app and does what is chosen.
///
/// ```dart
/// showWin95CommandPalette(
///   context,
///   commands: [
///     Win95Command(label: 'New task', shortcut: '⌘N', onPressed: add),
///     Win95Command(label: 'Empty the trash', onPressed: empty),
///   ],
/// )
/// ```
///
/// {@category Menus}
Future<void> showWin95CommandPalette(
  BuildContext context, {
  required List<Win95Command> commands,
  String? hintText,
  Win95Style? style,
}) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final chosen = await navigator.push<Win95Command>(
    RawModalDialogRoute<Win95Command>(
      motion: RawMotion.none,
      barrierColor: const Color(0x00000000),
      builder: (context, _) => themes.wrap(
        RawAboveKeyboard(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: CustomSingleChildLayout(
                delegate: _High(MediaQuery.devicePixelRatioOf(context)),
                child: Builder(
                  builder: (context) => Win95CommandPalette(
                    commands: commands,
                    hintText: hintText,
                    style: style,
                    onSelected: (command) => Navigator.of(context).pop(command),
                  ),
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

// A fifth from the top, so that the field stays where it is while the list gets
// shorter.
class _High extends SingleChildLayoutDelegate {
  const _High(this.devicePixelRatio);

  final double devicePixelRatio;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    double whole(double v) =>
        (v * devicePixelRatio).floorToDouble() / devicePixelRatio;
    return Offset(
      whole((size.width - childSize.width) / 2),
      whole(math.min(size.height / 8, size.height - childSize.height)),
    );
  }

  @override
  bool shouldRelayout(_High oldDelegate) =>
      oldDelegate.devicePixelRatio != devicePixelRatio;
}
