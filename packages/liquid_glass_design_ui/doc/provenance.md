# Provenance

Where the look's values come from, for review before a release. Not part of the API.

## Contrast

The look keeps Apple's colours, also where words in them stand out little: that is how they look on Apple's platforms. Only with
**Increase Contrast** on (`MediaQueryData.highContrast`, or the setting on macOS and in the browser) does it go further, so that every word
and icon of every part in the example's catalogue reads well. `example/test/contrast_test.dart` checks that on a phone and in a desktop
window, light and dark.

The faintest of the colours without it, as the same test finds them with `--dart-define=MORE=false` (words on glass are left out, as a
widget test does not draw glass):

| Words or mark | On | What it is | Source |
| --- | --- | --- | --- |
| #85858b | #f2f2f7 | secondary words on a grouped page (the catalogue's notes) | Apple's secondary label, 60 % of #3c3c43 |
| #8a8a8e | #ffffff | secondary words on a card: weekdays, captions, "Page 5 of 12" | Apple's secondary label |
| #838387, #848488, #828286 | #ededed–#f0f0f0 | a step to come, a key cap's words, an avatar group's "+3" | Apple's secondary label |
| #a5a5ab | #d3d3d8 | a filled text field's placeholder | Apple's placeholder, 30 % of #3c3c43 |
| #c4c4c6, #c1c1c3 | #ffffff, #fafafa | a bordered text field's placeholder | Apple's placeholder |
| #5b5b5e, #47474a, #4a4a4d | #1c1c1c, #000000, #050505 | the same placeholders in the dark | Apple's placeholder, 30 % of #ebebf5 |
| #6b6b70 | #1c1c1e | the colour picker's names in capitals over its sliders, in the dark | measured: dimmer than the secondary label |
| #a5a5ac | #3c3c3e | a key cap's words and a step to come, in the dark | Apple's secondary label |
| #0088ff | #ffffff | words in the accent: links, actions, breadcrumb, tour | Apple's system blue |
| #ffffff | #0088ff, #0091ff | white words on the accent: the page shown, my chat bubble | Apple's system blue, light and dark |
| #ffffff | the system's twelve colours | the words of a tinted `GlassButton` and a chosen `GlassChip`: faintest on yellow, then on mint, cyan, teal, green and orange. An app sets another colour with `color` | Apple's own prominent buttons, white on all twelve (tint12_l, tint12_d) |
| #0088ff, #0091ff | #e6f3ff, #153854 | a banner's action on its wash of the accent | Apple's system blue |
| #ff383c | #ffffff | red words: "Sign out", "Not sent" | Apple's system red |
| #ffffff | #ff383c, #ff4245 | the white mark on a failed message's red | Apple's system red, light and dark |
| #7f7f7f, #808080 | #ffffff | a row's subtitle: lists, tables, swipe and pull rows, a column list | measured: half of the ink |
| #757575 | #e9e9e9 | a column list's subtitle on its chosen row while another column is in use | measured: half of the ink |
| #8c8c8c, #828283 | #ffffff, #1c1c1e | the "…" between pages | measured: the ink at 45 % |
| #26733a | #bce6c7 | an avatar's initials on its soft colour | the look's own: a darker shade of the circle's hue |

### Past Apple's values with Increase Contrast on

Where words in Apple's own Increase Contrast colours are still hard to read, the look goes further. These are the look's own, not Apple's:

- Secondary and tertiary words on glass are a step of 137 levels from the glass in the light and 117 in the dark (Apple's: 132 and 108,
  106 and 83 for the tertiary): the least that reads well on light glass of any grey from 200 to 255 and on dark glass of any from 0 to 70.
- Placeholders in the light: 80 % of #3c3c43 (Apple's: 70 %).
- A row's subtitle: 70 % of the ink, and on a chosen accent row all white (white at 70 % without Increase Contrast, as Apple's).
- The "…" between pages: the ink at 65 %.
- White words on the accent (the page shown, a chosen place, a chosen column row, my chat bubble) sit on the light's tone for more contrast
  in the dark too, the system's blue's and an app's own accent's alike.
- An opaque tint under the words of a `GlassButton`, a chosen `GlassChip` or a `GlassButtonGroup` changes to the tone of its hue nearest it on
  which they read well (`strongTint`), light and dark. Apple's twelve colours get deeper so in the light too; in the dark Apple's get
  lighter under the same white words, which hardly show on yellow (tint12_l_ic, tint12_d_ic).
- The white mark on a failed message and on a badge sits on the light's darker red in the dark too.
- A segmented control's chosen segment keeps its usual fill in the dark, a little darker than Apple's.
- A banner's action goes a quarter of the way from the accent to the ink.
- An accent from one colour (`GlassAccent.from`) takes for more contrast the tone of its own hue nearest it that reads well on white in
  the light, and on black and #1C1C1E in the dark.

## Fitting words to Apple's: measure a picture

The baseline that Flutter reports is not where the letters are drawn. They are drawn on the whole point of the text's box nearest to it, on a
screen of any density: a difference of .1 in the reckoning is none or a whole point to the eye. Seen in 468 lines (six sizes from 10 to 22
points, heights from 1 to 1.6, both ways to share the leading) with Flutter 3.47 and 3.50, with and without Impeller, and in Chromium.

A line's height is a whole number of points too, so a style can ask for a little more than the line gets and place the letters by it. That is
how a Mac's 13 points on 16 (`macLineHeight`) stand on Apple's place both in Apple's font and in Roboto, which a browser shows.

Every line shares its height evenly (`TextLeadingDistribution.even`), which is where Apple's stand. One style that doesn't would move others:
Flutter keeps the layout of the same words in the same font, size and height, and gives it to both. `test/leading_test.dart` finds such a style.

## Captures behind the measurements

The numbers in the comments under `lib/` were read off our own captures: stills, frames read with `XCUIElement.frame`, and films of
SwiftUI and UIKit parts in test apps that use public APIs only, on the iOS and iPadOS 27.2 simulators and on macOS, and screenshots of
Apple's own apps where a row names one: Messages, Passwords and Files in the simulator (`app_`), Mail and VoiceOver Utility on a Mac. No capture is in the
repository. The comments give the numbers and say they are Apple's; this list names the captures
they came from, by file and by the declaration the comment stands over or in. A suffix names the setting: `_l` and `_d` light and
dark, `_ic` Increase Contrast, `_rt` Reduce Transparency, `_ar` and `_rtl` right to left, `_big` and `_ax` larger text, `_L` and `_P` an
iPad on its side and upright, `_m` and `.mov` a film. The system's colours (r20_colors, sys_colors2) were read through UIColor's public colours and traits on the same
simulator.

### alert.dart

| Declaration | Captures |
| --- | --- |
| (the file as a whole) | b_alert, b_alert_ic, b_alert_rt, b_alert_rtic, b_alert_frames, b_alert_m |
| `_red` | a0, c2, alert_w, d_alert_l, d_alert_d, d_confirm_l, d_confirm_d; r20_colors (the system red) |
| `_redFill` | a0, c2 |
| `glassDimLight` | a0_flat_l, a0_flat_d, a0_photo_d, c0_bottom_photo_d, b_alert, b_ctx |
| `glassAlertShape` | a0_flat_l, c0_bottom_flat_d |
| `_Answer` | b_alert_m, b_alert_big, b_alert_ax5, alert_plain_pref_l, alert_plain_pref_d, alert_plain_nopref_l, alert_plain_nopref_d |
| `GlassAlertAction.isDefaultAction` | alert_plain_pref_l, alert_plain_pref_d, l13_pref_open, l13_pref_after_return (macOS) |
| `_lines` | a5_flat_l, b_alert_big, b_alert_ax5 |
| `_answerStyle` | b_alert, a0, a2, b_alert_big, b_alert_ar |
| `_room` | b_alert_big, b_alert_ax5, a2, a4, a5, a6 |
| `_apart` | b_alert_big, a0, a2, a6, a4, b_alert_ax5 |
| `_dialogRoom` | b_alert_big, c0, c2, b_alert_ax5 |
| `GlassAlert` | b_alert_frames, a3 |
| `GlassAlert._stack` | a2, a6 |
| `GlassAlert.build` | b_alert_ax5, a6, a5, b_alert_keys, a1, b_alert_big, a0, a2 |
| `showGlassAlert` | b_alert_m |
| `route` | b_alert_m |
| `_comes` | b_alert_m |
| `GlassConfirmationDialog` | b_alert_frames, c0, c1, c2 |
| `GlassConfirmationDialog.build` | b_alert_ax5, c2, b_alert_big, c0 |

### animated_rows.dart

| Declaration | Captures |
| --- | --- |
| `GlassAnimatedRows` | parts_kitrows (rows of a `UICollectionView` list added, deleted and moved), parts_rows (the same in a SwiftUI `List`) |

### app.dart

