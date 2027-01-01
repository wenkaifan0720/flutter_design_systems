/// A form in steps, such as a new project or a booking ([RawWizard]).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'form_field.dart';
import 'internal/announce.dart';
import 'internal/dialog_head.dart';
import 'internal/focus_visible.dart';
import 'internal/quiet_focus.dart';
import 'internal/real_keys.dart';
import 'internal/route_requests.dart';
import 'internal/web_semantics.dart';
import 'localizations.dart';
import 'motion.dart';
import 'open_request.dart';

/// A step of a [RawWizard].
///
/// {@category Forms & fields}
@immutable
class RawWizardStep {
  /// A step called [title] with the fields in [child].
  const RawWizardStep({
    required this.id,
    required this.title,
    required this.child,
    this.isOptional = false,
    this.onNext,
    this.onSkip,
  });

  /// Tells the step from the others, also in an address such as
  /// `/projects/new/client`.
  final String id;

  /// The name of the step.
  final String title;

  /// The fields. They are in a [RawForm] of their own, and keep what is typed
  /// in them for as long as the wizard is there.
  final Widget child;

  /// Whether the step can be skipped.
  final bool isOptional;

  /// Called after the fields were checked, before the next step: return false
  /// to stay. The fields are checked again then, so a validator can say what the
  /// server found. The wizard is busy until it answers. If it throws, the wizard
  /// stays and says so ([RawWizard.errorMessage]).
  final FutureOr<bool> Function()? onNext;

  /// Called when people skip the step, such as to clear its values.
  final VoidCallback? onSkip;
}

/// How far a step of a [RawWizard] is.
///
/// {@category Forms & fields}
enum RawWizardStepStatus {
  /// It was filled in.
  done,

  /// It was skipped.
  skipped,

  /// It is the step that shows.
  current,

  /// Something in it is wrong, which the last step's button found.
  error,

  /// It comes later.
  upcoming,
}

/// A step as the builder of a [RawWizard] draws it in a list of all steps.
///
/// {@category Forms & fields}
@immutable
class RawWizardStepDetails {
  /// Made by the [RawWizard].
  const RawWizardStepDetails({
    required this.id,
    required this.title,
    required this.status,
    required this.isOptional,
    required this.onPressed,
  });

  /// The step's id.
  final String id;

  /// The name of the step.
  final String title;

  /// How far the step is.
  final RawWizardStepStatus status;

  /// Whether the step can be skipped.
  final bool isOptional;

  /// Goes to the step; null for one that wasn't reached yet, and for the
  /// current one.
  final VoidCallback? onPressed;
}

/// What [RawWizard.builder] gets to draw the wizard.
///
/// {@category Forms & fields}
@immutable
class RawWizardDetails {
  /// Made by the [RawWizard].
  const RawWizardDetails({
    required this.steps,
    required this.index,
    required this.stepLabel,
    required this.body,
    required this.onBack,
    required this.onSkip,
    required this.onNext,
    required this.onLeave,
    required this.isBusy,
    required this.errorText,
    required this.nextFocusNode,
  });

  /// All steps, in order.
  final List<RawWizardStepDetails> steps;

  /// The current step, from 0.
  final int index;

  /// The text "Step 2 of 4", in the app's language.
  final String stepLabel;

  /// The fields of the current step. Its height changes with
  /// [RawWizard.motion].
  final Widget body;

  /// Goes to the step before; null on the first one and while the wizard is
  /// busy.
  final VoidCallback? onBack;

  /// Skips the step; null for one that can't be skipped.
  final VoidCallback? onSkip;

  /// Checks the fields and goes on, or finishes on the last step. Null while
  /// the wizard is busy.
  final VoidCallback? onNext;

  /// Closes the wizard, for a close button; null if nothing is behind it.
  final VoidCallback? onLeave;

  /// Whether it waits for [RawWizardStep.onNext] or [RawWizard.onFinished].
  final bool isBusy;

