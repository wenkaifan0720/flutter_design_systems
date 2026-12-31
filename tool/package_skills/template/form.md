# A form in {{name}}

For a page whose answers are sent together. A page of settings is no form: each of its controls counts at once.

- **What is wrong is said at its field**, once somebody has left the field or sent the form, not while they still write.
  From then on check with every change, so that an error goes as soon as it is mended. Keep it in your state.
- **Sent with something wrong**, the form stays, and the first wrong field gets the focus. A text field scrolls into view by
  itself, anything else with `Scrollable.ensureVisible`.
- **While it is sent** no field can be changed, and the button can't be pressed a second time and shows that it works.
- **When sending fails** all that was written stays, and the page says what happened and what to do.
- **An answer that may be left out** says so. All the others are needed, and need no star.
- **Before somebody leaves** with something written and not sent, ask.

{{form}}

## One, whole

{{whole}}

## Check it

- [ ] Leave one answer out: the form isn't sent, and one sees which is missing.
- [ ] Write something wrong and send it: the error is at its field, and the focus is in it. Mend it: the error goes.
- [ ] Send it filled in: nothing can be pressed or written while it works.
- [ ] Let sending fail once: every answer is still there.
- [ ] With text at 200 % and the keyboard on the screen, the field that has the focus can be seen.