| Declaration | Captures |
| --- | --- |
| `GlassScrollBehavior.buildScrollbar` | scroll_l, scroll_d, scroll5_l |
| `GlassBouncingScrollPhysics._plain` | r5, td_top_l, td_bot_l, r4, plain_l |
| `GlassBouncingScrollPhysics._quick` | b4_m, b5_rfphone, b5_frpad, b5_rfL |
| `GlassPageRoute` | k_swipe |
| `GlassPageRoute._swipeable` | k_swipe; its `maxFlingVelocity` lets through the thrown page, which leaves at about 9,300 points a second there |
| `GlassPageRoute._dragEnd` | iOS 27.2 simulator, the touch probe's backs4, backs5, backspeed, backspeed2 and padquick, 45 pulls on 31 December 2026: let go at rest a page goes from 200 points on; pulled by 100 points it comes back at 400 to 700 points a second and goes at 850 and 1,000, on an iPhone and an iPad alike |
| `GlassHost.build`, the system bars' style | native_ios_phone/00_today_light, 01_today_dark (the phone in the page's own mode; in the other one iOS draws the signs as the app says, so it is told); native_android_phone/00_today_light (Android's white icons on a light page without one) |

### background_extension.dart

| Declaration | Captures |
| --- | --- |
| `_perPoint` (the blur grows 0.11 of a point a point out) | b6_1224 x_fx, x_narrow, x_insp, x_rtl, x_dark |
| `_sigmas` (sharp at the edge, up to 10 at 90 points out, then 10) | b6_1224 x_fx, x_narrow |
| the mirror about the picture's edge, one to one, not dimmed | b6_1224 x_fx, x_nofx, x_dark |
| past a narrow picture its far edge goes on | b6_1224 x_narrow |
| words over the picture stay out of the copy, words in it come along | b6_1224 x_words, x_inwords |
| `_plain` (without the page's pictures: one blur, the ramp's middle) | the package's own |

### bar.dart

| Declaration | Captures |
| --- | --- |
| `GlassBarPlace` | b_bars, b_frames, b_press; `beside` for words that share their glass too ("Edit" and "Select": 13 and 12 from its ends to their ink, 32 between; at an iPhone's foot 15 and 14, 32), `words` for words alone ("Done" 18): s_wordphone, s_wordpad |
| `_between` | b_frames |
| `_mostText` | b_frames, nav2_big, tool2_big |
| `_GlassButtonGroupState._darker` | f_ot, f_bt |
| `_GlassButtonGroupState.build` | nav2_off, b_set_ic, nav2_flat_d |
| `_ButtonState.held` | b_press |
| `_ButtonState.build` | b_bars, nav1_off, nav2_off, tool0_off, nav4, hover_all, tb_lone, tb_group, pad_nav_lone, pad_nav_group, pad_toolbar |
| `SplitBarScope` | b_bars, nav1 |
| `GlassNavigationBar.largeHeight` | b_frames, nav0 |
| `GlassNavigationBar.bareTop` | tm_land |
| `_GlassNavigationBarState._narrow` | t11, t13, tmini (l_proj, l_today, l_wide and upright) |
| `GlassNavigationBar.lineHeight` | u1_detail_hid_l |
| `GlassBarItem.sidebar` | u4a_hide (pushed) |
| `GlassBarItem.menu` | u2a_p11 |
| `GlassBarItem.selected`, `_ButtonState._mark`, `_heldSign`, `_heldLift`, `_groupWords`, `_wordsMark` | s_togphone, s_togpad; our own window on macOS 27.3, light and dark, 24 December 2026 |
| `StripMark` | u2b_mini2, u2b_p11 |
| `StripWords` | sb1222_l.mov, sb1222_d.mov, sb3_l.mov |
| `_Pages`, `_PageChevron` | Apple's: strip_1224, a TabView with `.sidebarAdaptable` on an iPad Pro 11-inch (M5) and an iPad mini, iOS 27.2 (24B8117), upright and turned, light and dark, right to left, six to eleven tabs: the tabs between the chevrons within the window less 300 and 600 at most (fit at 744: 425, not 479; at 834: 497.5, not 540.5; at 1133 and 1210: 587, not 615.5); the next page from the first tab left out, the last one filled back from the end; the chevrons 26.5 wide, 4 from their neighbour, their stroke 9 by 15 with its middle 9 from the inner side, Next Page at the left right to left; the page turned by a spring damped critically at 25.6 a second (46 % at 50 ms, 80 % at 117, 96 % at 183), the names at the ends narrowing and fading. The chosen tab's mark is gone from the first moving frame (82 ms after the press; whole at 75), its name still in the accent as it goes; the names coming in are cut where the magnifier's place begins; a press anywhere from the chevron to its neighbour turns the page. Narrower than 600 (where an iPad has its bar along the bottom instead): pages within the strip's own room, ours. Show Sidebar's symbol on the strip 19.5 by 15.5, the magnifier 16.5 across with a ring of 13.5 and a line of 1.75 (our `_LensGlyph` line .089 of its 19.6) |
| `_SearchPlace` | strip_1224: 48.5 wide, the magnifier 16.5 square in its middle (ring 13.5, line 1.75), in the accent while chosen; chosen, it keeps the page shown |
| `GlassSidebar.header` | Apple's: b6_1224 a_header, `tabViewSidebarHeader` with a title2 bold Text: its words, as the section headings', 36 in from the sidebar's edge and 16 into the places' capsules (ink 17), 8 under its top, 26.5 high, its baseline 14 above the first capsule; the first place 26.5 lower than without it. With a Mac's sizes 17: ours, no capture |
| `_GlassNavigationBarState._soft` | b_bars, nav1, b_set_ic |
| `_GlassNavigationBarState._small`, `_largeRoom`, `_comes`, `_goes` | b_motion2, s_large, s_large_back; a page under a large title drawn slowly up and down by a finger, twice (iOS 27.2, own app, iPhone 17 Pro): the titles change places at 52.0 points both ways, the large one is gone in .16 s and back in .17, the small one .02 to .98 in .3 s and .98 to .1 in .37 |
| `_GlassNavigationBarState` | sp3_L_all |
| `_GlassNavigationBarState.build` | b5_l, sp2_L_all, in_L, sp2_P, b_photo_ic, nav1_photo, tool3_photo, b4_m |
| `_GlassNavigationBarState.build`, an iPad's top | i11_bars_inline, i11_bars_large, i11_bars_inline_hide, i11_bars_large_hide (iPad Pro 11-inch M5); ia16_bars_inline, ia16_bars_large, ia16_bars_inline_hide (iPad A16) |
| `GlassBarStatus` | b_frames, tool2; in the middle of the bar, 201 of 402 and 417 of 834 with 112 of buttons before it and 75 after: s_footphone/fl2, s_footpad/pl2 |
| `GlassToolbar.build`, `glassToolbarFoot` | b_frames, tool0, tool3, b_photo_rt, tool3_photo, b_photo_ic |
| `_Keys.icon`, `_Keys.room`, `_IconRoom` | grow/s_footpad/pl0, pl5, pl7 and s_footphone/fl0: Apple's symbols against the same signs of `cupertino_icons` at 24, nine of them, are 1.05 to 1.09 times as large (a bin 24 high for 22, a folder 19.5 for 18.3, a share sign 24 for 22.3). At 26 they agree within half a point. Their middles stand 55 to 59 apart, with the sign's own width; ours 56, in a room of 24 with 8 beside it. Apple's button is as wide as its symbol's own box and 14 at the top, 16 at the foot, never narrower than 36 and 38 (rest3 on an iPhone Air, iOS 27.2: a pin 20 wide in 38, a pencil 27 wide in 43.3); so is ours for a sign of any width |
| `GlassToolbar.build`, `glassToolbarFoot`, `_Keys.of` on an iPad | grow/s_footpad (iPad Pro 11-inch, iPadOS 27.2, light, dark, right to left, accessibility2): every pane 44 high, 10 from the sides, on the edge of the safe area of 20, 12 between two; buttons where the top bar's are; ··· on a circle of 44; segments 48 high round the same line (1144.5 to 1192.5 beside panes from 1146 to 1190), all of it for a finger, which is ours. Over the keyboard, grow/s_keyspad: 44 high on the keyboard's top, 20 from the sides. 10 from the foot where there is no safe area: ours |

### button.dart

| Declaration | Captures |
| --- | --- |
| `_GlassButtonState._darker` | f_ot |
| `_GlassButtonState._faded` for the page's accent: a mid grey with .03 of its hue, at .25 in the dark and .23 in the light | rest10 on an iPhone Air (iOS 27.2 simulator): SwiftUI's `.glassProminent` that is off, at its foot, away from the light of a coloured button beside it: 54, 56, 57 over black and 223, 223.5, 224 over white; over a photograph as light as plain glass in the dark |
| `_GlassButtonState._content` | t_badgebar |
| `_GlassButtonState._bordered` | bordered, bordered_held2 (iOS 27.2); SwiftUI's and AppKit's buttons drawn offscreen (macOS 27.3) |
| `_Platter` | hover_all, tb_lone |

### charts.dart

| Declaration | Captures |
| --- | --- |
| `_grid` | d_bar, d_line, d_spark, d_scroll, d_edge, d_donut, d_scatter, d_heat, d_edge2, d1, d_\*_pickglass, d1_ic |
| `_bodies` | d1, d_bar, d_bar_big, d2, d_bar_n2, d_bar_n5 |
| `_strips` | d2 |
| `_holdFor` | rec_d |
| `_strip` | d1, d_bar, d_bar_big, d2, d_bar_n2, n4 |
| (the file as a whole) | d1, d2, d_donut_n4, d_donut_n5 |
| `_ChartState._holdAt` | rec_d |
| `_ChartState` | d1, d_spark |
| `_ChartState.build` | d1, d_edge, d_line, d_scroll, d_scatter |
| `_Plot.build` | d1, d_line_pick |
| `_text` | d1, d_bar_big, d2, d_bar_n4, d_bar_n5, d_line_n5 |
| `_dashes` | d1, d_line |
| `_GridPainter.paint` | d1, d_bar, d_scroll, d_scatter |
| `_MarksPainter._points` | d1, d_scatter |
| `_MarksPainter._bars` | d1, d_bar |
| `_MarksPainter._symbol` | d1, d_line |
| `_most` | d4, d_edge2, d1, d_heat |
| `_holding` | rec_d |
| `_legendStep` | d2, d_donut_n4, d_donut_n5 |
| `_legendRoom` | d1, d_donut, d2, d_donut_n2 |
| `_pointPath` | d4, d_pal_pt |
| `_oklab` | d1, d_heat |
| `_heatFade` | d1, d_heat, d1_ic |
| `_sectorPath` | d1, d_donut |
| `_GlassPieChartState.build` | d4, d_edge2 |
| `_PiePainter` | d1, d_donut |
| `_PiePainter.paint` | d4, d_edge2 |
| `_GlassHeatmapState.build` | d1, d_heat, d4, d_edge2, d_heat_big, d2, d_heat_n5 |
| `_HeatPainter._shade` | d4, d_edge2 |
| `_HeatPainter.paint` | the column names and the scale: d1, d_heat, d4, d_edge2. Ours on purpose, unlike the default of Swift Charts, which puts each row's name on the row's line and over its first cell: the rows' names in a column of their own that ends 8 before the grid, cells .9 of their place and in its middle, no lines between them, a ring round the picked one; and where the key's names would touch, fewer of them, evenly, always with both ends |

### chat.dart

| Declaration | Captures |
| --- | --- |
| `_second` | sys_colors2 (the secondary label colour) |
| `_red`, `_redUnderWhite` | r20_colors (the system red) |
| `_theirs` | sys_colors2 (the secondary system fill laid on white or black) |

### check_mark.dart

| Declaration | Captures |
| --- | --- |
| `CheckMarkPainter` | t_list_page_light (the chosen row's checkmark: 14.3 pt square beside 17-point words) |

### choice.dart

| Declaration | Captures |
| --- | --- |
| `GlassChoice._segments` | sp_seg2 |
| `_GlassChoiceState._go` | u4_ipad_rec, u4_iph_rec |

What a Mac lays under a pointer on a place of a segmented control was measured too (hover_all, tb_seg) and is left out on purpose, on every
platform: the chosen place is a pill that moves between the places, and a second mark beside it reads as a second choice.

### desk_menu.dart

| Declaration | Captures |
| --- | --- |
| `_row` | mac_b, m_hover_l, m_sub_l, m_file_l, mac_b2, m_hover_d, p_sort: the measures only |

The m_ captures hold a menu's window alone, without what lies behind it: its panel is (32, 32, 32) in all of them, light and dark, which no
menu shows on a screen. Its measures were read from them, its material was not.

### counter.dart

| Declaration | Captures |
| --- | --- |
| `GlassCounter.stagger` | parts_count: three digits of 64 points set out 80 and 165 ms after the first |
| `GlassCounter._width` | parts_swap: the spring of the width beside a word that changes |
| `_Rolled` | parts_count: 1298 to 1299, 1299 to 1300, 1300 to 1298 at 64 points, both digits fitted in every frame |

### dim.dart

| Declaration | Captures |
| --- | --- |
| `Tinted` | r7tint, l_confirm, l_popover, d_confirm, d_popover; tint_alert (l/d_page, l/d_list, l/d_more, l/d_strip) |
| `_onGlass` | r7tint, pad_l/d_alert, pad_l/d_popover |
| `Presented` | tint_alert (l/d_sheet, l/d 2 to 4, l/d_pop) |
| `greyed` | r7tint, tint_alert |
| `_Greying` | tint_time |
| `_TintFadeState._t` | r7tint, phone_l_confirm, phone_l_alert, phone_d_alert |

### edit_menu.dart

| Declaration | Captures |
| --- | --- |
| `GlassEditMenuItem` | b_edit2 |
| `GlassEditMenu` | b_edit_m |
| `_comeWait` | b_edit_md |
| `_off` | b_edit |
| `_seam` | b_edit, e0, b_hold_ic, b_hold_rt |
| `_title` | b_edit2, e7 |
| `_down` | b_edit2, e5, e6 |
| `_collapse` | b_edit_m, b_edit_md |
| `_sideNear` | b_edit_md |
| `_GlassEditMenuState._menu` | b_edit2, e0_more |
| `_Stand` | b_edit, e0_more |
| `_Ghost` | b_edit_m, b_edit_md |
| `_GhostViewState.build` | b_edit_md |
| `_Entry` | b_edit, e0 |
| `_Chevron.build` | b_hold_big |
| `_Cell` | b_edit, e0_more |
| `_deskRows`, `_deskGroupOf` | mac_edit |

### enter.dart

| Constant | Seen in |
| --- | --- |
| `enter` | keys_alert (fields, k7 to k11): no field takes the keyboard by itself |

### fields.dart

| Declaration | Captures |
| --- | --- |
| `GlassTextFieldStyle` | stint3, f_light |
| `_darker` | t_alert |
| `_paperOff` | t_fields |
| `_GlassTextFieldState.build` | t_fields, tw_sizes |
| `_GlassSearchFieldState.build` | ip_tasks, tw_ssenv, tw_sysbig |
| `step_pane.dart`'s `_held` | rec_tic, tw_ic |
| `step_pane.dart`'s `_pace`, `_fast`, `_slow` | stepB (held for 4 s, filmed) |
| `_HoldRecognizer` and its deadline | menuB (drags after .01, .1, .2 and .4 s at rest), stepB, stepE (presses, and drags along, off and across the stepper, filmed) |
| `_GlassStepperState.build` | cf_c |
| `GlassNumberField` | p_numf_light, p_numf_dark, p_numf_focus_light, pad_numf_light, pad_numf_dark (a field and a stepper side by side in a form, the number at the field's end), mac/m_number_light, mac/m_number_dark (AppKit's field with its stepper beside it, drawn off screen) |
| `_knob` | b_edit, e0_word_l, e0_word_d |
| `_knobs` | e0_ar_l |
| `GlassControlSize` | mac_c |
| `_paletteComes` | b_alert_m |
| `_Settles` | b_alert_m |

### float.dart

| Declaration | Captures |
| --- | --- |
| `GlassContextMenu` | b_ctx, c0, c7, c8, b_hold_big, c2 |
| `_wait` | b_hold_m |
| `_Grow` | b_hold_m |
| `_GlassContextMenuState._stage` | b_hold_m |
| `menuRed` | b_ctx, menu_w, menu_k, d_menu_l, d_menu_d; r20_colors (the system red) |
| `_gap` | b_ctx, c0, c3, c4, c6, b_hold_big |
| `tallestMenu` | b_long (a phone 956 high), menu24_phone (874), menuP (an iPad 1,210 high) |
| `_LiftedState._menu` | b_long |
| `_LiftedState.build` | c6_sub |
| `_LiftedState._wideMenu` | ctx_sub, ctx_pad, ctx_pad_ax |
| `_Place.performLayout` | b_long; ctx_sub, ctx_long, ctx_land (an iPad) |
| `MenuRow` | b_ctx, b_edit |
| `MenuLine` | b_ctx; an iPad's: ctx_sub, ctx_pad_ax, side_pad |
| `menuWidth` | b_ctx, b_edit |
| `_GlassSplitButtonState.build` | hover_all, tb_group, pad_toolbar |

### hover.dart

| Declaration | Captures |
| --- | --- |
| `presentsAsDesktop` | hover_all, tb_lone, tb_group |
| `pointed` | tb_lone |
| `shadeOver` | mac_press: a blue glass button on a page and one in a toolbar, before and under the pointer |

An iPad's pointer hover was measured too (pad_nav_lone, pad_nav_group_lp, pad_nav_group_d, pad_tabs, pad_seg) and is left out: on an
iPad, as on an iPhone, nothing marks a part before a press.

### key_cap.dart

| Declaration | Captures |
| --- | --- |
| `_second` | sys_colors2 (the secondary label colour) |

### keyboard_toolbar.dart

| Declaration | Captures |
| --- | --- |
| `GlassKeyboardToolbar` | b7_1224: k2_base (the ride up and down, from field to field), k2_long, k2_sheet, k2_search, k2_swipe, k2_bottom, k2_tab, k2_xxxl; k_\* (12-23, the row's sizes) |
| `_GlassKeyboardToolbarState.build` (on its side) | b7_1224: k2_land |
| `KeyboardRowScope` | b7_1224: k2_base, k2_land |

### laws.dart

| Declaration | Captures |
| --- | --- |
| `GlassLaws._column` | b5_ramp |

### link.dart

| Declaration | Captures |
| --- | --- |
| `_second` | sys_colors2 (the secondary label colour) |

### lists.dart

| Declaration | Captures |
| --- | --- |
| `_card` | t_list (tw_l / tw_l_sizes) |
| `_paragraph` | tw_c8, t_empty_big_light, t_empty_ax5_light |
| `_Title3` | tw_c8, t_empty_big_light, t_empty_ax5_light |
| `RowEnd` | stint3, m_row_ax2 |
| `_CardState` | l_del, l_ins, l_tapdel, l_rm |
| `_GlassListRowState._changed` | rec_l |
| `_Row.build` | tw_c8, t_badge, proj11, proj11b, kit, app_MobileSMS_light, app_MobileSMS_dark |
| `_Picture` | proj11, t11, t13, tmini (l_wide, p_wide) |
| `_CardState.rule` | proj11, proj11b |
| `GlassDisclosure._stiffness` | rec_l2 |
| `GlassTable.build` | t_empty_ax5_light |
| `_TableTitleState._back` | rec_t2, rec_t2_rm |
| `GlassBadge.build` | tw_c8 |
| `GlassEmptyState.build` | tw_c8, t_empty, t_emptysearch |
| `GlassEmptyState._iconGap` | tw_c8, t_empty, t_emptysearch |
| `_PushOut` | tw_c8, t_empty_big_light |
| `_Magnifier` | tw_c8, t_emptysearch |

### menu.dart

| Declaration | Captures |
| --- | --- |
| `_GlassMenuState._unfold` | app_Passwords_menul_then, app_Passwords_menud_then (the menu's frames), stint3, m4_\* |
| `_MenuScroll` | menu24_phone, menuL, menuP (24 rows, a picker of 24, and 10 rows), menuB, menuD (a finger that chooses) |
| `GlassMenuItem.subtitle` | u2sub_iph, u2sub_mini, u2c_mini, u2c_badge13 |

### menu_bar.dart

| Declaration | Captures |
| --- | --- |
| `_high` | mac_b, m_file, m_photo, m_edit, m_window, wins.json |

### menu_panels.dart

| Declaration | Captures |
| --- | --- |
| `MenuPanels._row` | stint3, m4_\*, m_alone_ax5, app_Passwords_ax\*, app_DocumentsApp_ax3 |
| `menuInk` | b_ctx, b_hold_ic, c0 |
| `largeWords`, `menuWidthOn` | app_Passwords_xxxl, app_Passwords_ax5, app_DocumentsApp_ax3, submenu_pad, ctx_sub, ctx_pad_ax |

### menu_picker.dart

| Declaration | Captures |
| --- | --- |
| `_labelInk` | r3, sd_l, sd_d |
| `GlassMenuPicker.build` | tm_pick_mid, tm_alone_mid, m4_row_\*, m_row_ax2 |

### nav.dart

| Declaration | Captures |
| --- | --- |
| `_wide` | b4, s2_open, s4_lead, s7_two_open, b4_m, b4_big |
| `_round` | b4_m |
| `_cardOut` | swipe7 |
| `_follow` | b4_m |
| `_slide` | b4_m |
| `_leave` | b4_m |
| `_outOfSight` | b4_m |
| `_openRows` | swipe7 |
| `_GlassSwipeRowState.build` | b4_big, b4_l, s1_part_down |
| `_ActionState._update` | b4_m |
| `_ActionState.build` | b4_m |
| `_ActionState._drawn` | b4_m |
| `_dot` | b4x_l, b4x_d, b4_l, b4_m |
| `_shift` | d0_auto30_blue |
| `_gapToSpinner` | b4_l, r1_pull40/90/150, b4_m, rf_short, rf_go |
| `_RefreshPainter._revealed` | r1_pull90, r1_pull150 |
| `_sideWide` | b5_l, b5_d, sp2_L_photo, sp3_L_all, tb_P_side, sp2_L_all, sp2_L_pressed |
| `_SideRows` | b5_big, b5_ax5 |
| `_deskRows`, `_deskWide` | Apple's: a screenshot of Mail on a Mac (macOS 27, two pixels a point, 2026-12-21): a place 32 high, no gap, the chosen one 10 in from both sides with a corner of 8.5; words of 13, medium, the chosen place's semibold, 37.5 into it; icons 17 to 18 high, their middle 19 into it; a heading 32 high, its words of 11, semibold, 8 in, their middle 22 down. Mail's sidebar is 200 wide; ours is 220 |
| `_deskIdle` | The same screenshot, dark: the chosen place 67 on a sidebar of 38. In light mode `_sideIdle`'s |
| `_sideAt` | b5_l, b5_big, b5_ax5 |
| `_tabsWide` | sb_l, s3_rest, s4_\*, app_Passwords_menul_then, app_Passwords_menud_then (the head's frames) |
| `_listWide` | sp3_L_all, sp3_P_open |
| `_inspectorWide` | in_L, in_P |
| `_shade` | sp2_L_all_l, in_L_l, sp3_L_all_d, sp2_L_photo_plain, b5_ic, b5_rt, b5_ramp |
| `GlassSidebar.build` | kf1, kf4, kv_keys, kv_tap, kg_tap, b5_big |
| `_Arrows` | s3_kd1, s4_kd1_d, kf1, s3_kret |
| `_SidebarRowState.build` | act_list, sp2_L_all_l, sp3_L_all_d, hover_all, kf1, kg_tap, kj_tap, kf3, s3_kd1, r7tint, pad_l/d_alert, pad_l/d_popover, b5_ax5 |
| `_TopBarGlyph` | s3_rest |
| `ColumnRows.pad` (bar.dart), `_listPad` | sp3_L_all, act_list, act_back |
| `ColumnRows.desktop` (bar.dart) | the chosen row's inset and corner: as `_deskRows`; its words 12 into the fill: ours, the list's words being larger than the sidebar's |
| `_sideIdle` | act_list, act_back |
| `accentTone`, `accentUnderWhite` (glass.dart) | act_back_ic |
| `_vibrantLight` | b5_ramp |
| `_ColumnRowState.build` | sp3_P_open, app_MobileSMS_light, app_MobileSMS_dark |
| `_SideHead` | mf_DocumentsApp |
| `_columnsMove` | b5_mL, b5_mP |
| `_GlassSplitViewState._pageKey` | kf1, kv_keys |
| `_GlassSplitViewState.build` | act_list, act_back, act_two, sb_l, r7tint, sp2_L_photo, sp3_L_photo, sp3_L_all_d |
| `_GlassSplitViewState._stacked` | splitc_l, splitc_d, r20_splitfilm_l, r20_splitfilm_d (iPhone) |
| `_deskMove`, `_GlassSplitViewState._slideOut`, `SidebarToggle` (bar.dart): a tab view's sidebar and a plain one alike | Apple's: an NSSplitViewController's sidebar on macOS 27.3, 220 wide in a window of 1,200 by 700, toggled by a timer of the app's own and filmed from the app's own views 120 times a second, 12 whole ways and 4 turned round, light and dark: it slides out past the window's leading edge at its full size, no fade, no change of size or corners; the page's leading edge on its trailing edge in every frame, the page laid out at each; .25 s, ease in and out (cubic .42, 0, .58, 1), from the next frame; the button stands still, open and closed, the pane going under it; turned round, from where it is, a full .25 s for what is left from rest. Ours: turned round while closing it goes back from where it is too (the Mac's pane jumps to its open place) | mac_sidebar.md, mac_sidebar_light.png, mac_sidebar_dark.png |
| `_overWide`, `_overOpen`, `_overClose`, `_GlassSplitViewState._overAt` | u2b_mini, u2b_mini_dark, u2b_mini2, u2b_p11; the opening and closing from the strip: sb1222_l.mov and sb1222_d.mov (iPad Pro 11-inch upright, 834 wide, three takes each, a frame every 8 ms), sb3_l.mov (iPad Pro 13-inch upright, 1032 wide) |
| `_StackedSidebarState.build` | splitc_l, splitc_icons_l, splitc_icons_d, r20_splitfilm_l, r20_splitfilm_d (iPhone) |
| `_GlassInspectorState.build` | in_L, in_P |

### on_glass.dart

| Declaration | Captures |
| --- | --- |
| `OnGlass.card` | b5, in_L |
| `OnSheet` | r3, sd_large, sd_l, sd_d |
| `OnSheet.tint` | sd_l; sheet8 and sg of 26 December: the sheet at half its height over white, black, three greys and a meadow, light and dark: the card 15 levels from the glass over each |
| `OnSheet.rule` | p_librarysheet_l, p_librarysheet_d (iPhone 17 Pro, iOS 27.2 24B8117): a grouped sheet short of its full height; sg of 26 December (iPhone Air): the line 21 darker than the card over white and 14 over black in the light; in the dark 12 to 32 lighter, less the lighter the card |
| `OnSheet.line` | sg of 26 December: the sheet at its full height, 232 on white; 64, 64, 67 on 44, 44, 46 |
| `OnSheet.glassOf` | sg of 26 December: a row's value 102 levels darker than the card in the light and 77 lighter in the dark over every ground, its chevron 76 and 51; a subtitle and a badge half the ink; headers and footers the page's greys at both heights |

### pickers.dart

| Declaration | Captures |
| --- | --- |
| `_ink` | t_calendar, t_wheels, t_datewheel |
| `_wheelOff` | tw_c5, tw_c6 |
| `GlassCalendar` | tw_c6p, place_d_220_478 |
| `_popWidth` | tw_p_open, both_date_open_light |
| `_popTimeWidth` | tw_p_open, time_open_light |
| `_dayStart` | tw_c5_apple, tw_c5s_apple |
| `_pageCurve` | rec_p, rec_p_rm |
| `_fadeTime` | rec_p, rec_p_rm |
| `_GlassCalendarState.build` | tw_p, t_calendar_time_light |
| `_GlassCalendarState._month` | tw_c6p, place_d_220_478, tw_c6, month_big_light, r3_cal_l, r3_cal_d, r3_cal0_l, r3_cal0_d, tw_c6ar, place_d_rtl_370_120, tw_p_open, month_light |
| `_GlassCalendarState._named`, `_GlassCalendarState._name` | ours: the rows with a check beside the days and the chips over them; the check is `CheckMarkPainter`'s, the words the size of the month's |
| `_Wheels.build` | tw_c5, t_datewheel, tw_p_open |
| `_Wheels._gap`, `_Wheels._spots` | wheel_\* |
| `GlassPicker.build` | tw_c5 |
| `GlassDateWheel` | tw_c6p, place_t_370_120 |
| `GlassDateWheel.build` | tw_c9w |
| `GlassDateWheel._wheels`, each column's `pad`, `at` and `round` | wheel_\* (date, time and both in 14 locales); a month first right to left, and the calendar's month and year: month_light, month_rtl_light; tw_p_open, tw_c6, both_time_open |
| `_partsOf`, `_dateParts`, `_dayMark`, `_hours24` | wheel_\* |
| `_capsuleFill` | tw_p, t_dates |
| `_held`, `_heldTime` | four_light, four_dark: pressed with a finger and with a pointer, a fifth is left in light and two fifths in dark; the way there within .02 of a critically damped spring of 14.3 a second |
| `_compactFeel` | rec_c6 (its step open_c), picker_l, picker3_l |
| `_ownWay` | tw_p, t_dates_rtl_light |
| `_GlassDatePickerState` | tw_c6p, tw_p_open, rec_c6, tw_c6ar, picker_l, picker4_l |
| `_GlassDatePickerState.build` | tw_p, t_dates, stint3, f_light_2, f_big_2, tw_c6c_pad, date_pad_light, f_light |
| `_hues` | tw_p, t_dates_light |
| `_edge` | no measurement: Apple draws no edge in colour_dark3, where its picker stands on glass; ours also stands on a page, so a colour less than .3 from it in every channel gets a line of up to .3 black or white |
| `_WellPainter` | tw_p, t_dates, tw_c6c_pad, col_pad_dark |
| `_grid` | tw_c6p, place_c_370_120_light, tw_c6e, col_grid_dark |
| `_hueStops` | tw_c6e, col_spec_light |
| `_spectrumOf` | tw_c6e, col_spec_light |
| `_fieldFill` | tw_c6e, col_slid, col_grid_dark |
| `_plusFill` | tw_c6e, col_slid_light, col_grid_dark |
| `_capsInk` | tw_c6e, col_slid |
| `_CheckerPainter` | tw_c6e, col_grid_dark, tw_c6c_pad, col_pad_dark |
| `_KnobPainter` | tw_c6k, k_dark, tw_c6r, k_light |
| `GlassColorPicker` | tw_c6c_pad, col_pad_dark |
| `_GlassColorPickerState.build` | tw_c6e, col_slid_light, tw_c6c_pad, col_pad_dark, place_c_370_120_light, col_grid_dark, col_grid_light, tw_c6p |
| `_ChosenPainter` | tw_c6e, col_op_light |
| `_GlassColorWellState.build` | tw_c6c_pad, col_pad_dark |
| `_EyedropperPainter` | tw_c6e, col_grid_light |

### popover.dart

| Declaration | Captures |
| --- | --- |
| `GlassPopover.greysTint` | l28_rest, l28_open, l28_closed (macOS) |
| `_GlassPopoverState._stays` | keys_alert (k3, k4) |

### press_reach.dart

| Declaration | Captures |
| --- | --- |
| `buttonReach` | p7: SwiftUI's `.glass` and plain buttons, UIKit's `.glass()` and `.plain()`, let go 70 to 76 points past the edge, across and up and down |
| `rowReach` | p7: SwiftUI's List and UITableView rows, scrolling off, let go 0 to 2 points past the edge |
| `barReach` | barreach: SwiftUI's toolbar button lets go 20 to 25 points past its circle, UIKit's bar button item 25 to 30, below and beside |

### progress.dart

| Declaration | Captures |
| --- | --- |
| `_ink` | t_progress, t_gauge |
| `_second` | t_progress |
| `_thin` | t_progress |
| `_thick` | t_gauge |
| `_ringTrack` | t_gauge |
| `_block` | t_skeleton |
| `_lead` | t_progress |
| `_tint` | t_gauge |
| `_line` | t_fields, t_gauge |
| `_GlassProgressBarState.didUpdateWidget` | rec_p, rec_rm |
| `_GlassProgressBarState.build` | t_progress |
| `_Along` | t_progress, t_gauge |
| `_texts` | t_progress |
| `_GlassSpinnerState.initState` | rec_p |
| `_GlassSpinnerState.build` | t_progress |
| `_SpokesPainter.paint` | t_progress |
| `_spring` | gauge_spring |
| `_GlassGaugeState.build` | t_gauge |
| `_GlassGaugeState._ring` | t_gauge |
| `_MarkedBarPainter` | t_gauge |
| `_RingPainter` | t_gauge |
| `_RenderRedact._capitals` | t_skeleton |

### scroll_edge.dart

| Declaration | Captures |
| --- | --- |
| `GlassScrollEdge` | stint3, e_tab, e_bot, l_tab, b_edge2, b_photo_rt, tool3_photo, b_photo_ic, nav1_photo |
| `GlassScrollEdge.build` | b_photo_rt, stint3, e_tab_\*, f_light_2, f_dark_2 |

### segments.dart

| Declaration | Captures |
| --- | --- |
| `_GlassSegmentedControlState._trough` | sys_colors2 (the tertiary system fill) |
| `GlassSegmentedControl` on a page: letters .22 closer than the system font's own spacing at 13 points | rest4 on an iPhone Air (iOS 27.2 simulator): "Day", "Week" and "Month" letter by letter |
| `macTrough`, `macLine`, `macLineEdge` (tones.dart), `_GlassSegmentedControlState._macFill`, `_macBarFill`, `_Look.mac`, `_Look.macBar` | segments_mac (our own window on macOS 27.3, 24 December 2026, light and dark) |
| `_Look.bar` | segbar, segpad (an iPhone 17 Pro and an iPad Pro 11 inch, iOS 27.2: white, black and coloured squares, tapped, held and dragged) |

### sheet.dart

| Declaration | Captures |
| --- | --- |
| `SheetMotion` | o_large, i_kb |
| `SheetMotion._ground`, `_groundThrown` | r3, sd_l, sg_l, o_large; sheet8 of 26 December (iPhone Air simulator, iOS 27.2, SwiftUI's sheet with a List, light and dark): under a slow finger the ground is 240, 240, 244 in one picture and 253, 253, 253 in the next, then 251, 239, 220, 204, 188, 177 and 171 after 48, 64, 100, 132, 184, 232 and 360 ms; thrown down it goes evenly in 165 to 180 ms |
| `SheetMotion.groundNote` | r3, sd_l, sd_d |
| `SheetMotion._band` | o_large |
| `SheetMotion._keys` | k_kb |
| `SheetMotion.restAt` | k_grab |
| `SheetMotion.shaded` | detents 1, 5, 7 |
| `_GlassSheetState._changed` | detents 1, 3 |
| `_GlassSheetState` | sheet8b |
| `_GlassSheetState._keyboard` | k_kb |
| `_GlassSheetState._withGrabber` | k_grab |
| `_GlassSheetState._foot` | o_large |
| `_GlassSheetState.build` | k_kb, i_kb, sl_light, sd_l; tint_alert (l/d 3: the shade over another sheet) |
| `_Hand` | sheet8b, sheet8c |
| `_SheetPhysics._give` | r4, hand2_l, plain_l |
| `_Outline` | o_large, r3, sd_large, i_card |
| `_Lifted` | i_card |
| `_darker` | k_grab |
| `_Grabber` | k_grab |
| `_sink` | k_kb |
| `_RenderPlace._roomTop` | i_kb, i_card |
| `_RenderPlace.performLayout` | i_card, i_kb |
| `_RenderPlace._layoutCard` | i_card |
| `_RenderPlace._layoutAt` | r3, sd_large, o_large |

### stat.dart

| Declaration | Captures |
| --- | --- |
| `_second` | sys_colors2 (the secondary label colour) |
| `_green`, `_red` | r20_colors (the system green and red) |

### style.dart

| Declaration | Captures |
| --- | --- |
| `GlassFeel.standard` | none of its own: it leaves every spring as the parts' own captures give it |

### swap.dart

| Declaration | Captures |
| --- | --- |
| `GlassSwap._fade` | parts_swap, parts_swap_mac: the word beside "Copy" as it turns into "Copied" goes over on a spring of 158 (macOS) and 179 (iOS) |
| `_Together` | parts_swap: the letters "Copy" and "Copied" share stay as dark as they are while the words cross |
| `GlassSwap._replace` | parts_swap (play to pause: handed over after 205 ms, at rest after 430), parts_swap_mac |
| `GlassSwap._frame`, `GlassSwap._whole`, `_Way.value` | app_a, app_a_int, morph_A at 22:45: one glass that turns into another in its place |

### tab_bar.dart

| Declaration | Captures |
| --- | --- |
| `GlassTabBar._tab` | r7tint, phone_l_alert, phone_d_alert |
| `GlassTabBar.build` | ts_0, ts_11, th_3, th_4, th_5 |
| `GlassTabBar._most`, `shownOf`, `GlassMoreTab`, `_Dots` | more_tabs: eight (six and eight tabs, and eight with a search, 402 wide, in an app of our own with SwiftUI's TabView and one with UIKit's, iOS 27.2 simulator, 31 December 2026): five places at most, search counted; the first four and More, or three, search and More; three dots 4.2 across and 8.3 apart, their middle 6.9 over the bar's; More without a badge; eight and a search, shrunk: the circle alone, no search apart from it (t_min). That a screen reader hears how many tabs are behind it is ours |
| `GlassTabBar._least`, `_beside`, `_ends` | p_tabs2_l, p_tabs3_l, p_tabs4_l (402 wide); promax_tabs_2, _3, _4, _5, _2long, _2short, _3long, _4short (440 wide) |
| `_ShowSidebar` | s2_hid_l, s4_hid_d, s4_rtl_hid_l |

### tag.dart

| Declaration | Captures |
| --- | --- |
| `_second` | sys_colors2 (the secondary label colour) |

### toggle_group.dart

| Declaration | Captures |
| --- | --- |
| `GlassToggleGroup` | p_toggles_light, p_toggles_dark, pad_toggles_light, pad_toggles_dark (Apple's toggle buttons, on in a solid accent with white signs), f_toggles_press_light (held, they dim), mac/m_toggles_light, mac/m_toggles_dark (a Mac's segmented control that lets several be chosen, drawn off screen) |
| `_GlassToggleGroupState._trough` | sys_colors2 (the tertiary system fill), as the segmented control's |
| `_GlassToggleGroupState._onBar` | s_togphone, s_togpad, our own window (Apple's toggles in a bar, 24 December 2026: iOS and iPadOS 27.2, macOS 27.3) |
| `_MacRow`, `_macIcon`, `_macWords`, what a press lays on a place | our own window on macOS 27.3, light and dark, 24 December 2026; a Mac's segmented control that lets several be chosen, drawn off screen at 4 pixels a point |

### tone.dart

| Declaration | Captures |
| --- | --- |
| `_secondStep` | v_vib, v_vib_ic, v_vib_rt |
| `_shadeLight`, `_shadeDark` | menu_w, menu_k, alert_w, d_menu_l, d_menu_d, d_alert_l, d_alert_d, d_confirm_l, d_confirm_d: the core of the red word against the glass beside it, its shade (.3, .59, .11) fitted as a line in the glass's shade, within 3.3 levels in the light and 11 in the dark |

### tones.dart

| Declaration | Captures |
| --- | --- |
| `blue`, `GlassAccent.blue` | r20_colors (the system blue) |

### tooltip.dart

| Declaration | Captures |
| --- | --- |
| `_high` | mac_b, mac_b2, mac_b4, t_edit, t_info |

### tour.dart

| Declaration | Captures |
| --- | --- |
| `_top` | tm_tip_light |
| `_act` | tm_tip_light, tm_tip_dark |
| `_between` | tm_tg, tipgroup_light |
| `_Close` | tm_tip_light |

### unfold.dart

| Declaration | Captures |
| --- | --- |
| `_GlassUnfoldState._gestures` | sp_menuhold, sp_menu |
| `_Homing` | menu_l |

## The glass: laws.dart and the shaders

`lib/src/laws.dart` holds the glass's measured behaviour as functions of its size, and `shaders/` draws it. The fits below are to our own
captures of Apple's glass on the iOS 27.2 simulator. None of the numbers comes from its software. S is the glass's short side in
points; "the ramp" is 0 up to S 64, rising evenly to 1 at S 160. The pages ph_night, textd, stripesc and chk36 and the sizes h44, h72,
h180 and h520 were held back from every fit, to check the fits on.

| What | Law | Captures and fit |
| --- | --- | --- |
| Outline of a rounded rectangle (`outline.glsl`) | a circle up to .335 r from the corner, then one smooth curve to the straight side, which it reaches at 1.60 r: inset / r = u^2 (.11036 - .20096 u + .02837 u^2 + .49601 u^3 - .181 u^4), u = (1.6007 - s) / 1.2653. Our own polynomial | a_flat, light glass on black: edge positions against our own known outline, 3 shapes by 8 corner edges |
| Direction of the pull | towards a corner centre 1.53 r in (at most half a side); regular rectangles above 64 pt lean it .5 towards the middle, capsules .25 | b_grating, g_sizes (phase shifts of gratings seen through the glass) |
| Lens (`GlassLaws.depth`, `width`) | shift = A (1 - sqrt(1 - s^2)), s = 1 - depth / W. The form, a bevel with a quarter-circle section, is a common public one from general optics; only its depth A and width W are ours, fitted: clear A = .65 S (at most 60), W = .36 S (at most 20); regular A = .49 S (at most 60), W = .25 S (at most 20) | b_grating, g_sizes |
| Clear scatter | a share a of a nearly sharp page (.25 pt blur) and 1 - a of a 1.47 pt blur; a = .433 - .387 depth / half, less .49 near the rim, fading out from S 100 to 280 | b_grating, 8 periods by 20 depths; the width of the blur from c_pattern, all pages: the best of 1.35, 1.41, 1.47 and 1.53 |
| Regular scatter (`_surroundings`; `pane.glsl`, the line that mixes `uMix` and `uScatter`) | page = soft + a max(d, 0) + b min(d, 0) + c p (far - l) + e p' l: soft the page blurred by 16 pt, d = the detail (refracted, blurred by .28 pt, and by 5.67 pt on the ramp) - soft, far = the page blurred wide - soft, l its brightness, p and p' powers of the glass's own openness (its brightness in the light, its darkness in the dark), T the ramp. Light: a .485 - .074 T, b .053 + .01 T, c .55 T with p^1.23, e .28 T^2 (brighter) or .15 T (darker) with p^2.2. Dark: a .05 + .02 T, b .5 - .045 T, c .24 T with p^1.65, e .22 T or .39 T^2 with p^2.9 | a and b were first fitted on c_pattern, e_half, b_grating and g_sizes together, then all five refitted with c_strong (17 strongly coloured pages) beside c_pattern: the interior within 1 level went from 215 to 242 of 306 checks. On e_half alone (a page half black, half white; five small shapes, S 36 to 64) a fit of a and b gives light a .501 ± .004, b .075 ± .002, dark a .060 ± .004, b .512 ± .001, a mean error of .56 and .57 levels against .72 and .95 at the shipped values: e_half alone would set both about .02 higher; the wider set keeps them where they are |
| Where the rim light's colour comes from (`out`, `aroundBlur`) | regular: the page max(12, .183 S) pt outside the glass, blurred by .4 of that; clear: the bent page itself | c_pattern: ph_meadow, ph_cliffs and noise. R2 of the light's colour .84, against .36 (small glass) and .04 to .12 (large) for the page inside |
| The outermost point of regular glass | goes over into the page just outside by .572 exp(-2.74 t^2), t the depth in points | c_strong, light and dark; the edges within 1 level went from 206 to 294 of 306, 542 to 602 of 612 on c_pattern |
| Tone (`_clear`, `_small`, `_large`, `_column`, `_sheet`, `_deep`) | brightness up to its fourth power, colour quadratic in brightness, a small and a large curve; the light moves on the ramp, the dark from S 64 to 104, then .0473 (1 - y)^2 off from S 120 to 150. The tables are least-squares outputs, given to four places: a level is .0039, so the fourth place moves the result by under .05 level | a_flat, f_colour and the flat pages of g_sizes, 14 sizes: mean error .22 level light, .27 dark, worst .8 and 1.8. `_column`: a sidebar over six greys and three colours (b5_ramp), within half a level of every grey |
| Tone with Increase Contrast, Reduce Transparency or both (`_bold`, `_boldLarge`, `_dense`, `_denseLarge`, `_both`, `_bothLarge`, `_clearBold`, `_clearDense`) | the same eight terms for each state, small and large, light and dark | a_flat_ic, a_flat_rt and a_flat_rtic: 27 flat pages by 9 sizes, mean error .1 to .35 level |
| Rim light | a line about 1.15 pt wide and a glow of 2.3 to 2.6 pt, brightest facing up and down; stronger with the brightness of its source, weaker with the glass's | a_flat, f_colour, c_pattern |
| Shade inside (`shade`) | about 1.7 %, lower than the rim, before clipping to white | a_flat; the order of the steps from red pages |
| Shadow (`shadow`) | multiplies the page: .011 to .1195 (light) or .1791 (dark), blur 2.33 to 17.19 pt on the ramp, 8 pt lower | a_flat and g_sizes on white and greys, 20 shapes: rms .0003 and .38 px |
| Dark line outside the glass | a band .504 pt deep with an edge of 1.14 px; its tone z (.091 + .616 z) a channel, z the darker of the page and the glass over it; its strength nx^2, nx how far the edge faces sideways, and on light regular glass .35 + .65 nx^2, so that .35 of it stays at the top and bottom (`uHair`) | one fit on a_flat in four states: 45 pages, 7 shapes, 11 directions, 3 depths, mean error 3.2 levels. Measured again for the .35 (12-21): over all light rows the fit gives .354; over the rows facing up or down alone, .336 (.334 to .339 across the four states). .31 would raise the mean error from 3.19 to 3.27 levels, so .35 stays |
| Dark line between joined pieces | its sideways share times the slope of the joined distance, squared | m_tone and the j_ and t_ stills on grey and white |
| Glass near glass (`pane.glsl`) | a smooth union of the pieces' distances, k = spacing (1 - n1.n2) / 2; the lens from each piece's corner, blended by the same weights; tone, blur and shadow follow the largest piece, the lens the smallest; each tint covers to 1.6 pt outside its own outline and is gone at 9.1 | m_tone, m_pair, m_size, m_tint (stills in a container). Our own construction: nothing is joined where two outlines face the same way |
| `tailed` | a popover's tail: 12.7 pt high, 86 degrees, tip radius 3.46, fillet 2.4 | k_pg2 l_128, the outline row by row |
| `gathered` | light gathers at a tail's tip: it goes .29 of the way to white in light mode and .046 in dark mode, falling evenly in every direction to a third over 11.2 pt | k_pg2 on seven flat greys, light and dark: rms .63 and .73 levels, falling to a third over 10.9 pt (light) and 11.9 pt (dark); k_pop_ic, k_pop_rt and k_pop_rtic agree within 4 levels |
| `pieceLength` | 24 numbers for each piece in the shader's uniforms (six groups of four): a layout of ours, not a measurement | |
| The tab bar's and segmented control's lens (`lens.frag`) | the page drawn from D further out along the outward normal and 1.16 c / (abs c + 4) pt from the middle, never from outside the lens; D = 5.7 (1 - t / reach)^2.93 (1 - back (1 - t / L)^2.81) pt; tabs reach 27.1, back 2.18, L 8.5; segments 36.2, 1.25, 4.73 | c_tabln, c_tabg, c_tabst, c_segln (lines, gratings, steps and flat pages under a still lens), 33 scenes at once: mean error 4.91 levels within 19 pt of the rim. The same numbers hold while it moves |
| The lens's colours | red is .425, .3, .17 and .105 of that picture at 3, 2, 1 and 0 steps to one side, blue the same to the other, green .385 at its place and .1925 and .115 one and two steps to each side; a step is s (ny - .3 nx, side nx + .06 ny) pt, n outwards; tabs s 2.2, side .304; segments s 1, side .568; mixed in by 1 - t / 16.5 (tabs), 1 - t / 9.32 (segments) | the same scenes; that the colours part after the dark line and the light are drawn took the fit from 5.75 to 4.91 |
| The lens's shade and light | shade .063 exp(-(u / w)^2), u = t - .5 + 8.5 ny, w 5.5 pt deeper in and 8.6 towards the rim; light (1 - abs nx)^.75 (.67 exp(-t / .61) + .037 exp(-t / 12)) (1 - page)(.55 + .9 page), in the dark (1 - page) | the same; the shade towards the rim and the second light term from c_segb1 and c_lens on white, c_tabsb1 on grey |
| The lens's dark line | .155, .27 at the sides, by exp(-((t + .29) / .44)^2), taken from any tone, but at least .36 of the tone stays | k_ink: 66 levels off bars of 147 to 253, 29 off one of 45 |
| The lens's shadow | .052 exp(-z^2 / 19.2)(.35 + .65 ny), 6.2 pt lower | c_lensg |
| Words under the lens (`lens.frag`, `words.frag`) | seen from 8.45 (1 - t / 10.85)^1.75 pt further in at a height of 44, 10.32 (1 - t / 11.49)^1.75 at 75.6, powers of the height between; 1.16 times larger under the risen lens, about their own middle | c_words, c_wordt, c_tabs: rms .08 and .12 pt, worst .25 and .73 |
| How the blurs are made (`blur.frag`) | every pixel, of the page or of a smaller picture of it, by a Gaussian's weights out to 2.4 sigma, less what the smaller picture already blurs; that is made of means that fall off evenly over 2 k pixels, one for every k; each reading lies between two pixels so that both count as they should | general signal processing; changes no law |

## Text and drawings of glass

The choices marked “Ours” for `GlassText` and `GlassSilhouette` were settled by eye over photographs. The glass itself uses the
measurements above. One em here is the font size, or the shorter side of a drawing. Lengths on the page are in points.

| File | Constants | Source | Captures |
| --- | --- | --- | --- |
| laws.dart | `GlassLaws.shape` takes `depth`, `width`, `out`, `_surroundings`, `_rimTakes`, the tone at the given amount of tint, `rim` and `dye` | Measured as for a pane. The stroke sets the lens and the other values go by a small pane | Lens, regular scatter, rim light, tone and tint above and under laws.dart below |
| laws.dart | `GlassLaws.shape`, the changes for strokes | Ours. For size L from `_brightOf`, the rim is 1 + .5 L times as wide. The shadow is (.07 + .05 L) times the style's shadow and light, zero on clear glass. At a negative tint amount A, regular glass leaves out a share −.33 A of its tone unless contrast is up. Clear glass keeps a share 1 − max(A, 0) of the detail at any tint amount A |  |
| silhouette.dart | `GlassSilhouette.stroke`, `GlassShapeBox._lawsOf`, `_largeOf`, `_brightOf` | Ours. A drawing's stroke starts at .2 em. Use a pane of 44 for the tone even at large sizes. Blur grows from 64 to 160 and rim light from 48 to 200 |  |
| silhouette.dart | `near`, `far`, `looser`, `pad` | Ours. Blur the shape by .006 em (at least .3) and .021 em (at least 1). The finer blur widens by up to .011 em in motion. Leave .2 em + 16 round it |  |
| silhouette.dart | `_Depths._most`, `_RenderSilhouette.paint` | Ours. Limit the depth picture to 4096 pixels on its long side. For the child's outline aim for 192 on the short side, up to 2048 on the long one, at least as sharp as the screen |  |
| silhouette.dart | `_Depths._joined`, `flowing` | Ours. Shapes meet at .08 + .17 min(4 times the looseness, 1). Keep looseness in 255 steps. Until the still shape shows, use at most 2 pixels per point. Leave .017 em times the looseness, 3.2 wide blurs and 2 points round what moves |  |
| silhouette.dart | `_ShapeLayer._seen`, `focus`, `looks` | Ours. Take 5 points more of the page and allow 3 blur widths. Of the five views one is sharp. Use the detail blur at no less than 1.55, the soft blur times 1.008 and the blur round the rim times 1.083. To choose light or dark, blur by a quarter of the short side of the shape or group, from 16 to 80 |  |
| silhouette.dart | `_ShapeLayer._write`, `ShapeHost` | Ours. Aim for contrast of 3 to 1, or 4.5 to 1 with Increase Contrast, which keeps `legibility` at 1 |  |
| shape/content.dart | `ShapeContent.lines`, `groups`, `aloneOf` | Ours. Start a line half a letter's height away. Draw alternate letters in 2 groups, or 4 on several lines, to keep their blurs apart. At an open end allow 100000 points |  |
| shape/content.dart | `TextContent.em`, `stroke`, `flows`, `paint` | Ours. Fall back to 14 points. A stroke is (.028 + .00016 times the weight) em. Fade by default past 60 parts or with joined letters. Keep 6 layouts of parts drawn alone |  |
| shape/picture.dart | `_sharp`, `figureOf`, `TextFigures._size`, `_read`, `of` | Ours. Trace at 192 pixels per em with 2 pixels clear on each side. Lay out at 100 points with .35 em round the letters. Keep the last 200 figures |  |
| shape/picture.dart | `Turns.room`, `PictureReader._readSome`, `_readAll`, `_drawn` | Ours. After 3 ms leave work for the next frame. Read batches under 160000 pixels or one alone, in rows up to 2048 wide. Check a mark 4 pixels square for alpha over 200 and a clear pixel above it. In a browser try up to 4 times and allow 2 frames to draw again |  |
| shape/trace.dart | `trace`, `_joins`, `_evenly` | Ours. Follow half cover (127.5 of 255) between pixel centres. Join at a corner above 510 in four pixels together. Keep lines of at least 3 points |  |
| shape/trace.dart | `smoothed` | Ours. On a line of 12 or more places, take samples a pixel apart. Look up to 3 places each way, at most a sixth of the line. Keep a corner at a turn of .5 radians or more if the sides cross within 2 pixels and the absolute cross product is at least .2. Smooth the rest with weights 1, 4, 6, 4, 1 |  |
| shape/figure.dart | `Figure.traced`, `Ring.many` | Ours. Leave out specks under 2 square pixels and mark 384 places evenly round each outline |  |
| shape/pair.dart | `pair`, `calmWay`, `_walks`, `_bends` | Ours. Drop the oldest match past 32. Compare 96 places on each line, with bends a 48th of a turn each way. Try 3 starts more than a 16th apart, judged at 12 places |  |
| shape/pair.dart | `_weights`, `_eased`, `_easing` | Ours. Weights for turn, bend and gap are (.1, 0, .02), (.1, .03, .05), (.3, 0, .05), (.3, .05, .1), (.05, 0, .01) and (.6, .1, .2). Smooth 128 steps 24 times with weights 1, 2, 1 |  |
| shape/pair.dart | `_leastWay`, `_few`, `_fine`, `_rounds`, `_even` | Ours. Also try 96 places against twice as many, 5 starts more than a 24th apart judged at 8 places, steps of 1 to 4 and 2 passes to smooth them. Squared distance counts 3 times. Weights for turn, even steps and bend are (.18, .012, 0), (.05, .012, 0), (.5, .012, 0), (.05, .06, 0), (.18, .06, 0), (.02, .3, 0), (.05, .012, .06), (.18, .03, .15), (.02, .03, .3) and (.5, .03, .06) |  |
| shape/pair.dart | `_shown`, `_between`, `_faultsOn`, `_faults` | Ours. Check 120 places (96 in the second search) at .2, .35, .5, .65 and .8 of the way. Count crossings at least 6 places apart (5 in the second search) and 10 times any loss of area below .7 of the expected area |  |
| shape/pair.dart | `_unrest`, `_turning`, `_closeOn`, `_restless`, `_closeness`, `_margin` | Ours. Movement over distance d costs 1 − exp(−d² / .005). Count extra bending over 3 places at .08 and near touches within .03 at least 8 places apart at 10. For equal faults the second search has to win by .05. Ties and small divisors allow 1e−9 |  |
| shape/flow.dart | `_Line._count`, `send`, `open`, `close`, `_small` | Ours. One place per .021 em, from 40 to 384, allowing 1.2 times the longer outline for a change. Open from .02 of the size and close to .01. A drop starts or ends at a diameter of .06 em at most, up to .35 of its size |  |
| shape/flow.dart | `_Line._wait`, `_rounded`, `curve` | Ours. The far side follows up to .07 s later. Start still lines at 10 s and closing ones at .2 s, past the wait. Below .008 em take (.29, −.96) as the way out. Round by up to .045 em, skipping less than .003 em and stopping at 2.6 widths or a third of the line. The curve takes up to half the next step as rounding rises to .2 |  |
| shape/flow.dart | `_Line.step` | Ours. For n places, multiply both hold (900) and drag (40) by the lesser of (n / 144)² and 3.5. Press by 70 n / 144 times the share of area lost, limited to ±.6, above .00006 em². Build up over .16 s. Rounding peaks halfway, less for travel under .05 em, and follows at rate 40 |  |
| shape/flow.dart | `_Line.lakes`, `_Hole._least`, `_Hole.share`, `_Body.send` | Ours. Fill slits within .012 em of the widened edge from 5 places apart, of area .00001 to .006 em², over .7 of that upper bound. Holes start and end at .3 size. Their share goes by area from 1.1 × .3² over a span of .24 − .3², and from .45 to .95 of the smaller of .007 em² and .85 of full area. A new hole waits .05 s, one growing past 1.1 times its area .08 s |  |
| shape/flow.dart | `_Room.share`, `ShapeFlow.aim`, `_arrived`, `_share`, `_isDrop`, `_join`, `_within` | Ours. Show a letter from .15 to .55 of its size. Keep neighbours within half an em of the same line. Treat .002 of size or .002 em of travel as home. Match pieces by distance plus .7 times the difference in size. Under .4 of the other's area a drop goes .05 em inside it, testing every fourth place |  |
| shape/flow.dart | `ShapeFlow.step`, `_calm`, `rest`, `_measure` | Ours. Four steps, a .03 s wait and .16 s to set off. From .5 to .1 of the way left, stiffness rises from 190 to 200 and damping from 23 to 30. A closing hole has 260 and at least 30. Size counts .3 towards travel. Start to show the still picture when .34 of the way or .05 em remains, whichever is less. Its share rises as the cube of progress over .97 of that distance |  |
| shape/flow.dart | `ShapeFlow.step`, `loose`, `drawInto`, `_drawAll`, `crossings` | Ours. For letters that stay, stop within .0003 em and under .01 em per second. Drop pieces below .0002 em² as they close. Follow speed at rate 12 and take half for looseness. Add a stroke up to .034 em wide above .1 point, with 2 points to spare. Only count crossings separated by at least an 18th of the line or 5 places, whichever is more |  |
| shape/flow.dart | `_pairRest` | Ours. A match costs 0, a change within a kind 1, a gap 1.1 and a change of kind 2.4. Allow 1e−9 for rounding |  |
| shape/motion.dart | `ShapeMotion._flows`, `_fades`, `show`, `_find`, `_tick` | Ours. A timed flow covers .74 s of spring motion. A fade takes .5 s by default. A size change over .001 of the old em goes at once. Allow .1 s before pairing again, up to .034 s per step and 1 s for an outline before fading |  |
| shape/motion.dart | `ShapeMotion._grow` | Ours. Width and height take 4 steps with stiffness 190 and damping 27. Stop within .05 point and under 1 point per second |  |
| shaders/silhouette.frag | `uLens`, `uTakes`, `toned`, `dyed`, `uLine` to `uHues`, outer edge, shade and hairline | Measured as for a pane. The same quarter circle, .572 exp(−2.74 t²) at the edge, glow falling to the sides with offset .2 and span .8 (floor .0001), shade .01685 with offset 5.94, start 1.41 and span 15.42, and hairline .504, 1.14, .091 and .616 | Lens, outermost point, tone, rim light, shade and dark line above |
| shaders/silhouette.frag | `uAll`, `at`, `inside`, `depth` | Ours. 28 groups of four values, with maps for 5 views. Stay within .002 and .998 of the depth picture. Invert the blur with limits ±.985 and factors 4.3307, .5, .147 and 1.41421. From 1 to 2 fine blur widths go to the wide one, keeping at least .8 of the fine depth |  |
| shaders/silhouette.frag | `main`, shadow, slope and pull | Ours. Shadow 6 lower, alone below .004 cover. Read a pixel of the picture or 1 point each way, widening to .6 of the wide blur with divisor .8 times the reach. Blend directions over depths 1 to 5. Allow at least .05 for the slope and .35 for the pull. Ease the slope correction from a floor of .55 to 1 over 6 points |  |
| shaders/silhouette.frag | `thin`, `ti`, `even`, `deep`, `cover` | Ours. Use 4 times the blue channel for an opening hole, falling away at slopes .12 to .45. Add up to 24 to depth. Average four neighbours from 3 to 8 in. Bring detail back over 3 and mix in up to .55 of the bent page at the rim. A hole takes cover from .08 to .6 |  |
| shaders/silhouette.frag | `LUMA`, `linear`, `whiter`, `uRead` | Ours. Use .2126, .7152 and .0722 with power 2.2. Read at .1, .3, .5, .7 and .9 of the group's width at half height, each with weight .2. Turn from light to dark between .235 and .265. Add .05 to both levels for contrast and guard the divisions at .001 |  |
| shaders/silhouette.frag | `falls`, `lit`, `edge`, `behind`, `glass` | Ours. Light comes from half a point towards the start for each point up. The other side gets .35 as much. Add .75 at the edge and .22 behind it, with widths 1.5 and 3 times the rim scale. Shade the far edge by .10 over 4 such widths. Light grows by .9 of the extra width |  |

## Named constants and where they come from

The named numbers under `lib/` whose comment doesn't already say whose they are, and the captures each was measured on. Files whose head says every number in them is Apple's (alert, bar, fields, hover, lists, pickers, scroll_edge) are
not repeated here, nor laws.dart, which the section above traces, except where a constant there needs a row of its own; nor are numbers worked out from
other named ones, or 0, 1, black and white. "Ours" is a choice of ours where Apple's can't be measured or isn't a look; "our design" a
part Apple doesn't make, from our own sketches.

| File | Constants | Source | Captures |
| --- | --- | --- | --- |
| app.dart | `GlassPageRoute._dragUpdate`, the 4 points | Ours: a finger at the edge takes the page once it has gone 4 points back, and more sideways than up or down |  |
| app.dart | `_deep`, `_deepFinger`, `_phone` | Apple's: a fit to four films of deep pulls on lists, two on an iPhone and two on an iPad; 956 is the iPhone list's length the shares are taken of | b4_m, b5_rfphone, b5_frpad, b5_rfL |
| animated_rows.dart | `_motion` | Apple's: rows added, deleted and moved go on one critically damped spring of stiffness 444 (mean error .5 % of the way over three changes), and a new row fades in with it | parts_kitrows |
| arriving_text.dart | `motion`, `_Clearing` | Our design: Apple's own text that arrives can't be filmed in a simulator. A word clears out of a blur of a sixth of its line's height in .35 s |  |
| avatar.dart | `_hues`, `gap` | Our design: option A of sketch sheet E1 (Apple has no avatar part) |  |
| avatar.dart | `_share`, the letters' weight | Apple's: the capitals of a contact's two letters are 14.9 high in a list's circle of 45 and 71.3 in a card's of 215, which is a font of .47 and .46 of the circle, bold in the list and regular on the card; MW has the same size as any pair, 33 wide of 45. Ours: semibold up to 45, as the letters are dark on a soft colour, and lighter evenly up to 215 | Contacts, iPhone 17 Pro simulator, iOS 27.2, eight people of our own |
| avatar.dart | `_alone`, `_pairFrom`, `_InCircle`, `GlassAvatarGroup._lettersOf` | Ours: one letter under 18 points; in a group the letters stand in the middle of what the next circle leaves, and all of them and the number take the largest size at which each fits; Apple's groups weren't measured |  |
| bar.dart | `GlassNavigationBar.largeHeightOf`, `_LargeWords` | Apple's, at ten of the twelve text sizes from extra small: the title 31, 34 (also at the usual size), 36, 38, 40 and 44, 48, 52, 56, 60 points; the line under it 11, 11, 13, 15, 17 and 20, 24, 29, 34, 40; the bar's end under the safe area 106 up to the third of the larger sizes, then 108, 112, 115.7, 119.7, 123.3 and 127, and 19.3, 21.7, 24, 26.3, 30, 34.7, 40.7, 46.7 and 54 more over a subtitle; the page 15.9 under the title's letters throughout. The starts are ours, so that the letters stand within a point of Apple's. Earlier the title stopped at 42, from a capture at the second accessibility size alone, where the page is 9.7 lower | own probe in SwiftUI, iOS 27.2 (24B8117), an iPhone Air at all ten, an iPad Pro 11-inch at four of them: the same; p_large, p_large_ax, i_large, i_large_ax |
| bar.dart | `GlassNavigationBar.titleInRow`, `_stays` 4, `_leastLarge` .6, .25 s | Apple's (`toolbarTitleDisplayMode(.inlineLarge)`), an iPhone 18 Pro 402 wide: the title's capitals are 24.3 high with their middle on the buttons' (84.2), 16 from the side; the page starts where it does under a small title. It doesn't go with the page, nor down with one pulled down. Still large with the page 3 points up, at 6 it fades out where it stands and the small one fades in, both in .25 s and easing out (half after .08 s, nine tenths after .18 s), and the other way round back at the top. The small one is in the middle with no button or one, at the start beside three or where it is too long for the middle. A long large title shrinks to .6 of its size (capitals 14.7 high), then is cut 12 before the buttons' glass. Over a subtitle it is 22 points, bold, on an iPhone and an iPad: its letters on 23.3 under the safe area, the subtitle's 11 points on 39, the two boxes 40 high in the row's middle; both give way to the small title and subtitle at the same place and come back there. A long title over a subtitle shrinks to .6 too, in the middle of its line, and the subtitle keeps its size and is cut. With larger text the title is 36, 38 and no more, over a subtitle 24 and 26, the subtitle 13 and 15. At the largest text it grows by .11 and the small one from 17 to 21. With `toolbarMinimizationBehavior(.onScrollDown)` the whole bar goes and comes back with the large title | inrow_rest, inrow_move, inrow_pull, inrow_go, inrow_ret |
| bar.dart | `glassHeadTop` | Apple's: on an iPad the titles of the sidebar and the page are on one line, their middle 22 under the safe area's top | i_side |
| bar.dart | `GlassNavigationBar.shown`, .18 and .2 s | Apple's, read off the film picture by picture: as a search at the foot opens the title bar fades out where it stands (.9, .56, .3, .15 of it, nearly gone after 75 ms), and as it ends it fades back in within .2 s | s_bottom, s_min |
| bar.dart | `GlassNavigationBar._roomIn`, 54 and 52 | Apple's: a page starts 54 points under the safe area below a bar and 52 further down below a large title, on an iPhone (122 and 174 under 68) and on an iPad (86 and 138 under 32) | large_openclose, p_pad, q_large |
| bar.dart | the edge's foot on an iPad, `_high` | Apple's: on an iPad too the edge under the bar ends 10 points under the buttons, 86 under a safe area of 32 with the buttons at 32 to 76 | beneathpad hard_l, iPad Pro 11, iOS 27.2 |
| bar.dart | `_Rises` | Apple's: meanwhile the list goes up 54 points on a spring of .34 s, damping .81, .7 past its end, with Reduce Motion too (mean error .3 to .4 points over four films), and comes back down from one picture to the next. Scrolled 30 or 573 points it goes the same way and keeps its place; coming down while scrolled: not filmed | s_bottom, s_min, s_scrolled |
| bar_flight.dart | `_Piece._spring`, `_wait` .092 and .056, `_time` .24, `BarFlight._push` | Apple's, read off the film picture by picture: a bar's buttons stay in their places as another page comes in. Each group's glass goes to the width and place of the one that stands in its place on that page, on a spring of stiffness 289 damped at .7 (.37 s), .092 s after the page at the top and .056 s after it at the foot; signs that aren't on both pages blur into one another | push_same, push_other, push_without |
| bar_flight.dart | `_Piece._show` | Apple's, read off films at full speed, four times each way: a group that only one of the two pages has goes as the others in its bar set off, critically damped at 50 a second, and comes .045 s after them, there .17 on by 1 - (1 - t)²; so the back button, one beside the title and one at the foot, on the way there and back. Ours beside it within 15 ms. Slowed ten times Apple's comes sooner, as part of its wait isn't slowed with it. After a finger lets go of the page Apple's sets off some .03 s sooner; ours goes as after a tap | quick2 |
| bar_flight.dart | `_Piece._calm`, `_calmSpring` .77 | Apple's, with Reduce Motion: the buttons stay over both pages as without it, and a group's glass goes to the next one's width, 57 points of it 2 % past the end (a spring of 289 damped at .77 within .06 over 16 pictures), 44 high all the way. Its signs change over sharp and at their full size, and a group that only one page has fades at its own size, each as 1 - (1 - t)² over .24 s, there and back (within .04 over 14 pictures at the foot, within .07 at the top). Ours: no glass flows into other glass then | bars_rm: two pages with buttons at the head and the foot, iPhone Air simulator, iOS 27.2, 29 December 2026, without and with the setting |
| bar_flight.dart | `_Piece._here`, `_Piece.words`, `_Glide` | Apple's, read off films at 60 pictures a second: a page that changes its own bar moves its glass and its title at once on one spring of stiffness 226 damped at .75: .1 of the way after 33 ms, .52 after 100, .84 after 167, 1.03 after 300 (the title within .0006 of it). The groups beside the one that stays flow out of it and into it, the signs blur into one another in .24 s, a colour that Done has comes over all of the glass in step with its width, its word white from the start, and a second tap turns it round where it is. A group that stays as it is and words on glass don't swell. With Reduce Motion the groups beside slide under the one that stays, as large as ever. In plain UIKit and SwiftUI that is so where the app asks for an animation; ours always | bars, quick, calm, more: a page with Select that becomes Done, iPhone Air simulator, iOS 27.2, 31 December 2026 |
| bar.dart | an icon that becomes another one on a bar's button | Apple's, as `.contentTransition(.symbolEffect(.replace))` and `setSymbolImage(_:contentTransition: .replace)` do it: half as large, over to the other one, whole again, .43 s. An app of Apple's asks for that; without it the other icon is there in the next picture. Ours always | signs: iPhone Air simulator, iOS 27.2, 31 December 2026 |
| unfold.dart, bar.dart | `UnfoldMotion.home`, a menu whose row changes the bar | Apple's: with Select chosen from the ··· menu of a bar, the menu folds as ever, into Done: its words blur away, Done comes in on the glass, and no other glass is to be seen of the buttons that go. The title stands there with its new words at once; ours glides | frommenu: iPhone Air simulator, iOS 27.2, 31 December 2026 |
| unfold.dart | `_dropBack` 250, `_early`: a menu turned round on its way out | Apple's, closed 150 and 170 ms after it was asked for: a round drop all the way, widest (112 and 142 points) three frames after it turned, then 94, 76, 60 and 42 points wide after 3, 5, 7 and 10 more, its middle on the same spring, its foot on the button; its words, hardly there, go at once. A question and a small window aren't turned round: they open to the end first and close then, half a second later. Ours turn at once | halves: iPhone Air simulator, iOS 27.2, 31 December 2026 |
| bar_flight.dart | `BarFlight._fadeTabs`, .1 s | Apple's, read off films at full speed: a tab bar whose page another one covers stays where it is over both pages. Its icons are gone in the first picture and its glass a tenth of a second later; here one fade that is nearly all at the start. On the way back it is there whole from the first picture, under a finger too, and where the finger lets the page go home it fades again once that is there. A tab bar that stays on the opened page doesn't move at all: both pages pass under it | stpush, stay |
| bar_flight.dart | `_Swell`, the .2 of a group by itself | Apple's: 44 high swells to 53 on the way and 48 to 57.6; a group without another half goes and comes 1.2 times as large, fading | push_same, push_without |
| bar_flight.dart | `_give` .48, `_signsGive` .5 | Apple's: while a finger takes the page back only the inner edge of a group gives, by .48 of what its width would change, and its signs by half of that; at the foot it gives nothing where there is a search | push_swipe, pv_swipe |
| bar_flight.dart | `BarFlight._near` 12.5, `_Piece._speck` .22 | Apple's: a group without another half that stands 12 points or less from glass that has one doesn't fade. It goes into that, down to .22 of its height, or comes out of it | ps_tools, ps_search, pt_start, pt_end, pt_min, pw_field |
| bar_flight.dart | `_Signs._blur` 5 | Ours, by eye beside the film: how blurred a sign is that is hardly there |  |
| bar_flight.dart | `_Sign._steps` 14, `_finer` 1.8 | Ours: a sign's blur goes in steps, each a picture made once, finer where it is nearly sharp. Drawn beside a blur made afresh in every frame, in light and dark mode at 3 pixels a point, no frame of a push can be told from it |  |
| built_in_words.dart | every word | Ours: the English words are the ones the parts already had. The words in the other 29 languages of ui_core are translated by machine for this package, none copied from Apple's software or another package; not yet checked by native speakers |  |
| sizes.dart | `Sizes.corner` | Apple's: the corners of an inset grouped list, 26 points, which our cards and a stretched rail take too; with a Mac's sizes 12, ours | t_list (tw_l / tw_l_sizes) |
| card.dart | `_shadow`, `_drop`, `_blur` | Our design: option A of sketch sheet E (a plain card) |  |
| carousel.dart | `_inset`, `_gap` | Our design: Carousel A of sketch sheet E3 |  |
| carousel.dart | `_dots` | Our design: Carousel A of sketch sheet E3; the other pages' dots take the words' colour at 25 %, 40 % with more contrast |  |
| carousel.dart | `_name` | Our design: Carousel A of sketch sheet E3, the name under a picture in 15 points |  |
| board.dart | `_phone`, `_pad`, `_mac`, `_between`, `_card` in the light on a white page | Apple's: Reminders shown as columns, read off the pictures of Apple's guides for iPhone, iPad and Mac, so a point out at most: columns of 307, 225 and 200, 17, 20 and 16 apart, cards 38 and 32 high with one line, 8 apart, with corners of 12 and 8 | support.apple.com, Reminders, 25 December 2026 |
| board.dart | the colours in dark mode and with more contrast, white cards on a grey page (a list's), how a card lifts, the place it would go to | Our design: Apple's pictures show neither |  |
| code_block.dart | every other number | Our design, on the system's fills and its fixed-width type: Notes, which has a block of the kind, isn't in a simulator |  |
| code_block.dart | `_size` | 13, Apple's Footnote, on a phone as on a Mac: some forty characters a line of a phone |  |
| confirm.dart | `_high`, `_macHigh`, `_inside`, `_behind` | The proportions of the slide that stops an iPhone's alarm (iOS 26.1: 356 by 104, its knob 4 inside, its words 11 behind the knob), at the height of a control in a page: Apple offers apps none | press screenshots, 25 December 2026 |
| confirm.dart | `_back`, `_runs`, `_rests`, `GlassHoldToConfirm` | Our design: the alarm can't be filmed in a simulator, and Apple has no button that fills |  |
| counter.dart | `_each`, `stagger`, `_fade`, `_slide`, `_travel`, `_blur`, `_least` | Apple's: fitted to three changes of SwiftUI's numeric text, light, 64 points. A digit fades, shrinks to .4 and blurs by .185 of its size on a critically damped spring of 348, and goes .43 of its size up or down on one of 235 with a damping ratio of .53; each sets out 85 ms after the one before it (mean error 1.3 %) | parts_count |
| follow_end.dart | its place, 36 and 28 across | Ours: Messages in the simulator (iOS 27.2) showed no way back to the newest message however far up its 45 messages it was scrolled; the key is a round key of glass as in our bars |  |
| fields.dart | `_suggested` | Apple's: the grey of iOS's predictions, #8E8E93 in light and dark mode, there and gone within a frame. Tab and the key behind the words are ours: Apple takes a prediction with Space, which a whole sentence can't be | screen recordings, iPhone 17 Pro simulator, iOS 27.2, 25 December 2026 |
| image_viewer.dart | `_opens`, `_closes`, `_turns`, `_zooms`, `_clears`, the bars, the strip, 40 between two pictures | Apple's: Photos | screen recordings, iPhone 17 Pro simulator, iOS 27.2, 25 December 2026 |
| image_viewer.dart | a Mac's sizes, the buttons at the sides and those that zoom, the caption | Our design: Photos on a Mac is a window of its own |  |
| lists.dart | `_TableRowState._comes`, `_goes`, the arrow's place and turn | Apple's: SwiftUI's Table with rows that disclose others. On an iPhone the arrow is at the end, a disclosure's in the ink, its point under the end of the line, and turns once the rows are still; what is inside is 20 further in and comes out on a spring of 259 ms, goes back on one of 300. On a Mac the arrow is 9 before the words, turns at once, and a level is 13 | screen recordings, iPhone 17 Pro simulator, iOS 27.2, 25 December 2026; a window of our own on macOS |
| lists.dart | the arrow of a wide table on an iPad | As a Mac's; Apple's wasn't seen |  |
| lists.dart | `_onCapsule` | Apple's: the other columns of a chosen row, and the line under its name, are (141, 195, 249) on the blue (0, 136, 255), which is the dark's second grey, #EBEBF5 at 60 %, over it. That is 1.9 to 1; white there is 3.5 to 1. With more contrast ours are white | Files in its list view, iPad Pro 13-inch simulator, iPadOS 27.2, 31 December 2026 |
| mentions.dart | a Mac's rows, corners and insets | Apple's: the suggestions under a text field, 22 high, 36 with a second line | WWDC24, session 10124 |
| mentions.dart | a phone's and an iPad's list | Our design, on the rows of our menus of glass: iOS has none. The piece is coloured words, as a tag in Notes |  |
| parts_meter.dart | `_high`, `_between`, `_dot`, `_free`, the names under the bar | Apple's: iPhone Storage in Settings | support.apple.com, 25 December 2026 |
| parts_meter.dart | `_macHigh`, `_macLine`, the callout | Apple's: the Finder's bar for a phone, with the pointer on it: 20 high, corners of 4, a callout 39 high whose tail takes the bar's colour | support.apple.com, 25 December 2026 |
| parts_meter.dart | how the others stand back while one is picked | Our design: an iPhone's bar doesn't answer |  |
| sound_bars.dart | `_each`, `_wide` | Our design: Voice Memos isn't in a simulator |  |
| swap.dart | `_fade`, `_replace` | Apple's: a critically damped spring of 158 on macOS and 179 on iOS, 170 here for both; a symbol .43 s on iOS and .45 on macOS | parts_swap, parts_swap_mac |
| swap.dart | `_frame`; `_Way.value`: 11 points, the wait of .1 s, rates 26.3 and 31.6 | Apple's: as `GlassPresence._turn` and `_Piece.soft` have them. The frame goes over on a spring of 12.566 damped by .7, what was on the glass is blurred away by 150 ms, and what comes sets off after 100 ms and is clear by 280; between them there is nothing on it for a frame or two | app_a.mov, app_a_int.mov, morph_A |
| swap.dart | `_whole` .42 s | Ours: by then both are done | |
| work_mark.dart | the signs, `line` | Apple's: the check, the question mark, the exclamation mark and the pause as large in their disc, and as thick, as those of SF Symbols at 24 points; the ring as thick as theirs. The turning arc, and the way from one state to the next, are our design | parts_marks |
| change.dart | `duration` | Apple's: light and dark change over in .49 s on iOS 27.2 | screen recordings, simulator, 15 December 2026 |
| style.dart | `GlassStyle.ice`: frost 2, thickness .4, rim light .75, shadow .8, milk .6, rim softness .8 | Ours, after ice: milky and matt, as rime with its air bubbles, so that nothing behind it keeps an edge; it bends less than glass, as ice's refractive index (1.31) is below glass's (about 1.5); a soft glow at its rim |  |
| style.dart | `GlassStyle.ice`: rigidity 1.4, bounciness 0, stickiness 0, growth 0 | Ours, after a solid: quick, never swinging past its place; it keeps its place and size under a finger and answers it with light |  |
| style.dart | `GlassStyle.soapBubble`: clarity .3, frost .45, thickness .25, shadow .2, rim film 1 | Ours, after a soap bubble: a film far thinner than glass, which hardly bends the page and lets more of it through where no words are read; a little frost so that words on it stay legible; the colours of thin-film interference only along its rim while it is pressed; almost no shadow |  |
| style.dart | `GlassStyle.soapBubble`: bounciness 1.05, stickiness 1.1 | Ours, after surface tension: a breath past its place, once, and clinging a little to glass near it; never so far that the next tab's name comes into a tab bar's lens |  |
| style.dart, pane.glsl | `barOptics`, `calmPage`: under the words and symbols on glass the page is frosted at least as under Apple's, and no more than that where the style has no tone of its own; on a style with frost below .25 so along the whole of a bar or a button that they lie on, eased in from .25 down to 0 | Ours: the page's own words never run into those on a bar, nor show bent in the ends of a clear one; a style's own frost shows around the words, in the rim and on glass without words |  |
| laws.dart, pane.glsl | `GlassLaws.toned`, `GlassLaws.frost`, `uToned`, `uApples`; `lookOf`'s `pane` | Ours: only glass with a tone of its own (`GlassOptics.milk`) keeps a brightness behind words and signs, and takes Apple's inks for more contrast on large panes. Any other has Apple's tone and Apple's frost there, up to its rim, and with them lets through what Apple's glass does; on a pane from 44 to 96 points across its frost goes over to Apple's |  |
| glass.dart | `keepInside`, `pageRoom`: 4 points in from the page's edges, eased over the last 6 | Ours: glass, and a tab bar's lens, of a style that moves in its own way stays on the screen however a finger grows or pulls it; Apple's glass moves as measured |  |
| style.dart | `FeelSprings.damping`'s .08 and 1.02 | Ours: the least damping ratio a bouncy feel goes to, and a little past critical for a feel with no bounce; a feel of 1, 1, 1 is Apple's springs unchanged |  |
| style.dart | `GlassSettings`: style, tint amount and glass for the parts in it, starting no page | Ours: Apple sets glass view by view (`glassEffect(_:in:)` with `Glass.regular`, `.clear`, `.identity`; `buttonStyle(.glass)` beside `.bordered`); here one widget for every part |  |
| change.dart | A part off glass: the colours of glass with Reduce Transparency (`GlassLaws.plain`), opaque (`GlassLaws.opaque`), no picture of the page; a button's face of its own (`GlassLaws.face`) | Ours, after Apple's Reduce Transparency; a button's after Apple's `.bordered` and `.borderedProminent` (see button.dart) |  |
| button.dart | `_GlassButtonState._bordered`: a button's face off glass | Apple's: on an iPhone SwiftUI's `.bordered` is (120, 120, 128) at .16 in the light and .32 in the dark, 233, 233, 235 over white and 38, 38, 41 over black, its words the accent (#0088FF, #0091FF), and `.borderedProminent` the accent, opaque, with white words. Held, in the light a quarter of the way to white with the words at .75 over it; in the dark the grey a twentieth of the way and its words a tenth, a colour a fifth under words at .75. Off, the grey with words of 194, 194, 197 and 82, 82, 87, prominent too. On a Mac black at .078 in the light (235 on white) and white at .078 in the dark (48 on 30), with words of black and of white at .85, not the accent, and Delete not red; held a tenth of the way to black in the light and to white in the dark (AppKit's push button held, which has SwiftUI's fill at rest); off 245 and 38 under words at .25, a colour at .69 under white at .5. Ours: opaque, where Apple's lets the page through: the grey Apple's makes over what it lies on where the package knows that (ground.dart: a card, a list's card, a column off glass, a page of the app's colour) and it is about as light as a light page (luminance over .7) or as dark as a dark one (under .05), else over white and black (30 on a Mac); on glass, as a sheet's, a popover's or a column's, it lets that through as Apple's does | own SwiftUI probe, iOS 27.2 simulator; SwiftUI and AppKit drawn offscreen on macOS 27.3; 25 December 2026 |
| button.dart | `_GlassButtonState._bare`, `_LetGo`: `GlassButton.plain` is in the accent, grey when it is off (197, 197, 199 over white, 70, 70, 73 over black); held, .3 of it is left on white and .39 on black from the first frame on; let go, half of the way back after .12 s, .9 after .26; its box is what is on it | Apple's: SwiftUI's `.borderless` button, which shows as much .04 s later, counted from the touch's end, as its picture comes that much after the touch | plain_light, plain_dark, iPhone Air, iOS 27.2 simulator |
| button.dart | `GlassButtonSize._pane`, `_GlassButtonState._lying`, `_sign`: `GlassButton.onGlass` | Its height (36, on a Mac 28), its icon (26 of 36) and its mark when it is chosen are those of a button of a `GlassButtonGroup`, which are Apple's; that a larger one keeps the icon's share, and that it goes pale on a pane that doesn't answer a finger, as a plain button does, are ours |  |
| button.dart | `_macFlatSmall`, `_macFlatMedium`, `_macFlatLarge`, `_flatCorner`: a Mac's button off glass is 20, 24 and 28 high with corners of 5 and 6 and round ends | Apple's: SwiftUI's `.bordered` and `.borderedProminent` in the small, regular and large control size are 20, 24 and 28 high; an edge of 5.0 and 6.0 fits their corners within .04 of a point, and the large one is a capsule; "Open" is 49, 57 and 61 wide | drawn offscreen on macOS 27.3 at 8 pixels a point, 26 December 2026 |
| button.dart | `_across`: a round button off glass is drawn 34.7 wide on an iPhone and 24 on a Mac, its sign 20 and 15.5: the star of cupertino_icons is as wide as Apple's then | Apple's: SwiftUI's round `.bordered` button is 34.7 wide with its star 18.7 wide on an iPhone; on a Mac it goes by its sign, 21 wide for a plus, 23 to 25 for most and 24 for a star 14.3 wide. Ours: one size for all signs, so that a row of them is even, in the room a round button of glass takes | own SwiftUI probe, iOS 27.2 simulator, 25 December 2026; drawn offscreen on macOS 27.3, 26 December 2026 |
| press_reach.dart | `barReach` 25 | Apple's: a finger slid off a bar's button, held and lifted, acts 20 points below and 15 beside the 45-point circle of SwiftUI's toolbar button and not at 25 and 20; 25 beyond the circle of UIKit's bar button item, not 30; nothing acts 40 or more past either | own SwiftUI and UIKit probe, iOS 27.2 simulator, the app's own log of 20 slides, 25 December 2026 |
| laws.dart | `GlassLaws.opaque`: a column off glass grey 228 in the light, 38 in the dark, under a sidebar's cool tint 228, 233, 237 and 39, 43, 47 | Ours, not Apple's: what a sidebar's glass shows over Stint's page (255 in the light, 30 in the dark), so that it stands apart from the page |  |
| lens.dart | The chosen tab's mark off glass: 237 in the light, black in the dark | As our glass draws it with Reduce Transparency, after Apple's |  |
| bar.dart | Off glass a bar's button in a colour of its own keeps it, flat and opaque and as deep as the app's colour (deeper only for more contrast), and one in a sidebar's head (`BarButtons`) has no background | Ours, after Apple's `.borderedProminent`: how a prominent bar button looks off glass is not measured |  |
| bar.dart | A `GlassButtonGroup` off glass has no background | Apple's: with SwiftUI's `sharedBackgroundVisibility(.hidden)` a bar's button is its sign alone, no circle, in the light and in the dark; UIKit's `hidesSharedBackground` not filmed | own SwiftUI probe, iOS 27.2 simulator, 25 December 2026 |
| group.dart | Glass of other settings stands apart; a union takes the first one's settings | Ours, as clear beside regular glass; the union as Apple's `glassEffectUnion` takes the first one's glass |  |
| laws.dart | `GlassOptics`: thickness times the lens's depth (at most .7 of the glass's half side) and its square root times the bevel's width (at most .32); frost times the detail blur and the take-up of detail; clarity towards an untoned page (above 0) or a flat tone (below); rim light times the rim's line and glow, on a large pane only 1 - `thin` of the way (`_lit`); shadow times its amount; milk that much of the way to one even tone, .955 in the light and .3 in the dark (`tone`); rim softness takes .85 of the line's strength, gives the glow half as much again over a width .8 greater, and fades the hairline outside the rim by .6 | Ours: each lever scales one of the measured laws, so that 1 (0 for clarity, milk and rim softness) is that law unchanged; a large pane keeps Apple's light on its rim, so that its edge shows no band of its own |  |
| laws.dart, pane.glsl | `GlassLaws._rimTakes`: towards the clear end of the Tint Amount, the take-up of detail at the very edge goes two fifths of the way that of the glass inside it goes, over the outer three fifths of the bevel; from the default on it is the glass's own | Measured: Apple's tab bar on an iPhone 17 Pro simulator at Tint Amount 0, 25 and 50 %, over the same list at the same place as ours, a title right at its top edge: the detail of the words its top rim shows mirrored, ours 0.98 to 1.12 times Apple's at each |  |
| laws.dart | `GlassLaws.softBlurAt`: past .4 of the Tint Amount towards its tinted end, regular glass's soft blur widens, to 1.55 times in the light and 1.2 times in the dark at the end | Measured: Apple's tab bar at five stops of the Tint Amount slider on iOS 27.2: its blur goes from 4 points at the default to 25 in the light and 19 in the dark at the tinted end (a fit, with `_frostShift`) | the Tint Amount sweep, simulator, 23 December 2026 |
| laws.dart | `GlassLaws._toneShare`: the share of the way to the glass's own tone, white in the light and its tone over black in the dark, that the Tint Amount takes it, away from it below 0: in the light .375 of the amount towards the tinted end and .25 towards the clear end; in the dark a sheet's .5 and .08, other glass's .5 - .1 `thick` and .27 `thick`, `thick` how far past small the glass is; none for clear glass, nor with Reduce Transparency or Increase Contrast | Measured on iOS 27.2 at five stops of Apple's slider, on a tab bar, buttons, a search field, a menu and a sheet over a photograph, white and black: in the light all glass moves alike, in the dark small glass keeps its tone on the clear side and changes its blur alone (a fit) | the Tint Amount sweep, simulator, 23 December 2026 |
| laws.dart | `GlassLaws._frostShift`: regular glass's frost moves by .8 of the amount towards the clear end and by the amount towards the tinted end, within 0 and 2 | Ours, by eye against the same captures: towards the clear end the glass takes up more of the page's detail, towards the tinted end less, down to none |  |
| laws.dart, pane.glsl | `GlassLaws._clearScatter` | Apple's: at 50 % of the slider clear glass is as above; towards 100 % it goes over evenly to the page's soft colours (.3 of the way at 65 %, .6 at 80 %, all at 100 %), and its tone and the light at its rim stay; at 25 and 0 % it shows more of the page's detail. Ours: .9 of the way to a sharp page at the clear end. The detail left inside is within .6 of 255 of Apple's at all six | sw_0, 25, 50, 65, 80 and 100: the side-by-side app's tenth scene, a clear button over a photograph, light and dark, 26 December 2026, iPhone Air simulator, iOS 27.2 |
| pane.glsl, lens.frag | the rim film: a band 1.4 points deep inside the rim, brighter above (.55 + .45 of its strength), three colours a third of a turn apart at half their strength, their phase .9 of the way along the long side, .35 of the way across and .004 of its place on the page in points, a fifth of a turn more as it is pressed; only while it is touched, never on glass whose short side is past 100 to 140 points, nor under a dye; a lens the same while it is up | Ours: the colours of thin-film interference, as they show where light glances off the edge of a bubble, several at once and drifting as the glass moves; at rest and on large panes the glass stays calm |  |
| group.dart | `_thread` 2.6, `_rest` | Ours: glass reaches for glass near it over the spacing times the stickiness where that is below 1; above 1, pieces that have flowed together reach further as they are pulled apart, 2.6 points for each point past half the spacing, up to the spacing times the stickiness |  |
| group.dart, pane.glsl | a piece's `thread`: its tint reaches half as far again as the spacing grew past its rest | Ours: a thread drawn out of a tinted drop keeps the drop's tint along its whole length |  |
| lens.dart | `_LensLayer._material` | Ours: the lens takes the page style's rim film as it rises, so that a soap bubble's tab bar lifts a drop with the same colours along its rim |  |
| lens.dart | `LensFeel.recoil`'s .06 | Ours: a lens of any feel but the standard one stays within its bar as it springs back from a stretch |  |
| lens.dart | `LensFeel.felt`: the page drawn from thickness times as far out at the rim, over the square root of it times the reach; no colours parted at its rim; the shadow and the line times the shadow and the rim light; its springs rated by the feel, its sway and swing times the stickiness up to 1, its jolt times (1 + stickiness) / 2 | Ours: each lever scales one of the measured laws of the lens, as on the glass under it; a style's lens shows its own body at the rim, where Apple's parts colours |  |
| charts.dart | `_cap` | The look's fonts: Roboto's capitals stand .71 of the size |  |
| charts.dart | `_GridPainter`: a label along numbers has the room up to the next line less 4 | Apple's: a label is cut with "…" and every tick keeps its line and its label; the plot's far end has a line alone. Swift Charts on macOS 27.3 needs 5 to 5.7 points more than the words (59.0 wide: whole at 65.3, cut at 64.0; 34.4 wide: whole at 40.0, cut at 39.4). Ours are the 2 points between the line and the words, as measured on iOS, and 2 before the next | our own chart drawn off screen at sixteen widths, with dates and numbers, at 11 and 20 points |
| charts.dart | `_rule`, `_calloutFill` | Apple's sample: the selection pattern of WWDC23 session 10037 (a RuleMark in grey at 30 %, 221 on white and 43 on black); the callout's fill is our probe's own plain grey at 12 % on a card (241), opaque, as Apple shows no glass in a chart's annotation | d_bar, d_line, d_*_pickglass |
| charts.dart | `_calloutTouch`, `_calloutDesktop` | Apple's sample: Caption over Title 3 in bold, 12 on 16 and 20 on 25, 6 round them. With a Mac's sizes its Subheadline and Title 3, 11 on 14 and 15 on 20 (Human Interface Guidelines, Typography); the corners of 8 and the room of 9 and 5 ours |  |
| check_circle.dart | `diameter`, `_large` | Apple's: a list's selection circle in edit mode, 22 beside 17-point body text and in step with the text up to 23 points (29.8 there), then 28.4, 33.3, 32.0, 37.6 and 41.8 beside the five accessibility sizes' 28, 33, 40, 47 and 53 points, on iOS 27.2 | checks_all00_l to checks_all11_l (the twelve text sizes), checks_n0_l, checks_n0_d |
| selection_frame.dart | `_fill`, `_line` | Apple's: the frame over a grid of cards (`NSCollectionView`) is black at .098 and its line, one point wide, .333 in all, on white and on a blue; in the dark white at .098 and .32; the same with more contrast; its corners are square, and the cards lie over it | a program of ours on macOS 27.3, drawn without a window on the screen, 31 December 2026 |
| chip.dart | `_GlassChipState._ground` | Ours: on a white page the grey of a segmented control's ground, dense enough that a chip's words read well on any page, still better with Increase Contrast. Apple has no such chip |  |
| choice.dart | `_move`: which place is chosen | Apple's: the place the finger is over as it lets go, wherever it holds the lens; the old place holds on until the finger has left where the lens rests on it: a tab 53.3 points from its middle (changed between 51.7 and 54.7), a segment of 126.7 points between 60.7 and 66.7 | tabgo, tabgo2, seggo: an iPhone Air simulator, iOS 27.2, 36 places, two rounds with the same outcome |
| choice.dart | `overlap` | Apple's: the tab bar's lens at rest, 13.1 wider than its place | c_tabsb1 to c_tabsb3, frames before the touch |
| choice.dart | `_swing`, `_lag`, `_top` | Apple's: the stretch's spring is pushed by .0072 of the change of a speed felt with a lag of .26 s, at most 880 pt/s (a fit) | drag and flick scenes of tabs and segments |
| choice.dart | `_click` | Ours: on a desktop, how long a mouse press on a segmented control on a page may last and still be a click that moves the selection without a lens; on tabs a mouse's press is a finger's |  |
| choice.dart | `GlassChoice.segments` with `macBar` | Apple's: in a Mac's toolbar the lens goes to a pressed segment as the mouse goes down, is there within .3 s, stays while it is held and has gone back to the plain mark .2 s after the release | our own window on macOS 27.3, filmed at 60 frames a second on 22 December 2026, light and dark |
| choice.dart | `_macSegments`, `_give` in a Mac's bar | Apple's: a lens over a mark of 51.5 by 28 grows to 73 by 45, its glass with it, and gives 2.6 when it is pulled 42 past the last mark's middle. The other laws are those of a finger's lens | our own window on macOS 27.3, filmed at 60 frames a second on 22 December 2026 |
| motion.dart | `segmentsTouch` | Apple's: a mouse makes the row's glass 2.6 larger from the first frame until it lets go, 8 from its neighbour at rest, and lays neither light nor shade on it. A finger's answer is a bar's | the same films, light and dark |
| choice.dart, tones.dart | `macLineEdge`, `_Lines._clear` | Apple's: a hairline between two segments of a Mac's control stays 5 from the upper and lower edge of its 28, and none stands beside the chosen one. Ours: it is all there again once the lens is 12 away | our own window on macOS 27.3, drawn at 2 pixels a point on 24 December 2026, light and dark |
| segments.dart | `_Look.bar`, `_Look.macBar` | Apple's: in a bar 48 high, words of 15 points in one weight at every text size, the chosen one's mark 4 inside its place, and no trough; on a Mac 36 high, words of 13, the mark 7 % darker than the glass in the light and 9 % lighter in the dark. Ours: with more contrast 12 % and 14 % | segbar, segpad (iOS 27.2, light, dark, over coloured squares, right to left, larger text); our own window on macOS 27.3 |
| segments.dart, lens.dart | the `BarPiece` in `build`, `_LensLayer._flat` | Apple's: at the end of a page's bar the control's glass stays as another page comes in, blurs from .12 to .28 s and becomes that page's buttons; on the way back its grey mark is there from the first blurred picture. In the title's place it goes with its page. Ours: the mark in such a picture is as much darker as on glass over a plain page | segpush (an iPhone 17 Pro, iOS 27.2, light) |
| bar.dart | `GlassBarItemPriority`, `GlassButtonGroup.overflow`, `_Ellipsis`, `_Apart`, `_TitleRow`'s room for the end | Apple's: bar buttons fold by `visibilityPriority` (low first wherever they stand, then automatic, high last; of two alike the later one), what stays keeps its order; 6 icons fit at 402 points, of 8 five stay with ··· as the capsule's last button, 4 with a button at the start; the title gives way; ··· in a bottom toolbar on a circle of its own 12 from the capsule; the menu lists the folded buttons in bar order then the app's `toolbarOverflowMenu` rows, 250 wide, rows 42, opening out of the capsule; ··· three dots 4 points across, 7.8 apart. With a Mac's sizes the sign is », drawn by us at the weight of the bar's chevron: no capture of a Mac toolbar that has run out of room yet (its size, place and menu are to be measured); an inline title cut short keeps at least 88 points from its start to the buttons' glass (a long title still there 89.7 from it, gone at 87.7, the same for titles of 13, 24 and 40 letters), a shorter title is cut down further ("N…"), and the title goes altogether while buttons are in the ··· menu (the same room shows "N…" with six that fit, nothing with five and ···); on an iPad the same. That a hidden title is still read by a screen reader, and that a short one goes once less than half of it would show (iOS cuts it to a lone "…" and then to a clipped letter), are ours. The » menu hangs under the » because a menu belongs to what was pressed, not from a capture | ovf1223, title1224 (inline titles with 1 to 6 buttons and with a bar of a set width, 24 December 2026): our own SwiftUI app (public toolbar API), iPhone 17 Pro simulator, iOS 27.2 (24B8117), 23 December 2026, light, dark, larger text, right to left, on its side |
| menu_icons.dart, menu_item.dart | `MenuIcons`, `MenuHeading`, `menuLines`, `menuUpwards`, `GlassMenuItem.closeOnActivate` | Apple's (`ControlGroup`, `Section` with a header, `menuActionDismissBehavior(.disabled)`): icons in boxes with corners 22, on an iPhone 4 apart and 57 high with a label of 12 points, 31.7 without; on an iPad 6 apart, 52 with a label of 11, 35.5 without; two or three with labels or four without, the rest rows under them; one that is on has a grey ground and no check; a heading of 13 points medium in the secondary tone, on an iPad 12, in line with the rows' words, wrapping; a menu that opens upwards has the icons at the foot and each heading still over its rows; a row that keeps the menu open changes its check and nothing else; at accessibility sizes those with labels are rows. Ours: the number alone decides about the labels; a screen reader hears a heading as one; the arrows along the icons and back to the one they came from | an app of our own on an iPhone 17 Pro and an iPad Pro 11-inch (iOS 27.2, 31 December 2026): its accessibility frames, light, dark, right to left, three larger sizes of text, menus over and under their button |
| desk_menu.dart | `_iconHigh`, `_iconWide`, a heading | Apple's: icons 31 high and 33 wide without a gap, all in one line; a heading of 11 points semibold in a row 24 high; the line between groups 11. Ours: the accent under the marked icon, the grey ground of one that is on, the label as a tooltip, the arrows, and the line before a heading, which AppKit leaves to the app | the sizes AppKit gives such a menu on macOS 27.3; none was seen on a screen |
| bar.dart | `_TitleRow`: where a bar's title stands | iOS 27.2 on an iPad Pro 11-inch (834 wide) and an iPhone 17 Pro: the inline title is in the middle while it keeps clear of the buttons' glass at the end (still there 14.5 points from it, at the start at 9.5); otherwise it stands at the start, 12 points after Back's glass (iPad: Back 10 to 54, title at 66; iPhone: 16 to 60, title at 72). Ours: 12 points on both sides | b2_1223/title_ipad, title_phone (iOS 27.2, 24B8117, 24 December 2026) |
| bar.dart, page_follow.dart | `GlassNavigationBar.hidesOnScroll`, `backOnScrollUp`, `PageFollow` | Apple's (`toolbarMinimizationBehavior(.onScrollDown, for: .navigationBar)`): under a finger the bar goes with the page, the page's top inset going from 116 to 62 point for point; let go of before that, it is back in about 15 frames (.25 s); once gone, scrolled up 8 points it stays away and 16 bring it back (in about 16 frames, .27 s); with `.atScrollEdge` only at the top, brought there by a throw. Its title and buttons go up with the page point for point, blurring (a sigma of about 2 points by 40 points up) and fading (about half their ink left 26 points up, a quarter at 37, none by 46). Only the navigation bar goes; a bottom toolbar stays. Ours: the rules for going and coming back are the tab bar's (64 points down there, the bar's 54 here; 16 up; back at the top at speed); a wheel and the keys take it in its own time (.18 s away) rather than point for point; its title and buttons go up with the page, fading as 1 - (up / 46)^1.3 and blurring by a sigma of up / 18 (fitted to the films, light and dark); the page under it keeps its padding (what shows is the same); a key that brings the focus to one of its buttons brings it back; it stays while a menu of its is open, something in it has the focus or a page lies over its own, on a page too short to scroll its height, and with a Mac's sizes (macOS has no such bar) | b2_1223 (iOS 27.2, 24B8117, 23 December 2026) |
| bar.dart | the soft edge of a bar that hides on scroll; the edge's first 6 points | Apple's, iOS 27.2: over a black page in the dark a bar's edge (`.automatic`, which on an iPhone over a ScrollView or a grouped List measures as `.hard`: an even veil of about .52 in the light and .56 in the dark, 8 over black, ending at the bar's foot) grows evenly over the first 6 points of the page that go under the bar (1 of 6 at 1.3 points, full at 6 to 6.7), also while a large title folds. With `toolbarMinimizationBehavior(.onScrollDown)` the page's inset follows the folding title and the leaving bar, so nothing goes under them and no edge shows on the way (0 over black all through); once gone there is none (0 in the status bar's band too); scrolled up it is there in full as the bar comes back, its foot coming down with the bar's. Ours: the page keeps its padding, so the edge counts only the page past what the fold and the bar's way have taken, and none once the bar has gone | b4_1224 (fadein_d, fold_large_d, hide_inline_d, blocks_*, grp_*), b2_1223/dark (iOS 27.2, 24B8117, 24 December 2026) |
| scroll_edge.dart | `GlassScrollEdgeStyle.soft` | Apple's, iOS 27.2, `scrollEdgeEffectStyle(.soft, for: .all)`: the veil is the page's own colour (white; a grouped page's F2F2F7; black in the dark, so 0 over black), .497 of it in the light and .597 in the dark down to 72 points over the bar's foot, then .936, .875, .811, .728, .63, .519 and .4 of that at 56, 44, 36, 28, 20, 12 and 4 over it, .34 at the foot, .282 to .032 at 4 to 28 under it, nothing by about 38; no line; blur 3.96 (3.65 in the dark) easing to nothing over the same; no stronger colours (red at the top in the light 255, 126, 126). Under the veil lies a second, wide blur of 31 points, mirrored at the screen's sides: two plain colours side by side read .62 of it in the light and .49 in the dark from 98 to 58 points over the foot, .5 (.39) at 30, .34 (.25) at 12, .2 (.14) at the foot, .1 (.07) 12 points under it and nothing by about 34; the rest is the near blur. Ours: that veil as a gradient to 34 points under the foot, the page blurred 3.95 (3.65) down to 31 points over the foot and 2.2 (2.0) under that, with the wide blur at those shares under it, all giving way to the page itself from 8 points over the foot to the band's end. Over the two colours within 2 levels on average, day and night, and up to 14 within 5 points of the line between them, where our near blur is a little softer. Over the five blocks within 2 levels, day and night | b4_1224 (blocks_soft, blocks_soft_d); steps_1224 (st_bw, st_red, st_line, st_side, st_bw_d, st_red_d) (iOS 27.2, 24B8117, 24 December 2026) |
| scroll_edge.dart | `_EdgeLayer`, hard: `_cover`, `_light`, `_wide`, the .64 and .52 of `wholeOn`, `_low`, `_high`, `_foot`, `_line` | Apple's: what scrolls under a hard edge, blurred, is c; 136 + .5 S(c) shows on a light page, 8 + .4 S(c) on a dark one (S: the next row). Of c .64 on a light page and .52 on a dark one is a blur of 31 points that sees the band alone, mirrored at its four sides, so that colours reach the screen's sides and nothing below the band is seen in it; the rest is a blur of 4.4 (4.1) points, over the last 31 points of 1.4 to 2. One fit over 16 stills, the page under each rebuilt from the others: rows on white and on black, a photograph, eight places each, light and dark. Ours is .4 to 1.9 levels off on average, 3 to 8 before. The last row of the screen's pixels in the band is a tenth black, on a dark page a tenth white: 255 is 230 there, 137 is 123, 8 is 33, 110 is 124 | lanes/phones side: edge (el-apple, ed-apple), Glass Check's own SwiftUI scene, iPhone Air simulator, iOS 27.2, 26 December 2026 |
| scroll_edge.dart | `_stronger`, `_folded` | Apple's, iOS 27.2: under its hard edge (`.automatic` on an iPhone) S takes each colour 1.25 times as far from its Rec. 709 grey, unclamped before the veil: red 255, 129, 129 on a light page and 130, 2, 2 on a dark one, blue 133, 133, 255 and 6, 6, 133, greys as without. Ours: the same, with our veil in one colour filter that each look at the page is drawn through, so that the clamp comes after both and no layer is added. Glass on the edge sees the colours as strong. A scroll over the photograph costs the same with it as without: raster .74 to .75 ms a frame | b4_1224 (blocks_hard, blocks_hard_d) (iOS 27.2, 24B8117, 24 December 2026) |
| scroll_edge.dart, bar.dart, toolbar_search.dart | `_thinBehindField`, `past`, when a bar's edge is soft by itself, `TitleEdge` | edge, edgeuse, edgeblock: an app of our own with SwiftUI's List and ScrollView in the simulators of an iPhone 17 and an iPad Pro 11-inch (M5), iOS 27.2, 31 December 2026. Over F2F2F7 a bar without a search, or with one that goes in as the page is scrolled, reads 251, 252, 255 beside the cards, with a small and a large title alike, and over a page all of that grey 255: the hard edge. With a search that is always there it reads 242, 243, 247, without a line, and 0 to 4 over black: the soft edge. Over a black page on white (F2F2F7) that one reads 127 (121) down to 76 points, 125 (119) at 116, 120, 102, 74, 43, 17, 2 and 0 at 124 to 172, every 8: the field lies from 116 to 160. White on black in the dark: 102, and 112, 132, 165, 204, 235, 251 and 255. While the search is open on an iPhone, white on black: 139 at 4, 140, 148, 162, 186, 216, 243 and 255 at 12 to 60, with the field from 62 on; in light mode over black that still showed no veil at all, and ours has the same share as in the dark. On an iPad the bar reads the same as on an iPhone at rest; its open search is not measured. With scopes ours reaches to their foot, not measured |
| scroll_edge.dart | `_hardOnMac`, `_mac`, `_through`, `_greyed`, `_line` of it | mac_hard and macedge: a window of our own behind all others with SwiftUI's NavigationSplitView, a ScrollView under its toolbar and `scrollEdgeEffectStyle(.hard, for: .top)`, macOS 27.3.1, 31 December 2026. Over black, white and grey (808080) 211, 255 and 234 on a white page, 34, 77 and 56 on its dark one (1E1E1E); red 255, 210, 210 and 77, 32, 32: .17 of what lies there, the colours no stronger, in light and dark mode alike. Black on a page of F2F2F7 reads 207, 207, 211, on a red one 209, 10, 10: the page's colour, .815 of it over 10 and at most 211. One blur, the same from top to foot: a step from black to white takes 5.6 to 6 points each way to .84, and no colour reaches further. The line is the first row of pixels after it, on the page as it is: .1 black, in the dark .07 white. Without a style, and with `.soft`, a Mac's reads 143, 255 and 200 on a white page, about as an iPhone's hard one, and 31, 127 and 78 in columns on its dark one (1E1E1E); a page all of black there reads 27, all of white 129, and on a black page 8 and 110: in the dark .4 of what lies there, as on an iPhone, over 8 and .615 of the page's colour (`_lifted`; F2F2F7 reads 153, red 166, 6, 6). On a light page of F2F2F7 black reads 130, 130, 132; ours 136. Ours without a style and with the soft one is that |
| bar.dart, toolbar_search.dart | a bar that hides on scroll with a search under its title | Apple's, iOS 27.2, SwiftUI `.searchable` in the navigation bar's drawer with `toolbarMinimizationBehavior(.onScrollDown)`: scrolled down, the field goes first and then the bar, which comes back on the way up without it; with the drawer's `.always` the title row goes, the field goes up from 116 to 62 under the status bar and stays, the page's inset going from 170 to 116, and the edge stays under it. UIKit's `hidesBarsOnSwipe` with a search controller puts the field at the screen's foot on iOS 27, so it isn't the one to follow. Ours: the field takes the page in first as before, and the bar's way up takes a field that stays with it | srch1224 (sw_large, sw_inline, sw_large_always, ui_large, ui_inline) (iOS 27.2, 24B8117, 24 December 2026) |
| bar.dart (GlassBarRoom) | A search under a small title out at first; under a large one hidden till pulled | iOS 27.2 (24B8117) simulator, own SwiftUI probe, .searchable navigationBarDrawer(.automatic), toolbarMinimizationBehavior .never: inline title shown at rest over a List and a ScrollView, 80 rows and 3 (8 of 8 runs); large title over a ScrollView hidden (6 of 8), over a List shown (7 of 8); UIKit UISearchController stacked, hidesSearchBarWhenScrolling default: hidden under both titles. Our large title follows the ScrollView and UIKit. |
| bar.dart (bar's ride, TitleField.stop) | A staying search under a bar that hides: flat till it has taken the bar's place, glass from there till the page is at its top | same probe, .navigationBarDrawer(.always) with .onScrollDown: fill 237 light (26 dark) while it rides up 54 points with the page, rows already under it; glass (250 light, 30 dark) within 0.17 to 0.2 s of reaching 62; with the bar back over rows it stays glass (252 at 116); back at the top it is flat 0.15 s after it is at 116. With .never it is glass from the start. srch1224b c_*, h_inline_l, h_inline_d (film, every frame) |
| bar.dart (`staying`), stuck_heads.dart (`HeadLayer._edge`) | The edge under a large title with a search that stays, and round a header under a bar that has gone | Apple's, SwiftUI `List`, `.plain` and `.insetGrouped`, `.navigationBarTitleDisplayMode(.large)` with the drawer's `.always`, a drag of 40 points a second: no edge while the title goes, over cards too; it comes as the field stands at 116, and over cards it ends at the field's foot, 160, where a row's words are sharp again from 160.3. With `.onScrollDown` and no search the header of a plain list stands at 62 once the bar has gone, with the hard edge and its line round it | act_findlarge, act_hide (iOS 27.2 simulator, 31 December 2026) |
| bar.dart (large title) | A subtitle under a large title: 11 points in the subtitle grey, 38.33 under the title's top, 16 in; the title 3 lower than alone; the bar 19.33 higher | iOS 27.2 (24B8117) simulator, own probe in SwiftUI and UIKit, navigationSubtitle with a large title: on 402 wide "Inbox" 16,122.7 (119.7 alone), "12 unread" 16,161 13.3 high, ink 133/133/139 on 242; the bar 62 to 187.3 (168 without). On an iPhone Air (safe area 68) the letters stand on 158.0 alone, over a plain, a grouped and an inset grouped list and over a page without one, and on 161.0 over a subtitle, that on 177.3; the bar ends at 174 and 193.3. An iPad Pro 11-inch upright (safe area 32) has the same places under its safe area: 122, 125 and 142, the bar's end at 138 and 157.5. Earlier the title was thought to go 5 up, from a capture whose title had a line of the app's own under it (`largeSubtitle`, 127.7). |
| lists.dart (GlassBadge on a bar button), bar.dart (BadgeRoom) | Its end 2.7 past the button's place, its middle 7 under the glass's top; a longer count grows towards the start | same probe, .badge on a toolbar Button: 3 on Bell (286 to 325.3, glass 61.33 to 105.33) at 310 to 328, 59.33 to 77.33; 128 at 299.67 to 329; read out as the button's value "3 items". b2_1223 u_sub, u_large, u_sub_d |
| lists.dart (GlassBadge.dot, BadgesOff), bar.dart (_rowOf) | The dot is a one-figure count's capsule without the figure, in its place; a folded button's badge is left out of its ··· row and of ··· | iOS 27.2 (24B8117), own UIKit probe: UIBarButtonItem.badge .indicator(), .count(3) and .string("New") on a bell: dot and 3 both 310 to 328, 59.33 to 77.33; "New" 295.33 to 329. A UITab badgeValue "" and "3": both 18 (18.33) at 167.33, 797. Bell folded into ···: the row shows the bell and its name, no badge, no value; ··· has none. SwiftUI's .badge(3) on a folded toolbar button the same. |
| bar.dart (_TitleLines) | Title and subtitle in the middle of each other; both at the start where one is cut | same probe, navigationSubtitle under an inline title: "12 unread" centred under "Inbox" at 173/181.3; a long one cut at 270, "Inbox" and it both at 16. At the largest text without accessibility sizes the bar with a large title and subtitle ends at 196.33 (ours 196.93). b5_1224 s_long_inline, s_xxxl*, s_collapse |
| choice.dart | `_calmTabs` | Apple's: the tab bar's lens follows a finger on a spring of 37.6 rad/s, damping 1.22, and goes to a tapped place .02 s after the touch; where there is less to move (Reduce Motion), it does so as a flat lens | t_drag_slow, t_tap1, t_tap3 |
| choice.dart | `_RenderBadges._smaller` .91, and that a badge doesn't grow with its tab | Apple's: a TabView of five tabs, the first with a badge of 3, on an iPhone 17 Pro (iOS 27.2 simulator, 402 by 874), light and dark, held for 3 s, slid over and held beside: the sign and the name grow, the badge stays in its place on the bar, 17.3 wide where the bar shows it 19 beside the lens, and as much nearer to the lens's middle. Where the rim passes over it Apple's is bent; ours lies over the glass and stays whole, our own rule | badge_1228 (sim/out/b_film, b_s016 to b_s067) |
| choice.dart | `GlassChoice.rail` and its `ends` | Ours: Apple makes no upright tab bar. The tab bar's lens (`_tabs`) turned upright: at rest its mark is `overlap` higher than its place, as the bar's is wider, with half of that before the first place and after the last; as it rises it grows 16.6 points along the rail and 16 across it, and what is on it 1.16 times; at the ends it presses against the glass 3 points past the first or the last place, shorter along the rail and wider across it, and the icon and the name there keep to its middle |  |
| concentric.dart | the rule in `_Follows.corners` | Apple's: a `ConcentricRectangle`'s corner is its container's less the larger of the two distances to the container's sides, never under 0 nor over half its own shorter side, and more outside the container; its `minimum:` holds for each corner, `isUniform` makes all four as the largest, and a capsule counts as half its height. Read as numbers (`GeometryProxy.concentricCornerRadii`) in 23 boxes on iOS 27.2 | cc_laws, cc_shapes |
| concentric.dart | what is a container | Apple's: the screen, a sheet, a popover, an inset list's first and last row, a shape an app names. A `GroupBox` tells none; ours, a `GlassCard`, does: our design | cc_screen, cc_sheet, cc_medium, cc_cover, cc_popover, cc_list, cc_group |
| concentric.dart | four alike in a group (`placedGlass`) | Ours: a piece in a `GlassGroup` has one radius, that of its roundest corner | |
| tones.dart | `macBlue` | Apple's: with the system's blue a Mac draws a menu's marked row, a progress bar and `NSColor.controlAccentColor` in 0, 122, 255 in light and dark; a switch, a slider's line, a chosen segment, a checkbox and a radio button in 0, 120, 249 and in the dark 6, 126, 255; buttons and toggles in a toolbar within 7 of it. Ours: the one blue for all of them, for words and for what an app asks for. With more contrast an iPhone's, as we can't switch that on here | a screenshot of a pop-up button's menu, macOS 27, turned over from Display P3 (52, 120, 246 there); AppKit's and SwiftUI's controls drawn off screen in sRGB (mac_c6), macOS 27.3 |
| tones.dart | `macLink` | Apple's: `NSColor.linkColor`, 0, 104, 218 in the light and 65, 156, 255 in the dark, which SwiftUI draws a link in too. With more contrast in the dark an iPhone's accent: ours | read through the public API and drawn off screen, macOS 27.3, 31 December 2026 |
| glass.dart | `accentWords` | Ours: with a Mac's sizes words in the system's blue on dark glass are in `macLink`, 3.84 to 1 on the glass over a dark page where `macBlue` has 2.70. On a page and a card they are `macBlue`, as Apple's |
| desk_menu.dart | the panel in `_Panel.build` | Apple's: a Mac's menu is regular glass. Over a page of (30, 30, 30) it is (58, 58, 58) to (59, 59, 59), over white (253, 253, 253), and the page's words come through it blurred. Labels at 85 % of the ink; a separator at 10 % in the light, 14 % in the dark | p_sort_l, p_sort_d: a menu captured with the window under it, macOS 27.2 |
| desk_menu.dart | `_off`, `_signGap`, `_keyGap`, `_keyWide`, `_signSide`, `_ErasePainter` | Apple's: over a photograph the words that are on cover 85 % of what is behind them, those that are off and every shortcut 24 to 29 %, light and dark. Signs and letters 9.5 high; ⌘ 9.5 wide, ⇧, ⌥ and ⌫ 10.5 to 11, their middles 13.5 to 14 apart; the last key's middle, ⌫ too, 24 to 24.5 from the trailing side. Our panel at the same places is 0 to 9 levels off the Mac's in the light, up to 24 darker in the dark | macrun 18_menu, 24_dark_menu: a menu over a photograph in our own window, recorded on screen, macOS 27.3, two pixels a point |
| desk_menu.dart | the line of a row's words, check and keys | Apple's: the middle of the capitals half a point under the row's, in every row, light and dark (117 to 135 and 165 to 183 of two pixels a point, ours the same) | p_sort_l, p_sort_d, macrun 18_menu, 24_dark_menu |
| desk_menu.dart | `_off`, `_strongShortcut` | Apple's: a shortcut is as pale as the words of a row that is off, 25 %. Ours: with more contrast 60 % | macrun 18_menu, 24_dark_menu, as above |
| desk_menu.dart | `DeskAnchor.over`, `_before`, `_Panel.least` | Apple's: the menu of a pop-up button lies over it, the row checked over the button's words, as wide as the button and 12.5 before it. Its panel is (80, 81, 81) over a page of (38, 39, 39) with buttons of (52, 53, 53), a light line on its rim | a screenshot of VoiceOver Utility on macOS 27, dark, two pixels a point, 2026-12-22: a button 159.5 by 24, its menu 160 by 82 |
| desk_menu.dart | `_second`, the second line's 11 points | Apple's: `NSMenu.size` on macOS 27.3 of menus that were never shown. A row is 24 high, one with a subtitle 36, each by itself; the menu is as wide as a subtitle in the system font at 11 points, within .3 | menu_size, 1 January 2027 |
| desk_menu.dart | The second line at 50 %, with more contrast 60 %, white on the marked row; both lines, the check and the chevron in the middle of the row | Ours, until a Mac's menu with subtitles is seen |  |
| laws.dart | `GlassLaws.lightest` | Ours: under a menu's small white words dark glass gives back .112 of the light at the most, so that they read well over a white page or a bright photograph; up to two thirds of that it is as it was. Clear glass has no limit: Apple's stays as it is under white words, whatever the page and while it moves, and its Human Interface Guidelines ask the app for a dark layer of 35 % over bright content | ct_light, ct_dark, ct_move |
| choice.dart | `chosenHold` | Apple's: the chosen tab's sign and name are the accent over any page, and nothing holds them or their place; ours are within 10 of 255 of its sign and 2 of its place over fourteen pages of one colour, light and dark (test/chosen_tab_colour_test.dart). A rail, which Apple doesn't have, does the same. Ours: with more contrast they get darker in light mode and lighter in dark mode, as far as they read well | side by side g2, an iPhone Air's simulator, iOS 27.2 |
| laws.dart | `GlassLaws.shadow`, where it is `read` | Apple's: the shadow round a Mac's menu of 181 by 141 points, .21 black in the light and .24 in the dark, spread 17, 10 lower; fitted on its four sides against the same window without it, to .001 | 18_menu and 00_window, 24_dark_menu and 20_dark (a small Mac app, macOS 27.2) |
| edit_menu.dart | `_comeWait`, `_down`, `_up`, `_ghostWait`, `_ghostTime`, `_shrink` | Apple's: the edit menu's motion, fitted frame by frame | b_edit_md, b_edit2 e5, e6, e7, e0_more |
| edit_menu.dart | `_off` | Apple's: the capsule 15 under the selection's line | b_edit |
| edit_menu.dart | `GlassEditMenuItem._select`, `_Glyph.word` | Apple's: at a caret in some text the menu offers Select, then Select All; Select takes the word there. Ours: the mark, a word between the two knobs of its selection; and no AutoFill, for which Flutter offers nothing | m9field: the side-by-side app's ninth scene, 26 December 2026, iPhone Air simulator, iOS 27.2 |
| edit_menu.dart | `systemEditItems`, `_Selects._menuAgain` | Apple's: after Select and after Select All what is selected has its two knobs, and the menu is there again with what can be done with it. On an iPhone a field shows iOS's own menu, filled by Flutter: both entries are ours in it | sel: the side-by-side app's ninth scene, 26 December 2026, iPhone Air simulator, iOS 27.2 |
| edit_menu.dart | `_deskRows`, `_editGroup`, `_otherGroup`, `_deskGroupOf` | Apple's: the menu AppKit gives a right-click in an `NSTextField`, an `NSTextView`, a selectable label and an `NSSecureTextField`, read with `NSView.menu(for:)` in a window that was never shown, macOS 27.3. Look Up and Translate, Search With Google, Cut Copy Paste (with Paste and Match Style), Share… are groups of their own; Cut, Copy and Paste are grey where they can do nothing, Paste with nothing to paste and in words that can't be changed; a selectable label has Copy alone; a secure field Cut, Copy, Paste, Delete and Select All with no lines. What Flutter can't carry out is left out. No marks: from macOS 27 on AppKit "will typically hide images" of a menu's items | mac_edit; `NSMenuItem.image` in AppKit's public header, macOS 27 SDK |
| edit_menu.dart | `_list` | Apple's documentation: on an iPad a secondary click makes `UIEditMenuInteraction` show a context menu, where `presentEditMenu(with:)` shows an edit menu. Not filmed | UIKit's reference for `UIEditMenuInteraction`; WWDC22, "Adopt desktop-class editing interactions" |
| fields.dart | `_black`, `_white` | Black and white, named for reading |  |
| step_pane.dart, fields.dart | `_trough`, `_held`; the minus and plus 13 long, 1.75 thick (`_glyph`) | Apple's: over a photograph the stepper is .914 of the page and (5.1, 4.9, 6.1) in the light, .92 and (18.1, 18, 19.2) in the dark, within .8 of 255 over 750 places; over white 238, over black 18. With more contrast, and held, as strong as Apple's over 242 and black | the side-by-side app's fourth scene, 26 December 2026, iPhone Air simulator, iOS 27.2 |
| step_pane.dart | `_held` | Apple's: a half held is 20 levels darker whatever lies under it (238 to 218 on white, 84, 93, 46 to 64, 73, 26 on a meadow), in the dark to the page itself on black. Ours: black at .149 and .078, which is that on a white and a grey page and 13 on the meadow; taking a fixed amount away would need a copy of the page | the pad set (iPad Pro 11-inch, M5, upright and on its side, iPadOS 27.2 simulator, 29 December 2026) |
| segments.dart | `_Look.page`, `_Look.bar` | Apple's: three segments as wide as their words, "Day", "Week" and "Six months", are 261 wide on a page and 283 in a bar, every place as wide as the widest needs; the letters in a bar .16 closer than the system font's | the pad set (iPad Pro 11-inch, M5, upright and on its side, iPadOS 27.2 simulator, 29 December 2026) |
| tab_bar.dart | `_stripWeight` | Apple's: a strip's places are as wide as their names in the weight of the others, 16 beside each, whichever is chosen (486 for the button, four names and the search) | the pad set (iPad Pro 11-inch, M5, upright and on its side, iPadOS 27.2 simulator, 29 December 2026) |
| tab_bar.dart | `_stripMost` 200 at 17 points | Apple's: in an iPad's strip a name is 17 points high, at most 200 wide, chosen or not, and cut off there with an ellipsis; its letters keep their distance. At other sizes of text, and with a Mac's: ours, as many letters | a TabView of three to six tabs with names of up to 130 letters, iPad Pro 11, iPadOS 27.2 simulator, 31 December 2026 |
| bar_name.dart | `BarName._closest` .12 | Apple's: an iPhone's names are 10 points high however long; the letters of one that has no room are set closer, by 1.17 at least and less than 1.41 where that isn't enough, and the rest is cut off with an ellipsis. On a rail: ours, the same. Letters that join, as Arabic's, stay as they are: ours | a TabView of two to five tabs, its labels' own frames, iPhone, iOS 27.2 simulator, 31 December 2026; the closeness reckoned with the system's font |
| choice.dart | `_leastBeside` 4 | Ours: in a crowded bar the short names stay whole, 4 apart, and the longest gives way. Apple's take from all of them, and let two overlap by 1.5 | the same |
| alert.dart | 288 | Apple's: a confirmation dialog on an iPad, on a page and out of a bar's button | the pad set (iPad Pro 11-inch, M5, upright and on its side, iPadOS 27.2 simulator, 29 December 2026) |
| popover.dart | `_over` | Apple's: a popover and a dialog out of a button at the top of an iPad begin at the button's top (10 without a status bar) and lie over its middle | the pad set (iPad Pro 11-inch, M5, upright and on its side, iPadOS 27.2 simulator, 29 December 2026) |
| fields.dart | a placeholder in medium | Apple's: "Search" in the field of an iPad's bar is 52.5 wide, as in medium (51 in regular) | the pad set (iPad Pro 11-inch, M5, upright and on its side, iPadOS 27.2 simulator, 29 December 2026) |
| near_tap.dart | `_RenderNearTaps._alone`, `_inRow`, `_pointer` | Apple's, SwiftUI on iOS 27.2, taps a point each on a small bordered button of 59 by 28: alone it answers 18 points outside its shape on every side, at 20 nobody does; in a row that can be tapped 13 above, 12 below and 10 beside, and the row from 15 above and 12 beside; the gap to another button is split in its middle. Regular, plain and borderless buttons answer 16 off as well, the farthest asked. A toggle drawn as a button, which our `GlassChip` is, 18 yes and 20 no on every side; a link 18 on every side and 20 on three of them. A small menu doesn't open from 12 above, nor from 18 on any side, a menu with an action of its own not from 16 above, a picker's value not from 12 above; nearer ones weren't asked. iPadOS 27.2, a trackpad beside a button: 15 yes, 18 no. AppKit's on macOS 27.3: nothing outside its frame. Ours takes 12 both above and below in a row. `GlassSplitButton` is ours: as a menu. `GlassUnfold` is ours: as a button |  |
| nav.dart | `_pitchOn`, `_tallOn` | Apple's: page dots 18 apart on a platter 26 high at two pixels a point, 17.67 and 25.67 at three: rounded up to the pixel | the pad set (iPad Pro 11-inch, M5, upright and on its side, iPadOS 27.2 simulator, 29 December 2026); the iPhone's stills |
| nav.dart | `_PageShade` | Apple's: under the sidebar of tabs the shade on the page is .09 where it is .2 beside it (a fit over 945 places of a photograph and white, within .5 of 255); in the dark .48 in both | the pad set (iPad Pro 11-inch, M5, upright and on its side, iPadOS 27.2 simulator, 29 December 2026) |
| nav.dart | `_Fading` | Apple's: a place held in an iPad's sidebar shows .3 of its words and its sign, in the first frame, by a finger and by a mouse; the grey capsule of the chosen one goes to .2 to .3 with them. The way back is ours, and so is the same share for the capsule in the accent | the pad set (iPad Pro 11-inch, M5, upright and on its side, iPadOS 27.2 simulator, 29 December 2026); UIKit's sidebar list in our own app, filmed at 60 frames a second, light and dark, 22 December 2026 |
| lists.dart, nav.dart, choice.dart | `lap: Ring.wide` on rows, places of a sidebar and of a rail | Ours: Apple's lists show the keyboard by the chosen row alone. Within the row the ring lies on no neighbour |  |
| hover_card.dart | `_box` | Ours: the card points at the wash under the link, and at the ring round that |  |
| lists.dart | `treeRoomOf` | Ours: a Mac's outline lies in no card; on one it keeps as far from the card's top and foot as from its sides |  |
| nav.dart | `_splitRows.chosen`, `headingWeight`, `headingFoot`, `_tabRows.insetEnd`, `_tabsBare`, the grey of a split view's headings and counts | Apple's: the chosen place and the headings in medium; the headings the secondary label (#3C3C43, #EBEBF5 at .6) in a split view, a step from the glass in a sidebar of tabs; a count black or white at .5; a chosen place from 20 to 264 of 280; Hide Sidebar 10 from the top without a status bar | the pad set (iPad Pro 11-inch, M5, upright and on its side, iPadOS 27.2 simulator, 29 December 2026) |
| step_pane.dart | `_divider` | Apple's public tertiary label colour, with its Increase Contrast values, as the stepper's divider shows it | sys_colors2; the stepper stills of the tw set |
| fields.dart | `_boxOff`, `_chosenOff`, `_chosenAway`, `_markAway`, `_labelOff` | Apple's: a Mac's checkboxes and radio buttons, off, chosen in a window that isn't the key one, and their words; the blue of a chosen box is 2, 119, 248 and in the dark 17, 125, 255 there, ours `macBlue` | the mac_ scenes: our probe's own window on macOS 27.2, light and dark, on, off and held |
| window_active.dart | `calmSwitch`, `calmSlider`, `calmToggle`, `calmProgress` | Apple's: a Mac's controls in a window that isn't in use. A switch that is on 219 in the light and 62 in the dark; the filled part of a slider 197 and 81; what is on in a segmented control where several can be 205 and 74, which here lies over the trough; the filled part of a progress bar 170 in both. A default button, one in the accent and a red one 235 and 48, as a plain one. Links, words in the accent, a tinted symbol and a level indicator's green kept their colour | our probe: every control of AppKit's in a window of our own behind all others, macOS 27.3, 1 January 2027, on 255 and 30 |
| window_active.dart | `calmChosen` | Apple's: a chosen row of a table without the keyboard and the marked words of a field, 220 in the light and 70 in the dark. That a chosen row is so in a window that isn't in use too is not measured but told: Apple names one background for what is chosen in the key window or view and another for what is chosen in one that isn't key. By the same sentence the sidebar's place is grey there, in the grey it has without the keyboard | the same probe; Human Interface Guidelines, Color, the table of macOS's own colours (https://developer.apple.com/design/human-interface-guidelines/color, read 1 January 2027) |
| window_active.dart | `calmSign`, `calmMark`, `calmTitle` | Apple's: a toolbar in a window that isn't in use. Its signs 138 on glass of 251 in the light and 126 on glass of 28 in the dark; one that is on 113 and 150 over a mark of 204 and 70, by the same share; the window's title 133 and 129. A menu button's sign and the words of a segmented control in it are as the signs; the words of the chosen segment weren't drawn there and go with them, and a large title and the words an app puts at the bar's start with the title: ours | our probe: every control of AppKit's in a window of our own behind all others, macOS 27.3, 1 January 2027, on 255 and 30 |
| fields.dart | `_touchMarks` | Ours: Apple has neither a checkbox nor radio buttons on an iPhone or an iPad. The words are iOS's text styles Footnote, Subheadline and Body (13, 15 and 17), and a box is as high as their line, as a Mac's is; so at the regular size it is as large as a `GlassCheckCircle` there. The marks are a Mac's, drawn larger; the room to the words and to the next one is by eye |  |
| fields.dart | `_paletteGoes` | Apple's: an alert closes on a critically damped spring of stiffness 730; the command palette goes the same way | the alert films, b_alert |
| fields.dart | `_paletteHigh`, `_Holds` | Ours: at most 480 on a wide screen and with a Mac's sizes, and as high while one types as with all commands, so that the glass doesn't move under the words |  |
| fields.dart | `_PaletteSizes.head`, `_headOver`, `_headFirst`, `_headUnder`: a section's heading in the palette | Ours: a sidebar's small grey heading, 11 on a Mac and 13 with the larger sizes |  |
| fields.dart | `GlassTextField.build`: the hint's room | As wide as the words' own, which Flutter ends by the caret and 1 before the field's right edge |  |
| fields.dart | `_Glyph.lens`, `_Glyph.clear`, `_ClearMark`, the search field's 12.2, 10.4, 7.5 and 8.5 | Apple's: SwiftUI's own search field, under a title (44 high) and in the bar at the foot (48), light and dark, stills and films | s_large, s_bottom, s_min_dark |
| fields.dart | `_hint`, `_hintOnGlass` | Apple's: the grey system colour of a placeholder (placeholderText, 3C3C43 at .3 and EBEBF5 at .3), on a glass field as on a plain one: a SwiftUI TextField with `glassEffect` has its words at 196 on glass of 253 over white and 131 on 165 over a photograph, in the dark 201 on 185 and 139 on 92. With more contrast: ours | the side-by-side app's ninth scene, 26 December 2026, iPhone Air simulator, iOS 27.2 |
| fields.dart | `GlassNumberField._wait`, `_pace` | Apple's stepper's first wait of half a second and its quicker pace of a tenth; ui_core's number field repeats at one pace, so the five slower steps Apple takes before the quicker ones are left out | stepB (held for 4 s, filmed) |
| fields.dart | `GlassNumberField`'s 8 between the field and the stepper | Ours: the room between two parts side by side in a row |  |
| fields.dart | `GlassNumberField._width`: at least 80, a Mac's 64, with 16 (a Mac's 12) beside the number; 16 (8) between the label and the field | Ours: a field as wide as its widest number. A Mac's least is the width of AppKit's time field beside its stepper (64) | mac/m_number_light |
| fields.dart | `SearchPill.finds`, `FilledStep`'s fill | Apple's: in the find bar the hint, the pencil and the clear mark are in the third label colour and the caret is in the ink; a field and a button on the pane are filled with the third fill colour, (118, 118, 128) at .12. In the dark .24, the system colour Apple documents: not filmed on the pane | fedit_first, fuedit_replace, fedit_dark |
| fields.dart | `_Knobs`, `_KnobPainter` | Apple's: on iOS 27 a selection's knobs are the accent itself, #0088FF, in the dark #0091FF, and an app's tint where it has one (#FF8D28). The dot's shadow is black at .31, 2 points down and blurred by a sigma of 8; it lies on the bar, which is a tenth darker at the dot and clear 14 points on. iOS 26.2 had the dot in #146FE1 and the bar in #136BD9, in light and dark alike | words_touch, words_more, words_dark, words_tint, act_knobs, iPhone 17 Pro, iOS 27.2 simulator |
| fields.dart | `markedWash` | Apple's: on iOS 27 marked words lie on the accent at .2, in the dark at .35, with an app's tint too. A Mac's is solid, the accent at .3 over white, in the dark over #5A5A5A: #B3D7FF and #3F638B with its blue, and so with each of its other accents (NSColor.selectedTextBackgroundColor, macOS 27.3). Ours was .25 of the accent everywhere. Not ours yet: a Mac's grey under marked words in a window that isn't the key one (#DCDCDC, #464646) | the same pictures; AppKit's own numbers |
| fields.dart | `GlassSearchField.textCapitalization`, `GlassCommandPalette.textCapitalization` | Apple's: the keyboard stands with capitals as one begins to search in Settings and in Contacts. The palette follows the search field | ask_search, iPhone 17 Pro, iOS 27.2 simulator |
| selection_area.dart | `GlassSelectionArea`: what a finger does | Apple's: a double tap and a hold mark the word and open the menu, a hold and a pull mark on from the word, a tap beside ends it; links, buttons and the page's scrolling stay. SwiftUI's `Text` with `textSelection` marks within one text only; going on across several is ours, as in a page of Notes | words_touch, iPhone 17 Pro, iOS 27.2 simulator |
| selection_area.dart | `_GlassSelectionAreaState._ofSystem` | Apple's menu at marked words has Copy, Look Up, Translate, Search Web and Share, in this order; no Select All. Ours has Select All after Copy, where a field's menu on iOS has it, as a page of several texts has no other way to it by finger. Translate isn't open to Flutter | words_more |
| selection_area.dart | `_GlassSelectionAreaState._pulled` | Apple's: the magnifier comes as a finger that was held on a word pulls on from it, over the end that goes with the finger, and goes as the finger lifts or is well below the line. Flutter has it only while a knob is pulled | words_touch, filmed |
| selection_area.dart | `_GlassSelectionAreaState._speed` | For a finger Apple's: nothing 56 points from the bar or from the screen's foot, then 60 points a second at 48, 120 at 40, 360 at 24, 240 under the bar at 30, 360 at 22, 600 at 6, 740 two over the bar; the curve between is ours. A knob counts by its line: 100 a second with the finger at 24. For a mouse AppKit's text view: as far as it is past the edge, ten times a second, and nothing before the edge. A quarter of a low list at each end is ours | moor_fine and moor_knob, iPhone 17 Pro, iOS 27.2 simulator; NSTextView in an NSScrollView, macOS 27.3 |
| find.dart | what counts as the same | Apple's: "cafe" and "café" both find café, cafe and Café; a straight and a curly apostrophe are two signs | f5 |
| find_bar.dart | `_Place.phone`: 48, 9, 17, 40, 11.7; 13 over the foot, 28 for an arrow with larger text | Apple's: SwiftUI's `findNavigator` on a `TextEditor`, iOS 27.2 simulator, an iPhone Air (420 by 912). Close is a circle of 48, the arrows are 80 wide together, 56 with larger text; the bar stands 11.7 over the keyboard and 13 over the foot of the screen | fedit_first, fread_first, fread_xxl |
| find_bar.dart | `_Place.tablet`: 43, 8, 17, 43, 12, `widest` 567 | Apple's: the same on an iPad Pro 11-inch, 834 wide. In the middle, with Find & Replace in one row and no count there | f3pad |
| find_bar.dart | `_Place.desktop`, `_deskApart`, `_deskRoom`, `_start`'s 36, the corners of 20 and the 6 round everything | Ours. Its place over the text, its order (field, arrows, a Replace checkbox, Done; below it the second field, Replace, Replace All) and Shift Command G are those of AppKit's text finder, from Apple's documentation; no picture of one has been measured | `NSTextFinder`, `NSScrollView.FindBarPosition`; TextEdit's guide |
| find_bar.dart | the pane: everything 32 high, 9 from its edge and 9 apart | Apple's: Find & Replace on a phone is one pane of 329 by 91, two fields of 221 by 32, arrows and Replace 80 by 32 | fuedit_replace |
| find_bar.dart | `_start`, 54 and 30; the lens 16.2 in, the arrow beside it 16.8 further, 7.9 wide and 1.45 thick | Apple's: the words begin 62.3 points from the field's start, 72 with words of 23 and 83.3 with the largest | fread_first, fread_xxl, fread_ax |
| fields.dart | `_Glyph.fineLens`, 1.4 and 1.9; `_Glyph.fineCross`, 17 across and 1.6 thick | Apple's: the lens and the cross of a find bar are drawn finer than a search field's; the cross is 17.0 across on a phone and on an iPad | fread_first, pfread |
| find_bar.dart | `before`, 4.3; `ticks` | Apple's: the options menu begins at 69.7 where the field begins at 74; its words stand in by a tick's room only in a menu with a ticked row, as Find is in an editor | fread_menu, fedit_menu |
| find_bar.dart | `_Keyboard`, 24 and .383 s | Apple's: the bar comes and goes with the keyboard, on the keyboard's own curve | fedit_first |
| find_bar.dart | the 300 ms before it searches | Apple's: 248 to 350 ms after the last letter in six takes read every 50 ms; the keyboard's search key searches at once | fread_first, fedit_first, fuedit_key |
| find_bar.dart | `_show`: .3 s easing in and out, 130, 8 | Apple's: a match below comes up to about 130 over the bar, one above only just under the bar at the top, one in sight leaves the page where it is. Seven moves of 142 to 882 points are within 1 to 4 points of UIKit's ease in and out over .32 s, read a frame early | fedit_next, fedit_round, fread_far |
| find_bar.dart | `_dimmed`, `_lit`, `_current`, `_onCurrent`, in light and dark mode | Apple's: the page under black at .2; in the dark a match is lit by white at .2 besides; the current one is on (255, 221, 0) in both, its words black at .75 | fread_first, fedit_dark |
| find_bar.dart | the same with more contrast | Ours: black at .4 and .5, white at .3, words in full black. Apple's has not been filmed with Increase Contrast |  |
| find_bar.dart | `_round`: 1.4, 1.85, 4.7, 4.85, 6 on a line of 20.3 | Apple's: round words of 17 a match is 24 high, the current one 30 high and 4.7 wider at each end. With other text in proportion: ours | fread_first |
| find_bar.dart | `_Settles`, a fifth and .13 s, `Eased` .2 s | Apple's: the current match is there at once a fifth larger and settles, with Reduce Motion too; the dim fades in and out in .2 s | fread_next, f4calm |
| find_bar.dart | the shadow under the current match, 4 and 8 at .25 | Ours, by eye beside Apple's |  |
| find_bar.dart | the arrows: 14.55 high for ink of 16 by 9, 1.45 thick, in the secondary tone; .3 of it held down | Apple's: ink of 16.0 by 9.0, 91 levels over glass of 193, as the count beside them. Held down, and 10 and 1.4 on a desktop: ours | fread_first |
| find_bar.dart | 100 ms and 50 ms in `_watch` and `_keep` | Code: how long after a frame it counts again, and after all has come to rest it looks whether the current match is in sight |  |
| find_bar.dart | the page shorter at its end by the bar and 8 | Ours: the last lines come out from under it. Apple's text view leaves them behind the bar until the search ends |  |
| float.dart | `menuPad` | Apple's: a glass menu's side room | b_ctx, b_edit |
| float.dart | `menuUp` | Apple's: a submenu's heading 3.6 over a row 52 down the menu, 4.8 over one 94 down (iPhone, iOS 27.2) | c6_sub, p_top_sub, label_sub |
| float.dart | `_holds`, `_opens` | Apple's (iPhone, iOS 27.2): held things grow from .26 to .77 s and open at .79; a finger that goes after .43 s still opens them, one after .40 s has tapped | p4phone, p4warm; the touch probe's hold2, six holds from .25 to .48 s, 31 December 2026 |
| float.dart | `_Hold`, a mouse's first button held | Apple's: on an iPad a click held for 1.4 s opens SwiftUI's `contextMenu` as a finger's hold does: what is held lifts, the page dims, the menu stands beside it and stays when the button is let go; the page dims some .7 s after the press. With a right click nothing lifts and nothing dims | our own app on the iPad Pro 11-inch (M5) simulator, iPadOS 27.2, 31 December 2026 |
| edge_scroll.dart | `_reach`, `_more`, `_most` | Apple's: a carried thing scrolls a list from 49 points from its bars on, by 19.3 points a second for each point nearer, at most 1200 | iOS 27.2 simulator, the touch probe's edge2 and edge3, ten places, 31 December 2026 |
| app.dart | `_Flick` | Apple's: a finger that sends no move for .03 to .22 s before it goes still throws a page, and as far (404 to 436 points on, from 600 a second). Ours: up to .13 s, since a finger that rests in a browser sends none either | iOS 27.2 simulator, the touch probe's flick and flick2, eight rests, 31 December 2026 |
| float.dart | `_flies`, 504 and .82 | Apple's: a card of 180 by 120 turns into 300 by 380 with a response of .28 and a damping of .82, within a point | p4third |
| float.dart | `_Place.mostOf`, 600, 170, 343 by 480 | Apple's: the largest preview over a menu on 420 by 912 and beside one on 834 by 1210. Larger ones: Apple's shrink in proportion, ours are laid out in that room | p4warm, p4warmpad |
| float.dart | `_Place.performLayout`, the side | Apple's: without a preview the menu is under what is held in the upper half of the room and over it in the lower one (iPhone: middle at 443 under, 482 over; iPad: 480, 760); with one always under it on a phone | p4third, p4warm, p4warmpad |
| float.dart | `_Place._aside` with a preview | Apple's on an iPad: the menu on its right, on its left where there is no room, also from right to left; over a row as wide as the page the preview goes left for it, 227 to 570 with the menu from 590 | p4padrow, p4padside |
| lifted.dart | `liftComes`, `liftStays`, `RenderLiftedBox._leaves` | Apple's: how strong preview, menu and held thing are along the way, read off the film, within .06 | p4third |
| lifted.dart | `paintLiftShadow`, black at .3, 34 (a sigma of 20), no offset | Apple's, round a held card and round a preview alike, within .02 of the page's brightness | p4third |
| app.dart | `GlassHost`'s `_slack`, `GlassBouncingScrollPhysics.dragStartDistanceMotionThreshold` | Apple's: a list takes the finger at the first event past 10 points and then keeps up with it exactly: 300 points in 1.2 s move a page 284 and a grouped list 287, 60 in 3 s move it 50.0; after a rest of .8 s in the middle of a pull it goes on with the first third of a point, forth, back, slowly or fast | iOS 27.2 (24B8117) simulator, iPhone Air, own SwiftUI probe, the list's offset read in every frame: l_slow, l_quick, l_creep, l_rows, r_rest, r_creep, r_back, r_quick |
| app.dart | `_Pull.letGo`, `_Left.slow`, `_Aimed` | Apple's: a page let go of under a large title, SwiftUI's List and UIKit's table alike (iOS 27.2, own app, iPhone 17 Pro, the page's own public offset in every picture). Halfway decides: from 8, 14, 20, 24 and 26 points it goes back to 0, from 28, 32, 38 and 46 on to 52, the same on the way down; from 56 it stays. From a still finger the rest of the way is .785 of what it was after every sixtieth of a second, within .01 over eleven goes. Speeds under about 200 points a second are told as none. A throw that would end at 6 or at 24 ends at 0 itself, slowing at 2.0 a second towards 5 points past it, within .5 and 8 of Apple's over 345 points; one that would end at 61 ends there. One that would end between 26 and 52 wasn't seen; that it goes to 52 is taken from the still finger. With a search that comes out there are three places, 54 before the top, 0 and 52, and halfway decides between two. A page with 4 points to scroll rests at 52, one that lacks 2 to fill the screen goes back to 0, and both give only from 52 on. A wheel's rest wasn't measured: it stays where the wheel leaves it, which is ours, and so is that a page stays where it is let go of if it stops dead at an end before 52, and that a throw from in between always goes to the place ahead of it: iOS's always get there, Android's are shorter | rest_place, rest_speed, rest_throw, rest_find, rest_short, rest_more, rest_last |
| lifted.dart | `GivingScroll` | Apple's: a finger on a long menu moves either the preview or the rows; past the end the preview gives 17 points for 140. Ours: 350 ms and 200 a second, how it settles; that the keys and a screen reader have all the room at once | p4long, p4drag |
| lifted.dart | `LiftAhead`, `RenderLiftedBox._waits`, `_LiftedState._came` 200 ms | Ours: a preview is built .16 s into the hold; what is held stands in for a picture that is late, and fades over it in .2 s. One that has no size without its picture is lifted as what is held is, 206 for 180 |  |
| lifted.dart | `Afterimage`, 200 ms | Ours: Apple's flies back into the place that is closing |  |
| float.dart | under Reduce Motion | Ours: the preview and the menu fade where they are. Apple's still fly | p4calm |
| float.dart | `_LiftedState._wideMenu`, `_Place._aside` | Apple's on an iPad: a context menu has the sizes of a menu, rows 38 high and 54 with a second line, 224 wide or 236 with a submenu in it, 343 at accessibility text, its corners 28; submenus beside it. Where all its rows, those that don't show too, have room neither under nor over what is lifted, it stands 20 beside it, level with its top, 520 high at most (iPadOS 27.2, upright and on its side) | ctx_sub, ctx_pad, ctx_pad_ax, ctx_long, ctx_land |
| fab.dart | `actionDiameter` and `spacing` when they are null | Ours: actions in the share a finger's 48 is of 56, or with a Mac's sizes AppKit's large 28 of its extra large 36, at any `diameter`; 12 between them at 56 or 36 and in step with it; their icons half as large as they are |  |
| motion.dart, presence.dart, group.dart | `GlassSteady`, a fab's glass | Ours, unlike Apple's: glass that stays as a neighbour goes back into it within reach swells to 1.22 times its side at .12 to .19 s and dips 4.6 % under it at .43 s before it rests at .62 s; a fab's comes to rest at once. A press goes back on the same spring without its bounce; glass coming out of it or going back swells it by a push of .0094 on a critically damped spring, at most .036 of its side (2 points on 56, 1.3 on 36), round its middle, and rigid glass not at all; with Reduce Motion as elsewhere | morph_D rmv_reach_s40 |
| group.dart | `_swells` | Apple's: glass coming out of a neighbour swells by at most 80 pt of side | p_swell |
| group.dart | `GlassGroupLayer._findSources` | Apple's: two views of one glass effect ID in a container, one shown as the other goes, turn into each other where they share a place, and 60 apart each fades where it is; with Reduce Motion they still turn into each other in place, and 60 apart they cross-fade. Ours: `from` reaches across the page, which Apple's can't; with less motion glass out of reach fades where it is | app_a.mov, app_b.mov, rm_app_a.mov, rm_app_b.mov |
| group.dart | `GlassGroupLayer._findSources`, rigid glass | Ours: Apple's glass is never rigid. Rigid glass that turns into other glass fades out where it is in the time that glass fades in where it is, on the timing of glass that fades in out of reach (`GlassPresence.place`, `cross`) |  |
| group.dart | `GlassGroupLayer._findHosts`, the guests of glass | Apple's: a 64 point circle with a symbol, out of which another comes 6 points away, swells and blurs its symbol from 50 ms, wholly from 117 to 330 ms, sharp again by 470 ms, both as the other comes and as it goes; ours from 50 to 470 ms, most at 200 ms. 60 apart each fades where it is and the other keeps its symbol. Ours: glass that names it from out of reach leaves it as it is | morph_H.mov (bud_stay_white, bud_stay_light, bud_stay_dark, one_two_row_sym), morph_B.mov |
| group.dart | `_together`, glass that fades where it is | Ours: it joins no glass, not even glass it lies on, since a drop is drawn at one opacity |  |
| group.dart, bar.dart | `GlassGroup.held`, `_flowsHeld` | Apple's: a bar's piece of glass that a finger holds grows up to the piece beside it; their outlines reach for each other from 90 ms on and are one by 300. Light and dark, at the head and the foot. Ours: with Reduce Motion they stay apart, since nothing grows then; and pieces that met are drawn as one until all rest | r18, r18d, r18s: the side-by-side app's third scene held for .7 s, 26 December 2026, iPhone Air simulator, iOS 27.2 |
| group.dart | `_move`, glass that fades where it is | Ours: it swells only as much as the page's glass grows (`GlassFeel.growth`), so rigid glass not at all |  |
| group.dart | `_drawContent`, the cut | Apple's: what lies on glass that comes, goes or changes its shape is cut at the glass's outline (a pencil leaving its circle, frames 2359 to 2365); at rest nothing is cut, nor the shadow | morph_B.mov |
| group.dart | `_move`, glass turning into other glass | Apple's: the glass takes the shape of the view it becomes at once, fitted to the moving frame; a circle becoming a card stays a circle of the frame's short side, centred | app_a.mov |
| group.dart | `GlassGroupLayer._unite` | Apple's: glassEffectUnion draws one glass in the first piece's shape over the boxes of all the pieces: a capsule spans it, its ends round (a Circle shape stays a circle of the box's short side in its middle; ours has no circle shape, round glass is a capsule with equal sides as Apple's own glass is by default); the others' own glass goes at once | morph_A, scenes 18 and 19; morph_U, scenes 306 and 307 |
| group.dart | `_unite`, its glass | Apple's: the one glass is the first piece's, tint and all, whatever the others' tints; plain glass beside tinted takes the tinted first's | morph_U, scenes 301 to 303 and 311 |
| group.dart | `_unite`, a finger on it: the press of the piece under it, in proportion to how much glass of the union's size grows | Apple's: held on either of two 64 point circles 24 apart, the one glass grows from 65 to 72 points, about 1.1 times, where a circle alone grows to 80 | morph_U, scene 310 |
| group.dart | `_unite`, of two that change | Ours: the one further from being one leads the way, so that glass that joins a union while another leaves it goes no further than both allow |  |
| laws.dart | `plain` | Ours: one fill for glass without its shaders, set against this package's own tone laws (above) over greys from black to white, not against captures. With less transparency it is within 1 level of regular glass; clear glass, which runs from 88 to 64 there and in the dark from 24 to 0, takes the middle of the greys (76 and 18). With more contrast clear glass is within 1 level, and regular glass takes what it has with both settings on, within 1 level in the light and 8 in the dark. With neither setting the tone follows the page and no one fill comes near it (up to 205 levels apart): white and #1E1E1E at 90 % are a choice, for words to be read over any page |  |
| needs_native.dart | `_effects`: Windows' "Transparency effects" | Microsoft documents `UISettings.AdvancedEffectsEnabled` for it. We read the registry value `EnableTransparency` under `HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize`, which Microsoft describes nowhere that we found: Chrome answers `prefers-reduced-transparency` from it, and Flutter reads light and dark beside it. Both said the same on Windows Server 2025 as it comes, off, on again and in a contrast theme | our own app there, 31 December 2026 |
| needs_native.dart | Linux | Nothing to read: the settings that desktops share (the XDG desktop portal, `org.freedesktop.appearance`) are light or dark, accent, contrast, reduced motion and the places of a window's buttons | the portal's documentation, 31 December 2026 |
| lens.dart | `_reach` | Ours: how far round the lens its shadow and hairline are drawn (room to draw in, not a look) |  |
| lens.dart | `_place` | Apple's: the chosen tab's place is the bar's picture blurred by 1.75 pt. `bar.frag` reads the page in five by five places instead while the mark lies at rest, at most 5 levels from the lens's own picture over a photo and 9 over a chequerboard | stills of the tab bar at rest |
| lens.dart | `_glide` | Ours: a key, a tap through semantics, a change the app makes and a mouse's click on a desktop's segmented control on a page glide the choice flat, most of the way in a quarter of a second; the lens is for what is under a finger, and a mouse's press on tabs is one, as is an iPad's pointer (a tab moves under the press, a segment on the release) | u4_ipad_rec, u4_iph_rec |
| lens.dart | `LensMotion._apart`, .1 and .002 points, .015 s | Ours: once no edge of the lens has a third of an iPhone's pixel left to go, on its way, sinking or swinging, what is left goes within about four frames and no more are asked for. A tab the app chose was drawn for 1.74 s before, now for .59; a switch 1.84 and 1.24, a segment 1.66 and .56 |  |
| run.dart | `Run.points`, .01 | Ours: a spring that counts points is there once a hundredth of one is left, and moves no faster than that asks for; one that counts a share of a way ends at a thousandth |  |
| motion.dart | `GlassMotion._tick`, the light's place | Ours: where the light is goes to its end at once when the light is out |  |
| lens.dart | `_tintVeil`, `_tintShadow`, `_tintLine` | Ours: on glass of a colour of its own the lens lifts what it shows at least .12 towards white, and draws its shadow 1.6 and its rim's line 1.3 times as strong, so that it shows as it travels |  |
| lists.dart | `_GlassListRowState._rest`, `_greys`, `_left` | Apple's: a finger greys a row after .15 s, or as it is let go, and no longer once it moves away. A row that opens a page turns grey on a critically damped spring of 18 a second from the time the page sets off (within .08 at 14 times), stays so under it, and on the way back, by a tap, a flick or a slow finger alike, is as grey as (1 + 7.5 q) e^(-7.5 q), where q is how much of its way back the page has gone (within .05 at 17 places). With Reduce Motion it turns grey the same way and is plain again as soon as the page goes back. Under a page that grows out of it, it doesn't turn grey. Ours: a page interrupted half way takes the row on from as grey as it is; on a Mac only the press shows | f_page1, lone, calmrow, zoomrow |
| lists.dart | `_rule` | Apple's: an inset list's separators, one point and opaque (232 on white, 56 to 59 on the dark card) | tw_l, tw_l_ic, t_list_page_light |
| lists.dart, on_glass.dart | `OnGlass.cardStep`, `_StepCard` | Apple's: a card on a sheet at half height is 15 levels darker than the glass under it in the light and 15 lighter in the dark, whatever is under the glass: 133 to 118 and 231 to 216, 120 to 135 and 32 to 47. Ours: where an app fades it in a layer of its own it is a share of black or white | the sheet over white and black, light and dark, on an iPhone Air (iOS 27.2 simulator), 26 December 2026 |
| alert.dart | `GlassConfirmationDialog` stays 10 from the sides of the screen | Apple's: 170 to 410 of 420 beside a button near the edge | m5alert, iPhone Air, iOS 27.2 simulator |
| fields.dart | a bordered field's words start 7 in on an iPhone and an iPad | Apple's: SwiftUI's `.roundedBorder`, one point less than ours had | rest9, iPhone Air, iOS 27.2 simulator |
| lens.dart, thumb.dart | `LensMotion.put`: a value the app sets moves a slider's knob at once | Apple's: SwiftUI's slider jumps to a value set without an animation, so that one moved in every frame keeps up | side by side on an iPhone Air, iOS 27.2.1 |
| line.dart | `SystemLine`: a line 1.1934 of its size high, up to the next pixel, its baseline .9522 of it under the top, on the nearest one | Apple's: nine sizes from 11 to 34 points, Latin, Chinese and Arabic, on an iPhone Air (iOS 27.2 simulator), three pixels to a point: 20.33 and 16.33 at 17 |
| lists.dart | `_deskRule` | Apple's: the line between two rows of a grouped form on a Mac, one point, 235 on its card in the light and 47 in the dark; the same drawn with more contrast | SwiftUI's `Form` in the `.grouped` style in a window of our own, macOS 27.3, 24 December 2026, light and dark |
| chat.dart | `_over` | Ours: in the dark a message that came in is at least 8 of 255 lighter than what it lies on, as it is on a Mac's window of 30: on a card there, which is 37, it would not show |  |
| ground.dart | `macCard` | Apple's: a card of a grouped form on a Mac, 247 in a white window and 37 in a dark one of 30; the same drawn with more contrast. A board's card takes it too, though Reminders' columns on a Mac show 230 in Apple's picture. Ours: white on a page an app makes grey, 37 on a black page | the same windows |
| lists.dart | `_cardEdge`, `ColumnRows.pad` | Apple's: a row's words 20 in on a card and 8 in in a split view's middle column, whose rows stand 16 in; its headers 39 over and 17.5 under | t_list, proj11, proj11b |
| lists.dart | `_third` | Apple's public tertiary label colour, a link's chevron | sys_colors2, tw_l |
| list_index.dart | `_letter`, `_dot`, `_wide`, `_beside`, `_words`, `_line` | Apple's: the index beside a SwiftUI List and a UITableView. Letters of 11 points, semibold and in the accent at every text size, 7.75 high and 6 apart, a dot 6 across; their middle 7.4 from the side, where the touch reaches 15 in, for "Jan" 26.7. On an iPad 24 from one letter to the next and 22 for a dot, their middle 15 from the side, the touch 30; rows and cards end where that begins, at 804 of 834, and at 814 without an index, in SwiftUI's plain and grouped List and UIKit's table. With a Mac's sizes there is none, as on a Mac; an app that asks for a touch screen's sizes in a computer's large window gets an iPad's, which is ours. They stand in the middle between the bar as it is under a large title and the foot or the keyboard. Words with a letter that goes under the line, "Apr", stand 2 further apart on Apple's; ours are even | iOS 27.2, own app: frames by its accessibility and the ink of its pictures |
| lists.dart | `_tableRule`, `_titleOff` | Apple's: a SwiftUI Table's separators (232 on white, 42 on black) and its titles where it can't be used | tw_t (iPad Pro 11-inch, iPadOS 27.2) |
| lists.dart, plain_rows.dart | a plain list: `_plainGround`, `_plainGap`, `_Header.plain`, `PlainRows` | Apple's `.listStyle(.plain)`: white and black grounds; rows from side to side, words 16 in on an iPhone and 20 on an iPad, separators from the words to as far from the other side, under a last row too and over a first one without a header; a header 40.3 high, 22 more over a later one; a chosen row #D1D1D6 and #3A3A3C on an iPhone, with the separator between two, and in the accent on an iPad; a lifted row square and as wide as the page. With a Mac's sizes ours | l_look, l_pad, l_rtl (iPhone 17 and iPad Air simulators, iOS 27.2) |
| lull.dart | `_step`, `_still`, `_reading`, `_aiming` | Ours: it looks for a lull every 50 ms; a lull is a second with nobody doing anything, three where a page around the app is read, and .3 after a mouse moved. A second also lies between two shaders loaded while something moves |  |
| margin.dart | `sideMargin` | Apple's: 16 points beside cards, bar buttons and large titles on a phone 402 wide, 20 on one 420 or 440 wide; the step put at 414, between the widths measured | p_settings_l (402, iPhone 17 Pro), w_FIX-d-air_rows (420, iPhone Air), captures of an iPhone 17 Pro Max (440) |
| menu.dart | `MenuPlaces` | Apple's: a menu's words begin 28.0 points from the glass's edge on a phone and 20.0 on an iPad, an icon's middle is at 40.2 and 33.1, words beside one begin at 64.0 and 55.0; with checks the words begin at 43.3 and 32.0, the check's middle at 27.7 and 22.2; a chevron is 29.9 and 23.5 from the end. At iOS's xxxLarge text the words stay, icons are at 47.1 and 39.0, words beside one at 77.7 and 66.4, checks at 32.5 and 26.2 with words at 48.3 and 36.1, chevrons at 34.0 and 25.8; at accessibility 1 checks at 35.9 and 29.8 with words at 52.0 and 39.4, chevrons at 36.2 and 28.0. A row of one line is 42, 56.7 and 67.3 high on a phone, 38, 50.5 and 61 on an iPad; one of three lines 82 and 74 (iOS and iPadOS 27.2). The places between go in a straight line, within 1.1 points of Apple's at six sizes of text. A chevron's ink is 10.3 by 6.0 in lines of 1.77, a check's 10.3 by 10.0 in lines of 1.77 (an iPad's 9.0 by 9.0, 1.58), both in proportion with the words | p_top_menu, p_top_sub, p_order_top_priority, p_order_bottom_auto, p_pick_top_auto, p_ctx_top, p_picker_top_8, menu_top_1, order_pad, submenu_pad, pad_picker_24_mid, ctx_pad, ctx_pad_ax, big_ax1, big_ax5, mi_phone, mi_phone_ps, mi_phone_pl, mi_phone_pxx, mi_phone_xxxl, mi_phone_ax1, mi_phone_pa, mi_ipad, mi_ipad_xxxl, mi_ipad_ax1 |
| menu_panels.dart | `_MenuColumn` | Apple's: a menu that opens upwards has its first item at the foot, dividers and submenus turned with the rest and a submenu's heading at the top; one with a fixed order, a context menu and one that opens downwards don't (iPhone and iPad, iOS 27.2) | p_order_bottom_auto, p_order_bottom_auto_sub, p_order_bottom_fixed, p_order_top_priority, p_ctx_bottom |
| menu_panels.dart | `subBack`, `_sideOver`, `_sidePad`, `_Beside` | Apple's on an iPad: a submenu beside its menu, the row it shows first level with the row that opened it, 10 over the edge of the menu, which draws back to .99 as the submenu is drawn at .99; before the menu where the window ends; out of a menu that opened upwards no lower than that; 236 wide with a submenu of its own, else 224 (iPadOS 27.2) | submenu_pad, order_pad, side_pad |
| menu_picker.dart | `fixedOrder` | Apple's: a picker that shows its value lists its values from the top down, upwards too | p_picker_bottom_8, p_picker_bottom_24 |
| menu_picker.dart | `_glassBlue` | Apple's: the chevron of a menu picker in a grouped sheet, (0, 123, 236) and (35, 178, 252) in the dark | build/films/r3 sd_l, sd_d |
| motion.dart | `far`, `farLight`, `farSpread` | Apple's: the light of held glass far from where the finger came down (a fit) | q_light, q_light2, q_light3, q_press (45 pictures) |
| motion.dart | `lift` | Apple's: 13 levels all over while glass is held, none from 157 points up | q_light, q_press |
| motion.dart | `liftIn` | Ours: Apple's steps in one frame and stays for .4 to .6 s after the finger has left; ours comes in over about .2 s and goes with the light | p_tap, k_button |
| motion.dart | `MouseLaws` | Apple's: glass pressed by a mouse on a Mac, 2.6 points longer at 30, 92 and 107 points (2.53 to 2.66, fitted on the words' picture), there in the first frame on a page and over .1 s in a toolbar, back on a spring of 205 ms; on dark glass 32 levels more light at the pointer and 14 at the ends, on light glass the pointer's shade gone there, 247 of 254 left at the ends | mac_press, mac_ways: our own AppKit and SwiftUI window, macOS 27.3, 60 frames a second |
| motion.dart | `fingerTouch`, `GlassMotion.press` | Apple's: a button pressed by a mouse in an alert or a popover changes alone, the glass under it doesn't, and a field pressed doesn't light up; a toast's likewise, ours | mac_opens, mac_ways |
| motion.dart | `GlassMotion.shade` | Apple's: slid off the glass, the press loses the pointer's shade at the outline and keeps its size; let go, the shade comes back as the light goes, over .45 s | mac_press, mac_ways |
| nav.dart | `_sideUpright`, `_listUpright` | Apple's: an upright iPad opens a split view of two columns with its sidebar, and one of three with its middle column | split1, split_mini, split_iPad-A16, split_iPad-Air-13-inch-M4 |
| nav.dart | `_GlassSplitViewState._roomFor` | Apple's: with a Mac's sizes the sidebar folds once the columns no longer fit at their least, and comes back with the room, whatever the window's height; the room a page needs, 320, is ours, as is the same floor on an iPad | AppKit's NSSplitViewController.h (`minimumThicknessForInlineSidebars`) and NSSplitViewItem.h (`canCollapseFromWindowResize`), macOS 27.2 SDK |
| nav.dart | `_round`, `_cardTime`, `_fadeOut`, `_opens` | Apple's: swipe actions on a row | b4_l, b4_big, b4_m |
| nav.dart | `_cardOut` | Apple's: the open row's grey goes with the row, gone by .45 s | swipe7 |
| nav.dart | `_GlassSwipeRowState._destroy`, `_paler`, `_pressOut`, `_fades`, `_nameGoneBy` | Apple's: Delete tapped. The row slides out on the spring its gap closes on, the action at the edge grows after it (tapped, its icon and name stay beside the row, otherwise in its middle), the actions between them fade to a quarter, a pressed one is paler. Right to left Apple's leaves the name at the outer side and the icon beside the row; ours is the mirror image | list_delete_apple_1223 |
| nav.dart | `_wide`, `_tallest`, `_gap`, `_edge`, `_nameGap`, `_lowest` | Apple's: a swipe action's capsule on rows of 44 to 120: with its name under it the row less 8, 4 and the name's line, 60 wide and at most 50 high; under 32 the name goes beside the icon | swipeh, swipen_a |
| nav.dart | `_even`, `_loose`, `_tight`, `_icon`, `_smallIcon`, `_iconGap`, `_rowLeft` | Apple's: capsules with the name beside the icon, all as wide as the widest up to 98 and each its own past it; three long names on a row 339 wide are left out. The 40 is a place between what was seen with names and without | swipen_a |
| nav.dart | `_nameSize`, `_nameLine`, `_nameGrows` | Apple's: a name of 13, growing with the reader's text up to 17. At the accessibility sizes Apple's icon beside a name grows to 25.5 and the room round it a little; ours keep theirs | swipen_a, swipen_xxxl, swipen_ax1, swipen_ax5 |
| row_exit.dart | `RowExitNote.lined` | Apple's: the separators beside a swiped row go at its first way and fade in as it closes | swipe1, swipen_f |
| nav.dart | `_offPlatter`, `_onLight`, `_onDark`, `_blur`, `_saturation`, `_holdToScrub`, `_platterTime`, `_tapFade`, `_scrubFade` | Apple's: UIPageControl's dots and platter | b4x_\*, b4_l, b4_d, b4_m |
| nav.dart | `_platterLeaves` | Apple's: the platter is gone four frames after the finger lifts | b4_m |
| nav.dart | `_shadeIn`, `_spokeStep`, `_trail` | Apple's: pull to refresh, the spokes' shading | b4_m rf_go, r1 stills |
| nav.dart | `_listWide`, `_inspectorWide` | Apple's: an iPad's split view and inspector | sp3_L_all, sp3_P_open, in_L, in_P (b5_l, b5_d) |
| nav.dart | `_GlassInspectorState._lie`, its shades .2 and .09 | Apple's: on an upright iPad of 834 points, beside a sidebar of 320, the facts come over the page's end; the page keeps its 514 points and its place, a fifth darker in step with their way in and out (255 to 204), the sidebar's glass 226, 230, 240 to 212, 216, 224 and the facts' to 221, 225, 233. Without the sidebar the page makes room. Ours: that they do so from less than 320 points on, .09 under their own glass, which gives Apple's tone, the dark's .48 as under a sidebar over its page, and that a tap on the page closes them | twofacts scene, iPad Pro 11-inch (M5), iPadOS 27.2 simulator, 2 January 2027 |
| nav.dart | `GlassPagination`, `_pagesMost`, `_PagesKeys`, `_PageStep` | Our design, as Apple has no numbered pager: option A of the own-parts sketches with an iPad's and a Mac's sizes, the pages as places on glass under the segmented control's lens, as many at every page (the stable window) and each as wide as the widest number, so the glass keeps its width; option B on a phone and where the places don't fit, "3 of 20" on glass that opens a menu of every page. The steps are round glass buttons as high as the capsule, 44 (36 with a Mac's sizes); words of 17 (13), held at 150 % as a bar's scopes are. A screen reader gets a button over each place ("3 of 12", "…" the page it goes to); the keys take the places as one stop | own_parts_sketch_1222 (A, B) |
| nav.dart | `_cardTones` | Apple's: the card under a row swiped aside, light and dark, with more contrast | b4_l, b4_d, b4_ic |
| nav.dart | `_name` | Apple's public secondary label colour, an action's name under its icon | sys_colors2, b4_l, b4_d |
| nav.dart | `_lift` | Apple's: the platter under held page dots, the page behind blurred and lifted towards light or pressed towards dark (white under it shows 245 in the light and 125 in the dark) | b4_l, b4_d, b4_m |
| nav.dart | `_spokeFrom`, `_spokeFull` | Apple's: the points of pull at which each of the refresh spinner's eight spokes appears, and the pull at which it is full | b4_m, rf_go |
| nav.dart | `_strongShade`, `_denseShade` | Apple's: a column's shade with more contrast and with less transparency | b5_ramp, b5_ic, b5_rt |
| nav.dart | `_sideInk` | Black and white, named for reading |  |
| nav.dart | `columnIdle`, `columnRule` | Apple's: a column list's choice while another column is in use (233, 233, 235 on white, 223 with more contrast, 38, 38, 41 on black) and its hairlines (232; 42, 42, 44) | b5_act_l, act_list, act_two, act_back |
| nav.dart | `_vibrantDark` | Apple's: the colour of the sidebar's chosen place on a dark column, as a matrix of the column behind it | b5_ramp |
| nav.dart | `_macPlace` | Apple's: a Mac's sidebar has its chosen place flat in the accent, 0, 112, 245 in the light and 0, 122, 255 in the dark with the system's blue, over AppKit's column and SwiftUI's alike; red, green and purple as they are, yellow 243, 190, 31 for 255, 199, 38 in the light. An app's own accent stays as it is here. With more contrast: ours | an unshown sidebar of AppKit and one of SwiftUI on macOS 27.3, five accents, light and dark, 31 December 2026 |
| nav.dart | `_GlassSplitViewState._offSide` | Apple's on a Mac: a list's chosen row is in the accent while the list has the keyboard, and grey while it has not. On an iPad inferred: a tab view's sidebar shows the keyboard by its accent alone, so on a button of its head the place can't have it | macOS 27, own window, filmed with the keyboard |
| nav.dart | `_ClaimState` with a Mac's sizes | Apple's: a click gives a list the keyboard, and its chosen row is in the accent for as long as the list has it. That a click on a button and an open menu leave it there: from what is known of AppKit, not measured | macOS 27, own window, filmed by clicks and with the keyboard |
| lists.dart | `_AskedPainter` | From what is known of AppKit, not measured: with a Mac's sizes a row that isn't chosen has a ring in the accent while the menu of a right click is open, a chosen one none. How wide it is, 2 points within the row's edge: ours |  |
| lists.dart | `_Lifted.grows` | From what is known of AppKit, not measured: a row that a mouse carries keeps its size with a Mac's sizes. The shadow under it and its words at 81 %: as on an iPhone, ours there |  |
| nav.dart | `_offWords` | Apple's: a switch's track when off, rgba(58, 58, 65, .296) and rgba(235, 235, 245, .291), which the package's parts that are off share | k_rest3 |
| nav.dart | `_crumbSize`, `_crumbPad`, `_crumbGap`, `_crumbChevron`, `_crumbWeight` | Our design: option A of the S1 sketches (iOS has no breadcrumb), in 15 points with a chevron 10 high |  |
| nav.dart | `_SideRows.badge`, `_SideRows.badgeWeight` | Apple's: a count at the end of a sidebar's place, 17 points regular in the secondary label's grey on an iPad, its end 16.5 before the capsule's; 10 points semibold on a Mac, 11 before it. On the accent Apple's is white at half; ours is white at .8, easier to read | i_side, i_side_dark, i_side_ax; an unshown SwiftUI list on macOS 27 |
| on_glass.dart | `offTrack` | Apple's: a switch's track when off on a sidebar's or an inspector's glass, 77 levels darker than the card in the light, 107 with more contrast, 51 lighter in the dark | in_L, light, dark, photo, IC and RT |
| on_glass.dart | `OnSheet.rule` | Apple's: the separators on a grouped sheet's glass, black at .098 in the light, a grey of 187 at .227 in the dark (within 5 levels), turning into the opaque card's line as the sheet turns opaque | p_librarysheet_l, p_librarysheet_d; sg of 26 December |
| magnifier.dart | `MagnifierMotion.size`, `zoom`, `above`, `below` | Apple's: 114 by 88, 1.25 times as large, its middle 75 to 77 over the middle of the line and over the place where the handle would be; it goes as the finger is about 47 below the line | act_grip and act_hold of our text probe (iPhone 17 Pro, iOS 27.2), films |
| magnifier.dart | `grown`, `there`, `sway`, `wider`, `flatter`, `comes` | Apple's: it grows out of the line on a critically damped spring of 16 a second, clear to full in .2 s, and is 123 by 83 once about half a second in | the same films, a picture every 33 ms |
| magnifier.dart | `left`, `goes`, the enlarging as it goes | Apple's: in .16 s it sinks to half its size and fades, and its words shrink faster than it does. Ours stop at the words' own size, as our lens shows nothing from past itself | the same films |
| magnifier.dart | `beside` | Apple's: held at the start of a line its middle is 38 past the caret, 45 in from the field's side, and straight over what it shows; at the line's end 45. Near the top of the screen it goes past that | act_side, the same phone |
| magnifier.dart | `_DropLayer._rim` | Ours: clear glass that bends what lies in its last 17 points, by eye beside Apple's |  |
| magnifier.dart | the drop's shadow, the plain one's hairline, the 10 points it keeps to the sides, 45 ms from line to line | Ours; the last two are Flutter's for its iPhone magnifier |  |
| over_keyboard.dart | `_under`, 20 | Flutter's own: the room a text field asks for round its caret |  |
| over_keyboard.dart | the 250 ms in a browser | Ours: a browser tells where its keyboard ends and not how it comes |  |
| own_keyboard.dart | `OwnKeyboard` | Apple's: an alert over a page that has the keyboard stays in the middle of the safe area (450.6 on a screen 874 high) as the keyboard goes and comes back; one with a field of its own goes with the keyboard to the middle of what is left over it (304), and fades where it is | the keysalert scene of our probe (iPhone 17 Pro, iOS 27.2), a film |
| page.dart | `ends` | Code: a flag value, not a measurement |  |
| laws.dart | `softBlur` | Apple's: regular glass scatters over the page blurred by 16 pt (a fit) | c_pattern, e_half, b_grating, g_sizes |
| page.dart | `_overflow` | Ours: how far a picture may draw past its bounds, as a shadow does, and still be seen to |  |
| pickers.dart | `_height`, `_lift` | Apple's: a wheel 216 points high, the middle of its middle row's figures .3 above the band's | tw_c6, t_wheels; more_light, more_dark |
| pickers.dart | `_WheelPhysics.minFlingVelocity` | Apple's: the years' wheel pulled over 100 points and let go of in motion, twice each, stays at its row up to a pull of 350 points a second and runs on from 400, as far as a list does (within a row or two of ours up to 1400); the places' wheel pulled over 60 at 300 stays too. Here those that stay let go at 286 at most, those that run on at 352 and more | years150 to years2200, wheel (simulator, 29 December) |
| alert.dart | `_AnswerFill`: 31 levels darker than the glass, 28 lighter in the dark | Apple's: an alert's and a confirmation dialog's answers, over white, black, grey 128 and green, light and dark: the same step in every channel. On a Mac a share of .12 as before, not measured. Held a third of it | answers g0 to g6 (simulator, 29 December) |
| pickers.dart | `_GlassCalendarState._monthIn` in a popover: the weekdays 78.35 under the top, the first week 110.7, weeks 45.7 apart | Apple's: a compact date picker's calendar | more_light, more_dark, iPhone Air, iOS 27.2 simulator |
| popover.dart | `_least` 68 | Apple's: a popover with one line of 17-point words, 20 round them, is 68 high, the words in its middle; that this is its least, twice its corner of 34, is our reading of the one | more_light, more_dark, iPhone Air, iOS 27.2 simulator |
| alert.dart | `_Measures._touch.under` 19.15, a dialog's title .3 and its message .25 further down | Apple's: an alert's answers begin 21.3 under the ink of its message, 495 on a screen where that ends at 473.7; a confirmation dialog's 24 | dialogs_light, dialogs_dark, iPhone Air, iOS 27.2 simulator |
| alert.dart | `_DontAsk`, `_Help`, `_withHelp` | Apple's on a Mac: "Don't ask again" 22 from the side, 16 under the words or the field, 16 above the answers, its long words on a second line; the round question mark 28 wide, 12 from the top and the side, the title 58 from that side then. A click reaches 24 of the checkbox, so long words of it are 2 nearer to what is round them. Ours: the checkbox on an iPhone and an iPad, Tab coming to the question mark last, and the 30 languages. Not seen on a Mac's screen | NSAlert's `showsSuppressionButton` and `showsHelp`, SwiftUI's `dialogSuppressionToggle` and `HelpLink`, laid out through the public API, macOS 27.3, 31 December 2026 |
| alert.dart | `_Asked` | Apple's on a Mac: a choice of actions is an alert 260 wide in the middle of the window, a single action with Cancel before it in one line, two and more one under another, 28 high and 6 apart, with Cancel last, in the app's word if it gives one; Escape is Cancel. SwiftUI's has four buttons at the most and leaves the rest out, and calls the last of them OK where three actions stand before it: taken for a fault, ours shows all and says Cancel. Not seen on a Mac's screen | SwiftUI's `confirmationDialog` with one to five actions, on a window of our own, macOS 27.3, 31 December 2026 |
| alert.dart | `GlassConfirmationDialog._started` | Ours on purpose: a choice opened by a key starts on its first answer that isn't red, or on none. What an iPad with a keyboard marks there isn't known |
| bar.dart | `GlassBarItem.isDefaultAction` | By Apple's documentation (SwiftUI `.defaultAction`, AppKit's default button): Return presses it wherever the keyboard is; not filmed. As `GlassButton.isDefaultAction` |
| alert.dart | `_isLine`, `_Message` | Apple's on a Mac: title and message in the middle while each takes one line and there is no checkbox, help or field, from the side otherwise; both in the same ink, 35 on 232 and 238 in the light. On an iPhone and an iPad the message is ours: a step of 137 from the glass in the light and 117 in the dark, 4.57 to 1 on 254 and 5.23 on 56, where Apple's 102 and 77 come to 2.86 and 3.18 | l13_pref_open, the alert of the film opens (macOS 27.3, turned over from Display P3; greys are the same in both), and eight alerts laid out through the public API, 31 December 2026 |
| alert.dart | `_redWash` | Apple's: under an answer that destroys the system's red at .25, 255, 56, 60 in the light and 255, 68, 72 in the dark. A pointer and a press lighten it as the other answers: ours. Not seen on a Mac's screen | AppKit's own button in an alert, drawn off screen, macOS 27.3, 31 December 2026 |
| tone.dart, alert.dart | `_readsLight`, `_white` | Ours: with more contrast the red of an answer that destroys has 4.5 to 1 and more on its fill over pages from black to white, in an alert with a phone's and a Mac's sizes and in a phone's choice of actions. The system's red for more contrast, which it was, has 2.0 to 4.9 in an alert there | reckoned on our own glass, 31 December 2026 |
| pickers.dart | `_whiteStops`, `_blackStops` | Apple's: the colour picker's spectrum, how much white and black it takes down its height | tw_c6e col_spec_light |
| pickers.dart | `_GlassColorWellState.build`, the opacity while pressed | Apple's: half, there and back at once, for a finger and a pointer | four_light, four_dark |
| pickers.dart | `_plusInk` | Apple's: the cross of the colour picker's plus (74 on 217 in the light, 32 in the dark) | tw_c6e col_grid_light, col_grid_dark |
| pickers.dart | `_SavedColours` | Apple's: the saved colours in the middle of the room beside the swatch, as many on a line as fit: the first 20.3 after the swatch on a screen 402 wide, 36.67 on 440, 26.5 in the popover | p_colour, i_colour, tw_c6e col_grid_light |
| pickers.dart | the arrows of `GlassCalendar` | Apple's: black on a sheet or a popover of glass, the accent on a page and on a sheet at its full height; the month's own chevron in the accent on both | p_multi_low, p_multi |
| pickers.dart | `_checkA`, `_checkB` | Apple's: the squares under the opacity track, 214 and 232 in the light, 214 and 35 in the dark | tw_c6e col_grid_dark, col_op |
| pickers.dart | `_divider` | Apple's public separator colour, with its Increase Contrast values | sys_colors2 |
| pickers.dart | `_cells`, `_cell`, `_ring` | Our design: the eyedropper's loupe, which can't be seen in the simulator | rec_c6x |
| pickers.dart | `_GlassDatePickerState._place` | Apple's: the compact picker's glass 8.25 off its capsules, its end 3.75 (day) or .75 (time) past the picker's, mirrored right to left, alone and in a form | dt300r_time, dt300r_date, dt100_time, row_date, row_time, ar_row_date, ar_row_time, x_timeopen_l |
| plain_colour.dart | `PlainColour` | Ours: 22 names, translated by us from our own English, and the bounds between them, set by looking at the grid's 120 colours and about fifty others. Apple's picker says a name too, of more and finer ones ("azure") | what a screen reader is told of Apple's grid (iPhone simulator, iOS 27.2) |
| presence.dart | `_unit` | Ours: the longest step, in seconds, a presence's springs are worked out in |  |
| presence.dart | `_turn`: stiffness 12.566, damping .7 | Apple's: SwiftUI's bouncy animation (response .5 s, damping .7), with which the take changed the views; the glass's frame follows it, 3.3 % past at 350 to 384 ms and at rest by 617 ms | app_a.mov |
| presence.dart | `_turn`: wait 1/60 s | Apple's: the glass starts to move on the frame after the change | app_a.mov |
| presence.dart | `_turn`: keep .5 | Apple's: turned back 150 ms in, the glass turns at once with half the speed it had; a bouncy spring from there fits every frame of the take within .01 of the way | app_a_int.mov |
| presence.dart | `_turn`: the words' wait .1 s and rates 26.3 and 31.6 | Apple's: what lies on the view it was is blurred away by 150 ms, and what lies on the one it becomes comes from 100 ms and is sharp by 280 | app_a.mov, app_a_int.mov |
| presence.dart | `GlassUnite._join`: wait .021 s, stiffness 12.91, damping .703 | Apple's: glass that joins a union: the one glass moves to the middle of the box from about the second frame, a little past (46 of 44 points at 367 ms), at rest by about 600 ms, whether it moves 44 or 132 points | morph_A, scenes 18 and 19 |
| presence.dart | `GlassUnite`, the swell joining: .0375, wait .0183 s, rate 26.71, stiffness 14.92, damping .455 | Apple's: meanwhile the one glass swells to 1.23 of its height at about 170 ms and dips to .97 at 400 | morph_A, scene 19 |
| presence.dart | `GlassUnite._part`: wait .018 s, stiffness 12.76, damping .691; the swell parting: .0322, wait .0155 s, rate 36.27, stiffness 13.13, damping .302 | Apple's: parting, the one glass springs back to the first's place, 1.7 points past at 317 to 400 ms, swelling to 1.22 of its height at 183 ms and dipping to .91 at 400 | morph_A, scene 19 |
| presence.dart | `GlassUnite.grow`: from a fifth, rate 64.41, stiffness 16.81, damping .498 | Apple's: the others' glass is there at once at about a fifth of its size at its own middle and grows, 1.1 of its size at about 250 ms | morph_A, scene 19 |
| presence.dart | `GlassUnite.own`: rate infinite, stiffness 12.05, damping .766 | Apple's: glass that parts from a union starts in the union's tint and turns to its own, a third of the way at 83 ms, .6 at 150, all of it by about 280 ms, at dark and light, over a photo too | morph_U, scenes 301 to 303 and 311 |
| presence.dart | `GlassUnite._calm`: wait .027 s, stiffness 13.87, damping 1.047 | Apple's, with Reduce Motion: the one glass glides over, half way at 150 ms, with no swell; glass that parts is there at once at its full size | morph_C, scene 206 |
| presence.dart | `_frame` | Apple's: glass that comes or goes where it stands starts to change on the frame after the change: the page behind glass that moves at +34 to 50 ms, the tone of one that comes at +50 | morph_B, scenes 101 and 112 |
| presence.dart | `_frostIn`: 11.7 | Apple's: glass that comes where it stands is the page crossing into the glass's own picture, its blur on a critically damped curve of rate 11.7. That fits every frame within 7 to 9 levels; one opacity for all misses by 13 to 14, and a blur that grows is no fit at all | morph_B, scene 101 (a 64 point circle 156 points from another, on a photograph) |
| presence.dart | `_lightIn`: wait .05 s, rate 12 | Apple's: its light (tone, rim, shade) follows the blur two to three frames behind, at rate 12 | morph_B, scene 101 |
| presence.dart | `_wordsIn`: wait 1/60 s, rate 15; `_sharpIn`: wait 1/60 s, rate 11 | Apple's: what lies on it comes with the blur, a third there 110 ms after the page starts to blur and half at 150, while it sharpens: 2.5 points blurred at 177 ms, 1.5 at 243, 1 at 310, sharp by 460 (each frame fitted with the sharp symbol blurred and scaled; the light's share is the same in ours) | morph_B, scene 101 |
| presence.dart | `_frostOut` 15.5, `_lightOut` 22; `_wordsOut`: wait .05 s, rate 11; `_sharpOut` 18 | Apple's: going, the light is half gone at 130 ms and the blur at 157, all by about 370; what lies on it blurs first, .5 points at 27 ms, 1 at 44, 2.5 at 77, and fades with the blur, half gone at 110 ms | morph_B, scene 101 |
| group.dart | `_Piece._farBlur`: 6 points | Apple's: what lies on glass that comes or goes where it stands is blurred by up to 6 points; the 11 of glass within reach is a neighbour's | morph_B, scene 101 |
| laws.dart | `GlassLaws.light` | Apple's: glass that comes or goes where it stands has the page's blur and its own light apart, the light after the blur coming and before it going; at 0 it is the page bent and blurred, with no tone, rim, shade, shadow or film | morph_B, scenes 101 and 104 |
| laws.dart | `GlassLaws.split` | Apple's: where the corners at the ends of a side differ, they share it by their radii, so that a corner of 28 beside one of 8 on a side of 56 starts 36 points from its end and not at the middle. Read from the paths SwiftUI gives `UnevenRoundedRectangle` in eleven boxes; in four of them ours lies within .14 points of it | cc_uneven |
| progress.dart | `_radius`, `_line` | Apple's: a gauge's ring, 58 across at every text size | t_gauge and its size series |
| progress.dart | `_stepGap` | Our design: step progress A of sketch sheet E2 |  |
| progress.dart | `_levelYellow`, `_levelRed` | Apple's public system yellow and red, with their Increase Contrast values | r20_colors, d_pal |
| progress.dart | `_stepCircle`, `_stepLine`, `_stepWash` | Our design: step progress of sketch sheet E2, option A; a step to come on the words' colour at 7 %, 14 % in the dark |  |
| ring.dart | `width` | Ours: the keyboard's two rings on a phone or an iPad, each 2 wide |  |
| ring.dart | `wide`, `_near`, `lap` | Apple's: the ring round what has the keyboard on a Mac, the same round a field and, after Tab, round every control: 3.5 points wide, 2 of them outside a box's edge, 2.5 outside a filled one's and all round glass; it reaches 14 points out .15 s after the press, 9.5 at .175, 7 at .19, 4.5 at .225 and stands at .28. Its strength: 254/254/254 becomes 129/180/255 under it and 93/181/250 21/142/253, in the dark 26/31/31 0/103/149 and 93/181/249 2/177/255: about half the accent. Ours is easier to see on a page, a card and a photograph: the accent whole, 2.5 wide, and a line of 1 between it and the part, white or in the dark black | mac_ways: field.page, find.photo, search; mac_keys: every control, light and dark |
| rows.dart | `_rest`, `_moved`, `_glide`, `_fade` | Apple's: a row is marked after 150 ms at rest or 10 pt of way; it comes and goes at 13 a second and glides at 52 | k_sheet2 (steps m_row / m_tap / m_pull); k_rows (steps s1 to s3 / q_tap) |
| stuck_heads.dart | `_Sticks` | Apple's, read off films of slow drags: a plain list's header stops where the bar ends and the bar's edge reaches down round it; as the next one comes, it goes up before that and fades by as much of its height as it has gone, while the edge stays; a higher next one has its height at once, for a lower one the edge goes up with the page | act_push, act_tall (iPhone 17 simulator, iOS 27.2) |
| stuck_heads.dart | `HeadRule`, `_Sticks._from` | Apple's: a SwiftUI `List` on macOS 27.3, `.plain` and `.inset`, with a toolbar and without. The heading stands at the list's top (the row view's own `isFloating`), nothing of the rows shows in its 28 points, a hairline lies under it. The next one goes in under it and takes its place as the last row has gone. Ours has the strength of the line that a Mac's bar ends with | headings, 1 January 2027, a window of our own behind all others |
| stuck_heads.dart | `_over`: 8 | Ours: as far as a bar keeps off what the keys go to |  |
| scroll_edge.dart | `flatBlur` | Apple's: the flat backing under a bar with less transparency or more contrast shows the page under it all but flat | b_photo_rt, b_photo_ic, b_bars |
| sheet.dart | `_band` | Apple's: where a finger takes a sheet to the next height (253 and 265 points from the top) | o_large |
| sheet.dart | `_lagOut`, `_lagBack`, `_lagHeld`, `_give`, `_most`, `_ahead` | Apple's: a sheet's start, its give under a finger (1 / (1 / (.505 y) + 1 / 106)) and where a letting go closes it | h_up and recordings of a sheet, 15 December 2026 |
| sheet.dart | `_sets`, `_leads`, `SheetMotion._downAt`, `_further` | Apple's: how far a sheet's upper edge goes with a finger. From the full height, 14, 30, 40, 60, 80, 110, 130, 160, 170, 230 and 300 points of finger take it 4, 20.7, 31.3, 52.7, 73.7, 105.3, 126, 157.3, 167.7, 229.3 and 300.3: the first 10 are lost, then it is drawn smaller round its foot as it stands in, from 9 points on (within .3). Pulled away from its lowest place 30, 70, 140 and 220 take it 21.4, 63.2, 137 and 221: 1.05 (w - 10), within .5 | stills of a finger at rest, iPhone Air's simulator, iOS 27.2, the same twice |
| motion.dart | `SheetTouchLaws.opaque` | Apple's: a sheet at its full height keeps its size and shape under a finger to .01 point; one of glass grows by .81 % of its width and follows the finger, until it turns white. Pulled up from half height by 30, 60, 100, 160 and 230 points of finger Apple's edge stands 22.5, 53.7, 95.5, 159.3 and, white, 223.5 higher; ours 21.8, 52.6, 94.1, 158.7 and 223.6 | the same; sheetup, 29 December |
| sheet.dart | `SheetMotion._aim`, to and from out of sight | Apple's: a sheet of several heights that comes up to its full height, or closes from there by itself, is as opaque as the share of the way it has come (grey at its foot 250, 238, 229, 212, 200 and 187 with its upper edge 90, 210, 300, 460, 590 and 720 points down: a straight line). Eleven pulls let go of, five of them after 1500 points a second or more, end where `_ahead` says | closing 1 to 6, closing2 1 to 8 |
| sheet.dart | `SheetMotion._keeps`, `_keptMost` | Apple's: how far a sheet that may not be pulled away gives, 97.6 tanh(.491 y / 97.6) for y points of finger; a slow pull of 260 points, within .7 points (rms .32), and back within 300 ms | detents 6 |
| sheet.dart | `_RenderPlace._layoutAt`, a height in points | Apple's: what lies on the sheet has that many points, and the safe area of 34 lies under it (`.height(200)` to `.height(600)` each measured so); a card's points are the card's own height (580 by 300 to 600 on an iPad). Apple draws a sheet that isn't at its full height .96 as large, so its glass is 263.6 high at 240 and 609.5 at 600 | detents 7, 8 |
| sheet.dart | `SheetMotion.drawnAt`, `_RenderDrawn` | Apple's: all that lies on a sheet along the foot of a phone, its grabber too, is laid out as wide as the screen and drawn as large as the glass is wide: .9619 on an iPhone Air, 420 points wide, with 8 points clear on each side, and in a straight line with the sheet's upper edge up to 1 at its full height (a button 40.0 high at half the height, 41.7 at the full one; the grabber 57.7 and 60 wide) | sheet8 of 26 December 2026 (iPhone Air simulator, iOS 27.2, SwiftUI's sheet) |
| sheet.dart | `_comesFrom`, `_wayTime`, `_thereIn`, `_thereOut`, `_shadedTime` | Apple's: a Mac's sheet fades in where it stands, from 33 points above its place, with its size unchanged; down in some .28 s, opaque after .14 s, the page beside it darker evenly over .25 s; it goes the same way back and fades over .27 s. Fitted frame by frame: the way within .4 points | our own window on macOS 27.3, filmed at 60 frames a second on 22 December 2026, light and dark |
| sheet.dart | `_RenderPlace._centred` | Apple's: a Mac's sheet of 260 by 120 in a window of 1200 by 760 stands exactly in its middle, across and down, over its sidebar too. Ours: it stays there as it gets higher or lower, and keeps 24 points (`_windowEdge`) from the window's top and foot | the same films |
| sheet.dart | `_greyLight`, `_greyDark` | Apple's: a grey over the page under a Mac's sheet, 60 % of 171 in the light, 61 % of 21 in the dark; fitted over a photograph, pixel by pixel, within .6 of a level | the same films |
| sheet.dart | `SheetMotion.sink`, `_sinksTo`, `_Shade.under`, `_Veil`, `_RenderPlace._uncovered` | Apple's: a sheet short of its full height goes down behind a lower one that is opened from it, both on the one spring of .4 s, and is out of sight at rest; a finger that pulls the other away leaves it down until that has let go to close; the page beside them stays at 202 of 255 (97 in the dark) under one, two or three sheets, while the sheet behind gets as much darker as one of the full height does (its body 165 to 148, its red words 253 to 182 in the dark), by how much of the other is there; and the upper one's glass is at rest as grey as over the page alone (207 at its foot, the first's red words nowhere in it), so what lies under it isn't drawn. It is so on an iPad's cards as well. Ours: over a sheet that leaves the page its light the other darkens the page as it would alone | atop 1 to 7 on an iPhone 17 Pro, atoppad 1 and 2 on an iPad Pro 11-inch, iOS 27.2 |
| sheet.dart | `SheetMotion.solid` of a card without heights | Apple's: on an iPad a sheet without detents is opaque, and so is one that is only as high as its content (`.presentationSizing(.fitted)`): 243, 245, 242 from its first picture, over a page whose yellow shows through one with detents. Ours: that with a Mac's sizes it stays as it was | sheets scene, iPad Pro 11-inch (M5), iPadOS 27.2 simulator, 2 January 2027 |
| sheet.dart | `_Lifted` | Apple's: the shadow round an iPad's form sheet, over a page dimmed to 204: 189 at its edge, 192 at 20 points, 196 at 40, 199 at 60, 201 at 80, 204 from 120 on, alike on all sides, and no rim (a fit). On a Mac as before: over grey, 57 out and blurred by 29 | the pad set (iPad Pro 11-inch, M5, upright and on its side, iPadOS 27.2 simulator, 29 December 2026); i_card |
| sheet.dart | `_Opaque` | Apple's: an iPad's sheet at its full height, 243, 244, 242 and 20, 25, 18 in the dark, the same over white, black, grey, red and mixed pages; under a list the grouped page's 242, 242, 247 and 28, 28, 30 | our own app with SwiftUI's sheet at one and several heights, empty and with a List (iPad Pro 11-inch simulator, iPadOS 27.2), 21 December 2026 |
| sheet.dart | `_darker`, `_lighter` | Apple's: a sheet's grabber, what lies under it made darker by 56 levels in the light and lighter by 71 in the dark, on its glass and on its opaque white alike | the sheet scene of our probe (iPhone 16e, iOS 27.2) |
| sheet.dart | `_Grabber`'s value | Apple's: "Half screen" at half height, in English. "Full screen", the share of any other height and the other 29 languages are ours, translated by us from our own English | what a screen reader is told of a sheet's grabber (iPhone simulator, iOS 27.2) |
| sheet.dart | `_low`, `_coverTop` | Apple's: on an iPhone 17 Pro on its side (874 by 402) a sheet covers the screen, whatever its detents, opaque and without a grabber, its bar's buttons 24 under the top, 10 more than upright. That it does so below 480 points of height is ours: iPhones on their side are 375 to 440 high, an iPad's windows higher | l_none, l_part, l_one, l_both |
| sheet.dart | `SheetMotion._keysRate`, `SheetMotion._keysAfter` | Apple's: the rate is `_keys`'s own, 24 a second. Ours: how long a keyboard has been under way, taken from how far it has come, as Flutter tells of it 41 to 45 ms after it sets off | k_kb; our own app's log of the keyboard's height on an iPhone 17 Pro simulator |
| zoom.dart | `_Way` and its ways, `ZoomMotion._rounder` | Apple's: a page or a sheet out of a card, a sheet out of a button in the page, a sheet of the whole height out of a button in a bar, and each back: when every side sets off, its spring and its damping, and when the one picture comes in and the other goes (fits of the filmed edges, within some 4 points and 15 ms) | grow, extra, ways, pageways |
| zoom.dart | `ZoomCard`'s blur of 4 | Apple's: what lies on a button blurs as it goes with the sheet | ways 3 and 6 |
| unfold.dart | `UnfoldMotion._sheetWords` | Apple's: on a sheet that drops out of a bar's button what lies on it is as wide as its glass and comes in over .16 s; on the way back .83, .60, .41, .26, .17 and .10 of it are left at frames 16.7 ms apart, the first of them as its glass is 10 points narrower (rms .01). Apple's trails the glass a little on the way back; ours keeps to it | ways 1, 4 and 5; grow 6; pad 4 and 5 |
| unfold.dart | `_wHome`, `_hHome`, `_xHome`, `_yHome`, `_less`, the push of 6.4 | Apple's: the way of a sheet that dropped out of a bar's button back into it: springs through every film frame from .06 to .3 s, within 1.4 points, the same into a bar above and below (191 by 197 points after 142 ms, 112 by 117 after 190, 60 by 63 after 240) | finger 8, ways 1 and 4 |
| unfold.dart | `UnfoldMotion.sourceShift`, `_comes`, `own` for a sheet | Apple's: the button comes out of the drop's near edge with its sign on it, from 80 to 120 ms on by how far the sheet has to go, and is in its place after some .29 s. That the sheet's glass has turned into the bar's by then is fitted by eye | finger 8, ways 4 |
| sheet.dart | `_find` | Apple's: out of a button in a bar a sheet that leaves some of the page to see drops, as menus do, and so does every sheet on an iPad; all others zoom. An iPad's sheet out of a button in the page isn't filmed: ours zooms | grow, ways, pad |
| passage.dart | `Passage.pulledScale` | Apple's: pulled down by a finger, such a sheet is 343 points wide after 90 points and 219 after 337, from 386, round the middle of its upper edge; the shade beside it stays until it is let go. Its least, .3, is ours | finger 4 and 5 |
| sheet.dart | `SheetMotion._lagCarriedOut`, `_lagCarriedBack` | Apple's: when the shade beside such a sheet sets off | grow, ways |
| sheet.dart | `SheetMotion._tug` | Ours: a finger takes hold of such a sheet while it still comes, and it goes on growing under the finger. Apple's loses a pull that begins in its first half second | hand, hand2 |
| zoom.dart | `_Way.asked`, `_Way.barPage` and their ways back | Apple's: a page out of a button in the page runs as one out of a card, which it is laid over whole, and its fade is over after .11 s; out of a button in a bar it swings, damped at .8, over a pane of glass that shows through it until .2 s. Out of a card it is all there after .107 s. Ours: back into a bar's button it goes on into it. Apple's gets smaller round the middle of the screen and is gone at 116 ms | pageways 1 to 5 |
| zoom.dart | `ZoomFrom.over`, `_Way.overPage` and its way back, `ZoomMotion._drawn` | Apple's: a page out of `tabViewBottomAccessory` runs on the springs of one out of a card, and all of it draws together about its middle meanwhile: to .74 of its size (a second time .80) .1 s after it sets off, and .65 on its way back, 280 and 244 points wide between 360 and 402. The two pushes and their springs (10 and 7.1, 16 and 15) are a fit, within .04 of its size. Out of a row and a card as wide, of paint, it doesn't | zooms: iPhone Air simulator, iOS 27.2, 31 December 2026 |
| zoom.dart | `_Way.overHigh` and its way back | Apple's: a sheet of the whole height out of `tabViewBottomAccessory` goes the same way as a page out of it, drawn together less: to .76 of its size on its way out and .72 on its way back. The pushes and springs (10 and 5.4, 11 and 7.6) are a fit, within .06 of its width | glasses: iPhone Air simulator, iOS 27.2, 31 December 2026 |
| unfold.dart | `UnfoldMotion.wide`, `_spread`, `_draws`, the .35 and the .75 | Apple's: a sheet that leaves some of the page to see drops out of the middle of `tabViewBottomAccessory` as out of a round button. That glass draws together to there first, 373, 330, 240 and 157 points wide frame by frame, going 16 points along, and spreads from there again as it comes back: 169 points at .14 s, 261 at .19, 334 at .26. The powers of its width that its height and its words go by are a fit | glasses: the same film |
| page_zoom.dart | `PageZoom.pullAside`, `_far`, `_slop` | Apple's: under a finger to the side the page is 1 - way / (1.555 of the screen's width) as large, once the finger has gone 6 or 7 points, and the point under the finger stays there. How small it gets at least, .3, is ours | finger 1 and 2, pageways 6 to 8, pagedrag 7 |
| page_zoom.dart | `PageZoom.pullDown`: .945, 4.35, half of the way across | Apple's: pulled down it is 1 - way / (1.54 of the screen's height) as large, its top at .945 of the finger's own, its foot cut off way² / (4.35 of the height) over the screen's; to the side it follows the finger by half (within 3 points from 40 to 190 points of way) | pagedrag 1 to 4 and 8 |
| page_shadow.dart, page_zoom.dart | `PageShadow.blur`, `below`, `_Shadow` | Apple's: black at .35, blurred by 38 and 16 points down, as large as the page is; on the way out it gets larger and darker with it (fits of the shade 4, 12, 24 and 40 points under the edge, within 4 levels). Ours: that it is one picture, stretched, within 3 levels of the same shadow blurred at its size | pagedrag 2, pageways 1 |
| page_zoom.dart | `ZoomedPage._corner` | Ours: corners of 48 on the way where Flutter doesn't tell the screen's, none at its place |  |
| app.dart | `GlassPageRoute._aside`, `_downwards`, `_asideAhead`, `_downwardsAhead` | Apple's: let go of after 190 points to the side or 190 down the page closes, after 170 and 140 it comes back, on a screen of 402 by 874; on an iPad of 834 by 1194 after 220 and 150, not after 190 and 120: as many points on both. A quick finger is counted some way ahead, the least and the most that agree with eight flicks: from the edge 140 points at 1400 a second closes, 70 and 100 at 1400 and 140 at 600 don't; down 40, 70 and 140 at 1400 close, 70 at 600 doesn't | pageways 6 to 8, pagedrag 1 to 7, flick 1 to 12, padpull 1 to 6, padpull2 1 to 4 |
| bar.dart | `GlassBarItem._said` | Apple's: on a page opened from Letters its Back button is called "Letters" to a screen reader, on an iPhone and on an iPad. Ours: the word Back after it, since Flutter has no trait that says so | iOS 27.2 simulator, the touch probe's title and pad_title, 31 December 2026 |
| app.dart | `GlassPageRoute._dragEnd`, 550 on a trackpad | Apple's: two fingers on an iPad's trackpad. Of 16 strokes four that ended before a movement was told of left the page, whatever their speed (up to 2,992 points a second); of the others one of 59 points at 452 left it, and eleven of 62 to 217 points at 653 to 4,571 took it. So its limit lies between 452 and 653; 550 is ours. The strokes under 1,000 are over Apple's page drawn 5 to 10 times as large, in its own points, since the machine makes none so slow | iPadOS 27.2 simulator, the merge probe's scene way, 31 December 2026 |
| app.dart, page_beneath.dart | `_PageMoves`: 17.5 and .155; `KeepsPlace` | Apple's: the page beneath is drawn back round its middle until it lies 17.5 points in from each side, as much on a width of 420, 834 and 1210 (.917, .958 and .971 of its size), and dimmed by .155 of black, critically damped at 22 a second, on the ground that fills it. Under a finger it stays so until it is let go. The band under its bar stays as wide as the screen and its foot where it is, with the smaller page blurred beneath it and the dimming over both; hard and soft, light and dark, opening and closing. Under a sheet out of a button the page keeps its size and only darkens, on an iPhone and an iPad | pageways 1 to 3, pagedrag 2, beneath (12 runs), beneath2, beneathpad (6), beneathland |
| app.dart, tree.dart, lists.dart | `_PageMoves`, `_GlassTreeState._spring`, `_TableRowState._comes` with Reduce Motion | Apple's: with Reduce Motion on, and no cross-fade asked for, a page comes in from the side and goes back as without it, in the same time (its pictures change over 563 and 564 ms on the way back, 563 and 538 without), and a disclosure and a tree in a list open and close as without it, their rows fading in as those below move down (423 to 431 ms, 426 to 428 without). Before this our pages cross-faded | trip_rm: a List with a DisclosureGroup, an OutlineGroup and a NavigationLink, iPhone Air simulator, iOS 27.2, 29 December 2026, each without and with the setting |
| bar_flight.dart | `_Title` | Apple's: the bar stays over both pages. The title that goes fades in its place critically damped at 22 a second, the one that comes at 18.5, and the buttons go and come as on a push. Under a finger, down or to the side, 1 - 4.1 of how much smaller the page is, is left of the title that goes, and the next one starts to show once two thirds of that one are gone (within .03 at 40 steps a finger rested at, iPhone and iPad, day and night; while the finger moves Apple's is up to .04 behind). The back button doesn't change | pageways 1 and 2; titlepull and titlepullpad, five pulls |
| submenu.dart | `_outBeside`, the fade from half its size | Apple's: beside a menu it grows out of the menu's edge at 28 a second, damped at .8, all there after .13 s, and goes back at 21 a second | side_film, side_back |
| submenu.dart | `_spring` | Apple's: a submenu grows down out of its row, critically damped at 21 a second, there after .25 s, and goes back the same way | submenu_film |
| slab.dart | `_clearBlur` | Apple's: clear glass scatters through a 1.47 pt blur (a fit, by the blur that strips.dart makes) | c_pattern |
| slab.dart | `_plain`, its outline | Ours: a line half a point wide that shows where glass without its shaders ends on a page of its own colour, white at 20 % on dark and clear glass, black at 12 % on light glass. A choice, fitted to nothing |  |
| slab.dart | `_marked` | Ours: the share of a blur of the page under a chosen tab's mark, by eye beside the lens that lay there |  |
| slab.dart | `_unmarked` | Code: what the shader of a bar and its mark is given where there is no mark, one so far away that none of it shows |  |
| strips.dart | `_finest`, `_most`, `_own`, `_shared`, `_pixel` | Ours: how much smaller a picture of the page may be for a blur, how few of its pixels that blur may read and how large its own may be, with no pattern to be seen in it that Apple's glass doesn't show | b_grating, c_pattern |
| glass.dart | `_RenderGlassScope._waits` | Ours: an app's first frame waits three seconds at most for the shaders it is drawn with |  |
| toolbar_search.dart | `_near`, `_Spring`, `_Move.lens`, `_Move.words`, `_Led`, the lens's 1.28 on the button | Apple's: SwiftUI's own search in the bar at the foot of an iPhone Air (iOS 27.2 simulator, 420 by 912), as a field and as a button, every place read 60 times a second beside a film: one critically damped spring of .22 s for place and width, within 3 points of 327 at every reading; the other buttons grow to 1.2 and fade on it. Ours stays on the keyboard, where Apple's runs 55 to 70 ms behind it, partly under it | s_bottom, s_min, s_bottomlast, s_minlast, s_alone, s_minalone |
| toolbar_search.dart | `_Move._tick`, 1815, .803 and 30.8 | A fit to four of Apple's runs, mean error .84 points: the glass that turns from a button into a field swells from 48 to 57.6 and settles by way of 47.2 | s_min, s_minlast |
| toolbar_search.dart, motion.dart | `_Move._dark` .97, `afterglow` | Apple's: the light of the finger that opened the search is on all of the field as it goes up, and gone from one picture to the next: at 96 to 97 per cent of the way out of a button, at 99.7 out of a field (164/236/252 against 160/221/253 before; ours 165 to 172/237/255) | s_bottom, s_min |
| toolbar_search.dart | `_Move._patience` .08, `_SearchRowState._focusChanged` | Ours, after Apple's: its search shows its first picture 84 to 152 ms after the command (four runs). Flutter draws nothing while an iPhone brings its keyboard up, some 70 ms, so what sets off before that stops on its way. It waits for the keyboard, .08 s at most where none comes, and the page is told as it sets off | the pictures a second of our own test app on an iPhone, 26 December 2026 |
| toolbar_search.dart, presence.dart | `_Led.sign`, .55 and 16 | Apple's: out of the button's field the other buttons' signs grow from about .55 of their size in step with the field's way (.64 at 20 per cent, .75 at 36, .8 at 52, .89 at 75, .95 at 88), about a point some 16 points up and to the left of the glass's middle (14.6 to 18). Mirrored from right to left: ours, not filmed | s_min |
| toolbar_search.dart | `GlassToolbarSearch.width` 240, `_Stretch._more` 40 | Apple's: a search at the end of an iPad's bar at the top, 44 high, 240 wide and 280 in use, upright and on its side (iPad Pro 11-inch simulator, iPadOS 27.2, 834 by 1210). On a Mac 240 throughout is ours, not measured | p_pad, p_padmin, q_empty, q_min_empty, q_min_row |
| toolbar_search.dart | `_Stretch._opens`, `_Stretch._closes` | Apple's, read off the film's pictures: field and button open on a spring of .39 s damped at .77, within 2.5 points of 40; the button takes the field in on one of .41 s damped at .88; the field gives its 40 points back from one picture to the next | p_pad, p_padmin, q_empty, q_min_empty, q_min_row |
| toolbar_search.dart | `_Stretch._tick`, 1.7 and 1.22 | Apple's: the glass between button and field swells from 44 to 57 as it opens and to 53 as it closes, and its far end leans out by as much (10 points at 10). The way it swells is the phone's | p_padmin, q_min_empty, q_min_row |
| toolbar_search.dart, bar.dart | `SearchBeside`, `_Stretch.apart` 12 | Apple's: a search button (`searchToolbarBehavior(.minimize)`) after other buttons with no `ToolbarSpacer` between lies on one glass with them, 100 wide with one and 156 with two: places of 44, 12 apart before the search, the signs where they are on two pieces. The first picture after the finger is up shows two pieces, 12 apart; as the search ends the field's glass takes the buttons in at once and narrows. A spacer or a tint keeps them apart, each on glass of its own, 12 apart; from right to left it is mirrored. That other glass keeps them apart too is ours | p_padmin, q_dark, s7_two, s7_spacer, s7_prominent, s7_two_rtl |
| toolbar_search.dart | `_Stretch.unfolded`, `_wait` .065, `_comes` .17 | Apple's, read off the film's pictures by fitting the still lens, blurred, to each: opening, the field's lens is at .12 of its strength 82 ms after it sets off, .32 at 117, .51 at 147, .73 at 179, .87 at 219, blurred by 5 points at 117, 3 at 131, 2 at 150 to 180. Closing, .7 at 13 per cent of the way, .5 at 20, .35 at 28, .2 at 36, gone by 50, blurred by 2 to 5. The words, their hint in its own tone, go with it. For a search button with no other beside it the same, not filmed | p_padmin, q_min_empty |
| toolbar_search.dart | `_Stretch.folded`, `_Stretch.slid`, `_Stretch.short` | Apple's, fitted as above: closing, what lies on the shared glass comes up at its start, .17 at 38 per cent of the way, .33 at 60, .62 at 75, .9 at 87, blurred by 8 at 38, 2 at 70, sharp by 90; the search's own lens comes out of the button before it to its place, 12 further than that, while the field's lens and words slide on towards the end till they are gone. Opening, it is gone in one picture | q_min_empty, s7_two |
| toolbar_search.dart | `_Parted._sizes` | Apple's: the button's own glass is a dot 8 across until a tenth of the way, then 17 at 30 per cent, 21 at 42, 27 at 53, 37 at 72, 44 at 86, 46 at 95 and 44 at the end; its sign shows from 46 per cent on, blurred, and is sharp at 99. Its place is ours, 12 points before the field; Apple's dot lies up to 10 points further out half way | p_padmin |
| bar.dart | `_TitleRow.first` 10 | Apple's: on an iPad a title at the start of its bar, with no button before it, is 20 points from the side, 10 further in than the buttons | s7_two, s7_midlong |
| toolbar_search.dart, bar.dart | `_Stretch.title`, `SearchRoom` | Apple's: where the open field and the buttons before it leave the title no room in the middle of the bar, it goes to the start as the field sets off, .30 of the way 67 ms on, .52 at 100, .70 at 133, .89 at 183, 2.7 per cent too far at 300, on the spring that opens the field, and back in the same time. With room it stays | s7_two, s7_two_rtl, s7_spacer |
| toolbar_search.dart | `_RenderHalves` | Apple's: of the 12 points between two buttons on one glass each has the half beside it: 26 points from the lens a touch opens the search, 31 from it presses the other button | s7_gap, s7_gap2 |
| toolbar_search.dart | `_Stretch.caret` | Apple's: a field that comes out of its button has its caret as it comes to rest, .68 s after it set off; one that only gets wider has it at once | p_padmin, p_pad |
| toolbar_search.dart | `_Searches._touchedElsewhere` | Apple's: on an iPad a touch elsewhere ends a search without words as the finger goes up, some 60 ms after | q_min_row, s7_pushopen |
| bar_flight.dart | `_Piece._late` .06, `_slides` 225, `_slidesOut` .155, `_slidesIn` .08 and .2 | Apple's, read off the film picture by picture: a page that comes in from a tap on a row while the search is open. The field's glass becomes the next page's buttons; what was on it slides towards the end, 79 points at .34 of the way and 115 at .52, and is as good as gone before the next signs come up blurred at the start. The button beside it goes the same way 60 ms later (.07 of it where the field is at .39, .42 at .73, .75 at .93), a circle 43 wide that is 15.5 wide as it touches the glass. No two signs meet. How they fade is ours, by eye beside the film. Apple's takes the signs of an empty field away in one picture; ours fade there as with words | s7_pushopen, s7_pushtyped |
| bar.dart | `GlassNavigationBar.searchInMiddle`, `_TitleRow._field` 240 | Apple's: with `searchable(placement: .toolbarPrincipal)` on an iPad the title goes to the start, 12 points after the button there, and the field fills all between the title and the buttons at the end, 12 from both: 645 of 834, 44 high. A long title is cut short where the two are about as wide (369 and 359 points). Used, nothing moves. On a phone the field is under the title. Apple cuts a title of five letters to two there, which ours doesn't; that the title gives way under 240 is ours | p_padmid, s7_midlong, s7_midnone, s7_phone_mid |
| toolbar_search.dart | `TitleSearch.highOf`, `TitleSearch.under` 10 | Apple's: SwiftUI's own search under a large title on an iPhone Air (iOS 27.2 simulator, 420 by 912) and an iPad Pro 11-inch (834 by 1210): the field is 44 high round words of 17 points, 58 round 23 and 96 round 40, with 10 points between it and the page | large_openclose, large_xxl, large_ax3 |
| toolbar_search.dart | `TitleField._rises`, `_slides` | Apple's: the field goes up into the bar's place, and back, on the spring that the page goes up on (.34 s, bounce .19), and the large title with it | large_openclose |
| toolbar_search.dart | `TitleField.glass`, `_turns` | Apple's: flat under the large title. Used it is glass by a third of the way up, and as it ends the glass goes with the way. Scrolled it stops under the bar's buttons and turns to glass there by the clock, in about .25 s, while the small title comes | large_openclose, large_scroll, pin |
| toolbar_search.dart | `TitleField._late` .13, bar.dart `Follows(.095)` | Apple's: the scopes come .13 s after the field sets off (.06, .18, .34, .48, .61, .72, .8, .86 picture by picture) and are gone at once as it goes back; the bar's title and buttons are back .095 s after that | scopes |
| toolbar_search.dart | the round button beside the field: 11, .89 | Apple's: 11 points from the field, riding with it and coming with the way; as the search ends it shrinks to .89 of its size and goes | large_openclose |
| toolbar_search.dart | the field of an iPad: 20, 896 | Apple's: 20 points from the sides and as wide as the page, without a round button; used it is at most 896 wide, in the middle | pl_keep, pl_twice, ps_land |
| toolbar_search.dart | the scopes: 36, 178, `_scopeMost` 1.5 | Apple's: 36 high; on an iPad 178 points for each of two, three or four, in the middle, and all of the width for five; under the field or under the bar whose search they belong to. Apple's stay 36 at every size of the words; ours grow with them by up to a half, so that they can be read. On a Mac they are as its segments, 28 high with words of 13 points, each 138 wide: ours, not measured | scopes, scopes_bottom, big_scopes_xxl, ps_auto, ps_land, psb_land, ps_n2, ps_n4, ps_n5, ps_n5land |
| search_tokens.dart | the token: 24.3, 4.8, 3.4, corners of 4, its colours | Apple's: a plate 24.3 high round words of 17 points, 4.8 past them and 3.4 from what follows; (97, 126, 146) in the light and (170, 188, 211) in the dark with white words, the chosen one in the accent. With more contrast its words in the dark are dark: ours | tokens, tokens_dark |
| toolbar_search.dart | `_Move._patience`, `_Move._leap` | Ours: Apple's search and keyboard set off within the same few frames; a keyboard not seen within .08 s is a hardware one or late. 150 points in one frame is no keyboard that moves by itself |  |
| tab_bar.dart | `_Lift.near` 8, `_Places.beside` 8 | Apple's: a tab bar's search over the keyboard on an iPhone Air (iOS 27.2 simulator, 420 by 912): the field from 8 to 356, its round button from 364 to 412, both 48 high and 8 over the keyboard; the circle of the tab chosen before stays at the foot, behind the keyboard | m1tabs, stab |
| tab_bar.dart | `_Lift._side` .3, `_late` .12 | Apple's, read off the film's pictures: the field widens on a critically damped spring of .3 s that sets off .13 s after the keyboard, within 2.6 points of 78 on average | stab |
| tab_bar.dart | `_Lift` as search closes | Apple's: the field is gone from the keyboard with the first picture after the touch; its row closes at the foot, behind the keyboard, on which the whole bar stands before the keyboard has gone | stab |
| tab_bar.dart | `_Lift.look` | Code: where the bar is seen to have moved up with the keyboard, the app lifts it, and the field goes only as far as is left |  |
| tab_bar.dart | `_railName`, `_railTouch` | Ours: Apple makes no upright tab bar. Names of 12 points, medium, following the text size up to 15, under an icon of 24 in a square of 26; each place 14 points and 40 more for every 12 points of name, all of one height; 12 points on each side of the longest name, the rail 72 to 120 wide; the chosen tab's mark higher than its place by the share a tab bar's lens is wider than its 86 (13.1 of 86), rounded to whole points so that its words stay sharp: 8 on 54, 7 on a Mac's 44; where a tab lies at an end, corners half its mark and 4 points round, so that the mark has 4 points to the glass all the way round; with something at both ends and up to three tabs a capsule; in a place that makes it higher than what it holds, a card's corners (`Sizes.corner`). Sized for names read at arm's length, between the bar along the bottom and a sidebar's rows |  |
| tab_bar.dart | `_railDesktop` | Names of 11 points: a Mac's Subheadline, 11 on 14 (Human Interface Guidelines, Typography). The rest ours, a phone's proportions: names up to 14, an icon of 20 in a square of 22, a place 44 high, 11 of it staying when the names grow; 10 on each side of the longest name, 8 over and under what lies at the ends, 60 to 104 wide; the lens grows by the same share less, 13.5 along and 13 across |  |
| tab_bar.dart | `_namesOn`, `_mark`, `_chosen` | Ours: on a tint the names are white, or black where the colour's luminance is over .3; on one that lets light through, whichever reads better on the glass it makes. From half its strength the chosen tab's mark is that colour lightened towards white by the least of .24, .22 … .02 at which the names read well on it, or where none will do darkened by the first of .18, .2 … .38; below that it is plain glass's. A colour the app gives the chosen tab shows as it is |  |
| tones.dart | `dyedGlass`, `wordsOn` | Ours: a tint over regular glass on a white page in the light (254 of 255) and on a black one in the dark (32), measured on our own; black words over a luminance of .179, where black and white read alike |  |
| text_styles.dart | all sizes, weights and line heights | Apple's: iOS at the usual text size, and the built-in styles of macOS | Human Interface Guidelines, Typography, read on 30 December 2026 |
| thumb.dart | `_thumb`, `_pitch` | Apple's: the switch's thumb 37 x 24 and its way of 22 | k_rest3 |
| thumb.dart | `_rate` | Apple's: a thrown slider's knob slows at 11.4 a second | k_slider2 |
| thumb.dart | `_slack`, `_over` | Apple's: a pull counts from its first 10 points and turns the switch 16 further (26 in all) | k_switch, k_switch2 |
| thumb.dart | `_comes`, `_goes`, `_comesOver`, `_goesOver`, `_comesBy`, `_goesBy` | Apple's: the switch's colour, 400 ms on, running along the track within 45 ms, and 250 off, within 20 | k_switch; off: three taps and a hold on an iPhone Air's simulator, iOS 27.2, within 8 of 147 at both ends |
| thumb.dart | `_run`, `_fast` | Apple's: a slider thrown runs on by .083 s of its speed; let go at 122 and 146 pt/s it still did (10 points), at 97 it stayed | k_slider2 (its nine throws from 150 to 1300 pt/s), 18 more on an iPhone Air's simulator, iOS 27.2 |
| thumb.dart | `_rests` | Apple's: a finger that rested .05, .1, .15, .2, .3 and .5 s before it left threw the knob as far as one that didn't (314 against 319 to 322); a longer rest wasn't filmed, there it stays. A mouse: ours, 40 ms | the same films |
| thumb.dart | `_high` | Apple's: a slider's track, 6 high (18 pixels at 3x) in light and dark mode, on white, black and the grouped grey; the range slider, which Apple doesn't make, keeps the slider's track. A Mac's is 6 high too (NSSlider's barRect at every size) | slider_l, slider_d, slider_grey_l, slider_grey_d, mac_c6 geo |
| thumb.dart | `_apart` | Ours: two knobs stand at least 4 points apart where they touch |  |
| thumb.dart | `_macSwitchKnob`, `_macSwitchWay` | Apple's: a Mac's switch standing alone is 54 by 24 at every control size, its knob 32 by 20 and 2 points in from each edge, so that it goes 18 from one place to the other (NSSwitch's intrinsic size; AppKit's and SwiftUI's switch drawn at 3x on macOS 27.3) | mac_c6 geo, sui, act |
| thumb.dart, sizes.dart | `_macFormKnob`, `_macFormWay`, `Sizes.form`'s switch | Apple's: in a row of a grouped form a Mac's switch is 36 by 16, its knob 21 by 13 and 1.5 in from each edge, so that it goes 12. Ours: held, the knob grows as the larger one does, two thirds as far, and the room to click is as large as any control's; off, its track is the larger one's | SwiftUI's `Form` in the `.grouped` style in a window of our own, macOS 27.3, 24 December 2026, light and dark, switched on, two pixels a point |
| sizes.dart | `Sizes.form`'s row | Apple's: a form's row with a pop-up button is 38 high with its line, one with a switch 37, one with a stepper 41. Ours: 38 for each, and 40 with a second line, as in a list | the same windows |
| thumb.dart | `_macSwitchGrowth` | Apple's: held, a Mac's switch knob turns to glass about 2.5 points past its track all round: those 2.5 and the 2 it stands in, on each side | mac_press |
| thumb.dart | `_macRise`, `_macFall` | Apple's: a Mac's held knob turns to glass over .15 to .25 s and is white again .15 s after it is let go. Ours: springs that are there in .2 and .15 s without going past | mac_press |
| thumb.dart | `_macKnob` | Apple's: a Mac's slider knob, 20 by 16, on a line of 6 (NSSlider's knobRect and barRect at the regular size; the same drawn) | mac_c6 geo, sui |
| thumb.dart | `_macDot`, `_macDotBelow`, `_macDotTone` | Apple's: a Mac's slider of steps shows a dot 2 wide for each, its middle 7 below the line's, where the knob's middle can rest, all of them even 101 (SwiftUI's `Slider(value:in:step:)` drawn on macOS 27.3); in the tertiary label, black at .26 in the light and white at .25 in the dark (189 over white, 86 over 30). With more contrast an iPhone's tertiary label: a Mac's needs this Mac's own setting. Ours: closer than half a point there are none | mac_c6 sui, act, colors |
| thumb.dart | `_Stops` (steps) | Apple's: a knob of steps jumps from one to the next at the middle between them; steps that don't fit end at the last one, at the line's end (0 to 10 by 3: 0, 3, 6, 9). With marks of its own beside them the steps still say where it rests | c1phone, c1d; mac2 |
| thumb.dart | `_Stops.knob` between plain marks: 16, .5 | Apple's: between two marks, however far apart, the knob goes along an S, 1 / (1 + e^(-16 (u - .5))) of the way with the finger at u; past the first and the last mark it goes with the finger, and back when it is let go | c1phone, c1c, c1d |
| thumb.dart | `_Stops._near` .05, the fifth power | Apple's: a mark with a name, or any mark beside one, has the value within .05 of the way, and what the knob is off it is .05 (d / .05)^5 | c1phone, c1c |
| thumb.dart | `_dot`, `_dotBelow`, `_dotTone` | Apple's: an iPhone's mark is a dot 3 wide, its middle 8.33 below the line's, (198, 198, 200) over white and (56, 56, 58) over black, all of them even 61. With more contrast: ours, .7 and .55 of the ink | c1phone a_light, a_dark, b_light |
| thumb.dart | `_bareFeel`, `_SliderTrack.highOf` | Apple's: an iPhone's slider without its knob is 7 high, 15 under a finger, there in about .2 s and a little past it, and down again in .2 s. Its colour ends at the value's share of the whole line. Past an end it goes on as a slider's line does and gets .09 thinner for each point; it shows no marks. Ours: 44 high for a finger | c1phone, c1d |
| thumb.dart | `_Names`: 10 points, `_apart` 4 | Apple's: the names under a Mac's marks, 10 points, their baseline 20 below the line's middle; each begins at the mark's share of what its width leaves of the line, and at least 4 after the one before. Ours: one there is no room for is left out, where Apple's run into the last; and the ring of the keyboard round a line without a knob | mac, mac2 |
| thumb.dart | `_macNone` | Apple's: a Mac's slider that is off has its line up to the knob at 233 where the rest is 230 in the light, and at 62 beside 52 in the dark; its knob stays white, its dots and names fade | mac_a_off |
| thumb.dart | `_macOff` | Apple's: a Mac's switch off, in the system fill, black at .098 in the light and white at .098 in the dark (NSColor.systemFill; drawn 230 over white and 52 over the window's 30). With more contrast an iPhone's | mac_c6 colors, sui, act |
| thumb.dart | `_Form.toggle` (a Mac's on colour) | Apple's: a Mac's switch is in the accent (drawn 0/120/249 in the light and 6/126/255 in the dark, a little deeper than the iPhone's blue); ours takes the page's accent, as the slider's line does, which is `macBlue` there | mac_c6 sui; the lead's film |
| thumb.dart | `_GlassSwitchState._move` (on a Mac) | Apple's: pulled with the pointer, a Mac's switch knob goes with it, the track's colour changes as it passes the middle, and it stays as it is let go. A press that hasn't pulled it over, moved up to 12 points either way, turns it as a click does; 13 below the middle of it nothing happens | mac_press; AppKit's own switch in a window of ours, macOS 27.3, clicks posted to it, 31 December 2026 |
| thumb.dart | `_exact` | Apple's: a mouse moves the knob of a Mac's slider point for point from the first point on, pressed on its middle or 6 points beside it, and let go of at up to 2,600 points a second it stays there | AppKit's own slider in the same window: eight ways from 0 to 84 points, and eight let go in motion |
| whole_glass.dart | `_RenderWholeGlass`, a bar's | Apple's: on a Mac a toolbar's button takes a click up to 18 points above, 16 to 18 below and 18 beside its middle, in glass 36 high, and its neighbour begins where it ends; let go of within that it acts, 19 away it doesn't, nor does the neighbour. Ours: the same on an iPhone and an iPad, with their glass | AppKit's own toolbar in the same window |
| whole_glass.dart | `_RenderWholeGlass`, 4 round the tabs of a tab bar | Apple's: a tab takes a tap on all 62 points of the height of a tab bar's glass and from 5 points in from its round ends; what lies under it takes none there. Ours: the same on a strip, on a rail and on the pages of a list | SwiftUI's own tab bar on a 402-point phone, iOS 27.2: 48 taps 2 to 4 points apart |
| bar.dart | `_GlassNavigationBarState._ground` | Apple's: a tap on the empty part of a bar at the top comes to no row under it and takes the page to its top, in about half a second; a drag from there, 160 down or 60 up, doesn't move the page; on a Mac a click and a wheel on all 52 points of a toolbar come to nothing under it, and right below it to the list. A bar along the bottom lets both through beside its buttons, as ours does. The time and curve are those of Flutter's tap on the status bar | SwiftUI's own bars over a list of 40 rows, iPhone and iPad, iOS 27.2; AppKit's own toolbar over a list, macOS 27.3 |
| fields.dart | `_SearchPillState._beside` | Apple's: a tap 4 points in from the start of a search field begins to write on a phone; on a Mac a click does on every point of it from 1 in, and up to 20 points from its start, and at its top and foot, it marks the words in it | SwiftUI's own search field, iOS 27.2; AppKit's own search field, macOS 27.3, 15 places, empty and with words |
| mac_bezel.dart | `macGround`, `macHeld`, `macOffGround` | Apple's: a Mac's stepper and pop-up button lie on the ink at 20 of 255 over the page, 43 where a half or the button is held, 10 where they can't be used (NSStepper and NSPopUpButton drawn off screen at 2x on macOS 27.3, over white and the window's 30, in light and dark mode; held with `isHighlighted`, which holds the stepper's lower half). In the dark the held grey is lighter than the ground. With more contrast an iPhone's fills: a Mac's needs this Mac's own setting, and the named high-contrast appearances draw no differently off screen | mac_c6 apple_states, form |
| mac_bezel.dart | `_line` | Apple's: the stepper's line between its halves, 14 by 1 across its middle, the ink at 13.6 % over the ground and 13 % where it can't be used, gone while a half is held | mac_c6 apple_states |
| mac_bezel.dart | `macArrowInk`, `macOffInk` | Apple's: the stepper's arrows at 85 % in the light and 90 % in the dark, and a quarter (0x42 in the light, 0x3F in the dark) where they can't be used and for the stepper's half that can go no further (AppKit greys its arrow at the end), as a pop-up button's words are then | mac_c6 apple_states, c6end |
| mac_bezel.dart | `macCorner`, `macStepper` | Apple's: NSStepper's intrinsic 20 by 24, and both parts' corners of 6 | mac_c6 apple_states, fit_mac |
| mac_bezel.dart | `_ArrowPainter`: 7.5 across, 3.875 high, a line of 1.45, round, tips 4.375 from the top and 3.75 from the bottom | Apple's: NSStepper's arrows, fitted to its drawing at 2x; their places within .04 of a point and their ink within 2 %, the lower one sitting lower than the upper one's mirror | mac_c6 apple_states |
| mac_bezel.dart | `_ChevronsPainter`: 5.75 across, 2.75 high, a line of 1.5, their bases 3.5 apart, a quarter point below the middle | Apple's: NSPopUpButton's chevron.up.chevron.down, fitted the same way | mac_c6 apple_states |
| menu_picker.dart | `_MacPopUp`: 24 high, 12 before the words, the chevrons' middle 13.75 from the end, as wide as the longest value and 47.9 | Apple's: NSPopUpButton at the regular size (`sizeToFit`: 148.5 for a longest title of 100.6) | mac_c6 apple_states |
| menu_picker.dart | `_MacPopUp` in a list's row: the value, 12.5, and a disc of 20 at the ground's grey holding the chevrons, 3.5 further in than a switch's or a stepper's end; no button ground | Apple's: SwiftUI's `Picker` in a `.grouped` `Form` on macOS 27.3 (drawn in a window off screen at 2x: the disc's edge 13 in from the section's, a toggle's and a stepper's 9.5); AppKit's borderless pop-up shows no disc, so the form's is SwiftUI's own | mac_c6 form, form2 |
| timeline.dart | `_ring` | Our design: the timeline of sketch sheet E2, option A |  |
| toggle_group.dart | `_inset`, `_room` | As the segmented control's: the mark of one that is on lies 2 inside its place, 8 beside its words, 16 in a Mac's bar where it has a trough of its own |  |
| toggle_group.dart | the least width of a place | Ours: a key's, 44, so that a single letter or sign has room for a finger; a Mac's 28, the control's height |  |
| toggle_group.dart | the fill of one that is on | Apple's: the accent itself under white words | p_toggles_light |
| toggle_group.dart | `_MacRow`: the fill to the trough's edge, joined neighbours, the line between them, `_macWords` 14, `_macIcon` 15 and 6.5 | Apple's: with large size, 28 high, a place of an icon 28 wide, one with a word as wide as the word and 14 on each side (Bold 55.5, Italic 57, Underline 86.5), each a third wider by the same 40 where three have 120 more; two neighbours that are on lie on one capsule with a line 1 wide between them from edge to edge, darker in the light (0, 90, 223 on 1, 120, 248) and lighter in the dark (32, 154, 255 on 8, 125, 252); between two that are off a hairline 5 from the edges, none beside one that is on. A change the app makes is there in the next frame. Ours: a place is a whole number of points wide, where there is too little room all words get smaller alike, and switched off the signs stay readable (Apple's nearly go) | our own window on macOS 27.3, light and dark, 24 December 2026; the same controls drawn off screen at 4 pixels a point |
| bar.dart | `_ButtonState._mark` | Apple's: on an iPhone and an iPad a disc of (0, 135, 254) in the light over white with a white sign, of (19, 164, 255) in the dark over black with a dark one (32); switched off a grey of 172 in the light and 82 in the dark. On a Mac (0, 122, 255) with a white sign in both. Ours, on purpose: words on a disc in the dark are dark too, where Apple's are white; a colour of the app's own takes the ink that reads better; switched off the sign keeps more of its strength | s_togphone, s_togpad; our own window on macOS 27.3, light and dark, 24 December 2026 |
| bar.dart | `_Disc` | Ours, fitted to Apple's on an iPhone: seven tints over pages of 0, 64, 153 and 255 (the glass beside the disc 31, 89 and 146 in the dark, 161, 204 and 249 in the light). In the light each channel is the tint's own on white, and falls by .4 of what the glass falls (to 0 where there is less of it); in the dark the glass is added, .6 of it under the system's blue, .9 under a dull brown. Within 6 levels of Apple's over white, grey and black, 13 in the lowest channel of the brown over 64 in the light | tint, s_togphone, s_footpad, s_footphone |
| toggle_group.dart | `_MacRow.shade`: .17 of black in the light and .18 of white in the dark on a place that is off, .1 and .13 on one that is on | Apple's, pressed for .6 s with mouse events sent to our own window: a place that is off goes from 236 to 196 and from 44 to 82, one that is on from 207 to 186 and from 73 to 90 in a window that isn't in use, and on Apple's toggle buttons in the accent from (0, 117, 250) to (0, 108, 225) and from (15, 123, 255) to (49, 138, 255). All of it is there in the next frame and gone in the next one after the mouse is let go. It lies under the words, on a capsule of its own without the hairlines beside it, or on its part of a joined mark. Ours: under a finger too | our own window on macOS 27.3, light and dark, 24 December 2026, pressed with mouse events sent to it |
| bar.dart | `_ButtonState._sunkLight`, `_sunkDark` | Apple's: SwiftUI's toggles in a window's toolbar, pressed the same way, on glass the press has lit: a disc of 232 on 254 in the light and of 93 on 69 in the dark where it is off, (0, 116, 252) for (0, 127, 255) and (32, 161, 254) for (0, 146, 255) where it is on; there and gone within a frame, while the light goes on fading | our own window on macOS 27.3, light and dark, 24 December 2026, pressed the same way |
| bar.dart | the disc's size: 5 inside a glass of 48, 4 inside one of 44; `_wordsMark` 36, `_groupWords` 8; on a Mac 28 in 36, and all of the glass where it is alone | Apple's | s_togphone, s_togpad; our own window on macOS 27.3, light and dark, 24 December 2026 |
| bar.dart | the disc is there at once and goes in .13 s where it stands; `_heldLift` .25 in the light, `_heldSign` .9 | Apple's: on in the first frame, off within .13 s, nothing slides; held, the disc goes from (0, 135, 254) to (66, 180, 254) in the light and stays as it is in the dark. On a Mac both ways at once | s_togphone, our own window on macOS 27.3, light and dark, 24 December 2026 |
| bar.dart | held with a finger, a bar button's sign, words and back arrow stay as they are; the finger's light alone washes them | UIKit's bar: black is .61 as strong within 80 ms in the light, white stays white in the dark, and it comes back on a spring of about .5 s. A SwiftUI toolbar's own symbol buttons do the same. A SwiftUI button that draws its own label fades to .11 there; ours has one way for all | hold, holdbars, holdkit, r18; iPhone Air's simulator, iOS 27.2, light and dark, 26 December 2026 |
| bar.dart | held, one without glass is .2 as strong at once, .4 in the dark | UIKit's, words and icon with `hidesSharedBackground`: .20 and .40 from the first frame on, half back .13 s after the finger has gone | holdbare, the same simulator |
| tab_bar.dart | `_washed` .62 in the light, within .08 s; `_heldLens` .2, in the dark .4, at once | Apple's: the chosen tab's sign in the circle of a bar that has shrunk goes from (0, 122, 240) to (96, 184, 253) while it is held, in the dark from (65, 211, 254) to (131, 238, 254); the lens of the search beside it keeps .13 of itself, in the dark .42 of the way from the glass to white, from the first frame on, and is there again as the search opens | r18s, r18d, f_search1; iPhone Air's simulator, iOS 27.2, 26 December 2026 |
| tab_bar.dart, fields.dart | `_LensIcon.box` 27.7, `_Glyph.tabLens` .075, `_gap` 2, `_endsBySearch` 8.85 | Apple's: a TabView with a search tab on an iPhone Air (iOS 27.2 simulator, 420 by 912). The lens is 22.7 across beside the bar and 22.2 in the circle of one that has shrunk, its ring 18.6 and its line 2.07; an icon's middle is 7.2 over the bar's middle and its name's line begins 7.7 under it; the first chosen place reaches from 25 to 131.7 | sheet8, r18s |
| tab_bar.dart | `_HeldState._room` 48 | our own: the lens's picture of a sign was as large as its place of 26, and a sign of that width or more was drawn on to both sides of the glass | r18s |
| tab_bar.dart | `_Within._round` 16 | Ours: how far round a held lens nothing is cut while the bar folds; its shadow ends nearer |  |
| tab_bar.dart | `_AlongState._room` 245 and 270 ms, `_overSeen` | Apple's: `tabViewBottomAccessory(isEnabled:)` changed inside `withAnimation` fades where it stands, its words with it, without a move, a blur or glass that runs together: on, .1 after 62 ms, .3 after 112, .8 after 170, whole after 245; off, .76 after 68, .5 after 103, .4 after 118, gone by .27 s. Its room is half way after .12 s. Ours: it fades with a change of tab too, where Apple's is there or gone in one frame, and two or three tabs glide to their other width, which jumps | iPhone 17 Pro simulator, iOS 27.2, three tabs, 60 frames a second, 31 December 2026 |
| tone.dart | `_third` | Apple's public tertiary label colour, off glass | sys_colors2, v_vib n 2 |
| tones.dart | `macInk`, `fullInk`, `pageInk` | Apple's: macOS draws the words of a page, a list's rows and tables, a form, a sheet and its controls in 85 % (0xD8) of black in the light and of white in the dark, and those on a pane of glass, on a glass button, in a sidebar and in an alert in all of it (SwiftUI and AppKit in our own windows on macOS 27.3, the shares read off the strokes). A bar's buttons and segments are all of it, as in AppKit's bar, and its title, which lies on the page, 85 %; SwiftUI's has them at 85 % as well. All of it with more contrast is ours: the public high-contrast appearances don't change it | mac_c6 apple_states, mac_ink |
| tooltip.dart | `wait` | Apple's: a Mac's tooltip shows after the pointer rests a second | mac_b, mac_b2, mac_b4 |
| tooltip.dart | `_plate` | Apple's: a Mac's tooltip plate, 226 in the light and 70 in the dark. Its window was captured alone, without what lies behind it, so what comes through it is not known | mac_b2, mac_b4 |
| cut_words.dart | `_side`, where the words lie | Apple's: AppKit's frame for words that are cut off begins 2 points before them and ends 2 after the last letter, on their own line; it gives none for words that fit, on two lines or on a button or a segment. Ours: the plate, the wait and the fade of our tooltip, more lines where the window is narrower than the words, and that it stays while the pointer goes along it. Not seen on a Mac's screen | asked of AppKit's text field, table and heading cells on macOS 27.3, 31 December 2026, without a window |
| tour.dart | `_between` | Apple's: an ordered TipGroup opens the next tip 550 ms after Next | tm_tg |
| tour.dart | `_closeAcross`, `_closeEnd`, `_closeTop`, `_closeGap` | Apple's: a tip's close button, 26 across, 14.3 from the tip's end and 14.8 from its top, 8 from the words | tm_tip_light, tm_tg |
| unfold.dart | `_drop`, the .968, `UnfoldSide.held` | Apple's: a menu under its submenu, 242 points wide where it is 250, held at the end where its button is, across too: from 151.5 to 158.8 at the start and still at 401.8 at the end, where its button is; on both sides alike with the button in the middle. On an iPad .99, still at 804 of 804 | p_top_sub, p_bottom_sub, mm: the side-by-side app's third scene, 26 December 2026; i_end_menu, i_end_sub (iPadOS 27.2) |
| customizable.dart | `_Palette`, `_Board`, `_Tile`, `_Rows`, the dashed line round the bar | Ours. Apple's documentation has what a Mac's does (a right click or the View menu opens it, items are dragged into the bar and out of it, a default set); how macOS 27 draws it hasn't been seen, until somebody looks at one. The list is ours: Apple's palette has none | NSToolbar's documentation |
| customizable.dart | Command and a drag move an item without the palette, out of the bar takes it away; a right click has Remove and Customize | Apple's documentation of a Mac's toolbar. The words of the menu, and that an item is out 28 points from the bar, are ours | NSToolbar's documentation, Apple's guide for the Mac |
| customizable.dart | on an iPad Customize Toolbar is the last row of the ··· menu; on an iPhone there is nothing | After Apple's documentation (`UINavigationItem.customizationIdentifier`), not seen: in the simulator the bar showed its first set, but neither the menu nor the palette came up | iOS 27.2 simulator, iPad, December 2026 |
| menu.dart | `_overMenu`, .032, 1.1 and 12.1 | Apple's: a submenu of a menu that opened upwards has its heading 4.8 under where its row was, 185 over the menu's foot, and its foot 12.1 over the menu's at the lowest | p_bottom_menu, p_bottom_sub, p_order_bottom_auto, p_order_bottom_auto_sub, mm (12.7) |
| sizes.dart | `macLineHeight`: 16.13 for a line of 16 | Ours: the .13 isn't in the line; with it Roboto is drawn 13 under the line's top, as Apple's font is | pictures of a line in both fonts |
| bar.dart | `_TitleLines.line` | Ours: heights at which the letters are drawn where they were measured against Apple's bar, a title .33 under Apple's, alone and over a subtitle | tabscroll1223: b2_1223 u_sub, u_inline, inline |
| menu.dart | the second line of a row: .87 above, 18.2 high | Apple's: its letters 19 under the first line's | u2sub_iph |
| tooltip.dart | 11 points on 16 | Apple's: the capitals begin 6 under the plate's top | mac_b, mac_b2, mac_b4 |
| fields.dart | `low` | Ours: several lines at up to 17 points are drawn a point above Apple's place without it | t_fields |
| tab_bar.dart, nav.dart | 1.22 for a name or a count of 10 points | Ours: at 1.2 Roboto is drawn a point higher than Apple's font | pictures of a line in both fonts |
| type.dart | `_spaces` | Apple's, published: the "Tracking (points)" column of the "SF Pro" table (Specifications, Tracking values, iOS, iPadOS, visionOS) on the Typography page of the Human Interface Guidelines (https://developer.apple.com/design/human-interface-guidelines/typography, read on 2026-12-21; the page's own change log ends on 2025-12-16), every value from 6 to 54 points as printed. The page's macOS table differs only at 52 and 53 points, by .02. None of them is measured | |
| type.dart | `systemLetterSpacing` between and past them | Ours: a straight line between two printed sizes, and from 54 points to the table's 0 at 80, within .05 of the values it prints there |  |
| type.dart | 17 and 28 in `SystemTextStyle.getTextStyle` | Ours, measured: with Flutter's public `FontVariation.opticalSize` the same words come out within .6 points of Apple's width at 13 sizes from 11 to 34 points, regular and bold; the letters don't change under 17 points or over 28. That the letterforms follow the size is on the same page ("dynamic optical sizes") | typ_reg, typ_bold |
| type.dart | `SystemTextStyle.nameFor` | Ours, measured on iOS 27.2 and macOS 27.3 at 11 to 34 points, regular and bold, against `NSAttributedString.size`: with the font named, Hebrew is within .1 % of Apple's width (12.5 % narrower to 5.6 % wider without) and Arabic within 1 % (1 to 10 % narrower). Chinese is 0.5 to 9 % wider without the name, Japanese 1.8 to 8 %, large words most: Apple sets their letters closer together the larger they are, and Flutter gives one spacing to all letters of a style, Latin ones too, so they stay as they are | type_rtl |
| unfold.dart | `_rests` | Apple's: a finger on a menu's button that goes after .15 s opens nothing in a bar and after .16 s does; in what scrolls nothing at .30 and it opens at .32. Ours waits .18 and .33 | iOS 27.2 simulator, the touch probe's menuwait, menuwait2 and menuwait3, 37 holds, 31 December 2026 |
| unfold.dart | `_press`, a mouse's second button | Apple's: on an iPad a right click opens the menu of UIKit's buttons, in a page and in a bar, of those whose click opens it and of those whose click does something else, and of SwiftUI's `Menu`, where a click puts it; the action isn't done. A button without a menu does nothing | our own app on the iPad Pro 11-inch (M5) simulator, iPadOS 27.2, 31 December 2026 |
| unfold.dart | `_long` | Code: a time long past, for a menu that has not moved yet |  |
| unfold.dart | `_lag`, `_lagBack`, `_small`, `_wait`, `_back` | Apple's: a menu opens 35 ms after it is asked, from .77 x .92 of its button (a fit) | k_menu2 |
| unfold.dart | the foot of a menu over a button that is nearer to it than 16 | Apple's: the find field's menu goes down to 1.3 under the field, 13 over the keyboard, where a menu elsewhere keeps 16 from it | fedit_menu |
| menu.dart, unfold.dart | `GlassUnfold.past`: 1.7, 3.7; 2 and 1.5 | Apple's: a menu out of a bar's button lies over the bar. Its top is the button's and its foot is where the safe area ends, 878 of 912 where the button goes down to 884. At its button's side it goes past it: from 14.3 where the button begins at 16 (a phone 402 wide), from 26.3 where it begins at 28 and to 403.7 where it ends at 400 (420 wide). On an iPad it goes 2 past its button's side, at the start and at the end, and 1.5 over its top. A menu on a page keeps 16 from the sides | m3menu (iPhone Air), menu_list (iPhone 17 Pro), the pad set (iPad Pro 11-inch, M5, upright and on its side, iPadOS 27.2 simulator, 29 December 2026) |
| unfold.dart | `_lateRest`, `_holdLate` | Apple's Back: held .31 s it goes back, from .42 s on its menu comes; lifted .6 s after the touch the menu stays, after .8 s the row under the finger is chosen. Ours: that it is as long with a mouse, and .3 s for the rest over the menu | held1, held2; iPhone 17 Pro's simulator, iOS 27.2 |
| unfold.dart, bar_flight.dart | `_into`, `_rise` | Apple's: a menu whose row opens or leaves a page folds back over both pages, as on a page that stays, into the glass that becomes the next page's button; its signs are the next page's | going, iPhone 17 Pro's simulator, iOS 27.2 |
| unfold.dart | `out` | Ours: a menu picker on the page rings its words 8 points out each side |  |
| unfold.dart | `_RenderHoming`, the 3 and the 1 | Code: a blur reaches three times its width, and a point more for its edge; the words are cut there |
| unfold.dart | `GlassUnfold.pane`, `_swept` | It opens and folds back as every `GlassUnfold` does, which is Apple's. Ours: that a swipe towards where it came from closes it, after 80 points or, faster than 300 a second, after 10 |  |
| upload.dart | `_gap` | Ours: the room between the two parts of a row laid side by side |  |
| upload.dart | `_wash` | Our design: the file drop of sketch sheet E3, option A; a round button on the words' colour at 7 %, 14 % in the dark |  |
| too_soon.dart | `settlesIn` .46 s | Apple's: an alert gives no answer to a finger that comes down up to .45 s after it begins to come, and does from .462 s. A tap beside a popover or a question closes nothing up to .50 s, and does from .58 s. With a Mac's sizes .3 s, not measured | bursts of ten taps on what was opening under them, iPad Pro 11-inch and iPhone 17 Pro, iOS 27.2 simulators, 2 January 2027 |
| unfold.dart, popover.dart | `readable`, half of the rows there | Ours: Apple's menu runs the row under a finger that comes down 15 ms after it begins to come, and one beside it closes it from 23 ms; in a bar the second tap's touch is cancelled | the same |
| tab_bar.dart | a badge in a strip: half a point after the name, 2 under the top of the glass, no wider place | Apple's: 18.5 across at 353, 34 on a strip from 32 to 76 whose name ends at 352.5, the same for the chosen tab and for 3 and 4; with one the places are as wide as without. At larger text it grows as the names, and with a Mac's sizes it is as high as on a Mac's bar: ours | pd_tabs, iPad Pro 11-inch (M5), iPadOS 27.2 simulator, 2 January 2027 |
| nav.dart | `_GlassSwipeRowState._full` .54 | Apple's: a finger that rests before it lifts runs the action from 440 points on a row of 794 (430 leave it open) and from 220 on one of 370 (200 leave it open). Ours: 40 points past the actions where they take more, three quarters at most and with a Mac's sizes | list scene, iPad Pro 11-inch (M5) and iPhone 17 Pro, iOS 27.2 simulators, 2 January 2027 |

## A Mac's sizes

What `GlassDevice.desktop` gives. "AppKit" is what its own controls answer by public API (`controlSize`, `fittingSize`, `cellSize`, an
`NSAlert` laid out and never shown) on macOS 27.3, 21 and 22 December 2026. "HIG" is the macOS table on the Typography page of Apple's Human
Interface Guidelines. The glass itself, its colours and its motion are the same at both sizes.

| Part | Size | Source |
| --- | --- | --- |
| Words | 13 on 16; under a title and in notes 11 on 14; a header bold; a bar's title 15 on 20 | HIG: Body, Subheadline, Headline, Title 3 |
| `GlassButton` | 24, 28 and 36 high | AppKit's regular, large and extra large |
| A bar's keys and glass, `GlassButton.round`, `GlassFab` | 36; a fab's actions 28 | AppKit's extra large and large |
| `GlassTabBar.strip` | 36, names of 13 up to 16, 14 beside a name, Show Sidebar 46 wide | AppKit's extra large; the rest ours, in proportion to an iPad's |
| A chosen key's mark in a bar | a circle of 28, the next key's 8 from it | ours: Apple's lies 30 by 28 |
| `GlassSegmentedControl` | 28, 14 beside the widest words and every place as wide, all of one weight, hairlines 18 high; in a bar 36, 11.5 beside the words and the mark 4 inside; as `tabs` in a page 8 beside the words, the chosen one's bold | AppKit's large, and what SwiftUI's `.segmented` style has in a page and in a toolbar; as `tabs`: ours, as on an iPhone |
| `GlassToggleGroup` | 28, icons of 15 in places of 28, 14 beside a word, all of one weight; in a bar as the bar's own keys, 36 | AppKit's large segmented control that lets several be chosen; SwiftUI's toggles in a toolbar |
| `GlassMenuPicker` | AppKit's grey pop-up button 24 high, as wide as its longest value; in a list's row the value and a grey disc of 20; on glass 28 | AppKit's pop-up button; SwiftUI's picker in a grouped form |
| `GlassSwitch` | 54 by 24 | AppKit |
| `GlassSlider`, `GlassRangeSlider` | 20 high | AppKit's large |
| `GlassStepper` | 20 by 24, a pair of arrows one over the other | AppKit's `NSStepper` |
| `GlassNumberField` | a box 24 (a capsule 28 when asked), an upright stepper 20 by 24 beside it, 4 between them | AppKit's field with an `NSStepper` beside it, as the date picker's time; the capsule ours |
| `GlassTagInput` | a phone's tag 24 high at 17 points, rounded by 6, 4 apart; a Mac's 18 high at 13, rounded by 4, 6 apart; suggestions in a menu's rows on glass | iOS's search tokens: 24 high in a field of 48, grey 140, 140, 145 in the light and 158, 158, 163 in the dark, 3.3 apart (captures p_tokens_tokens_light, _dark, iOS 27.2, 24B8117); AppKit's `NSTokenField`: 15 high, the accent at about a third on the field, 6 apart (mac/m_tokens_light, _dark, macOS 27.3, 26C62); in a live window one Delete after a token removes it, with no marked step (macrun/06_tokens_picked to 08_tokens_delete2, macOS 27.3, 26C62). The Mac's 18 in our field of 28, the cross on a tag a finger marked, and a second tap that removes it: ours |
| `GlassComboBox` and the suggestions of `GlassTagInput` | a phone's list: words of 17 points in the accent in rows of 52, hairlines between them 16 in from each side; an iPad's: a pop-up of glass 7 under the field, rows of 38, words 17 in the page's ink, rounded by 20; a Mac's: rows of 18 at 13 points, inset by 5, the one the keys are on filled with the accent and its words white, from the field's bottom edge; AppKit's grey key with a chevron, 20 by 16, at the field's end | iOS's search suggestions: accent words and icons, rows 52 apart, hairlines from 16 to 16 from the end (captures p_tokens_sugg_light, _dark, iOS 27.2, 24B8117); iPadOS's suggestion pop-up: 240 wide, rows 38 apart, 8 above and below them, rounded by about 20, icons at 33 and words at 55 (pad_tokens_sugg_light, _dark, iPadOS 27.2, 24B8117); AppKit's `NSComboBox` in a live window: its list at the field's bottom edge, rows 18, the highlight inset by 5 and rounded by about 5 in the accent (0, 112, 245), the arrows moving it while the field keeps its words (macrun/09_combo_open to 11_combo_down2, 23_dark_combo, macOS 27.3, 26C62). `NSComboBox` draws its list an opaque grey (230); that is not followed: the list is glass, as everything that opens on a desktop; the chevron on a phone or an iPad, which iOS lacks, turning up while the list is open: ours |
| The box of `GlassTextFieldStyle.bordered` with a Mac's sizes: the default of `GlassTextField` (not in a bar), `GlassPasswordField`, `GlassTagInput`, `GlassComboBox`, `GlassNumberField` and `GlassDatePicker`'s typed day and time there | white with a line of 235, one point wide; in the dark a paper of 24 and a line of 43; corners of 5, the words 8 in; 24 high, a combo box and a date 26; the keyboard's ring that every part has there, after a click too; a typed date shows none, its part being typed on the accent (0, 100, 225) 16 high with white words; a tag in it 16 high | AppKit's fields in a live window (macrun/05_tokens_completions, 09_combo_open, 13_date_typed, 16_secure_focus, 20_dark, 22_dark_focus, 23_dark_combo, macOS 27.3, 26C62). AppKit's token is 13.5 high there; ours 16, the height of its words: ours |
| `GlassTree` | on a phone and an iPad the rows of a list: 52 high, a level 20 further in, the picture in the accent, a chevron in the ink at the end turning down as it opens, separators from the words of the row under them; the chosen node grey across the card on a phone, on the accent with white words on an iPad; opened, the new rows fade in as the rows under them move down, closed they fade as those move up, on a critically damped spring of 0.3 s. With a Mac's sizes AppKit's outline: rows 24, the chevron centred 19 in, the picture's column centred 35 in, the words from 49.5, 12 further in a level; as the outline in a window's content, not a sidebar's: the chosen node on a capsule 10 in from each side, rounded by 6, of a chosen row's accent (`AccentTones.chosenRow`; Apple's 3, 100, 225 with the Mac's own blue) with white words of the same weight as the others while the tree has the keyboard, grey (188 on 208) while it hasn't; the pictures grey (127 on white; 155 on 33 in the dark), white on the chosen node; a press chooses a row as it goes down and only the chevron opens it; the chosen row follows the arrows | SwiftUI's `OutlineGroup` in an inset list on an iPhone and an iPad (captures p_tree_inset_light, _dark, p_tree_outline_*, p_tree_sidebar_*, pad_tree_inset_*, pad_tree_sidebar_*, films f_tree_inset_light, f_tree_sidebar_light, iOS and iPadOS 27.2, 24B8117); AppKit's `NSOutlineView` as a source list and inset in a live window (macrun/01_outline_closed to 04_inset_chosen, 19_inactive, 21_dark_chosen, macOS 27.3, 26C62). The keys and what a screen reader hears are ui_core's tree; a phone's and an iPad's tap opens a folder as it chooses it, as SwiftUI's outline row does: ui_core's. The Mac's grey in the dark: ours |
| `GlassPasswordField` | the eye at the field's end in its quiet ink (black at .5, white at .55, deeper for more contrast), 1.3 by .88 of the words' size, struck through while the password shows | Apple's secure fields show dots and nothing to show them with: SwiftUI's `SecureField` on an iPhone and an iPad (captures p_secure_light, _dark, p_secure_1_*, p_secure_2_*, pad_secure_1_*, iOS and iPadOS 27.2, 24B8117) and AppKit's `NSSecureTextField` in a live window, the box with the accent's ring (macrun/16_secure_focus, macOS 27.3, 26C62). The eye, its stroke drawn in over 0.2 s, and a shown password hiding when the keys leave the field: ours; what a screen reader hears is ui_core's reveal; a wrong password (`error`) empties the field and, told after Return, puts the cursor back into it unless something else has the focus by then (a Mac's password prompts keep theirs), and its words, as a wrong code's, stand 8 under it where the field's words start, the field invalid for a screen reader as ui_core's `RawInputDecorator` makes it: ours, Apple's secure fields having no such state |
| `GlassComposer` | on a phone a round glass key 40.7 across with a plus 15.3 wide (strokes of 2), 11 before a field of glass 40.7 high with a line, its words 16 in, lines 20 apart, growing upwards 20 a line, corners rounded by 20.3; once there are words the send key, a capsule in the accent 38 by 28 with a white arrow up, 6.3 inside the field's end and foot, level with the last line; 28 from the sides of the screen, 16 over the keyboard, and while the keyboard is up 16 from the sides on a screen under 414 wide, 20 from there; its keys keeping their size at every size of text, 40 across and 38 by 28, in the middle of the last line; growing until its top is 8 under the bar at the top; a photo 6 inside the glass, 155 high with corners of 12, its key a disc of 20 in a grey of 83 with a white cross 7.5 across in strokes of 1.6, 4 inside the photo's top end, and 6 under the photo a hairline of 1, 16 in from the sides, 222 on the white; a click or tap on its keys or a photo's keeping the cursor in the words, a photo attached putting it there, and a press on the glass beside a photo going into the words | Messages on an iPhone (captures a_sms_focus_empty_light, _dark, a_sms_typed_short_*, a_sms_typed_long_*, a_sms_rest_long_*, iOS 27.2, 24B8117, measured from the frames), and on an iPhone 17 Pro Max with the keyboard up and down, one to twenty-one lines and a photo attached (iOS 27.2, measured from the element frames and the pixels; 12-24). A Mac's buttons leave a field its keys when clicked, and Messages has the cursor in the words once a photo is chosen (seen on a Mac and in Messages, 12-24). Return sends and Option-Return begins a line, as Messages' guide for the Mac says; Shift-Return too, the hairline in the dark (the separators of a card on glass), several attachments 6 apart in a row that scrolls, an iPad's sides as a phone's, a Mac's sizes (a field of 28, a send key of 26 by 20, 12 from the sides as a Mac's rows are and the ring's 3.5 above and below, so its ring stays within it) the send key coming in from 60 %, and the composer mirrored right to left as the package's other parts are, where Messages keeps its order: ours |
| `GlassRulerPicker` | on a phone and an iPad marks 9 apart and 14 long, 1.4 wide and every tenth 2 wide and darker, the ink at 40 % and 70 %; the one at the value, or the last passed, in the accent, 28 tall and 2 wide, hopping from mark to mark as the scale slides; a dot 6 across 8 above the marks at the origin; a pull moves it a point for a point and a throw runs on, slowing as a thrown page does, and stops dead at an end; the scale fades out over 40 at the edges of its room | Photos' straighten scale in its editor on an iPhone and an iPad (stills and films on an iPhone 17 Pro and an iPad Pro 11-inch, on a photograph drawn for it, iOS and iPadOS 27.2, 24B8117, measured from the frames): 41 marks from -45 to 45 at 2.25, the value rounded down in the tool's button, upright at an iPad's side. The accent in place of Photos' yellow, a Mac's sizes (three quarters: marks 7 apart, 11 long, the lit one 21), the wheel, the keys and what a screen reader hears (ui_core's value handle): ours; haptics can't be measured in the simulator, a tick a mark is ours |
| `GlassDatePicker`'s day | a box 26 high (a capsule 24 when asked), an upright stepper 20 by 24 beside it, 4 between them, 4 before its time | AppKit's `NSDatePicker` with month, day and year: 79 by 24, its stepper 20 by 24 and 4 between them (captures mac/m_datef_light, m_datef_dark, macOS 27.3, 26C62); a day past the month's end moving back to its last as AppKit's does; the capsule and the mark on the part that is typed in: ours |
| `GlassDatePicker`'s time | a box 26 high (a capsule 24 when asked), an upright stepper 20 by 24 beside it, 4 between them | AppKit's `NSDatePicker` with hours and minutes: 87 by 24, its field 64 of them, its stepper 20 by 24 and 3 between them; the capsules and the mark on the part that is typed in: ours |
| `GlassTextField`, `GlassSearchField` | a text field the box, 24; a capsule 28, in a bar 36; a plain one 32, and 38 on a list's card | AppKit's field is 24; the capsule stands beside buttons of 28, and the plain one is a row: ours |
| A field and the keyboard (`FieldKeys`) | a click on an empty place leaves it the keyboard and its ring; Return leaves it the keyboard, all its words chosen. At such a click a number typed is told and a list of suggestions closes: ours, as both would wait for the keyboard to go | AppKit's `NSTextField`: a recording of clicks, and Return sent to one in a small app of ours, December 2026 |
| `GlassCheckCircle` | 17 across, 24 to click | ours, near AppKit's checkbox of 16 |
| `GlassListRow`, `GlassDisclosure` | 32, and 38 on a card; with a second line 40; places within places 12 further in | the sidebar's rows, as Mail's; AppKit's source list; on a card a grouped form's |
| `GlassTable` | a row 32, its header 28 with its line; words 18 in; the lines between the titles 16 high, 11 before the words; the chosen row 10 in, corners of 8; a title held down black at 5 % or white at 9 % between its two lines; the sort chevron 7 by 4, 7 before the line | AppKit's `NSTableView` (inset style, macOS 27.3): the Mac recording of 23 December, and the same table drawn offscreen for the sorted title; the row's height as a list's: ours (AppKit's is 24) |
| `GlassTable`'s ground, when asked for | white, or #1E1E1E in the dark | what AppKit's own table lies on in the same recording |
| `AccentTones.chosenRow` | the accent times .938 less .056, in the dark times .903 less .083, each channel from 0 | fitted to `NSColor.selectedContentBackgroundColor` in a small app of ours given eight accents of its own (`NSAccentColorName`), macOS 27.3, within 2 of 255. Of a Mac's own blue it makes 0, 100, 225 and in the dark 0, 89, 209, as the public colour and a table's row on screen are. A sidebar's chosen place stays on the plain accent, as Apple's. In a menu of an app with its own accent: ours |
| `GlassColorWell` | a capsule 44 by 24, its rim 3 wide, black at 9 % or white at 10 %, in the accent while held down and while its picker is open | AppKit's `NSColorWell`, the Mac recording of 23 December |
| `GlassBreadcrumb` | words of 13 in the ink at half, 17 between two, a chevron 6 high in the middle; held down in the page's ink (87 % of black in the light and 86 % of white in the dark on screen) with the chevron after it, at once and at once back | AppKit's `NSPathControl`, the Mac recording of 23 December |
| `GlassListRow` held down | black at 3 % or white at 6 % over its card | a row that opens a page in SwiftUI's grouped form on a Mac, the same recording |
| A list's card, `GlassCard` | 12 in, corners of 12, 20 between two | ours |
| `GlassAlert`, `GlassConfirmationDialog` | 260 wide, answers 28 high, 16 from the sides and 6 apart | AppKit; the corners and the room over the title ours |
| `GlassTour` | answers of 28, words 13 on 16; the rest three quarters of a phone's | AppKit's alert; ours |
| `GlassCalendar`, `GlassDateWheel`, `GlassPicker`, `GlassColorPicker` and their popovers | a phone's, drawn at 13 / 17 | ours: AppKit's calendar is 139 by 148, its days smaller than the 24 a click needs here |
| `GlassSheet` under a mouse and a trackpad | stays where it is and as large as it is; a finger on a screen pulls it | ours, after AppKit's alert, which keeps still under a press (the Mac recording of 22 December); the finger ours |
| `GlassCalendar`, what it does | the month's name is no button; an arrow turns on the press, in one frame, again after .5 s and then every .1 s, and stops off it; with Option by 12 months, with Command by 120; a drag over the days chooses them all, or takes a single day along; Shift and a click moves the end, or before the start the start | AppKit's `NSDatePicker`, clockAndCalendar, in a window of our own behind all others, macOS 27.3, 1 January 2027. Ours: no dot back to the chosen month, no days of the months beside it, the keys (AppKit's took none there), and no further than the last month |
| `GlassDatePicker` | 26 high in a box, 24 in a capsule when asked | AppKit's field |
| `GlassPopover`, `GlassHoverCard` | corners of 20 | ours |
| `GlassCommandPalette` | rows 28, words 13, corners of 20 | ours |
| `GlassCodeBlock` | words of 13 in the fixed-width type, corners of 10 | ours |
| `GlassFollowEnd` | a round key of 28 | ours |
| `GlassWorkMark` | 16 across | ours: AppKit's small round progress indicator is 16 |
| `GlassToaster` | 36 high, words 13 | ours: a Mac has none |
| `GlassChip`, `GlassTag`, `GlassKeyCap` | 24 with words of 12, 18 with words of 11, words of 11 | ours |
| `GlassPagination` | steps and capsule 36, places 28 high, words of 13 | ours |
| `GlassRating`, `GlassOtpField` | stars of 16, boxes at 13 / 17 | ours |
| `GlassStepProgress`, `GlassStat`, `GlassTimeline`, `GlassUploadRow`, `GlassChatBubble`, `GlassEmptyState` | words as above, the rest in proportion | ours |

## Known gaps

Where ours knowingly differs from Apple's.

- Words in scripts San Francisco doesn't draw: Flutter sets them in other fonts than iOS does, and spaces all of a line alike. Arabic isn't
  spaced. Chinese and Japanese come nearer Apple's widths up to 20 points and stay about 8 % too wide at 28 and more; Korean, Thai and Hindi
  are within 4 % up to 28. Hebrew, narrower to begin with, gets narrower: 65 points against Apple's 72 for the same words at 17, 68 before
  (typ_words13, typ_words17, typ_words20, typ_words28, typ_words34).
- Words in a see-through colour whose letters overlap, as Arabic ones do at every join: Flutter draws letter by letter, so the join is darker; Apple's
  text has one colour there, with the same font too (drawn by AppKit and CoreText into a picture, macOS 27.3). A list's greys are opaque in a page
  from right to left where the ground is known (test/joined_letters_test.dart). Elsewhere, as in a field's hint, a breadcrumb, a slide to confirm, or a
  header where the app gives no `pageColor`, it stays: a layer round the words would cost one more pass each. In our pictures it shows there
  at twice the text size.
- An app on macOS that was opened behind another one, and has never been in use, keeps its colours: Flutter tells it nothing of its window until that
  changes for the first time (`WidgetsBinding.lifecycleState` is null; 3.47.0, macOS 27.3). Apple's is grey from the start.
- A button of glass in the accent or another colour keeps it in a Mac's window that isn't in use. Only Apple's buttons without glass were measured there.
- Back's menu of the pages before: a title too long for a line goes on a second one, where Apple's cuts it, and a page without a title is called Back,
  where Apple's leaves its row empty.
- Under a panel of the system's, as the one that opens a file, a Mac's window goes grey while its app is still in use. Flutter's documentation speaks
  of the app alone, so ours should keep its colours there; not tried.
- On Windows a popover opened within about a second of the app's first picture is a plain pane with its tail for up to half a second, until
  its shader is there, and then turns to glass. Menus, sheets and alerts are of glass from the start. On an iPhone it is a frame or two.
- No clear style for a whole page. Clear glass under a part's words hardly show over black in the light in our tests, and in the dark a white page has to be darkened to a grey for them, so `GlassKind.clear` stays a choice for single panes, as on Apple's platforms, where the Clear look dims what lies behind it.
- A page that came out of something, pulled back slowly and in steps: Apple's sets off when the finger has gone about 24 points, ours always after
  6 or 7, as Apple's does under a quick finger (tp_down, tp_side against finger 1 and 2).
- The styles' dyes, from .42 to .88 strong, rest on the dye law between our captures at none, half and full strength; there are no captures of them.
- `GlassPageRoute`: on its way in or out iOS rounds a page's corners to the screen's (push_same, push_swipe, r20_splitfilm_l, r20_splitfilm_d). Ours does so where Flutter tells the radius, on Android 12 and later. On an iPhone it doesn't, so there the page stays square unless the app gives the radius: since iOS 26 a view with `cornerConfiguration = .corners(radius: .containerConcentric())` that fills the window has it as its `effectiveRadius(corner:)`, 62 on an iPhone Air. iOS rounds the page beneath as well; ours leaves that square, as only the window's empty ground would show in its corners.
- A press slid off a button and back is pressed again within the same 70 points. That it comes back follows from UIKit's public
  `touchDragEnter`; how near it must come is not measured, as a test's drag runs along one line (p7).
- The 70 points count from the box that takes a part's taps; Apple's were measured from the element's frame, which for those buttons is the
  capsule drawn. Where a small control lies in a larger box, as with a Mac's sizes, ours keeps the press a little further out.
- A mouse or a trackpad lets a press go as it leaves the part, on an iPad as on a Mac's controls, which track it by their bounds. Neither
  is measured.
- An alert's answers, a progress's steps, a timeline's moments and messages are let go at their own edge as rows are, so that a press slid
  on to the next one chooses neither. Not measured.
- A field's menu on a Mac has only the rows Flutter can carry out. AppKit's has Translate, Paste and Match Style, Writing Tools,
  Spelling and Grammar, Substitutions, Transformations, Speech and, in a text view, Font as well (mac_edit).
- The menu at words of a page (`GlassSelectionArea`) has no Translate, and no Share on an iPad, whose sheet needs a place to point at that
  Flutter takes from a field.
- After a right-click in a field Flutter keeps where it was (`RenderEditable.lastSecondaryTapDownPosition`) and opens every later menu of
  that field there. A finger's long press after a right-click in the same field then gets a pointer's menu, on a page used with both.
