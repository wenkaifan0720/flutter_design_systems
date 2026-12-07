import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../chrome_metrics.dart';
import '../icons.dart';
import '../localizations.dart';
import '../parts/well.dart';
import '../theme.dart';
import 'button/button.dart';
import 'feedback/spinner.dart';

import 'package:ui_core/ui_core.dart';

import '../styled.dart';
import 'icon/icon.dart';
import '../parts/words.dart';

/// What a page shows while its content loads: Fluent's medium spinner
/// with its [message] under it, centred in the space it has.
///
/// ```dart
/// Fluent2LoadingState(message: Text('Loading files'))
/// ```
class Fluent2LoadingState extends StatelessWidget {
  /// A spinner over [message], centred in its space.
  const Fluent2LoadingState({this.message, this.style, super.key});

  /// The text under the spinner; null is "Loading" in the app's language.
  final Widget? message;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.statusView]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.statusView],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(Fluent2Spacing.xxl),
      child: Fluent2Spinner(
        label:
            message ?? Text(RawWidgetsLocalizations.of(context).loadingLabel),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties.add(
      fluent2WidgetProperty('message', message, defaultValue: null),
    );
  }
}

/// The parts of a state, centred: the glyph (48, filled) on its tint's
/// disc (88 across), the title in subtitle1 16 under it, the text in body1 and the second text colour 4 under that, the
/// act 20 under them; at most 360 wide. Plumbing of the states.
class _Centred extends StatelessWidget {
  const _Centred({
    required this.glyph,
    required this.glyphColor,
    required this.disc,
    required this.title,
    this.body,
    this.act,
  });

  final Widget glyph;
  final Color glyphColor;
  final Color disc;
  final Widget title;
  final Widget? body;
  final Widget? act;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(t.spacing.xxl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: Fluent2ChromeMetrics.stateWidth,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Container(
                  width: _disc,
                  height: _disc,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: disc,
                    shape: BoxShape.circle,
                  ),
                  child: fluent2IconSlot(
                    glyph,
                    size: Fluent2ChromeMetrics.stateGlyph,
                    color: glyphColor,
                    active: true,
                  ),
                ),
              ),
              const SizedBox(height: Fluent2ChromeMetrics.stateGap),
              Semantics(
                header: true,
                child: fluent2Text(
                  title,
                  textAlign: TextAlign.center,
                  style: t.subtitle1,
                ),
              ),
              if (body != null) ...[
                SizedBox(height: t.spacing.xs),
                fluent2Text(
                  body!,
                  textAlign: TextAlign.center,
                  style: t.body1.c(t.textSecondary),
                ),
              ],
              if (act != null) ...[SizedBox(height: t.spacing.xl), act!],
            ],
          ),
        ),
      ),
    );
  }
}

/// What a page shows when its content failed to load: the error glyph in
/// the danger text colour on the danger tint's disc, the [title], the [message] and, with [onRetry], the
/// Try again button.
///
/// ```dart
/// Fluent2ErrorState(title: Text("Couldn't load your files"), message: Text('Check your connection, then try again.'), onRetry: reload)
/// ```
class Fluent2ErrorState extends StatelessWidget {
  /// An error state: [title], its [message], and a retry when [onRetry] is set.
  const Fluent2ErrorState({
    required this.title,
    this.message,
    this.onRetry,
    this.retryLabel,
    this.style,
    super.key,
  });

  /// What went wrong, in a line.
  final Widget title;

  /// What to do about it; null shows no line.
  final Widget? message;

  /// Called by the retry button; null shows none.
  final VoidCallback? onRetry;

