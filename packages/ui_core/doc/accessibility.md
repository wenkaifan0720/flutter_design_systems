# Accessibility and tap targets

Controls expose their label, value, role and available actions to assistive technology. Keyboard navigation follows the reading direction. Use a builder’s `WidgetState` values to show focus, press, selection and disabled states. Motion follows the platform’s reduced-motion preference.

A widget of your own that shows something and is no control, such as a ring at 70% or a step that is done, says so through `RawValueSemantics(label: 'Storage', value: '70%')`. It is a `Semantics` with a `value`, except on a Mac: Flutter leaves the value of such a widget out there, so it comes after the name. `testValuesHeard` of `ui_core_test` finds the widgets whose value isn't heard.

A part shows its focus as a browser's `:focus-visible` decides: after a key, not after a press or a click, until the next key. A design system's own pressable on a bare `FocusableActionDetector` shows it the same way through `RawFocusShown`, given the detector's `onFocusChange`; Flutter's highlight mode alone, which a mouse leaves traditional, keeps a ring on a row a click focused, and the detector's `onShowFocusHighlight` never comes on a touch platform once a mouse has connected before any input (Flutter reads the mode as the detector is built).

Such a pressable of your own takes a `RawPressAction` for its `ActivateIntent` and `ButtonActivateIntent`: Space or Enter presses it once, however long the key is held. Round the plus and the minus of a stepper put `RawStepButtons`, so that they go on while the key is held.

Put a `FocusTraversalGroup` with a `RawReadingOrderTraversalPolicy` round the app's pages, under the app's own `builder`, so that an app with a policy of its own keeps it. Tab then goes through a page to its end before it goes to the footer; with Flutter's own policy it goes to the footer before the fields that are scrolled away. Tab also scrolls to the control it goes to, as on a web page. For another policy, `rawFocusInView` as its `requestFocusCallback` does that: Flutter's own scrolls only in the direction of the key, so after a turn of the wheel the focus can be on a control above the view. A part with a group of its own hands on the callback of the group round it, as ui_core's do.

## Tap targets, density and spacing

A design system declares the minimum tap targets of all its controls at once, as a theme does: `RawTapTargetScope` holds
`RawTapTargets` (40 by 40 for a finger, 24 by 24 for a pointer, unless the design system says otherwise), and
`RawTapTargetPadding` lays a control out at that minimum, as Material's padded tap target size does: its visible box keeps its
size, aligned where you say (centred by default), and the room round it takes the taps and is what a screen reader
outlines and Flutter's tap-target guideline measures, so the hit area, the semantics and the layout agree. Whether a finger or a pointer
reaches the controls is `RawInput`, by platform unless the design system decides. `RawDensity` tightens a control's
visible box in steps (-4 to 4), never its target: a compact box stands in the same target, with more room round it.

The 40 by 40 default for a finger sits between WCAG 2.5.8's 24 by 24 and the platforms' own guides, 44 points on iOS
and 48 dp on Android. An app that wants a platform's size raises it for every control at once with
`RawTapTargetScope(targets: RawTapTargets.material, child: app)`, or `RawTapTargets.cupertino`.
Chips and tags smaller than the minimum tap target go in a `RawChipGroup`, which wraps them as `Wrap` does but puts its spacing
between their visible boxes, their targets taking the room between, so a row of small chips does not stand twice as far apart.

`RawSpacingScope` declares the grid a design system's spacing stands on (`RawSpacing`, 4 pt by default; a design system whose values
sit on 2 pt declares 2), read by `RawSpacing.of`.
