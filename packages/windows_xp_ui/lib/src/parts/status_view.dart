import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'card.dart';
import 'common.dart';
import 'panel_looks.dart';

/// What a page or a list shows when there is nothing in it or something went
/// wrong, with buttons for what to do. With a finger it stands in a blue box.
///
/// ```dart
/// WinXpStatusView(
///   picture: const EmptyFolder(),
///   title: const Text('No tasks yet'),
///   message: const Text('What has to happen before the market opens?'),
///   actions: [
///     WinXpButton(
///       isDefault: true,
///       onPressed: add,
///       child: const Text('New Task'),
///     ),
///   ],
/// )
/// ```
///
/// {@category Status}
class WinXpStatusView extends StatelessWidget {
  /// A view with [title].
  const WinXpStatusView({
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

  /// Its style, over [WinXpThemeData.statusViewStyle].
  ///
  /// Uses only `foregroundColor` and `textStyle` for the title, and
  /// `backgroundColor` for the box.
  final WinXpStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final touched = WinXpTheme.isTouched(context);
    final look = WinXpStyleOf([style, theme.statusViewStyle], const {});
    Widget words(Widget child, TextStyle style, Color color) => winXpLabel(
      context,
      child,
      style: style,
      color: color,
      maxLines: null,
      textAlign: TextAlign.center,
      alignment: Alignment.center,
    );
    final ground =
        look.backgroundColor ??
        (touched && !WinXpOnCard.of(context) ? c.sidebarBox : null);
    final box = ground == null ? null : winXpBoxLook(c, surface: ground);
    final inside = box == null ? 0 : 18;
    return WinXpAlign(
      fills: true,
      child: SingleChildScrollView(
        primary: false,
        child: winXpPadding(
          context,
          WinXpPaint(
            painter: (canvas) {
              if (box != null) canvas.surface(box);
            },
            child: winXpPadding(
              context,
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: grid.size(300)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (picture != null)
                      winXpPadding(
                        context,
                        WinXpAlign(child: ExcludeSemantics(child: picture)),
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
                      winXpPadding(
                        context,
                        words(message!, theme.textTheme.body, c.secondaryText),
                        top: 4,
                      ),
                    if (actions.isNotEmpty)
                      winXpPadding(
                        context,
                        WinXpAlign(
                          child: IntrinsicWidth(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minWidth: touched ? grid.size(220) : 0,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: grid.size(touched ? 10 : 6),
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
              start: inside,
              top: inside + (inside ~/ 3),
              end: inside,
              bottom: inside + (inside ~/ 3),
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
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}
