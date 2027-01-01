/// A form in steps, such as a new project or a booking.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../helpers/field_room.dart';
import '../helpers/message_reveal.dart';
import '../helpers/step_row.dart';
import '../helpers/timed.dart';
import '../theme.dart';
import 'button.dart';
import 'state_bleed.dart';

export 'package:ui_core/ui_core.dart' show RawWizardState;

/// A step of a [MinimalWizard]: its name, its fields, and what happens after
/// them.
///
/// ```dart
/// MinimalWizardStep(
///   id: 'client',
///   title: 'Client',
///   isOptional: true,
///   child: MinimalTextFormField(controller: client, labelText: 'Name'),
/// )
/// ```
typedef MinimalWizardStep = RawWizardStep;

/// A form in steps, with the steps above the fields and the buttons below. Next
/// checks the fields of a step; the last button checks all steps again and
/// calls [onFinished].
///
/// Put it in a page or open it in a sheet, which stands in the middle of a wide
/// window. The back button of a phone or a browser goes a step back. To go to a
/// step from inside another one, use [MinimalWizard.of].
///
/// ```dart
/// showMinimalBottomSheet<void>(
///   context,
///   title: const Text('New project'),
///   builder: (context) => MinimalWizard(
///     steps: [
///       MinimalWizardStep(
///         id: 'name',
///         title: 'Name',
///         child: MinimalTextFormField(
///           controller: name,
///           labelText: 'Name',
///           validator: (text) => text!.isEmpty ? 'Give it a name' : null,
///         ),
///       ),
///       MinimalWizardStep(id: 'review', title: 'Review', child: summary),
///     ],
///     finishLabel: const Text('Create project'),
///     onFinished: () async {
///       await create(name.text);
///       if (context.mounted) Navigator.of(context).pop();
///     },
///   ),
/// )
/// ```
///
/// In a `MinimalScaffold` with `scroll: false` the fields scroll between the
/// steps and the buttons; the buttons stand at the bottom of a phone.
class MinimalWizard extends StatelessWidget {
  /// A form in [steps], at least one.
  const MinimalWizard({
    super.key,
    required this.steps,
    required this.onFinished,
    this.finishLabel,
    this.step,
    this.onStepChanged,
    this.errorMessage,
    this.confirmLeave,
    this.onLeave,
  });

  /// The steps, in order. Leave one out to depend on an answer; it keeps its
  /// text until it comes back.
  final List<MinimalWizardStep> steps;

  /// Called by the last step's button when every step is right, such as to save
  /// and close the page. The button is busy until it is done. If it throws, the
  /// wizard stays and says so ([errorMessage]).
  final FutureOr<void> Function() onFinished;

  /// The label of the last step's button, such as "Create project"; "Done" when
  /// null.
  final Widget? finishLabel;

  /// The id of the step that shows; null starts with the first. The steps before
  /// it count as filled in, as in a saved draft.
  ///
  /// The wizard changes the step by itself. Give the new one here only when
  /// something else changes it, such as the address of the page.
  final String? step;

  /// Called with the id of the new step, such as to save a draft or to change
  /// the address of the page.
  final ValueChanged<String>? onStepChanged;

  /// What to say above the buttons when [onFinished] or the `onNext` of a step
  /// throws, such as "No connection. Your project isn't saved yet."
  ///
  /// Null says that it didn't work, and reports the error as Flutter does.
  final String Function(Object error)? errorMessage;

  /// Asked before people leave, once something was changed; return false to
  /// stay. Null never asks.
  final FutureOr<bool> Function()? confirmLeave;

  /// Called when people leave, with the close button, Escape or the back button
  /// on the first step. Null closes the page or the sheet.
  final VoidCallback? onLeave;

  /// The wizard around [context], to go to another step from inside one:
  /// `MinimalWizard.of(context).goTo('client')`.
  static RawWizardState of(BuildContext context) => RawWizard.of(context);

  // The room of a focus ring, which the scrolling fields would be cut off at.
  static const double _ring = MinimalSpacing.s4;

