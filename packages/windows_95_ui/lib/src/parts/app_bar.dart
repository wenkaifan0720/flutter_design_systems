import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'icon.dart';
import 'icon_button.dart';
import 'title_bar.dart';
import 'unroll.dart';

/// The title bar of a page that fills the screen, on a phone: with a back button
/// and actions, and behind the status bar too.
///
/// A window on a desktop has its own title bar: see [Win95Window].
///
/// ```dart
/// Win95AppBar(
///   title: const Text('Today'),
///   actions: [
///     Win95IconButton(
///       icon: const Win95Icon(Win95Icons.add),
///       semanticLabel: 'New task',
///       onPressed: add,
///     ),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class Win95AppBar extends StatelessWidget {
  /// A bar with [title].
  const Win95AppBar({
    super.key,
    required this.title,
    this.icon,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
    this.style,
  });

  /// The title of the page.
  final Widget title;

  /// A picture before the title, 16 pixels large.
  final Widget? icon;

  /// Something before the title, instead of the back button.
  final Widget? leading;

  /// Buttons at the end, usually [Win95IconButton]s.
  final List<Widget> actions;

  /// Whether it has a back button when there is a page to go back to.
  final bool automaticallyImplyLeading;

  /// Its style, over [Win95ThemeData.appBarStyle].
  ///
  /// Uses only `backgroundColor`, in place of the two colours of a title bar,
  /// `foregroundColor` and `textStyle`.
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final touched = Win95Theme.isTouched(context);
    final look = Win95StyleOf([style, theme.appBarStyle], const {});
    final words = look.text(theme.textTheme.heading);
    final back =
        leading ??
        (automaticallyImplyLeading && (ModalRoute.canPopOf(context) ?? false)
            ? Win95IconButton(
                icon: const Win95Icon(Win95Icons.back),
                semanticLabel: RawWidgetsLocalizations.of(context)
                    .backButtonTooltip,
                onPressed: () => Navigator.maybePop(context),
              )
            : null);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: const Color(0x00000000),
      ),
      child: Win95Paint(
        painter: (canvas) {
          final w = canvas.width, h = canvas.height;
          win95TitleGround(
            canvas,
            look.backgroundColor ?? c.title,
            look.backgroundColor ??
                (win95IsLate(context) ? c.titleEnd : c.title),
            w,
          );
          canvas.rect(0, h - 1, w, 1, c.shadow);
        },
        child: SafeArea(
          bottom: false,
          child: Win95Paint(
            minSize: (0, touched ? 44 : 29),
            child: win95Padding(
              context,
              Row(
                children: [
                  if (back != null)
                    win95Padding(context, back, end: touched ? 4 : 6),
                  if (icon != null)
                    win95Padding(
                      context,
                      ExcludeSemantics(
                        child: win95Icon(
                          context,
                          icon!,
                          times: win95TimesOf(context, words),
                          color: look.foregroundColor ?? c.onTitle,
                        ),
                      ),
                      start: back == null && touched ? 8 : 0,
                      end: touched ? 8 : 4,
                    )
                  else if (back == null && touched)
                    win95Padding(context, const SizedBox(), start: 8),
                  Expanded(
                    child: Semantics(
                      container: true,
                      header: true,
                      child: win95Label(
                        context,
                        title,
                        style: words,
                        color: look.foregroundColor ?? c.onTitle,
                      ),
                    ),
                  ),
                  for (final action in actions)
                    touched ? action : win95Padding(context, action, start: 2),
                ],
              ),
              start: 4,
              top: 2,
              end: 4,
              bottom: 3,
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
      ..add(IntProperty('actions', actions.length))
      ..add(
        FlagProperty(
          'automaticallyImplyLeading',
          value: automaticallyImplyLeading,
          ifFalse: 'no back button',
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