  /// Why it couldn't go on or finish, to show near the buttons; null when
  /// nothing failed. A screen reader is told by itself.
  final String? errorText;

  /// The focus node of the button that calls [onNext]: after a step back the
  /// focus is there.
  final FocusNode nextFocusNode;

  /// The current step.
  RawWizardStepDetails get step => steps[index];

  /// Whether this is the first step.
  bool get isFirst => index == 0;

  /// Whether this is the last step.
  bool get isLast => index == steps.length - 1;
}

/// Draws a [RawWizard] round [RawWizardDetails.body].
///
/// {@category Forms & fields}
typedef RawWizardBuilder = Widget Function(
  BuildContext context,
  RawWizardDetails wizard,
);

/// What [RawWizard.transitionBuilder] gets to move a step in or out.
///
/// {@category Forms & fields}
@immutable
class RawWizardTransitionDetails {
  /// Made by the [RawWizard].
  const RawWizardTransitionDetails({
    required this.presence,
    required this.isLeaving,
    required this.isForward,
  });

  /// From 0 to 1 as the step comes, and back to 0 as it leaves. A spring can
  /// go past 1 for a moment.
  final Animation<double> presence;

  /// Whether the step leaves.
  final bool isLeaving;

  /// Whether the wizard goes forward, not back.
  final bool isForward;
}

/// Builds the way the step [child] comes into a [RawWizard] or leaves it.
///
/// {@category Forms & fields}
typedef RawWizardTransitionBuilder = Widget Function(
  BuildContext context,
  RawWizardTransitionDetails details,
  Widget child,
);

/// A form in steps. Each step has its own fields; Next checks them, and the
/// last button checks all steps again and finishes.
///
/// People can go back to any step they reached, but not ahead. The back button
/// of a phone or a browser goes a step back, Enter in a text field goes on, and
/// a screen reader hears each new step.
///
/// Draw it in [builder]; use [RawWizard.of] to go to a step from inside one.
///
/// ```dart
/// RawWizard(
///   steps: const [
///     RawWizardStep(id: 'name', title: 'Name', child: SizedBox()),
///     RawWizardStep(id: 'review', title: 'Review', child: SizedBox()),
///   ],
///   onFinished: () {},
///   builder: (context, wizard) => Column(
///     children: [
///       Text('${wizard.stepLabel}, ${wizard.step.title}'),
///       wizard.body,
///       RawButton(
///         onPressed: wizard.onNext,
///         focusNode: wizard.nextFocusNode,
///         builder: (context, states, _) => const Text('Next'),
///       ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Forms & fields}
class RawWizard extends StatefulWidget {
  /// A form in [steps], at least one.
  const RawWizard({
    super.key,
    required this.steps,
    required this.onFinished,
    required this.builder,
    this.step,
    this.onStepChanged,
    this.errorMessage,
    this.confirmLeave,
    this.onLeave,
    this.motion,
    this.transitionBuilder,
  });

  /// The steps, in order. Leave one out to depend on an answer; it keeps its
  /// text until it comes back.
  final List<RawWizardStep> steps;

  /// Called by the last step's button when every step is right, such as to save
  /// and close the page. The wizard is busy until it is done. If it throws, the
  /// wizard stays and says so ([errorMessage]).
  final FutureOr<void> Function() onFinished;

  /// Draws the wizard.
  final RawWizardBuilder builder;

  /// The id of the step that shows; null starts with the first. The steps before
  /// it count as filled in, as in a saved draft.
  ///
  /// The wizard changes the step by itself. Give the new one here only when
  /// something else changes it, such as the address of the page.
  final String? step;

  /// Called with the id of the new step, such as to save a draft or to change
  /// the address of the page.
  final ValueChanged<String>? onStepChanged;

