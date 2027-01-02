import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'work_mark.dart';

/// A step of a [Win95Wizard]: its name, its fields, and what happens after them.
///
/// ```dart
/// Win95WizardStep(
///   id: 'client',
///   title: 'Who is it for?',
///   isOptional: true,
///   child: Win95TextField(controller: client, labelText: 'Client:'),
/// )
/// ```
///
/// {@category Forms}
typedef Win95WizardStep = RawWizardStep;

/// A form in steps: the name of the step on white, its fields, and the buttons to go
/// back and on below a line. Next checks the fields of a step; the last button checks
/// all steps again and calls [onFinished].
///
/// Put it in a page, a [Win95Window], a [Win95Dialog] or a sheet. The back button of
/// a phone or a browser goes a step back. To go to a step from inside another one, use
/// [Win95Wizard.of].
///
/// ```dart
/// Win95Dialog(
///   title: const Text('New project'),
///   child: Win95Wizard(
///     steps: [
///       Win95WizardStep(
///         id: 'name',
///         title: 'What is it called?',
///         child: Win95TextField(controller: name, labelText: 'Name:'),
///       ),
///       Win95WizardStep(id: 'ready', title: 'Ready', child: summary),
///     ],
///     onFinished: () => create(name.text),
///   ),
/// )
/// ```
///
/// A field that is checked is a [RawFormField] with one of the package's fields in
/// it.
///
/// {@category Forms}
class Win95Wizard extends StatelessWidget {
  /// A form in [steps], at least one.
  const Win95Wizard({
    super.key,
    required this.steps,
    required this.onFinished,
    this.finishLabel,
    this.step,
    this.onStepChanged,
    this.errorMessage,
    this.confirmLeave,
    this.onLeave,
    this.style,
  });

  /// The steps, in order. Leave one out to depend on an answer; it keeps its text
  /// until it comes back.
  final List<Win95WizardStep> steps;

  /// Called by the last step's button when every step is right, such as to save and
  /// close the window. The buttons are switched off until it is done. If it throws,
  /// the wizard stays and says so ([errorMessage]).
  final FutureOr<void> Function() onFinished;

  /// The label of the last step's button, such as "Create"; "Done" when null.
  final Widget? finishLabel;

  /// The id of the step that shows; null starts with the first. The steps before it
  /// count as filled in, as in a saved draft.
  ///
  /// The wizard changes the step by itself. Give the new one here only when
  /// something else changes it, such as the address of the page.
  final String? step;

  /// Called with the id of the new step, such as to save a draft or to change the
  /// address of the page.
  final ValueChanged<String>? onStepChanged;

  /// What to say above the buttons when [onFinished] or the `onNext` of a step
  /// throws, such as "No connection. Your project isn't saved yet."
  ///
  /// Null says that it didn't work, and reports the error as Flutter does.
  final String Function(Object error)? errorMessage;

  /// Asked before the user leaves, once something was changed; return false to
  /// stay. Null never asks.
  final FutureOr<bool> Function()? confirmLeave;

  /// Called when the user leaves, with Cancel, Escape or the back button on the first
  /// step. Null closes the page or the window.
  final VoidCallback? onLeave;

  /// Its style, over [Win95ThemeData.wizardStyle].
  ///
  /// Uses only `backgroundColor` and `foregroundColor`, for what is round the
  /// name of a step, and `textStyle` for the name.
  final Win95Style? style;

  /// The wizard around [context], to go to another step from inside one:
  /// `Win95Wizard.of(context).goTo('client')`.
  static RawWizardState of(BuildContext context) => RawWizard.of(context);

  @override
  Widget build(BuildContext context) => RawWizard(
    steps: steps,
    onFinished: onFinished,
    step: step,
    onStepChanged: onStepChanged,
    errorMessage: errorMessage,
    confirmLeave: confirmLeave,
    onLeave: onLeave,
    motion: RawMotion.none,
    builder: _build,
  );

