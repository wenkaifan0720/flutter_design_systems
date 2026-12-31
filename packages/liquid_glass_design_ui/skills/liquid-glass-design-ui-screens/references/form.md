# A form in Liquid Glass

For a page whose answers are sent together. A page of settings is no form: each of its controls counts at once.

- **What is wrong is said at its field**, once somebody has left the field or sent the form, not while they still write.
  From then on check with every change, so that an error goes as soon as it is mended. Keep it in your state.
- **Sent with something wrong**, the form stays, and the first wrong field gets the focus. A text field scrolls into view by
  itself, anything else with `Scrollable.ensureVisible`.
- **While it is sent** no field can be changed, and the button can't be pressed a second time and shows that it works.
- **When sending fails** all that was written stays, and the page says what happened and what to do.
- **An answer that may be left out** says so. All the others are needed, and need no star.
- **Before somebody leaves** with something written and not sent, ask.

## In Liquid Glass

- **The fields are the rows of a `GlassListSection`**: a `GlassTextField` with `fieldStyle: GlassTextFieldStyle.plain`, and
  for anything else a `GlassListRow` with the control as its `trailing:`. What belongs together is in one section.
- **One of a few answers** is a `GlassListRow` with a `GlassMenuPicker` at its end. Where all of them should be in view, or
  none is chosen at first, they are a `GlassListSection` with a `GlassListRow` for each, `onTap:` to choose it and
  `accessory: GlassRowAccessory.checkmark` on the chosen one. A `GlassRadioGroup` has no edges of its own, so in a
  section it stands beside the line of the other rows.
- **With large text** a title breaks in two beside a wide control, as a `GlassDatePicker`. Keep the `GlassListRow`, which has
  the room and the edges: where `MediaQuery.textScalerOf(context).scale(17) > 28`, leave out its `trailing:` and give it as
  `title:` a `Column` of the title and the control, with `spacing: 8` and `CrossAxisAlignment.start`.
- **The button that sends** is the last in the bar and the only `GlassButton` with a `tint:`. Its `onPressed:` is null until
  every answer that is needed is there, as Apple does it, so an answer that may be left out has to say so,
  once: `hintText: 'Optional'` in a `GlassTextField` whose section's header names it. A field that was left empty has no
  `errorText:`; one sees that it is empty.
- **What is wrong** is the `errorText:` of a `GlassTextField`, a `GlassPasswordField` or a `GlassComboBox`. None has a
  validator, so no `Form` is needed. A control at the end of a `GlassListRow` has one too: a `GlassMenuPicker`, a
  `GlassDatePicker` and a `GlassNumberField`. The row shows the words under itself.
- **While it is sent** the `GlassButton` has a `GlassSpinner` as its `icon:`, its words stay, and its `onPressed:` is null.
  So is the `onChanged:` of each `GlassMenuPicker`; a `GlassTextField` has `enabled: false`.
- **When it is sent** the page closes, and `GlassToaster.show` says so. When it fails the page stays, and a `GlassBanner`
  over the fields says why.
- **Before somebody leaves** with something written, a `PopScope` round the page asks with `showGlassAlert`. The back button
  goes through it because it calls `Navigator.maybePop`.
- **In the test** a form is more than the page as it opens. Add a `testWidgets` to `test/screens_test.dart` that shows the
  page with `_app`, writes with `tester.enterText`, presses, waits with `rest`, and calls `_save` with a wrong answer, while
  it is sent (a `Completer` in place of the server) and after sending failed.

## One, whole

A room is booked for a day.