  /// What to say when [onFinished] or a step's [RawWizardStep.onNext] throws,
  /// such as "No connection. Your project isn't saved yet."
  ///
  /// Null says that it didn't work, and reports the error as Flutter does.
  final String Function(Object error)? errorMessage;

  /// Asked before people leave, once something was changed; return false to
  /// stay. Null never asks.
  ///
  /// It can't be asked when a browser's tab is closed.
  final FutureOr<bool> Function()? confirmLeave;

  /// Called when people leave, with the close button, Escape or the back button
  /// on the first step. Null closes the page, the dialog or the sheet.
  final VoidCallback? onLeave;

  /// How the steps change, and the height with them; null changes them at once.
  final RawMotion? motion;

  /// Builds a step on its way in or out; null shows the new one at once. With
  /// Reduce Motion the steps only fade.
  final RawWizardTransitionBuilder? transitionBuilder;

  /// The state of the nearest wizard; null without one.
  static RawWizardState? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_WizardScope>()?.state;

  /// The state of the nearest wizard, to go to another step. There must be one.
  static RawWizardState of(BuildContext context) {
    final state = maybeOf(context);
    assert(state != null, 'No RawWizard above this context.');
    return state!;
  }

  @override
  State<RawWizard> createState() => RawWizardState();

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
      ..add(ObjectFlagProperty<RawWizardBuilder>.has('builder', builder))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onStepChanged',
          onStepChanged,
        ),
      )
      ..add(
        ObjectFlagProperty<FutureOr<bool> Function()>.has(
          'confirmLeave',
          confirmLeave,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onLeave', onLeave))
      ..add(
        ObjectFlagProperty<String Function(Object error)>.has(
          'errorMessage',
          errorMessage,
        ),
      )
      ..add(
        DiagnosticsProperty<RawMotion>('motion', motion, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<RawWizardTransitionBuilder>.has(
          'transitionBuilder',
          transitionBuilder,
        ),
      );
  }
}

// A step that was reached. Its fields stay in the tree, out of sight, while
// another step shows.
class _Page {
  _Page(this.child);

  Widget child;
  final GlobalKey<RawFormState> form = GlobalKey<RawFormState>();

  // Round the fields. It has the focus where no field should take it.
  final FocusNode area = FocusNode(
    debugLabel: 'RawWizard step',
    skipTraversal: true,
  );
}

/// The state of a [RawWizard], to change the step from inside one.
///
/// {@category Forms & fields}
class RawWizardState extends State<RawWizard>
    with SingleTickerProviderStateMixin {
  // The steps reached, by id. One that an answer takes away stays here.
  final Map<String, _Page> _pages = {};
  final Set<String> _passed = {};
  final Set<String> _skipped = {};
  final Set<String> _wrong = {};
  final FocusNode _next = FocusNode(debugLabel: 'RawWizard next');

  late String _id;
  int _index = 0;

  // From one step to the next, 0 to 1, and the step that leaves meanwhile.
  late final AnimationController _way;
  String? _leaving;
  bool _forward = true;

  bool _busy = false;
  String? _error;
  // Whether Next had the focus as it was pressed: busy, the button lets it go.
  bool _pressed = false;
  // Next was pressed, and the steps that follow from the answers are not built
  // yet.
  bool _turning = false;
  bool _changed = false;
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    _way = AnimationController.unbounded(vsync: this, value: 1)
      ..addStatusListener((status) {
        if (!status.isAnimating && _leaving != null) {
          setState(() => _leaving = null);
        }
      });
    _id = widget.steps.first.id;
    _place(widget.step);
    DialogHead.keep(context);
  }

  @override
  void didUpdateWidget(RawWizard oldWidget) {
    super.didUpdateWidget(oldWidget);
    for (final step in widget.steps) {
      _pages[step.id]?.child = step.child;
    }
    final from = _id;
    if (widget.step != oldWidget.step && widget.step != from) {
      _place(widget.step);
      if (_id != from) {
        _turn(from);
        _arrive(back: false);
      }
      return;
    }
    final at = _indexOf(from);
    if (at >= 0) {
      _index = at;
      return;
    }
    // An answer took the current step away.
    _place(widget.steps[math.min(_index, widget.steps.length - 1)].id);
    final id = _id;
    _afterFrame(() => widget.onStepChanged?.call(id));
  }

  @override
  void dispose() {
    for (final page in _pages.values) {
      page.area.dispose();
    }
    _next.dispose();
    _way.dispose();
    super.dispose();
  }

  int _indexOf(String? id) => widget.steps.indexWhere((step) => step.id == id);

  // Goes to [id], and counts the steps before it as filled in.
  void _place(String? id) {
    assert(widget.steps.isNotEmpty, 'A wizard has at least one step.');
    final at = _indexOf(id);
    if (at >= 0) _id = id!;
    _index = math.max(0, _indexOf(_id));
    for (final step in widget.steps.take(_index + 1)) {
      if (_pages.containsKey(step.id)) continue;
      _pages[step.id] = _Page(step.child);
      if (step.id != _id) _passed.add(step.id);
    }
  }

  void _afterFrame(VoidCallback then) {
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) then();
      })
      ..ensureVisualUpdate();
  }

  // -- From step to step -----------------------------------------------

  /// Checks the fields of the step and goes on, or finishes on the last step.
  void next() {
    if (_busy || _turning) return;
    if (_error != null) setState(() => _error = null);
    _pressed = _next.hasFocus;
    if (!_pages[_id]!.form.currentState!.submit()) return;
    final onNext = widget.steps[_index].onNext;
    if (onNext == null) return _pass();
    _run(onNext, (right) => right ? _pass() : _stay());
  }

  /// Goes to the next step without a check, if this one can be skipped.
  void skip() {
    final step = widget.steps[_index];
    if (_busy || _turning || !step.isOptional) return;
    step.onSkip?.call();
    _pass(skipped: true);
  }

  /// Goes to the step before.
  void back() {
    if (_busy || _turning || _index == 0) return;
    _show(widget.steps[_index - 1].id, back: true);
  }

  /// Goes to the step [id], if it was reached before.
  void goTo(String id) {
    assert(_indexOf(id) >= 0, 'No step has the id $id.');
    if (_busy || _turning || id == _id) return;
    if (_pages.containsKey(id) && _indexOf(id) >= 0) _show(id);
  }

  /// Closes the wizard, after [RawWizard.confirmLeave].
  Future<void> leave() async {
    if (_asking) return;
    final confirm = widget.confirmLeave;
    if (_changed && confirm != null) {
      _asking = true;
      try {
        if (!await confirm()) return;
      } finally {
        _asking = false;
      }
      if (!mounted) return;
    }
    if (widget.onLeave case final onLeave?) return onLeave();
    final navigator = Navigator.of(context);
    navigator.canPop() ? navigator.pop() : unawaited(SystemNavigator.pop());
  }

  // Does [work], busy until it is done, and goes on with its answer. Where it
  // fails, the wizard stays. One that is gone by then goes nowhere.
  void _run<T>(FutureOr<T> Function() work, ValueChanged<T> then) {
    final FutureOr<T> answer;
    try {
      answer = work();
    } catch (error, stack) {
      return _fail(error, stack);
    }
    if (answer is! Future<T>) return then(answer);
    setState(() => _busy = true);
    void end() {
      if (mounted) setState(() => _busy = false);
    }

    unawaited(
      answer.then(
        (value) {
          end();
          then(value);
        },
        onError: (Object error, StackTrace stack) {
          end();
          _fail(error, stack);
        },
      ),
    );
  }

  void _fail(Object error, StackTrace stack) {
    final message = widget.errorMessage;
    if (message == null) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'ui_core',
          context: ErrorDescription('while a wizard went on or finished'),
        ),
      );
    }
    if (!mounted) return;
    final text =
        message?.call(error) ??
        RawWidgetsLocalizations.of(context).actionFailedMessage;
    setState(() => _error = text);
    rawAnnounce(context, text);
    _stay();
  }

  // The step is right. Its answers may change the steps that follow, so this
  // waits until the app has built them.
  void _pass({bool skipped = false}) {
    if (!mounted) return;
    final id = _id;
    _turning = true;
    _afterFrame(() {
      _turning = false;
      if (_id != id) return;
      setState(() {
        _changed = true;
        _wrong.remove(id);
        (skipped ? _skipped : _passed).add(id);
        (skipped ? _passed : _skipped).remove(id);
      });
      _index + 1 < widget.steps.length
          ? _show(widget.steps[_index + 1].id)
          : _finish();
    });
  }

  // The app said no. What it found wrong is an error of a field by now, or it
  // told people itself.
  void _stay() {
    if (!mounted) return;
    _afterFrame(() {
      final form = _pages[_id]!.form.currentState!;
      // Checked again: a validator may know by now what the server found.
      if (form.validate()) {
        if (_pressed) _next.requestFocus();
      } else {
        form.focusFirstError();
      }
    });
  }

  void _finish() {
    final wrong = <String>{};
    String? first;
    for (final RawWizardStep(:id) in widget.steps) {
      final page = _pages[id];
      if (_skipped.contains(id)) continue;
      if (page?.form.currentState!.validate() ?? false) continue;
      first ??= id;
      if (page != null) wrong.add(id);
    }
    setState(
      () => _wrong
        ..clear()
        ..addAll(wrong),
    );
    if (first != null) return _show(first, check: wrong.contains(first));
    // A step may have been left with its tab, not with Next: all are saved.
    for (final RawWizardStep(:id) in widget.steps) {
      if (!_skipped.contains(id)) _pages[id]!.form.currentState!.submit();
    }
    _run(widget.onFinished, (_) {
      if (mounted) setState(() => _changed = false);
    });
  }

  // Shows the step [id]. With [check] its errors are shown as well.
  void _show(String id, {bool back = false, bool check = false}) {
    final from = _id;
    if (id != from) {
      setState(() {
        _id = id;
        _index = _indexOf(id);
        _error = null;
        _pages[id] ??= _Page(widget.steps[_index].child);
        _turn(from);
      });
      widget.onStepChanged?.call(id);
    }
    _arrive(back: back, check: check);
  }

  // Sets out from the step [from] to the current one.
  void _turn(String from) {
    final motion = widget.motion;
    final mode = RawMotionScope.of(context);
    _forward = _indexOf(from) < _index;
    if (motion == null || motion is RawNoMotion || mode == RawMotionMode.off) {
      _leaving = null;
      _way.value = 1;
      return;
    }
    _leaving = from;
    _way.value = 0;
    motion.drive(_way, 1, mode: mode, effects: mode != RawMotionMode.full);
  }

  // The new step is built: into view, the focus into it, and told to a screen
  // reader.
  void _arrive({required bool back, bool check = false}) {
    final id = _id;
    _afterFrame(() {
      if (_id != id) return;
      if (Scrollable.maybeOf(context) != null) {
        Scrollable.ensureVisible(
          context,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
        ).ignore();
      }
      final page = _pages[id]!;
      // Where its fields scroll by themselves, from their top.
      if (page.area.context case final fields? when fields.mounted) {
        Scrollable.ensureVisible(
          fields,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
        ).ignore();
      }
      if (check && page.form.currentState!.focusFirstError()) return;
      RawQuietFocus.open(page.area, () => _focus(page, back: back));
      rawAnnounce(context, _stepName(context));
    });
  }

  void _focus(_Page page, {required bool back}) {
    // After a finger no keyboard jumps up. In a browser Flutter takes a screen
    // reader for a finger too; there the button that was pressed is gone, and
    // the reader would be back at the top of the page.
    final controls =
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional ||
            (RawWebSemantics.inBrowser && !RawFocusVisible.pressedLast)
        ? ReadingOrderTraversalPolicy.sort(page.area.traversalDescendants)
        : const <FocusNode>[];
    // A last step without fields is a look over the answers: what follows is
    // its button, not the first answer.
    final over =
        controls.isNotEmpty &&
        _index == widget.steps.length - 1 &&
        !controls.any(_isField);
    if ((back || over) &&
        (_next.context?.mounted ?? false) &&
        _next.canRequestFocus) {
      return _next.requestFocus();
    }
    final first = controls.firstOrNull;
    final field = first == null ? null : _fieldOf(first);
    // Its text, also where a button stands before it, such as the currency of an
    // amount.
    final text = field == null
        ? null
        : controls
              .where(
                (node) => _isText(node) && identical(_fieldOf(node), field),
              )
              .firstOrNull;
    (text ?? first ?? page.area).requestFocus();
  }

  static FormFieldState<Object?>? _fieldOf(FocusNode node) =>
      node.context?.findAncestorStateOfType<FormFieldState<Object?>>();

  static bool _isText(FocusNode node) =>
      node.context?.findAncestorStateOfType<EditableTextState>() != null;

  static bool _isField(FocusNode node) =>
      _fieldOf(node) != null || _isText(node);

  String _stepLabel(BuildContext context) =>
      RawWidgetsLocalizations.of(context)
          .tourStepLabel(_index + 1, widget.steps.length);

  String _stepName(BuildContext context) =>
      '${_stepLabel(context)}, ${widget.steps[_index].title}';

  // -- Keys and the way back -------------------------------------------

  // Enter in a text field of one line goes on, as in a web page's form. A field
  // that does something with Enter itself keeps it.
  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent ||
        (event.logicalKey != LogicalKeyboardKey.enter &&
            event.logicalKey != LogicalKeyboardKey.numpadEnter)) {
      return KeyEventResult.ignored;
    }
    final keys = HardwareKeyboard.instance;
    final text = FocusManager.instance.primaryFocus?.context
        ?.findAncestorStateOfType<EditableTextState>();
    if (text == null ||
        text.widget.maxLines != 1 ||
        text.widget.onEditingComplete != null ||
        text.widget.onSubmitted != null ||
        !text.textEditingValue.composing.isCollapsed ||
        keys.isShiftPressed ||
        keys.isAltPressed ||
        keys.isControlPressed ||
        keys.isMetaPressed ||
        !hasRealKeys(context)) {
      return KeyEventResult.ignored;
    }
    // In a browser the field hears of Enter as well and lets the focus go: this
    // comes after it.
    if (event is KeyDownEvent) _afterFrame(next);
    return KeyEventResult.handled;
  }

  bool get _asksToLeave =>
      widget.onLeave != null || (_changed && widget.confirmLeave != null);

  void _onPop(bool didPop, Object? result) {
    if (didPop) return;
    final route = ModalRoute.of(context);
    final reason = route is RawRouteCloseRequests<Object?>
        ? route.closeReason
        : null;
    // Escape, a press beside a dialog and its close button leave.
    if ((reason ?? RawOpenChangeReason.back) != RawOpenChangeReason.back ||
        _index == 0) {
      unawaited(leave());
    } else {
      back();
    }
  }

  void _fieldChanged() {
    if (!_changed) setState(() => _changed = true);
  }

  // -- Building --------------------------------------------------------

  RawWizardStepStatus _statusOf(String id) => id == _id
      ? RawWizardStepStatus.current
      : _wrong.contains(id)
      ? RawWizardStepStatus.error
      : _skipped.contains(id)
      ? RawWizardStepStatus.skipped
      : _passed.contains(id)
      ? RawWizardStepStatus.done
      : RawWizardStepStatus.upcoming;

  Widget _buildPage(BuildContext context, String id, _Page page, bool reduced) {
    final current = id == _id;
    final builder = widget.transitionBuilder;
    final leaving = id == _leaving && (reduced || builder != null);
    final words = RawWidgetsLocalizations.of(context);
    Widget child = RawForm(
      key: page.form,
      onChanged: _fieldChanged,
      // Where the last button opened another step, its name comes first.
      problemsMessage: (count) => _wrong.contains(id)
          ? '${_stepName(context)}. ${words.formProblemsMessage(count)}'
          : words.formProblemsMessage(count),
      child: page.child,
    );
    final presence = leaving
        ? ReverseAnimation(_way)
        : current && _leaving != null
        ? _way.view
        : kAlwaysCompleteAnimation;
    if (reduced) {
      child = FadeTransition(opacity: presence, child: child);
    } else if (builder != null) {
      child = builder(
        context,
        RawWizardTransitionDetails(
          presence: presence,
          isLeaving: leaving,
          isForward: _forward,
        ),
        child,
      );
    }
    return Offstage(
      key: ValueKey(id),
      offstage: !current && !leaving,
      child: TickerMode(
        enabled: current || leaving,
        child: ExcludeFocus(
          excluding: !current,
          child: IgnorePointer(
            ignoring: !current,
            child: ExcludeSemantics(
              excluding: !current,
              child: Focus(
                focusNode: page.area,
                includeSemantics: false,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final reduced = RawMotionScope.of(context) != RawMotionMode.full;
    final ids = _pages.keys.toList();
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _onKeyEvent,
      child: _Stage(
        way: _way,
        moving: _leaving != null && !reduced,
        current: ids.indexOf(_id),
        leaving: _leaving == null ? -1 : ids.indexOf(_leaving!),
        textDirection: Directionality.of(context),
        children: [
          for (final MapEntry(key: id, value: page) in _pages.entries)
            _buildPage(context, id, page, reduced),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _WizardScope(
    state: this,
    child: PopScope<Object?>(
      canPop: _index == 0 && !_asksToLeave,
      onPopInvokedWithResult: _onPop,
      child: Builder(
        builder: (context) => widget.builder(
          context,
          RawWizardDetails(
            steps: [
              for (final step in widget.steps)
                RawWizardStepDetails(
                  id: step.id,
                  title: step.title,
                  status: _statusOf(step.id),
                  isOptional: step.isOptional,
                  onPressed:
                      _busy || step.id == _id || !_pages.containsKey(step.id)
                      ? null
                      : () => goTo(step.id),
                ),
            ],
            index: _index,
            stepLabel: _stepLabel(context),
            body: Builder(builder: _buildBody),
            onBack: _busy || _index == 0 ? null : back,
            onSkip: _busy || !widget.steps[_index].isOptional ? null : skip,
            onNext: _busy ? null : next,
            onLeave:
                widget.onLeave != null ||
                    (ModalRoute.canPopOf(context) ?? false)
                ? leave
                : null,
            isBusy: _busy,
            errorText: _error,
            nextFocusNode: _next,
          ),
        ),
      ),
    ),
  );
}

class _WizardScope extends InheritedWidget {
  const _WizardScope({required this.state, required super.child});

  final RawWizardState state;

  @override
  bool updateShouldNotify(_WizardScope oldWidget) => state != oldWidget.state;
}

// The steps over each other, as large as the current one. While one leaves, the
// size goes from what it was to the new step's.
class _Stage extends MultiChildRenderObjectWidget {
  const _Stage({
    required this.way,
    required this.moving,
    required this.current,
    required this.leaving,
    required this.textDirection,
    required super.children,
  });

  final Animation<double> way;
  final bool moving;
  final int current;
  final int leaving;
  final TextDirection textDirection;

  @override
  _RenderStage createRenderObject(BuildContext context) =>
      _RenderStage(way, moving, current, leaving, textDirection);

  @override
  void updateRenderObject(BuildContext context, _RenderStage renderObject) {
    renderObject.update(moving, current, leaving, textDirection);
  }
}

class _StageSlot extends ContainerBoxParentData<RenderBox> {}

class _RenderStage extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _StageSlot>,
        RenderBoxContainerDefaultsMixin<RenderBox, _StageSlot> {
  _RenderStage(
    this.way,
    this._moving,
    this._current,
    this._leaving,
    this._textDirection,
  );

  final Animation<double> way;
  bool _moving;
  int _current;
  int _leaving;
  TextDirection _textDirection;

  // The size as the last change began.
  Size? _from;

  void update(bool moving, int current, int leaving, TextDirection direction) {
    if (current != _current) _from = hasSize ? size : null;
    _moving = moving;
    _current = current;
    _leaving = leaving;
    _textDirection = direction;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _StageSlot) child.parentData = _StageSlot();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    way.addListener(_ticked);
  }

  @override
  void detach() {
    way.removeListener(_ticked);
    super.detach();
  }

  void _ticked() {
    if (_moving && _from != null) markNeedsLayout();
  }

  RenderBox? _childAt(int index) {
    if (index < 0) return null;
    var child = firstChild;
    for (var i = 0; i < index && child != null; i++) {
      child = childAfter(child);
    }
    return child;
  }

  Size _sizeFor(Size target) {
    final from = _from;
    if (!_moving || from == null) return target;
    final size = Size.lerp(from, target, way.value)!;
    return Size(math.max(0, size.width), math.max(0, size.height));
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _childAt(_current)?.getMinIntrinsicWidth(height) ?? 0;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _childAt(_current)?.getMaxIntrinsicWidth(height) ?? 0;

  @override
  double computeMinIntrinsicHeight(double width) =>
      _childAt(_current)?.getMinIntrinsicHeight(width) ?? 0;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _childAt(_current)?.getMaxIntrinsicHeight(width) ?? 0;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = _childAt(_current);
    return child == null
        ? constraints.smallest
        : constraints.constrain(_sizeFor(child.getDryLayout(constraints)));
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => _childAt(_current)?.getDryBaseline(constraints, baseline);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      _childAt(_current)?.getDistanceToActualBaseline(baseline);

  @override
  void performLayout() {
    var child = firstChild;
    while (child != null) {
      child.layout(constraints, parentUsesSize: true);
      child = childAfter(child);
    }
    final current = _childAt(_current);
    size = constraints.constrain(_sizeFor(current?.size ?? Size.zero));
    for (final child in [current, _childAt(_leaving)].nonNulls) {
      (child.parentData! as _StageSlot).offset =
          _textDirection == TextDirection.rtl
          ? Offset(size.width - child.size.width, 0)
          : Offset.zero;
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final shown = [_childAt(_leaving), _childAt(_current)].nonNulls.toList();
    void paintSteps(PaintingContext context, Offset offset) {
      for (final child in shown) {
        context.paintChild(
          child,
          offset + (child.parentData! as _StageSlot).offset,
        );
      }
    }

    // Only the foot is cut, where a step is higher than there is room yet: a
    // focus ring or a shadow reaches past the sides.
    if (!_moving || shown.every((c) => c.size.height <= size.height)) {
      layer = null;
      return paintSteps(context, offset);
    }
    const far = 1e4;
    layer = context.pushClipRect(
      needsCompositing,
      offset,
      Rect.fromLTRB(-far, -far, size.width + far, size.height),
      paintSteps,
      oldLayer: layer as ClipRectLayer?,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = _childAt(_current);
    if (child == null) return false;
    return result.addWithPaintOffset(
      offset: (child.parentData! as _StageSlot).offset,
      position: position,
      hitTest: (result, position) => child.hitTest(result, position: position),
    );
  }
}