  /// The retry's words; null is "Try again" in the app's language.
  final Widget? retryLabel;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.statusView]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.statusView],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final retry = onRetry;
    return _Centred(
      glyph: const Fluent2Icon(Fluent2Icons.errorCircle),
      glyphColor: t.danger,
      disc: t.colors.statusDangerBackground1,
      title: title,
      body: message,
      act: retry == null
          ? null
          : Fluent2Button(
              icon: const Fluent2Icon(Fluent2Icons.arrowClockwise),
              onPressed: retry,
              child:
                  retryLabel ?? Text(Fluent2Localizations.of(context).tryAgain),
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(fluent2WidgetProperty('title', title))
      ..add(fluent2WidgetProperty('message', message, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onRetry', onRetry))
      ..add(
        fluent2WidgetProperty('retryLabel', retryLabel, defaultValue: null),
      );
  }
}

/// How a [Fluent2StatusView] stands.
enum Fluent2StatusKind {
  /// Still working.
  loading,

  /// It failed.
  error,

  /// It worked.
  success,
}

/// The shared name for a page's loading, error and success states: Fluent's
/// spinner, or the status glyph over the [title], the [message] and one act.
///
/// ```dart
/// Fluent2StatusView.success(title: Text('Invitation sent'), message: Text('Sam will get an email.'))
/// ```
class Fluent2StatusView extends StatelessWidget {
  /// A status of [kind].
  const Fluent2StatusView({
    this.style,
    super.key,
    required this.kind,
    this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  /// Still working, saying [message].
  const Fluent2StatusView.loading({this.style, super.key, this.message})
    : kind = Fluent2StatusKind.loading,
      title = null,
      actionLabel = null,
      onAction = null;

  /// It failed; [onAction] tries again.
  const Fluent2StatusView.error({
    this.style,
    super.key,
    required Widget this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  }) : kind = Fluent2StatusKind.error;

  /// It worked; [onAction] is what's next.
  const Fluent2StatusView.success({
    this.style,
    super.key,
    required Widget this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  }) : kind = Fluent2StatusKind.success;

  /// How it stands.
  final Fluent2StatusKind kind;

  /// What happened.
  final Widget? title;

  /// More about it.
  final Widget? message;

  /// The act's words; null is the error's "Try again".
  final Widget? actionLabel;

  /// What the act does; null draws no act.
  final VoidCallback? onAction;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.statusView]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.statusView],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final words = Fluent2Localizations.of(context);
    final act = onAction;
    switch (kind) {
      case Fluent2StatusKind.loading:
        return Fluent2LoadingState(
          message:
              message ?? Text(RawWidgetsLocalizations.of(context).loadingLabel),
        );
      case Fluent2StatusKind.error:
        return Fluent2ErrorState(
          title: title ?? const Text(''),
          message: message,
          onRetry: act,
          retryLabel: actionLabel ?? Text(words.tryAgain),
        );
      case Fluent2StatusKind.success:
        return _Centred(
          glyph: const Fluent2Icon(Fluent2Icons.checkmarkCircle),
          glyphColor: t.colors.statusSuccessForeground1,
          disc: t.colors.statusSuccessBackground1,
          title: title ?? const Text(''),
          body: message,
          act: act == null || actionLabel == null
              ? null
              : Fluent2Button(onPressed: act, child: actionLabel!),
        );
    }
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(EnumProperty<Fluent2StatusKind>('kind', kind))
      ..add(fluent2WidgetProperty('title', title, defaultValue: null))
      ..add(fluent2WidgetProperty('message', message, defaultValue: null))
      ..add(
        fluent2WidgetProperty('actionLabel', actionLabel, defaultValue: null),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onAction', onAction));
  }
}

/// What a page shows when it has nothing to show yet: the glyph of what it
/// holds, filled in the brand's text colour on a soft brand disc, as Fluent's apps
/// open an empty view, the [title], the [body] and, with [onAction],
/// one primary act (Upload a file, Clear filters).
///
/// ```dart
/// Fluent2EmptyState(title: Text('No files yet'), body: Text('Files you upload or share appear here.'), icon: Fluent2Icon(Fluent2Icons.folder), actionLabel: Text('Upload'), actionIcon: Fluent2Icon(Fluent2Icons.arrowUpload), onAction: upload)
/// ```
class Fluent2EmptyState extends StatelessWidget {
  /// An empty state: [icon] over [title] and [body], with an act when
  /// [onAction] is set.
  const Fluent2EmptyState({
    required this.title,
    this.body,
    this.icon = const Fluent2Icon(Fluent2Icons.documentText),
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.actionKey,
    this.style,
    super.key,
  });

  /// What is empty, in a line.
  final Widget title;

  /// What would fill it; null shows no line.
  final Widget? body;

  /// The glyph over [title].
  final Widget icon;

  /// The act's words; null shows no act.
  final Widget? actionLabel;

  /// The act's glyph; null shows none.
  final Widget? actionIcon;

  /// Called by the act; null shows no act.
  final VoidCallback? onAction;

  /// The act button's key, for tests and tours.
  final Key? actionKey;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.statusView]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.statusView],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final label = actionLabel;
    return _Centred(
      glyph: icon,
      glyphColor: t.colors.brandForeground2,
      disc: fluent2BrandWell(t),
      title: title,
      body: body,
      act: label == null
          ? null
          : Fluent2Button(
              key: actionKey,
              icon: actionIcon,
              appearance: Fluent2ButtonAppearance.primary,
              onPressed: onAction,
              child: label,
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(fluent2WidgetProperty('title', title))
      ..add(fluent2WidgetProperty('body', body, defaultValue: null))
      ..add(
        fluent2WidgetProperty(
          'icon',
          icon,
          defaultValue: Fluent2Icons.documentText,
        ),
      )
      ..add(
        fluent2WidgetProperty('actionLabel', actionLabel, defaultValue: null),
      )
      ..add(fluent2WidgetProperty('actionIcon', actionIcon, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onAction', onAction))
      ..add(
        DiagnosticsProperty<Key>('actionKey', actionKey, defaultValue: null),
      );
  }
}

/// The disc a state's glyph stands on.
const double _disc = 88;
