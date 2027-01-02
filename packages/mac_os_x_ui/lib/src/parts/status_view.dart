import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// What a page or a list shows when there is nothing in it or something went
/// wrong, with buttons for what to do.
///
/// ```dart
/// MacOsXStatusView(
///   picture: const SizedBox.square(
///     dimension: 96,
///     child: FittedBox(child: MacOsXIcon(MacOsXIcons.folder)),
///   ),
///   title: const Text('No tasks yet'),
///   message: const Text('What has to happen before the market opens?'),
///   actions: [
///     MacOsXButton(
///       isDefault: true,
///       onPressed: add,
///       child: const Text('New Task'),
///     ),
///   ],
/// )
/// ```
///
/// {@category Status}
class MacOsXStatusView extends StatelessWidget {
  /// A view with [title].
  const MacOsXStatusView({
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

  /// Its style, over [MacOsXThemeData.statusViewStyle].
  ///
  /// Uses only `foregroundColor` and `textStyle`, both for the title.
  final MacOsXStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final touched = MacOsXTheme.isTouched(context);
    final look = RawStyleOf([style, theme.statusViewStyle], const {});
    Widget words(Widget child, TextStyle style, Color color) => macOsXLabel(
      child,
      style: style,
      color: color,
      maxLines: null,
      textAlign: TextAlign.center,
    );
    // A little above the middle, where it looks centred.
    return Align(
      alignment: const Alignment(0, -.2),
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (picture != null)
                Padding(
                  padding: EdgeInsets.only(bottom: touched ? 24 : 14),
                  child: ExcludeSemantics(child: picture),
                ),
              Semantics(
                container: true,
                header: true,
                child: words(
                  title,
                  theme.textTheme.title
                      .copyWith(fontSize: touched ? 19 : null)
                      .merge(look.textStyle),
                  look.foregroundColor ?? c.text,
                ),
              ),
              if (message != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: words(message!, theme.textTheme.body, c.secondaryText),
                ),
              if (actions.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(top: touched ? 20 : 14),
                  child: IntrinsicWidth(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minWidth: touched ? 220 : 0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: touched ? 10 : 8,
                        children: actions,
                      ),
                    ),
                  ),
                ),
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
      ..add(IntProperty('actions', actions.length))
      ..add(
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}
