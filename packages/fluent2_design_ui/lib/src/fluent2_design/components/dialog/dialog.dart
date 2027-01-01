import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../parts/corners.dart';
import '../../parts/mobile.dart';
import '../../parts/field_room.dart';
import '../../parts/field_text.dart';
import '../../parts/relief.dart';
import '../../parts/route_motion.dart';
import '../../parts/sizes.dart';
import '../../parts/windows.dart';
import '../../parts/words.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../host.dart';

/// A dialog with a title, a text and buttons. Open it with [showFluent2Dialog];
/// for a simple yes or no question, use [confirm].
///
/// For a button that deletes something, set [Fluent2Button.danger].
///
/// ```dart
/// Fluent2Dialog(title: Text('Delete Q3 plan.docx?'), content: const Text('It moves to the recycle bin for 30 days.'), actions: [Fluent2Button(onPressed: cancel, child: Text('Cancel')), Fluent2Button(appearance: Fluent2ButtonAppearance.primary, danger: true, onPressed: delete, child: Text('Delete'))])
/// ```
class Fluent2Dialog extends StatelessWidget {
  /// A dialog with [title].
  const Fluent2Dialog({
    this.style,
    super.key,
    required this.title,
    this.message,
    this.content,
    this.actions = const [],
  });

  /// Its style, over [Fluent2ThemeData.dialogTheme].
  ///
  /// Doesn't use `foreground`, `iconSize` and `tapTargetSize`. Also uses
  /// `overlay`, `depth` and `shadows`.
  final Fluent2Style? style;

  /// The title. An empty text shows none.
  final Widget title;

  /// The text under the title.
  final Widget? message;

  /// Any other content, under [message].
  final Widget? content;

  /// The buttons, the main one last. On a phone they are one below the other,
  /// with the main one at the top.
  final List<Widget> actions;

  /// Opens a dialog over the whole app and returns the value it was closed
  /// with; null when the user taps outside or presses Escape.
  /// [showFluent2Dialog] calls it.
  ///
  /// [isAlert] tells a screen reader that it is an alert; a tap outside still
  /// closes it.
  ///
  /// [dialog] builds it, usually as a [Fluent2Dialog].
  static Future<T?> show<T>(
    BuildContext context,
    Widget Function(BuildContext context) dialog, {
    bool isAlert = false,
  }) {
    final t = context.fluent2Theme;
    final navigator = Fluent2Host.navigatorOf(context);
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    return navigator.push(
      RawModalDialogRoute<T>(
        motion: const RawMotion.spring(
          dampingRatio: Fluent2Motion.springDamping,
          stiffness: Fluent2Motion.springGentle,
        ),
        isAlert: isAlert,
        barrierDismissible: true,
        barrierLabel: RawWidgetsLocalizations.of(context)
            .modalBarrierDismissLabel,
        // On Windows the smoke behind a ContentDialog
        // (`ContentDialogSmokeFill`: `SmokeFillColorDefault`).
        barrierColor: fluent2OnWindows(t)
            ? Fluent2WinColors.of(t).smokeFillColorDefault
            : t.overlay,
        builder: (dialogContext, details) => themes.wrap(
          RawAboveKeyboard(
            child: fluent2DialogRise(
              details.animation,
              Builder(builder: dialog),
            ),
          ),
        ),
      ),
    );
  }

