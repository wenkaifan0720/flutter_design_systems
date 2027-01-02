import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/align.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'picture.dart';

/// What a page or a list shows when there is nothing in it or something went
/// wrong, with buttons for what to do.
///
/// ```dart
/// Win95StatusView(
///   picture: const Win95Picture(Win95Pictures.folder),
///   title: const Text('No tasks yet'),
///   message: const Text('What has to happen before the market opens?'),
///   actions: [
///     Win95Button(
///       isDefault: true,
///       onPressed: add,
///       child: const Text('New Task'),
///     ),
///   ],
/// )
/// ```
///
/// {@category Status}
class Win95StatusView extends StatelessWidget {
  /// A view with [title].
  const Win95StatusView({
    super.key,
    this.picture,
    required this.title,
    this.message,
    this.actions = const [],
    this.style,
  });

  /// The picture above the title, usually a [Win95Picture], which is twice as
  /// large here with a finger; null for none.
  final Widget? picture;

  /// What happened, in short. For a screen reader it is a heading.
  final Widget title;

  /// More text below the title.
  final Widget? message;

  /// The buttons, one below the other, the main one first.
  final List<Widget> actions;

  /// Its style, over [Win95ThemeData.statusViewStyle].
  ///
  /// Uses only `foregroundColor` and `textStyle`, both for the title.
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final touched = Win95Theme.isTouched(context);
    final look = Win95StyleOf([style, theme.statusViewStyle], const {});
    Widget words(Widget child, TextStyle style, Color color) => win95Label(
      context,
      child,
      style: style,
      color: color,
      maxLines: null,
      textAlign: TextAlign.center,
      alignment: Alignment.center,
    );
    return Win95Align(
      fills: true,
      child: SingleChildScrollView(
        primary: false,
        child: win95Padding(
          context,
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: grid.size(300)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (picture != null)
                  win95Padding(
                    context,
                    Win95PictureTimes(
                      times: touched ? 2 : 1,
                      child: Win95Align(
                        child: ExcludeSemantics(child: picture),
                      ),
                    ),
                    bottom: touched ? 12 : 8,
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
                if (message != null)
                  win95Padding(
                    context,
                    words(message!, theme.textTheme.body, c.secondaryText),
                    top: 4,
                  ),
                if (actions.isNotEmpty)
                  win95Padding(
                    context,
                    Win95Align(
                      child: IntrinsicWidth(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minWidth: touched ? grid.size(200) : 0,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: grid.size(touched ? 8 : 6),
                            children: actions,
                          ),
                        ),
                      ),
                    ),
                    top: touched ? 16 : 12,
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
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