  Widget _build(BuildContext context, RawWizardDetails wizard) => LayoutBuilder(
    builder: (context, box) => StateBleed(
      by: _ring,
      child: RawScrollingBody(
        padding: const EdgeInsets.symmetric(horizontal: _ring),
        minChildHeight: minimalFieldRoom(context),
        // On a phone's page the buttons stand at its bottom; on a wider one
        // they follow the fields.
        expand: box.hasTightHeight && MinimalLayout.isCompact(context),
        top: Padding(
          padding: const EdgeInsets.only(
            top: MinimalSpacing.s4,
            bottom: MinimalSpacing.s12,
          ),
          child: MinimalStepRow(
            names: [for (final step in wizard.steps) step.title],
            statuses: [for (final step in wizard.steps) step.status],
            current: wizard.index,
            onPressed: (i) => wizard.steps[i].onPressed,
          ),
        ),
        bottom: _Footer(wizard: wizard, finishLabel: finishLabel),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: _ring),
          child: wizard.body,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => RawWizard(
    steps: steps,
    onFinished: onFinished,
    step: step,
    onStepChanged: onStepChanged,
    errorMessage: errorMessage,
    confirmLeave: confirmLeave,
    onLeave: onLeave,
    motion: minimalTimed(
      context.minimalTheme,
      context.minimalTheme.motion.slow,
    ),
    transitionBuilder: _move,
    builder: _build,
  );

  // The new step comes as a page does, from the side it lies on, once the old
  // one is gone.
  static Widget _move(
    BuildContext context,
    RawWizardTransitionDetails details,
    Widget child,
  ) {
    final faded = minimalFadeThrough(details.presence, child);
    if (details.isLeaving) return faded;
    final ahead =
        details.isForward == (Directionality.of(context) == TextDirection.ltr);
    final from = ahead
        ? MinimalChromeMetrics.pushSlide
        : -MinimalChromeMetrics.pushSlide;
    return AnimatedBuilder(
      animation: details.presence,
      builder: (context, child) => Transform.translate(
        offset: Offset(from * (1 - details.presence.value), 0),
        child: child,
      ),
      child: faded,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('steps', steps.map((step) => step.id)))
      ..add(StringProperty('step', step, defaultValue: null))
      ..add(
        ObjectFlagProperty<FutureOr<void> Function()>.has(
          'onFinished',
          onFinished,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onStepChanged',
          onStepChanged,
        ),
      )
      ..add(
        ObjectFlagProperty<String Function(Object error)>.has(
          'errorMessage',
          errorMessage,
        ),
      )
      ..add(
        ObjectFlagProperty<FutureOr<bool> Function()>.has(
          'confirmLeave',
          confirmLeave,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onLeave', onLeave));
  }
}

// What failed, and the buttons: Back at the start, Skip and Next at the end;
// one below the other where they don't fit.
class _Footer extends StatelessWidget {
  const _Footer({required this.wizard, required this.finishLabel});

  final RawWizardDetails wizard;
  final Widget? finishLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final words = RawWidgetsLocalizations.of(context);
    final error = wizard.errorText;
    final back = wizard.isFirst
        ? null
        : MinimalButton(
            key: const ValueKey('back'),
            variant: MinimalButtonVariant.secondary,
            onPressed: wizard.onBack,
            child: Text(words.backButtonTooltip),
          );
    final skip = !wizard.step.isOptional
        ? null
        : MinimalButton(
            key: const ValueKey('skip'),
            variant: MinimalButtonVariant.ghost,
            onPressed: wizard.onSkip,
            child: Text(words.tourSkipButtonLabel),
          );
    final next = MinimalButton(
      key: const ValueKey('next'),
      focusNode: wizard.nextFocusNode,
      busy: wizard.isBusy,
      onPressed: wizard.onNext,
      child: wizard.isLast
          ? finishLabel ?? Text(words.doneButtonLabel)
          : Text(words.tourNextButtonLabel),
    );
    return Padding(
      padding: const EdgeInsets.only(top: MinimalSpacing.s12),
      child: Container(
        padding: const EdgeInsets.only(top: MinimalSpacing.s12),
        decoration: BoxDecoration(border: Border(top: t.rule)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MinimalMessageReveal(
              id: error,
              child: error == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(
                        bottom: MinimalSpacing.s12,
                      ),
                      child: Text(
                        error,
                        style: t.bodySmall.c(t.destructiveText),
                      ),
                    ),
            ),
            RawActionBar(
              spacing: MinimalSpacing.s8,
              overflowSpacing: MinimalSpacing.s8,
              alignment: back == null
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.spaceBetween,
              children: [
                ?back,
                RawActionBar(
                  key: const ValueKey('on'),
                  spacing: MinimalSpacing.s8,
                  overflowSpacing: MinimalSpacing.s8,
                  children: [?skip, next],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
