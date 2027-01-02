import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/align.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// What a page or a list shows when there is nothing in it or something went
/// wrong, with buttons for what to do.
///
/// ```dart
/// MacOs9StatusView(
///   picture: const EmptyFolder(),
///   title: const Text('No tasks yet'),
///   message: const Text('What has to happen before the market opens?'),
///   actions: [
///     MacOs9Button(
///       isDefault: true,
///       onPressed: add,
///       child: const Text('New Task'),
///     ),
///   ],
/// )
/// ```
///
/// {@category Status}
class MacOs9StatusView extends StatelessWidget {
  /// A view with [title].
  const MacOs9StatusView({
    super.key,
    this.picture,
    required this.title,
    this.message,
    this.actions = const [],
    this.style,
  });

  /// The picture above the title, of any size; null for none.
  final Widget? picture;

  /// What happened, in a few words. For a screen reader it is a heading.
  final Widget title;

  /// More text below the title.
  final Widget? message;

  /// The buttons, one below the other, the main one first.
  final List<Widget> actions;

  /// Its style, over [MacOs9ThemeData.statusViewStyle].
  ///
  /// Uses only `foregroundColor` and `textStyle`, both for the title.
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final touched = MacOs9Theme.isTouched(context);
    final look = MacOs9StyleOf([style, theme.statusViewStyle], const {});
    Widget words(Widget child, TextStyle style, Color color) => macOs9Label(
      child,
      style: style,
      color: color,
      maxLines: null,
      textAlign: TextAlign.center,
      alignment: Alignment.center,
    );
    return MacOs9Align(
      child: SingleChildScrollView(
        primary: false,
        child: macOs9Padding(
          context,
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: grid.size(
                math.max(240, grid.round(theme.textTheme.list.fontSize!) * 18),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (picture case final picture?)
                  macOs9Padding(
                    context,
                    MacOs9Align(child: ExcludeSemantics(child: picture)),
                    bottom: touched ? 14 : 10,
                  ),
                Semantics(
                  container: true,
                  header: true,
                  child: words(
                    title,
                    look.text(theme.textTheme.heading),
                    look.foregroundColor ?? c.text,
                  ),
                ),
                if (message case final message?)
                  macOs9Padding(
                    context,
                    words(message, theme.textTheme.list, c.secondaryText),
                    top: 4,
                  ),
                if (actions.isNotEmpty)
                  macOs9Padding(
                    context,
                    MacOs9Align(
                      child: IntrinsicWidth(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minWidth: touched ? grid.size(190) : 0,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: grid.size(touched ? 16 : 12),
                            children: actions,
                          ),
                        ),
                      ),
                    ),
                    top: touched ? 18 : 12,
                  ),
              ],
            ),
          ),
          start: 12,
          top: 12,
          end: 12,
          bottom: 12,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('actions', actions.length))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