```dart
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

typedef Booking = ({String purpose, String email, String room, DateTime day});

/// Books a room. [onBook] sends the answers and throws when that fails.
class BookingPage extends StatefulWidget {
  const BookingPage({super.key, required this.onBook});

  final Future<void> Function(Booking booking) onBook;

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  static const rooms = ['Library', 'Garden room', 'Workshop'];

  final purpose = TextEditingController();
  final email = TextEditingController();
  final emailFocus = FocusNode();
  final today = DateTime.now();
  late DateTime day = today;
  String room = rooms.first;
  bool promised = false;

  // The address is checked once its field has been left.
  bool left = false;
  bool sending = false;
  bool failed = false;

  bool get written => purpose.text.isNotEmpty || email.text.isNotEmpty;

  bool get complete =>
      purpose.text.trim().isNotEmpty && email.text.isNotEmpty && promised;

  String? get emailError =>
      left && !RegExp(r'^\S+@\S+\.\S+$').hasMatch(email.text.trim())
      ? 'This is not an email address.'
      : null;

  @override
  void initState() {
    super.initState();
    emailFocus.addListener(() {
      if (!emailFocus.hasFocus && email.text.isNotEmpty) {
        setState(() => left = true);
      }
    });
  }

  @override
  void dispose() {
    purpose.dispose();
    email.dispose();
    emailFocus.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => left = true);
    if (emailError != null) return emailFocus.requestFocus();
    setState(() {
      sending = true;
      failed = false;
    });
    try {
      await widget.onBook((
        purpose: purpose.text.trim(),
        email: email.text.trim(),
        room: room,
        day: day,
      ));
      if (!mounted) return;
      GlassToaster.show(context, RawToast(message: '$room is booked'));
      Navigator.of(context).pop();
    } on Exception {
      if (mounted) setState(() => failed = true);
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  void _askToLeave() => showGlassAlert(
    context,
    title: 'Leave without booking?',
    message: 'What you wrote is not kept.',
    actions: [
      GlassAlertAction(label: 'Stay', cancel: true, onPressed: () {}),
      GlassAlertAction(
        label: 'Leave',
        isDestructiveAction: true,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !written,
    onPopInvokedWithResult: (left, _) {
      if (!left && !sending) _askToLeave();
    },
    child: LayoutBuilder(
      builder: (context, box) {
        final safe = MediaQuery.paddingOf(context);
        final side = math.max(0.0, (box.maxWidth - safe.horizontal - 760) / 2);
        final keyboard = MediaQuery.viewInsetsOf(context).bottom;
        return GlassBarRoom(
          bar: GlassNavigationBar(
            title: const Text('Book a room'),
            leading: [
              GlassButtonGroup(
                items: [
                  GlassBarItem.back(
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
            ],
            trailing: [
              GlassButton(
                tint: GlassScope.accentOf(context),
                icon: sending ? const GlassSpinner() : null,
                onPressed: sending || !complete ? null : _send,
                child: const Text('Book'),
              ),
            ],
          ),
          builder: (context, top) => GlassList(
            padding:
                safe.copyWith(
                  top: top,
                  bottom: math.max(safe.bottom, keyboard) + 24,
                ) +
                EdgeInsets.symmetric(horizontal: side),
            children: [
              GlassBanner(
                visible: failed,
                margin: GlassListSection.marginOf(
                  context,
                ).copyWith(top: 4, bottom: 8),
                icon: const Icon(LucideIcons.circleAlert),
                message: const Text(
                  'The room could not be booked. Your answers are still here.',
                ),
                actionLabel: const Text('Try again'),
                onAction: complete ? _send : null,
              ),
              GlassListSection(
                header: const Text('Your booking'),
                children: [
                  GlassTextField(
                    controller: purpose,
                    fieldStyle: GlassTextFieldStyle.plain,
                    semanticLabel: 'What for',
                    hintText: 'What for',
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    enabled: !sending,
                    onChanged: (_) => setState(() {}),
                  ),
                  GlassTextField(
                    controller: email,
                    focusNode: emailFocus,
                    fieldStyle: GlassTextFieldStyle.plain,
                    semanticLabel: 'Email',
                    hintText: 'Email',
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    enabled: !sending,
                    errorText: emailError,
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
              GlassListSection(
                header: const Text('Where and when'),
                children: [
                  GlassListRow(
                    title: const Text('Room'),
                    trailing: GlassMenuPicker<String>(
                      semanticLabel: 'Room',
                      value: room,
                      options: rooms,
                      onChanged: sending
                          ? null
                          : (next) => setState(() => room = next),
                    ),
                  ),
                  GlassListRow(
                    title: const Text('Day'),
                    trailing: GlassDatePicker(
                      semanticLabel: 'Day',
                      value: day,
                      firstDate: today,
                      lastDate: today.add(const Duration(days: 90)),
                      onChanged: sending
                          ? null
                          : (next) => setState(() => day = next),
                    ),
                  ),
                ],
              ),
              GlassListSection(
                children: [
                  GlassListRow(
                    title: const Text('I leave the room tidy'),
                    trailing: GlassCheckbox(
                      semanticLabel: 'I leave the room tidy',
                      value: promised,
                      onChanged: sending
                          ? null
                          : (next) => setState(() => promised = next),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ),
  );
}
```

## Check it

- [ ] Leave one answer out: the form isn't sent, and one sees which is missing.
- [ ] Write something wrong and send it: the error is at its field, and the focus is in it. Mend it: the error goes.
- [ ] Send it filled in: nothing can be pressed or written while it works.
- [ ] Let sending fail once: every answer is still there.
- [ ] With text at 200 % and the keyboard on the screen, the field that has the focus can be seen.
