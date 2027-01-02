import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'divider.dart';
import 'step_progress.dart';
import 'work_mark.dart';

/// A step of a [MacOs9Wizard]: its name, its fields, and what happens after them.
///
/// ```dart
/// MacOs9WizardStep(
///   id: 'client',
///   title: 'Who is it for?',
///   isOptional: true,
///   child: MacOs9TextField(controller: client, labelText: 'Client:'),
/// )
/// ```
///
/// {@category Forms}
typedef MacOs9WizardStep = RawWizardStep;

/// A form in steps: the name of the step, its fields, and the buttons to go back
/// and on below a line. Next checks the fields of a step; the last button checks all
/// steps again and calls [onFinished].
///
/// Put it in a page, a [MacOs9Window], a [MacOs9Dialog] or a sheet. The back button
/// of a phone or a browser goes a step back. To go to a step from inside another
/// one, use [MacOs9Wizard.of].
///
/// ```dart
/// MacOs9Dialog(
///   title: const Text('New project'),
///   child: MacOs9Wizard(
///     steps: [
///       MacOs9WizardStep(
///         id: 'name',
///         title: 'What is it called?',
///         child: MacOs9TextField(controller: name, labelText: 'Name:'),
///       ),
///       MacOs9WizardStep(id: 'ready', title: 'Ready', child: summary),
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
class MacOs9Wizard extends StatelessWidget {
  /// A form in [steps], at least one.
  const MacOs9Wizard({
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
  final List<MacOs9WizardStep> steps;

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

  /// Its style, over [MacOs9ThemeData.wizardStyle].
  ///
  /// Uses only `backgroundColor` and `foregroundColor`, for what is round the
  /// name of a step, and `textStyle` for the name.
  final MacOs9Style? style;

  /// The wizard around [context], to go to another step from inside one:
  /// `MacOs9Wizard.of(context).goTo('client')`.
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
    final theme = MacOs9Theme.of(context);
    final grid = MacOs9Grid.of(context);
    final side = MacOs9Theme.isTouched(context) ? 16 : 12;
    return LayoutBuilder(
      builder: (context, box) => RawScrollingBody(
        minChildHeight: grid.size(
          3 * macOs9LineOf(context, theme.textTheme.body) + 12,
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
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final look = MacOs9StyleOf([style, theme.wizardStyle], const {});
    final ground = look.backgroundColor;
    final name = MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: macOs9Label(
              Text(wizard.step.title),
              style: look.text(theme.textTheme.heading),
              color: look.foregroundColor ?? c.text,
              maxLines: null,
            ),
          ),
          macOs9Padding(
            context,
            macOs9Label(
              Text(wizard.stepLabel),
              style: theme.textTheme.caption,
              color: look.foregroundColor ?? c.secondaryText,
            ),
            top: 2,
          ),
        ],
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ColoredBox(
          color: ground ?? const Color(0x00000000),
          child: macOs9Padding(
            context,
            MacOs9Row(
              children: [
                Expanded(child: name),
                if (wizard.steps.length > 1)
                  macOs9Padding(
                    context,
                    MacOs9StepSquares(
                      count: wizard.steps.length,
                      current: wizard.index,
                      look: MacOs9StyleOf([theme.progressStyle], const {}),
                    ),
                    start: 12,
                  ),
              ],
            ),
            start: side,
            top: 8,
            end: side,
            bottom: 8,
          ),
        ),
        const MacOs9Divider(),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('steps', steps.map((step) => step.id)))
      ..add(StringProperty('step', step, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}

// Below a line what failed, and the buttons: Cancel at the start, Back and Next at
// the end. One below the other where they have no room.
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
    final theme = MacOs9Theme.of(context);
    final grid = MacOs9Grid.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final gap = grid.size(12);
    final error = wizard.errorText;
    final leave = wizard.onLeave;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const MacOs9Divider(),
        macOs9Padding(
          context,
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (error != null)
                macOs9Padding(
                  context,
                  macOs9Label(
                    Text(error),
                    style: theme.textTheme.body,
                    color: theme.colors.error,
                    maxLines: null,
                  ),
                  bottom: 10,
                ),
              RawActionBar(
                spacing: gap,
                overflowSpacing: gap,
                alignment: leave == null
                    ? MainAxisAlignment.end
                    : MainAxisAlignment.spaceBetween,
                children: [
                  if (leave != null)
                    MacOs9Button(
                      key: const ValueKey('leave'),
                      onPressed: wizard.isBusy ? null : leave,
                      child: Text(words.cancelButtonLabel),
                    ),
                  RawActionBar(
                    key: const ValueKey('on'),
                    spacing: gap,
                    overflowSpacing: gap,
                    children: [
                      if (wizard.isBusy)
                        const MacOs9WorkMark(state: RawWorkState.working),
                      if (wizard.step.isOptional)
                        MacOs9Button(
                          key: const ValueKey('skip'),
                          onPressed: wizard.onSkip,
                          child: Text(words.tourSkipButtonLabel),
                        ),
                      if (wizard.steps.length > 1)
                        MacOs9Button(
                          key: const ValueKey('back'),
                          onPressed: wizard.onBack,
                          child: Text(words.backButtonTooltip),
                        ),
                      MacOs9Button(
                        key: const ValueKey('next'),
                        focusNode: wizard.nextFocusNode,
                        isDefault: true,
                        onPressed: wizard.onNext,
                        child: wizard.isLast
                            ? finishLabel ?? Text(words.doneButtonLabel)
                            : Text(words.tourNextButtonLabel),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          start: side,
          top: 12,
          end: side,
          bottom: 12,
        ),
      ],
    );
  }
}