  /// Asks a question with two buttons. It returns true for [confirmLabel],
  /// false for [cancelLabel] and null when it is closed in another way. The
  /// labels are "OK" and "Cancel" in the app's language when null.
  ///
  /// [danger] makes the confirm button red, for something that deletes:
  /// `Fluent2Dialog.confirm(context, title: 'Delete Middlemarch?',
  /// confirmLabel: 'Delete', danger: true)`.
  static Future<bool?> confirm(
    BuildContext context, {
    required String title,
    String? message,
    String? confirmLabel,
    String? cancelLabel,
    bool danger = false,
  }) => show<bool>(
    context,
    isAlert: true,
    (dialogContext) => Fluent2Dialog(
      title: Text(title),
      content: message == null ? null : Text(message),
      actions: [
        Fluent2Button(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(
            cancelLabel ??
                RawWidgetsLocalizations.of(dialogContext).cancelButtonLabel,
          ),
        ),
        Fluent2Button(
          appearance: Fluent2ButtonAppearance.primary,
          danger: danger,
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(
            confirmLabel ??
                RawWidgetsLocalizations.of(dialogContext).okButtonLabel,
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final look = Fluent2StyleOf([style, t.dialogTheme], const {});
    if (fluent2OnWindows(t) &&
        look.backgroundColor == null &&
        look.side == null &&
        look.sideColor == null &&
        look.shape == null &&
        look.padding(TextDirection.ltr) == null) {
      return _windows(context, t);
    }
    final narrow = MediaQuery.sizeOf(context).width < 480;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(t.spacing.l),
        child: ConstrainedBox(
          constraints: fluent2Constraints(
            look,
            maxWidth: Fluent2ChromeMetrics.dialogWidth,
          ),
          // The route round it is the dialog a screen reader hears; its
          // title names it.
          child: Semantics(
            namesRoute: true,
            explicitChildNodes: true,
            label: switch (fluent2PlainText(title)) {
              final words? when words.isNotEmpty => words,
              _ => RawWidgetsLocalizations.of(context).dialogLabel,
            },
            child: DefaultTextStyle(
              // What an app puts here reads Fluent 2's typeface.
              style: fluent2MaterialBodyStyle(context.fluent2Theme),
              child: Fluent2Plate(
                fill: look.backgroundColor ?? t.colors.neutralBackground1,
                side:
                    look.side ??
                    (look.sideColor != null || t.isDark
                        ? BorderSide(
                            color: look.sideColor ?? t.colors.neutralStroke2,
                            width: t.strokes.thin,
                          )
                        : BorderSide.none),
                radius: BorderRadius.circular(Fluent2Mobile.sheetRadius(t)),
                shape: look.outline(t, Fluent2Mobile.sheetCorner(t)),
                shadows: fluent2Shadows(look, t.shadows.shadow64),
                padding:
                    look.padding(Directionality.of(context)) ??
                    const EdgeInsets.all(Fluent2ChromeMetrics.dialogPadding),
                child: DefaultTextStyle(
                  style: t.body1.merge(look.textStyle),
                  child: RawScrollingBody(
                    minChildHeight: fluent2FieldRoom(context),
                    top: fluent2PlainText(title) == ''
                        ? null
                        : Padding(
                            padding: EdgeInsets.only(
                              bottom: message == null && content == null
                                  ? 0
                                  : Fluent2ChromeMetrics.dialogGap,
                            ),
                            child: Semantics(
                              header: true,
                              child: fluent2Text(title, style: t.subtitle1),
                            ),
                          ),
                    bottom: actions.isEmpty
                        ? null
                        : Padding(
                            padding: const EdgeInsets.only(
                              top: Fluent2ChromeMetrics.dialogActionsGap,
                            ),
                            child: // Under 480 Fluent stacks a dialog's acts, the
                                // primary on top; wider they stand at the end at
                                // their own widths while they fit, and stack once
                                // they don't (long words, large text).
                                narrow
                                ? Fluent2ActsFill(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      spacing: t.spacing.s,
                                      children: actions.reversed.toList(),
                                    ),
                                  )
                                : Fluent2ActsFill(
                                    child: RawActionBar(
                                      spacing: t.spacing.s,
                                      overflowSpacing: t.spacing.s,
                                      children: actions,
                                    ),
                                  ),
                          ),
                    child: message == null
                        ? content ?? const SizedBox.shrink()
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: Fluent2ChromeMetrics.dialogGap,
                            children: [fluent2Text(message!), ?content],
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // WinUI's ContentDialog (`ContentDialog_themeresources.xaml`): on
  // `SolidBackgroundFillColorBase` in `SurfaceStrokeColorDefault` at
  // `OverlayCornerRadius`, 320 to 548 wide; the title (20 semibold, 12 over
  // the content) and the content on `LayerFillColorAlt` with 24 round them
  // over a `CardStrokeColorDefault` separator, then the buttons 24 in, in
  // equal columns 8 apart, the primary first; one alone takes the end half.
  Widget _windows(BuildContext context, Fluent2ThemeData t) {
    final w = Fluent2WinColors.of(t);
    final radius = BorderRadius.circular(t.radiusXLarge);
    final acts = actions.reversed.toList();
    final room = MediaQuery.sizeOf(context).width - 2 * t.spacing.l;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(t.spacing.l),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: math.min(Fluent2WinMetrics.dialogMinWidth, room),
            maxWidth: Fluent2WinMetrics.dialogMaxWidth,
          ),
          child: Semantics(
            namesRoute: true,
            explicitChildNodes: true,
            label: switch (fluent2PlainText(title)) {
              final words? when words.isNotEmpty => words,
              _ => RawWidgetsLocalizations.of(context).dialogLabel,
            },
            child: DefaultTextStyle(
              // What an app puts here reads Fluent 2's typeface.
              style: fluent2MaterialBodyStyle(context.fluent2Theme),
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(color: w.surfaceStrokeColorDefault),
                ),
                child: DecoratedBox(
                  decoration: RawBoxDecoration(
                    color: w.solidBackgroundFillColorBase,
                    borderRadius: radius,
                    boxShadow: t.shadows.shadow64,
                  ),
                  child: ClipRRect(
                    borderRadius: radius,
                    child: DefaultTextStyle(
                      style: t.body1.c(w.textFillColorPrimary),
                      child: RawScrollingBody(
                        minChildHeight: fluent2FieldRoom(context),
                        bottom: acts.isNotEmpty
                            ? Padding(
                                padding: const EdgeInsets.all(
                                  Fluent2WinMetrics.dialogPadding,
                                ),
                                child: Fluent2ActsFill(
                                  child: Row(
                                    spacing:
                                        Fluent2WinMetrics.dialogButtonSpacing,
                                    children: [
                                      if (acts.length == 1) const Spacer(),
                                      for (final act in acts)
                                        Expanded(child: act),
                                    ],
                                  ),
                                ),
                              )
                            : null,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: w.layerFillColorAlt,
                            border: actions.isEmpty
                                ? null
                                : Border(
                                    bottom: BorderSide(
                                      color: w.cardStrokeColorDefault,
                                    ),
                                  ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(
                              Fluent2WinMetrics.dialogPadding,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (fluent2PlainText(title) != '')
                                  Semantics(
                                    header: true,
                                    child: fluent2Text(
                                      title,
                                      style: t.subtitle1.c(
                                        w.textFillColorPrimary,
                                      ),
                                    ),
                                  ),
                                if (message != null || content != null) ...[
                                  if (fluent2PlainText(title) != '')
                                    const SizedBox(
                                      height: Fluent2WinMetrics.dialogTitleGap,
                                    ),
                                  ?message == null
                                      ? content
                                      : Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          spacing:
                                              Fluent2ChromeMetrics.dialogGap,
                                          children: [
                                            fluent2Text(message!),
                                            ?content,
                                          ],
                                        ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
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
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      )
      ..add(fluent2WidgetProperty('title', title))
      ..add(fluent2WidgetProperty('message', message, defaultValue: null));
  }
}