  Widget _build(BuildContext context, RawWizardDetails wizard) {
    final theme = Win95Theme.of(context);
    final grid = Win95Grid.of(context);
    final side = Win95Theme.isTouched(context) ? 14 : 12;
    return LayoutBuilder(
      builder: (context, box) => RawScrollingBody(
        minChildHeight: grid.size(
          3 * win95LineOf(context, theme.textTheme.body) + 12,
        ),
        // In a page the buttons stand at its bottom.
        expand: box.hasTightHeight,
        top: _head(context, wizard, side),
        bottom: _Foot(wizard: wizard, finishLabel: finishLabel, side: side),
        child: Padding(
          padding: EdgeInsets.all(grid.size(side)),
          child: wizard.body,
        ),
      ),
    );
  }

  // The name of the step, and which one it is.
  Widget _head(BuildContext context, RawWizardDetails wizard, int side) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final look = Win95StyleOf([style, theme.wizardStyle], const {});
    return MergeSemantics(
      child: Win95Paint(
        painter: (canvas) => canvas
          ..rect(
            0,
            0,
            canvas.width,
            canvas.height - 2,
            look.backgroundColor ?? c.field,
          )
          ..rect(0, canvas.height - 2, canvas.width, 1, c.shadow)
          ..rect(0, canvas.height - 1, canvas.width, 1, c.light),
        child: win95Padding(
          context,
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: win95Label(
                  context,
                  Text(wizard.step.title),
                  style: look.text(theme.textTheme.heading),
                  color: look.foregroundColor ?? c.fieldText,
                  maxLines: null,
                ),
              ),
              win95Padding(
                context,
                win95Label(
                  context,
                  Text(wizard.stepLabel),
                  style: theme.textTheme.caption,
                  color: look.foregroundColor ?? c.secondaryText,
                ),
                top: 2,
              ),
            ],
          ),
          start: side,
          top: 8,
          end: side,
          bottom: 10,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('steps', steps.map((step) => step.id)))
      ..add(StringProperty('step', step, defaultValue: null))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

// Below a line what failed, and the buttons: Back and Next side by side, as they
// belong together, and then Cancel. One below the other where they have no room.
class _Foot extends StatelessWidget {
  const _Foot({
    required this.wizard,
    required this.finishLabel,
    required this.side,
  });

  final RawWizardDetails wizard;
  final Widget? finishLabel;
  final int side;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final touched = Win95Theme.isTouched(context);
    final gap = grid.size(touched ? 10 : 8);
    final error = wizard.errorText;
    // The signs turn round by themselves in a language from right to left.
    final back = Win95Button(
      key: const ValueKey('back'),
      onPressed: wizard.onBack,
      semanticLabel: words.backButtonTooltip,
      child: Text('< ${words.backButtonTooltip}'),
    );
    final next = Win95Button(
      key: const ValueKey('next'),
      focusNode: wizard.nextFocusNode,
      isDefault: true,
      onPressed: wizard.onNext,
      semanticLabel: wizard.isLast ? null : words.tourNextButtonLabel,
      child: wizard.isLast
          ? finishLabel ?? Text(words.doneButtonLabel)
          : Text('${words.tourNextButtonLabel} >'),
    );
    return Win95Paint(
      painter: (canvas) => canvas
        ..rect(0, 0, canvas.width, 1, c.shadow)
        ..rect(0, 1, canvas.width, 1, c.light),
      child: win95Padding(
        context,
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (error != null)
              win95Padding(
                context,
                win95Label(
                  context,
                  Text(error),
                  style: theme.textTheme.body,
                  color: c.error,
                  maxLines: null,
                ),
                bottom: 8,
              ),
            RawActionBar(
              spacing: gap,
              overflowSpacing: gap,
              alignment: MainAxisAlignment.end,
              children: [
                if (wizard.isBusy)
                  const Win95WorkMark(state: RawWorkState.working),
                RawActionBar(
                  key: const ValueKey('on'),
                  overflowSpacing: gap,
                  children: [if (wizard.steps.length > 1) back, next],
                ),
                if (wizard.step.isOptional)
                  Win95Button(
                    key: const ValueKey('skip'),
                    onPressed: wizard.onSkip,
                    child: Text(words.tourSkipButtonLabel),
                  ),
                if (wizard.onLeave case final leave?)
                  Win95Button(
                    key: const ValueKey('leave'),
                    onPressed: wizard.isBusy ? null : leave,
                    child: Text(words.cancelButtonLabel),
                  ),
              ],
            ),
          ],
        ),
        start: side,
        top: 12,
        end: side,
        bottom: 10,
      ),
    );
  }
}
