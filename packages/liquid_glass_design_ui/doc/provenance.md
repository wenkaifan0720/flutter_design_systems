# Provenance

Where the look's values come from, for review before a release. Not part of the API.

## Contrast

The look keeps Apple's colours. With **Increase Contrast** on (`MediaQueryData.highContrast`, or the setting on macOS and in the browser) every
word and icon of every part in the example's catalogue reaches WCAG 2's AA levels: 4.5:1 for words, 3:1 for large or bold words and for
icons. `example/test/contrast_test.dart` checks this on a phone and a desktop window, light and dark.

With Increase Contrast **off**, some of Apple's own colours read under those levels, as they do on Apple's platforms. These are a known
exception, kept on purpose. The readings below are what the same test reads with `--dart-define=MORE=false` (the catalogue at 390 and 1440
points, light and dark); words on glass are left out, as a widget test does not draw glass.

| Words or mark | On | Reads | What it is | Source |
| --- | --- | --- | --- | --- |
| #85858b | #f2f2f7 | 3.28:1 | secondary words on a grouped page (the catalogue's notes) | Apple's secondary label, 60 % of #3c3c43 |
| #8a8a8e | #ffffff | 3.43:1 | secondary words on a card: weekdays, captions, "Page 5 of 12" | Apple's secondary label |
| #838387, #848488, #828286 | #ededed–#f0f0f0 | 3.21–3.26:1 | a step to come, a key cap's words, an avatar group's "+3" | Apple's secondary label |
| #a5a5ab | #d3d3d8 | 1.64:1 | a filled text field's placeholder | Apple's placeholder, 30 % of #3c3c43 |
| #c4c4c6, #c1c1c3 | #ffffff, #fafafa | 1.72–1.74:1 | a bordered text field's placeholder | Apple's placeholder |
| #5b5b5e, #47474a, #4a4a4d | #1c1c1c, #000000, #050505 | 2.26–2.51:1 | the same placeholders in the dark | Apple's placeholder, 30 % of #ebebf5 |
| #6b6b70 | #1c1c1e | 3.21:1 | the colour picker's names in capitals over its sliders, in the dark | measured: dimmer than the secondary label |
| #a5a5ac | #3c3c3e | 4.49:1 | a key cap's words and a step to come, in the dark | Apple's secondary label |
| #0088ff | #ffffff | 3.52:1 | words in the accent: links, actions, breadcrumb, tour | Apple's system blue |
| #ffffff | #0088ff, #0091ff | 3.52:1, 3.23:1 | white words on the accent: the page shown, my chat bubble | Apple's system blue, light and dark |
| #ffffff | the system's twelve colours | 1.51–5.09:1 by day, 1.41–3.63:1 by night | the words of a tinted `GlassButton` and a chosen `GlassChip`: least on yellow, 1.76–2.31:1 on mint, cyan, teal, green and orange. An app sets another colour with `color` | Apple's own prominent buttons, white on all twelve (tint12_l, tint12_d) |
| #0088ff, #0091ff | #e6f3ff, #153854 | 3.12:1, 3.76:1 | a banner's action on its wash of the accent | Apple's system blue |
| #ff383c | #ffffff | 3.56:1 | red words: "Sign out", "Not sent" | Apple's system red |
| #ffffff | #ff383c, #ff4245 | 3.56:1, 3.43:1 | the white mark on a failed message's red | Apple's system red, light and dark |
| #7f7f7f, #808080 | #ffffff | 3.94–4.00:1 | a row's subtitle: lists, tables, swipe and pull rows, a column list | measured: half of the ink |
| #757575 | #e9e9e9 | 3.79:1 | a column list's subtitle on its chosen row while another column is in use | measured: half of the ink |
| #8c8c8c, #828283 | #ffffff, #1c1c1e | 3.36:1, 4.43:1 | the "…" between pages | measured: the ink at 45 % |
| #26733a | #bce6c7 | 4.24:1 | an avatar's initials on its soft colour | the look's own: a darker shade of the circle's hue |

### Past Apple's values with Increase Contrast on

Where Apple's Increase Contrast colours still read under AA, the look goes further. These are the look's own, not Apple's:

- Secondary and tertiary words on glass are a step of 137 levels from the glass in the light and 117 in the dark (Apple's: 132 and 108,
  106 and 83 for the tertiary): the least that holds 4.5:1 on light glass of any grey from 200 to 255 and on dark glass of any from 0 to 70.
- Placeholders in the light: 80 % of #3c3c43 (Apple's: 70 %).
- A row's subtitle: 70 % of the ink, and on a chosen accent row all white (white at 70 % without Increase Contrast, as Apple's).
- The "…" between pages: the ink at 65 %.
- White words on the accent (the page shown, a chosen place, a chosen column row, my chat bubble) sit on the light's tone for more contrast
  in the dark too, the system's blue's and an app's own accent's alike.
- An opaque tint under the words of a `GlassButton`, a chosen `GlassChip` or a `GlassButtonGroup` changes to the tone of its hue nearest it on
  which they read at 4.5:1 (`strongTint`), light and dark. Apple's twelve colours get deeper so in the light too; in the dark Apple's get
  lighter under the same white words, down to 1.4:1 on yellow (tint12_l_ic, tint12_d_ic).
- The white mark on a failed message and on a badge sits on the light's darker red in the dark too.
- A segmented control's chosen segment keeps its usual fill in the dark, a little darker than Apple's.
- A banner's action goes a quarter of the way from the accent to the ink.
- An accent from one colour (`GlassAccent.from`) takes for more contrast the tone of its own hue nearest it that holds 4.5:1 on white by
  day, and on black and #1C1C1E by night.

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
| `GlassAlertAction.preferred` | alert_plain_pref_l, alert_plain_pref_d, l13_pref_open, l13_pref_after_return (macOS) |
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

### app.dart

| Declaration | Captures |
| --- | --- |
| `GlassScrollBehavior.buildScrollbar` | scroll_l, scroll_d, scroll5_l |
| `GlassBouncingScrollPhysics._plain` | r5, td_top_l, td_bot_l, r4, plain_l |
| `GlassBouncingScrollPhysics._quick` | b4_m, b5_rfphone, b5_frpad, b5_rfL |
| `GlassPageRoute` | k_swipe |
| `GlassPageRoute._swipeable` | k_swipe; its `maxFlingVelocity` lets through the thrown page, which leaves at about 9,300 points a second there |
| `GlassHost.build`, the system bars' style | native_ios_phone/00_today_light, 01_today_dark (iOS's status bar takes its own ink with no style set); native_android_phone/00_today_light (Android's white icons on a light page without one) |

### bar.dart

| Declaration | Captures |
| --- | --- |
| `GlassBarPlace` | b_bars, b_frames, b_press |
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
| `StripMark` | u2b_mini2, u2b_p11 |
| `StripWords` | sb1222_l.mov, sb1222_d.mov, sb3_l.mov |
| `_GlassNavigationBarState._soft` | b_bars, nav1, b_set_ic |
| `_GlassNavigationBarState._small` | b_motion2, s_large, s_large_back |
| `_GlassNavigationBarState` | sp3_L_all |
| `_GlassNavigationBarState.build` | b5_l, sp2_L_all, in_L, sp2_P, b_photo_ic, nav1_photo, tool3_photo, b4_m |
| `_GlassNavigationBarState.build`, an iPad's top | i11_bars_inline, i11_bars_large, i11_bars_inline_hide, i11_bars_large_hide (iPad Pro 11-inch M5); ia16_bars_inline, ia16_bars_large, ia16_bars_inline_hide (iPad A16) |
| `GlassBarStatus` | b_frames, tool2 |
| `GlassToolbar.build` | b_frames, tool0, tool3, b_photo_rt, tool3_photo, b_photo_ic |

### button.dart

| Declaration | Captures |
| --- | --- |
| `_GlassButtonState._darker` | f_ot |
| `_GlassButtonState._content` | t_badgebar |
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

### dim.dart

| Declaration | Captures |
| --- | --- |
| `_page` | r7tint, l_confirm, l_popover, d_confirm, d_popover |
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
| `_deskMove`, `_GlassSplitViewState._slideOut`, `SidebarToggle` (bar.dart): a tab view's sidebar and a plain one alike | Apple's: an NSSplitViewController's sidebar on macOS 27.3, 220 wide in a window of 1,200 by 700, toggled by a timer of the app's own and filmed from the app's own views 120 times a second, 12 whole ways and 4 turned round, light and dark: it slides out past the window's leading edge at its full size, no fade, no change of size or corners; the page's leading edge on its trailing edge in every frame, the page laid out at each; .25 s, ease in and out (cubic .42, 0, .58, 1), from the next frame; the button stands still, open and closed, the pane going under it; turned round, from where it is, a full .25 s for what is left from rest. Ours: turned round while closing it goes back from where it is too (the Mac's pane jumps to its open place) | fix_a mac_sidebar.md, mac_sidebar_light.png, mac_sidebar_dark.png |
| `_overWide`, `_overOpen`, `_overClose`, `_GlassSplitViewState._overAt` | u2b_mini, u2b_mini_dark, u2b_mini2, u2b_p11; the opening and closing from the strip: sb1222_l.mov and sb1222_d.mov (iPad Pro 11-inch upright, 834 wide, three takes each, a frame every 8 ms), sb3_l.mov (iPad Pro 13-inch upright, 1032 wide) |
| `_StackedSidebarState.build` | splitc_l, splitc_icons_l, splitc_icons_d, r20_splitfilm_l, r20_splitfilm_d (iPhone) |
| `_GlassInspectorState.build` | in_L, in_P |

### on_glass.dart

| Declaration | Captures |
| --- | --- |
| `OnGlass.card` | b5, in_L |
| `OnSheet` | r3, sd_large, sd_l, sd_d |
| `OnSheet.rule` | p_librarysheet_l, p_librarysheet_d (iPhone 17 Pro, iOS 27.2 24B8117): a grouped sheet short of its full height, the line 193 on a card of 214 by day, 89.5 on 61 by night |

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

### sheet.dart

| Declaration | Captures |
| --- | --- |
| `SheetMotion` | o_large, i_kb |
| `SheetMotion._ground` | r3, sd_l, sg_l, o_large |
| `SheetMotion.groundNote` | r3, sd_l, sd_d |
| `SheetMotion._band` | o_large |
| `SheetMotion._keys` | k_kb |
| `SheetMotion.restAt` | k_grab |
| `_GlassSheetState` | sheet8b |
| `_GlassSheetState._keyboard` | k_kb |
| `_GlassSheetState._withGrabber` | k_grab |
| `_GlassSheetState._foot` | o_large |
| `_GlassSheetState.build` | k_kb, i_kb, sl_light, sd_l |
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

### tab_bar.dart

| Declaration | Captures |
| --- | --- |
| `GlassTabBar._tab` | r7tint, phone_l_alert, phone_d_alert |
| `GlassTabBar.build` | ts_0, ts_11, th_3, th_4, th_5 |
| `GlassTabBar._least`, `_beside`, `_ends` | p_tabs2_l, p_tabs3_l, p_tabs4_l (402 wide); promax_tabs_2, _3, _4, _5, _2long, _2short, _3long, _4short (440 wide) |
| `_ShowSidebar` | s2_hid_l, s4_hid_d, s4_rtl_hid_l |

### tag.dart

| Declaration | Captures |
| --- | --- |
| `_second` | sys_colors2 (the secondary label colour) |

### tone.dart

| Declaration | Captures |
| --- | --- |
| `_secondStep` | v_vib, v_vib_ic, v_vib_rt |
| `_shadeLight`, `_shadeDark` | menu_w, menu_k, alert_w, d_menu_l, d_menu_d, d_alert_l, d_alert_d, d_confirm_l, d_confirm_d: the core of the red word against the glass beside it, its shade (.3, .59, .11) fitted as a line in the glass's shade, within 3.3 levels by day and 11 by night |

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

`lib/src/laws.dart` holds the glass's measured behaviour as functions of its size, and `shaders/` draws it. Every number in them is a
fit to our own captures of Apple's glass on the iOS 27.2 simulator; none is taken from Apple's software. S is the glass's short side in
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

## Named constants and where they come from

The named numbers under `lib/` whose comment doesn't already say whose they are, and the captures each was measured on. Files whose head says every number in them is Apple's (alert, bar, fields, hover, lists, pickers, scroll_edge) are
not repeated here, nor laws.dart, which the section above traces, except where a constant there needs a row of its own; nor are numbers worked out from
other named ones, or 0, 1, black and white. "Ours" is a choice of ours where Apple's can't be measured or isn't a look; "our design" a
part Apple doesn't make, from our own sketches.

| File | Constants | Source | Captures |
| --- | --- | --- | --- |
| app.dart | `GlassPageRoute._dragUpdate`, the 4 points | Ours: a finger at the edge takes the page once it has gone 4 points back, and more sideways than up or down |  |
| app.dart | `_deep`, `_deepFinger`, `_phone` | Apple's: a fit to four films of deep pulls on lists, two on an iPhone and two on an iPad; 956 is the iPhone list's length the shares are taken of | b4_m, b5_rfphone, b5_frpad, b5_rfL |
| avatar.dart | `_hues`, `gap` | Our design: option A of sketch sheet E1 (Apple has no avatar part) |  |
| bar.dart | `GlassNavigationBar.largeHeightOf` | Apple's: at the third accessibility size what follows a large title starts as far under it as without: the first card 9.7 lower on an iPhone 17 Pro, 9.5 on an iPad Pro 11-inch. Ours grows by its line | p_large, p_large_ax, i_large, i_large_ax |
| bar.dart | `glassHeadTop` | Apple's: on an iPad the titles of the sidebar and the page are on one line, their middle 22 under the safe area's top | i_side |
| built_in_words.dart | every word | Ours: the English words are the ones the parts already had. The words in the other 29 languages of ui_core are translated by machine for this package, none copied from Apple's software or another package; not yet checked by native speakers |  |
| sizes.dart | `Sizes.corner` | Apple's: the corners of an inset grouped list, 26 points, which our cards and a stretched rail take too; with a Mac's sizes 12, ours | t_list (tw_l / tw_l_sizes) |
| card.dart | `_shadow`, `_drop`, `_blur` | Our design: option A of sketch sheet E (a plain card) |  |
| carousel.dart | `_inset`, `_gap` | Our design: Carousel A of sketch sheet E3 |  |
| carousel.dart | `_dots` | Our design: Carousel A of sketch sheet E3; the other pages' dots take the words' colour at 25 %, 40 % with more contrast |  |
| carousel.dart | `_name` | Our design: Carousel A of sketch sheet E3, the name under a picture in 15 points |  |
| change.dart | `duration` | Apple's: light and dark change over in .49 s on iOS 27.2 | screen recordings, simulator, 15 December 2026 |
| style.dart | `GlassStyle.ice`: clarity -.25, frost 2, thickness .5, rim light 1.6, shadow .8 | Ours, after ice: frosted and milky, as rime with its air bubbles; it bends less than glass, as ice's refractive index (1.31) is below glass's (about 1.5); a bright cold rim |  |
| style.dart | `GlassStyle.ice`: rigidity 1.4, bounciness 0, stickiness 0, growth 0 | Ours, after a solid: quick, never swinging past its place; it keeps its place and size under a finger and answers it with light |  |
| style.dart | `GlassStyle.soapBubble`: frost .6, thickness .3, rim light .8, iridescence 1, shadow .25 | Ours, after a soap bubble: a film far thinner than glass, which hardly bends the page; a little frost so that words on it stay legible; the faint colours of thin-film interference; almost no shadow |  |
| style.dart | `GlassStyle.soapBubble`: bounciness 1.05, stickiness 1.1 | Ours, after surface tension: a breath past its place, once, and clinging a little to glass near it; never so far that the next tab's name comes into a tab bar's lens |  |
| style.dart | `GlassStyle.crystal`: frost .1, thickness 2.6, dispersion 1 | Ours, after cut lead crystal: very clear; a deep lens, as its refractive index (about 1.7) is above glass's; the "fire" of colours parting where its rim bends the edges behind it |  |
| style.dart | `GlassStyle.crystal`: rigidity 1.5, bounciness 0, stickiness 0, growth 0 | Ours, after a hard glass: quick, never swinging past its place; it keeps its place and size under a finger and answers it with light |  |
| style.dart | `barStyle`: frost at least 1 under a bar that words lie on | Ours: text behind a tab bar, a group with words or a status is blurred at least as under Apple's glass, so that it doesn't run into their words; other glass keeps its style's frost |  |
| glass.dart | `keepInside`, `pageRoom`: 4 points in from the page's edges, eased over the last 6 | Ours: glass, and a tab bar's lens, of a style that moves in its own way stays on the screen however a finger grows or pulls it; Apple's glass moves as measured |  |
| style.dart | `FeelSprings.damping`'s .08 and 1.02 | Ours: the least damping ratio a bouncy feel goes to, and a little past critical for a feel with no bounce; a feel of 1, 1, 1 is Apple's springs unchanged |  |
| laws.dart | `GlassOptics`: thickness times the lens's depth (at most .7 of the glass's half side) and its square root times the bevel's width (at most .32); frost times the detail blur and the take-up of detail; clarity towards an untoned page (above 0) or a flat tone (below); rim light times the rim's line and glow, on a large pane only 1 - `thin` of the way (`_lit`); shadow times its amount | Ours: each lever scales one of the measured laws, so that 1 (0 for clarity) is that law unchanged; a large pane keeps Apple's light on its rim, so that its edge shows no band of its own |  |
| laws.dart | `GlassLaws.material`: colours parting by .22 of the bend at dispersion 1 | Ours: a prism's red and blue bent by different amounts |  |
| pane.glsl, lens.frag | the film: a phase of .9 of the way along the long side, .35 of the way across and .002 of its place on the page in points, three colours a third of a turn apart; the glass changes by (.03 + .05 l²) of them, l its luminance, and takes .05 + (.02 + .06 of its own light + .035 (1 - l)) of them; pressed, a tenth of a turn (a tab bar's lens, a quarter as it rises); a dye hides it as far as it covers | Ours: the faint pastel colours of thin-film interference, several at once and drifting as the glass moves, as on a soap bubble, with a little light of their own so that they show over a dark page; the same on every part, a pane's too, up to its rim and under its words, which keep the brightness they read on; under a finger they come and go evenly, a few levels a frame |  |
| group.dart | `_thread` 2.6, `_rest` | Ours: glass reaches for glass near it over the spacing times the stickiness where that is below 1; above 1, pieces that have flowed together reach further as they are pulled apart, 2.6 points for each point past half the spacing, up to the spacing times the stickiness |  |
| group.dart, pane.glsl | a piece's `thread`: its tint reaches half as far again as the spacing grew past its rest | Ours: a thread drawn out of a tinted drop keeps the drop's tint along its whole length |  |
| lens.dart | `_LensLayer._material` | Ours: the lens takes the page style's film as it rises, and keeps the brightness its word reads on, so that a soap bubble's tab bar lifts a drop of the same film |  |
| lens.dart | `LensFeel.recoil`'s .06 | Ours: a lens of any feel but the standard one stays within its bar as it springs back from a stretch |  |
| lens.dart | `LensFeel.felt`: the page drawn from thickness times as far out at the rim, over the square root of it times the reach; colours taken from places 1 + .5 dispersion times as far apart, parting as far in as ever; the shadow and the line times the shadow and the rim light; its springs rated by the feel, its sway and swing times the stickiness up to 1, its jolt times (1 + stickiness) / 2 | Ours: each lever scales one of the measured laws of the lens, as on the glass under it; the colours come from places only half again as far apart at most, and part no further in, as otherwise the words split into copies of themselves |  |
| tab_bar.dart | `GlassTabBar._chosenTone`, `_legible`: on a style, the chosen tab in the accent's Increase Contrast tone, deepened toward black by day until its luminance is (.4 + .05) / 4.5 - .05 or less, lightened toward white by night until it is 4.5 (.1 + .05) - .05 or more | Ours: a chosen tab's name reads at 4.5:1 on its pill, as a style's glass may be clearer than Apple's: the glass draws words a little deeper by day and paler by night than their colour, so that on a page of middling tone, as over a photograph, every style's reads at 4.5:1 or more |  |
| lens.frag | `placeOn`: on a style, the chosen word turns white where black can't read at 4.5:1 on its place, and black where white can't | Ours: a style's glass may be too dark for dark words, as over a black page by day, or too light for light ones; only a style's lens turns its word over, and Apple's keeps the measured ink |  |
| charts.dart | `_cap` | The look's fonts: Roboto's capitals stand .71 of the size |  |
| charts.dart | `_rule`, `_calloutFill` | Apple's sample: the selection pattern of WWDC23 session 10037 (a RuleMark in grey at 30 %, 221 on white and 43 on black); the callout's fill is our probe's own plain grey at 12 % on a card (241), opaque, as Apple shows no glass in a chart's annotation | d_bar, d_line, d_*_pickglass |
| charts.dart | `_calloutTouch`, `_calloutDesktop` | Apple's sample: Caption over Title 3 in bold, 12 on 16 and 20 on 25, 6 round them. With a Mac's sizes its Subheadline and Title 3, 11 on 14 and 15 on 20 (Human Interface Guidelines, Typography); the corners of 8 and the room of 9 and 5 ours |  |
| check_circle.dart | `diameter`, `_large` | Apple's: a list's selection circle in edit mode, 22 beside 17-point body text and in step with the text up to 23 points (29.8 there), then 28.4, 33.3, 32.0, 37.6 and 41.8 beside the five accessibility sizes' 28, 33, 40, 47 and 53 points, on iOS 27.2 | checks_all00_l to checks_all11_l (the twelve text sizes), checks_n0_l, checks_n0_d |
| chip.dart | `_GlassChipState._ground` | Ours: on a white page the grey of a segmented control's ground, dense enough that a chip's words keep 4.5:1 on any page, 6.5:1 with Increase Contrast. Apple has no such chip |  |
| choice.dart | `overlap` | Apple's: the tab bar's lens at rest, 13.1 wider than its place | c_tabsb1 to c_tabsb3, frames before the touch |
| choice.dart | `_swing`, `_lag`, `_top` | Apple's: the stretch's spring is pushed by .0072 of the change of a speed felt with a lag of .26 s, at most 880 pt/s (a fit) | drag and flick scenes of tabs and segments |
| choice.dart | `_click` | Ours: on a desktop, how long a mouse press on a segmented control on a page may last and still be a click that moves the selection without a lens; on tabs a mouse's press is a finger's |  |
| choice.dart | `GlassChoice.segments` with `atOnce` | Apple's: in a Mac's toolbar the lens goes to a pressed segment as the mouse goes down, is there within .3 s, stays while it is held and has gone back to the plain mark .2 s after the release | our own window on macOS 27.3, filmed at 60 frames a second on 22 December 2026, light and dark |
| choice.dart | `_calmTabs` | Apple's: the tab bar's lens follows a finger on a spring of 37.6 rad/s, damping 1.22, and goes to a tapped place .02 s after the touch; where there is less to move (Reduce Motion), it does so as a flat lens | t_drag_slow, t_tap1, t_tap3 |
| choice.dart | `GlassChoice.rail` and its `ends` | Ours: Apple makes no upright tab bar. The tab bar's lens (`_tabs`) turned upright: as it rises it grows 16.6 points along the rail and 16 across it, and what is on it 1.16 times; at the ends it presses against the glass 3 points past the first or the last place, shorter along the rail and wider across it, and the icon and the name there keep to its middle |  |
| choice.dart | `_contrast` | Ours: a rail's chosen name and icon keep 4.6:1 against the place under them in the shader, so that they read at 4.5:1 on the screen once rounded to whole levels |  |
| desk_menu.dart | `_accent` | Ours: a Mac-like blue for the chosen row, dark enough that its white words hold 4.6:1 |  |
| desk_menu.dart | the panel in `_Panel.build` | Apple's: a Mac's menu is regular glass. Over a page of (30, 30, 30) it is (58, 58, 58) to (59, 59, 59), over white (253, 253, 253), and the page's words come through it blurred. Labels at 85 % of the ink; a separator at 10 % in the light, 14 % in the dark | p_sort_l, p_sort_d: a menu captured with the window under it, macOS 27.2 |
| desk_menu.dart | `_off`, `_signGap`, `_keyGap`, `_keyWide`, `_signSide`, `_ErasePainter` | Apple's: over a photograph the words that are on cover 85 % of what is behind them, those that are off and every shortcut 24 to 29 %, light and dark. Signs and letters 9.5 high; ⌘ 9.5 wide, ⇧, ⌥ and ⌫ 10.5 to 11, their middles 13.5 to 14 apart; the last key's middle, ⌫ too, 24 to 24.5 from the trailing side. Our panel at the same places is 0 to 9 levels off the Mac's in the light, up to 24 darker in the dark | macrun 18_menu, 24_dark_menu: a menu over a photograph in our own window, recorded on screen, macOS 27.3, two pixels a point |
| desk_menu.dart | `_shortcut` | Ours, on purpose: Apple's 25 % reads at 1.7 to 2.1:1. At 60 % a shortcut holds 5.5:1 or more in a light menu over an app's page, and 4.5:1 in a dark one over a page of (30, 30, 30) with grey cards; over bright text and photographs 3.2 to 5:1, where the labels hold 5:1 or more |  |
| desk_menu.dart | `DeskAnchor.over`, `_before`, `_Panel.least` | Apple's: the menu of a pop-up button lies over it, the row checked over the button's words, as wide as the button and 12.5 before it. Its panel is (80, 81, 81) over a page of (38, 39, 39) with buttons of (52, 53, 53), a light line on its rim | a screenshot of VoiceOver Utility on macOS 27, dark, two pixels a point, 2026-12-22: a button 159.5 by 24, its menu 160 by 82 |
| laws.dart | `GlassLaws.lightest` | Ours: under a menu's small white words dark glass gives back .112 of the light at the most, so that they keep 4.5:1 over a white page or a bright photograph; up to two thirds of that it is as it was |  |
| laws.dart | `GlassLaws.shadow`, where it is `read` | Apple's: the shadow round a Mac's menu of 181 by 141 points, .21 black in the light and .24 in the dark, spread 17, 10 lower; fitted on its four sides against the same window without it, to .001 | 18_menu and 00_window, 24_dark_menu and 20_dark (a small Mac app, macOS 27.2) |
| edit_menu.dart | `_comeWait`, `_down`, `_up`, `_ghostWait`, `_ghostTime`, `_shrink` | Apple's: the edit menu's motion, fitted frame by frame | b_edit_md, b_edit2 e5, e6, e7, e0_more |
| edit_menu.dart | `_off` | Apple's: the capsule 15 under the selection's line | b_edit |
| fields.dart | `_black`, `_white` | Black and white, named for reading |  |
| step_pane.dart | `_divider` | Apple's public tertiary label colour, with its Increase Contrast values, as the stepper's divider shows it | sys_colors2; the stepper stills of the tw set |
| fields.dart | `_boxOff`, `_chosenOff`, `_chosenAway`, `_markAway`, `_labelOff`, `_macBlue` | Apple's: a Mac's checkboxes and radio buttons, off, chosen in a window that isn't the key one, and their words; the blue of a chosen box (#3375F0, #397BF7 in the dark) where the app keeps the platform's accent | the mac_ scenes: our probe's own window on macOS 27.2, light and dark, on, off and held |
| fields.dart | `_paletteGoes` | Apple's: an alert closes on a critically damped spring of stiffness 730; the command palette goes the same way | the alert films, b_alert |
| float.dart | `menuPad` | Apple's: a glass menu's side room | b_ctx, b_edit |
| float.dart | `menuUp` | Apple's: a submenu's heading 3.6 over a row 52 down the menu, 4.8 over one 94 down (iPhone, iOS 27.2) | c6_sub, p_top_sub, label_sub |
| float.dart | `_LiftedState._wideMenu`, `_Place._aside` | Apple's on an iPad: a context menu has the sizes of a menu, rows 38 high and 54 with a second line, 224 wide or 236 with a submenu in it, 343 at accessibility text, its corners 28; submenus beside it. Where all its rows, those that don't show too, have room neither under nor over what is lifted, it stands 20 beside it, level with its top, 520 high at most (iPadOS 27.2, upright and on its side) | ctx_sub, ctx_pad, ctx_pad_ax, ctx_long, ctx_land |
| group.dart | `_swells` | Apple's: glass coming out of a neighbour swells by at most 80 pt of side | p_swell |
| laws.dart | `plain` | Ours: one fill for glass without its shaders, set against this package's own tone laws (above) over greys from black to white, not against captures. With less transparency it is within 1 level of regular glass; clear glass, which runs from 88 to 64 there and in the dark from 24 to 0, takes the middle of the greys (76 and 18). With more contrast clear glass is within 1 level, and regular glass takes what it has with both settings on, within 1 level in the light and 8 in the dark. With neither setting the tone follows the page and no one fill comes near it (up to 205 levels apart): white and #1E1E1E at 90 % are a choice, for words to be read over any page |  |
| lens.dart | `_reach` | Ours: how far round the lens its shadow and hairline are drawn (room to draw in, not a look) |  |
| lens.dart | `_place` | Apple's: the chosen tab's place is the bar's picture blurred by 1.75 pt. `bar.frag` reads the page in five by five places instead while the mark lies at rest, at most 5 levels from the lens's own picture over a photo and 9 over a chequerboard | stills of the tab bar at rest |
| lens.dart | `_glide` | Ours: a key, a tap through semantics, a change the app makes and a mouse's click on a desktop's segmented control on a page glide the choice flat, most of the way in a quarter of a second; the lens is for what is under a finger, and a mouse's press on tabs is one, as is an iPad's pointer (a tab moves under the press, a segment on the release) | u4_ipad_rec, u4_iph_rec |
| lens.dart | `_tintVeil`, `_tintShadow`, `_tintLine` | Ours: on glass of a colour of its own the lens lifts what it shows at least .12 towards white, and draws its shadow 1.6 and its rim's line 1.3 times as strong, so that it shows as it travels |  |
| lists.dart | `_rule` | Apple's: an inset list's separators, one point and opaque (232 on white, 56 to 59 on the dark card) | tw_l, tw_l_ic, t_list_page_light |
| lists.dart | `_cardEdge`, `ColumnRows.pad` | Apple's: a row's words 20 in on a card and 8 in in a split view's middle column, whose rows stand 16 in; its headers 39 over and 17.5 under | t_list, proj11, proj11b |
| lists.dart | `_third` | Apple's public tertiary label colour, a link's chevron | sys_colors2, tw_l |
| lists.dart | `_tableRule`, `_titleOff` | Apple's: a SwiftUI Table's separators (232 on white, 42 on black) and its titles where it can't be used | tw_t (iPad Pro 11-inch, iPadOS 27.2) |
| lull.dart | `_step`, `_still`, `_reading`, `_aiming` | Ours: it looks for a lull every 50 ms; a lull is a second with nobody doing anything, three where a page around the app is read, and .3 after a mouse moved. A second also lies between two shaders loaded while something moves |  |
| margin.dart | `sideMargin` | Apple's: 16 points beside cards, bar buttons and large titles on a phone 402 wide, 20 on one 420 or 440 wide; the step put at 414, between the widths measured | p_settings_l (402, iPhone 17 Pro), w_FIX-d-air_rows (420, iPhone Air), captures of an iPhone 17 Pro Max (440) |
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
| nav.dart | `_round`, `_cardTime`, `_fadeOut`, `_opens` | Apple's: swipe actions on a row | b4_l, b4_big, b4_m |
| nav.dart | `_cardOut` | Apple's: the open row's grey goes with the row, gone by .45 s | swipe7 |
| nav.dart | `_wide`, `_tallest`, `_gap`, `_edge`, `_nameGap`, `_lowest` | Apple's: a swipe action's capsule on rows of 44 to 120: with its name under it the row less 8, 4 and the name's line, 60 wide and at most 50 high; under 32 the name goes beside the icon | swipeh, swipen_a |
| nav.dart | `_even`, `_loose`, `_tight`, `_icon`, `_smallIcon`, `_iconGap`, `_rowLeft` | Apple's: capsules with the name beside the icon, all as wide as the widest up to 98 and each its own past it; three long names on a row 339 wide are left out. The 40 is a place between what was seen with names and without | swipen_a |
| nav.dart | `_nameSize`, `_nameLine`, `_nameGrows` | Apple's: a name of 13, growing with the reader's text up to 17. At the accessibility sizes Apple's icon beside a name grows to 25.5 and the room round it a little; ours keep theirs | swipen_a, swipen_xxxl, swipen_ax1, swipen_ax5 |
| row_exit.dart | `RowExitNote.lined` | Apple's: the separators beside a swiped row go at its first way and fade in as it closes | swipe1, swipen_f |
| nav.dart | `_offPlatter`, `_onLight`, `_onDark`, `_blur`, `_saturation`, `_holdToScrub`, `_platterTime`, `_tapFade`, `_scrubFade` | Apple's: UIPageControl's dots and platter | b4x_\*, b4_l, b4_d, b4_m |
| nav.dart | `_platterLeaves` | Apple's: the platter is gone four frames after the finger lifts | b4_m |
| nav.dart | `_shadeIn`, `_spokeStep`, `_trail` | Apple's: pull to refresh, the spokes' shading | b4_m rf_go, r1 stills |
| nav.dart | `_listWide`, `_inspectorWide` | Apple's: an iPad's split view and inspector | sp3_L_all, sp3_P_open, in_L, in_P (b5_l, b5_d) |
| nav.dart | `_pageKey`, `_pageStep` | Our design: the pagination of the S sketches, option A |  |
| nav.dart | `_cardTones` | Apple's: the card under a row swiped aside, light and dark, with more contrast | b4_l, b4_d, b4_ic |
| nav.dart | `_name` | Apple's public secondary label colour, an action's name under its icon | sys_colors2, b4_l, b4_d |
| nav.dart | `_lift` | Apple's: the platter under held page dots, the page behind blurred and lifted towards light or pressed towards dark (white under it shows 245 in the light and 125 in the dark) | b4_l, b4_d, b4_m |
| nav.dart | `_spokeFrom`, `_spokeFull` | Apple's: the points of pull at which each of the refresh spinner's eight spokes appears, and the pull at which it is full | b4_m, rf_go |
| nav.dart | `_strongShade`, `_denseShade` | Apple's: a column's shade with more contrast and with less transparency | b5_ramp, b5_ic, b5_rt |
| nav.dart | `_sideInk` | Black and white, named for reading |  |
| nav.dart | `columnIdle`, `columnRule` | Apple's: a column list's choice while another column is in use (233, 233, 235 on white, 223 with more contrast, 38, 38, 41 on black) and its hairlines (232; 42, 42, 44) | b5_act_l, act_list, act_two, act_back |
| nav.dart | `_vibrantDark` | Apple's: the colour of the sidebar's chosen place on a dark column, as a matrix of the column behind it | b5_ramp |
| nav.dart | `_offWords` | Apple's: a switch's track when off, rgba(58, 58, 65, .296) and rgba(235, 235, 245, .291), which the package's parts that are off share | k_rest3 |
| nav.dart | `_crumbSize`, `_crumbPad`, `_crumbGap`, `_crumbChevron`, `_crumbWeight` | Our design: option A of the S1 sketches (iOS has no breadcrumb), in 15 points with a chevron 10 high |  |
| nav.dart | `_SideRows.badge`, `_SideRows.badgeWeight` | Apple's: a count at the end of a sidebar's place, 17 points regular in the secondary label's grey on an iPad, its end 16.5 before the capsule's; 10 points semibold on a Mac, 11 before it. On the accent Apple's is white at half, 2:1 on the blue; ours is white at .8 | i_side, i_side_dark, i_side_ax; an unshown SwiftUI list on macOS 27 |
| on_glass.dart | `offTrack` | Apple's: a switch's track when off on a sidebar's or an inspector's glass, 77 levels darker than the card in the light, 107 with more contrast, 51 lighter in the dark | in_L, light, dark, photo, IC and RT |
| on_glass.dart | `OnSheet.rule` | Apple's: the separators on a grouped sheet's glass, black at .098 by day, white at .145 by night, turning into the page's line as the sheet turns opaque | p_librarysheet_l, p_librarysheet_d |
| page.dart | `ends` | Code: a flag value, not a measurement |  |
| laws.dart | `softBlur` | Apple's: regular glass scatters over the page blurred by 16 pt (a fit) | c_pattern, e_half, b_grating, g_sizes |
| page.dart | `_overflow` | Ours: how far a picture may draw past its bounds, as a shadow does, and still be seen to |  |
| pickers.dart | `_height`, `_lift` | Apple's: a wheel 216 points high, its middle row 1.4 above the middle | tw_c6, t_wheels |
| pickers.dart | `_whiteStops`, `_blackStops` | Apple's: the colour picker's spectrum, how much white and black it takes down its height | tw_c6e col_spec_light |
| pickers.dart | `_GlassColorWellState.build`, the opacity while pressed | Apple's: half, there and back at once, for a finger and a pointer | four_light, four_dark |
| pickers.dart | `_plusInk` | Apple's: the cross of the colour picker's plus (74 on 217 in the light, 32 in the dark) | tw_c6e col_grid_light, col_grid_dark |
| pickers.dart | `_SavedColours` | Apple's: the saved colours in the middle of the room beside the swatch, as many on a line as fit: the first 20.3 after the swatch on a screen 402 wide, 36.67 on 440, 26.5 in the popover | p_colour, i_colour, tw_c6e col_grid_light |
| pickers.dart | the arrows of `GlassCalendar` | Apple's: black on a sheet or a popover of glass, the accent on a page and on a sheet at its full height; the month's own chevron in the accent on both | p_multi_low, p_multi |
| pickers.dart | `_checkA`, `_checkB` | Apple's: the squares under the opacity track, 214 and 232 in the light, 214 and 35 in the dark | tw_c6e col_grid_dark, col_op |
| pickers.dart | `_divider` | Apple's public separator colour, with its Increase Contrast values | sys_colors2 |
| pickers.dart | `_cells`, `_cell`, `_ring` | Our design: the eyedropper's loupe, which can't be seen in the simulator | rec_c6x |
| pickers.dart | `_GlassDatePickerState._place` | Apple's: the compact picker's glass 8.25 off its capsules, its end 3.75 (day) or .75 (time) past the picker's, mirrored right to left, alone and in a form | dt300r_time, dt300r_date, dt100_time, row_date, row_time, ar_row_date, ar_row_time, x_timeopen_l |
| presence.dart | `_unit` | Ours: the longest step, in seconds, a presence's springs are worked out in |  |
| progress.dart | `_radius`, `_line` | Apple's: a gauge's ring, 58 across at every text size | t_gauge and its size series |
| progress.dart | `_stepGap` | Our design: step progress A of sketch sheet E2 |  |
| progress.dart | `_levelYellow`, `_levelRed` | Apple's public system yellow and red, with their Increase Contrast values | r20_colors, d_pal |
| progress.dart | `_stepCircle`, `_stepLine`, `_stepWash` | Our design: step progress of sketch sheet E2, option A; a step to come on the words' colour at 7 %, 14 % in the dark |  |
| ring.dart | `width` | Ours: the keyboard's two rings on a phone or an iPad, each 2 wide |  |
| ring.dart | `wide`, `_near`, `lap` | Apple's: the ring round what has the keyboard on a Mac, the same round a field and, after Tab, round every control: 3.5 points wide, 2 of them outside a box's edge, 2.5 outside a filled one's and all round glass; it reaches 14 points out .15 s after the press, 9.5 at .175, 7 at .19, 4.5 at .225 and stands at .28. Its strength: 254/254/254 becomes 140/179/252 under it and 115/179/244 66/140/245, in the dark 28/31/31 35/101/145 and 115/179/243 79/174/250: about half the accent, 2.1:1 on white. Ours to be seen at 3:1 on a page, a card and a photograph: the accent whole, 2.5 wide, and a line of 1 between it and the part, white or in the dark black | mac_ways: field.page, find.photo, search; mac_keys: every control, light and dark |
| rows.dart | `_rest`, `_moved`, `_glide`, `_fade` | Apple's: a row is marked after 150 ms at rest or 10 pt of way; it comes and goes at 13 a second and glides at 52 | k_sheet2 (steps m_row / m_tap / m_pull); k_rows (steps s1 to s3 / q_tap) |
| scroll_edge.dart | `flatBlur` | Apple's: the flat backing under a bar with less transparency or more contrast shows the page under it all but flat | b_photo_rt, b_photo_ic, b_bars |
| sheet.dart | `_band` | Apple's: where a finger takes a sheet to the next height (253 and 265 points from the top) | o_large |
| sheet.dart | `_lagOut`, `_lagBack`, `_lagHeld`, `_give`, `_most`, `_ahead` | Apple's: a sheet's start, its give under a finger (1 / (1 / (.505 y) + 1 / 106)) and where a letting go closes it | h_up and recordings of a sheet, 15 December 2026 |
| sheet.dart | `_comesFrom`, `_wayTime`, `_thereIn`, `_thereOut`, `_shadedTime` | Apple's: a Mac's sheet fades in where it stands, from 33 points above its place, with its size unchanged; down in some .28 s, opaque after .14 s, the page beside it darker evenly over .25 s; it goes the same way back and fades over .27 s. Fitted frame by frame: the way within .4 points | our own window on macOS 27.3, filmed at 60 frames a second on 22 December 2026, light and dark |
| sheet.dart | `_greyLight`, `_greyDark` | Apple's: a grey over the page under a Mac's sheet, 60 % of 171 in the light, 61 % of 21 in the dark; fitted over a photograph, pixel by pixel, within .6 of a level | the same films |
| sheet.dart | `_spread`, `_blur` | Apple's: the shadow round an iPad card at its full height | i_card over grey |
| sheet.dart | `_Opaque` | Apple's: an iPad's sheet at its full height, 243, 244, 242 and 20, 25, 18 in the dark, the same over white, black, grey, red and mixed pages; under a list the grouped page's 242, 242, 247 and 28, 28, 30 | our own app with SwiftUI's sheet at one and several heights, empty and with a List (iPad Pro 11-inch simulator, iPadOS 27.2), 21 December 2026 |
| sheet.dart | `_darker`, `_lighter` | Apple's: a sheet's grabber, what lies under it made darker by 56 levels in the light and lighter by 71 in the dark, on its glass and on its opaque white alike | the sheet scene of our probe (iPhone 16e, iOS 27.2) |
| sheet.dart | `_low`, `_coverTop` | Apple's: on an iPhone 17 Pro on its side (874 by 402) a sheet covers the screen, whatever its detents, opaque and without a grabber, its bar's buttons 24 under the top, 10 more than upright. That it does so below 480 points of height is ours: iPhones on their side are 375 to 440 high, an iPad's windows higher | l_none, l_part, l_one, l_both |
| submenu.dart | `_outBeside`, the fade from half its size | Apple's: beside a menu it grows out of the menu's edge at 28 a second, damped at .8, all there after .13 s, and goes back at 21 a second | side_film, side_back |
| submenu.dart | `_spring` | Apple's: a submenu grows down out of its row, critically damped at 21 a second, there after .25 s, and goes back the same way | submenu_film |
| slab.dart | `_clearBlur` | Apple's: clear glass scatters through a 1.47 pt blur (a fit, by the blur that strips.dart makes) | c_pattern |
| slab.dart | `_plain`, its outline | Ours: a line half a point wide that shows where glass without its shaders ends on a page of its own colour, white at 20 % on dark and clear glass, black at 12 % on light glass. A choice, fitted to nothing |  |
| slab.dart | `_marked` | Ours: the share of a blur of the page under a chosen tab's mark, by eye beside the lens that lay there |  |
| slab.dart | `_unmarked` | Code: what the shader of a bar and its mark is given where there is no mark, one so far away that none of it shows |  |
| strips.dart | `_finest`, `_most`, `_own`, `_shared`, `_pixel` | Ours: how much smaller a picture of the page may be for a blur, how few of its pixels that blur may read and how large its own may be, with no pattern to be seen in it that Apple's glass doesn't show | b_grating, c_pattern |
| glass.dart | `_RenderGlassScope._waits` | Ours: an app's first frame waits three seconds at most for the shaders it is drawn with |  |
| tab_bar.dart | `_railName`, `_railTouch` | Ours: Apple makes no upright tab bar. Names of 12 points, medium, following the text size up to 15, under an icon of 24 in a square of 26; each place 14 points and 40 more for every 12 points of name, all of one height; 12 points on each side of the longest name, the rail 72 to 120 wide; where a tab lies at an end, corners half a place and 4 points round, so that its mark has 4 points to the glass all the way round; with something at both ends and up to three tabs a capsule; in a place that makes it higher than what it holds, a card's corners (`Sizes.corner`). Sized for names read at arm's length, between the bar along the bottom and a sidebar's rows |  |
| tab_bar.dart | `_railDesktop` | Names of 11 points: a Mac's Subheadline, 11 on 14 (Human Interface Guidelines, Typography). The rest ours, a phone's proportions: names up to 14, an icon of 20 in a square of 22, a place 44 high, 11 of it staying when the names grow; 10 on each side of the longest name, 8 over and under what lies at the ends, 60 to 104 wide; the lens grows by the same share less, 13.5 along and 13 across |  |
| tab_bar.dart | `_namesOn`, `_mark`, `_chosen` | Ours: on a tint the names are white, or black where the colour's luminance is over .3; on one that lets light through, whichever reads better on the glass it makes. From half its strength the chosen tab's mark is that colour lightened towards white by the least of .24, .22 … .02 at which the names read at 4.5:1 on it, or where none will do darkened by the first of .18, .2 … .38; below that it is plain glass's. A colour the app gives the chosen tab is made darker or lighter until it reads at 4.5:1 on that mark |  |
| tones.dart | `dyedGlass`, `wordsOn` | Ours: a tint over regular glass on a white page by day (254 of 255) and on a black one by night (32), measured on our own; black words over a luminance of .179, where black and white read alike |  |
| thumb.dart | `_thumb`, `_pitch` | Apple's: the switch's thumb 37 x 24 and its way of 22 | k_rest3 |
| thumb.dart | `_rate` | Apple's: a thrown slider's knob slows at 11.4 a second | k_slider2 |
| thumb.dart | `_slack`, `_over` | Apple's: a pull counts from its first 10 points and turns the switch 16 further (26 in all) | k_switch, k_switch2 |
| thumb.dart | `_comes`, `_goes`, `_sweep`, `_comesBy`, `_goesBy` | Apple's: the switch's colour, 400 ms on and 265 off, running along the track within 45 ms | k_switch |
| thumb.dart | `_run`, `_fast` | Apple's: a slider thrown faster than 200 pt/s runs on by .083 s of its speed | k_slider2 (its nine throws from 150 to 1300 pt/s) |
| thumb.dart | `_high` | Apple's: a slider's track, 6 high (18 pixels at 3x) by day and night, on white, black and the grouped grey; the range slider, which Apple doesn't make, keeps the slider's track | slider_l, slider_d, slider_grey_l, slider_grey_d |
| thumb.dart | `_apart` | Ours: two knobs stand at least 4 points apart where they touch |  |
| timeline.dart | `_ring` | Our design: the timeline of sketch sheet E2, option A |  |
| tone.dart | `_third` | Apple's public tertiary label colour, off glass | sys_colors2, v_vib n 2 |
| tooltip.dart | `wait` | Apple's: a Mac's tooltip shows after the pointer rests a second | mac_b, mac_b2, mac_b4 |
| tooltip.dart | `_plate` | Apple's: a Mac's tooltip plate, 226 in the light and 70 in the dark. Its window was captured alone, without what lies behind it, so what comes through it is not known | mac_b2, mac_b4 |
| tour.dart | `_between` | Apple's: an ordered TipGroup opens the next tip 550 ms after Next | tm_tg |
| tour.dart | `_closeAcross`, `_closeEnd`, `_closeTop`, `_closeGap` | Apple's: a tip's close button, 26 across, 14.3 from the tip's end and 14.8 from its top, 8 from the words | tm_tip_light, tm_tg |
| unfold.dart | `_drop`, the .968 | Apple's: a menu under its submenu, 242 points wide where it is 250, held at the end where its button is | p_top_sub, p_bottom_sub |
| type.dart | `_spaces` | Apple's, published: the "Tracking (points)" column of the "SF Pro" table (Specifications, Tracking values, iOS, iPadOS, visionOS) on the Typography page of the Human Interface Guidelines (https://developer.apple.com/design/human-interface-guidelines/typography, read on 2026-12-21; the page's own change log ends on 2025-12-16), every value from 6 to 54 points as printed. The page's macOS table differs only at 52 and 53 points, by .02. None of them is measured | |
| type.dart | `systemLetterSpacing` between and past them | Ours: a straight line between two printed sizes, and from 54 points to the table's 0 at 80, within .05 of the values it prints there |  |
| type.dart | 17 and 28 in `SystemTextStyle.getTextStyle` | Ours, measured: with Flutter's public `FontVariation.opticalSize` the same words come out within .6 points of Apple's width at 13 sizes from 11 to 34 points, regular and bold; the letters don't change under 17 points or over 28. That the letterforms follow the size is on the same page ("dynamic optical sizes") | typ_reg, typ_bold |
| type.dart | `SystemTextStyle.nameFor` | Ours, measured on iOS 27.2 and macOS 27.3 at 11 to 34 points, regular and bold, against `NSAttributedString.size`: with the font named, Hebrew is within .1 % of Apple's width (12.5 % narrower to 5.6 % wider without) and Arabic within 1 % (1 to 10 % narrower). Chinese is 0.5 to 9 % wider without the name, Japanese 1.8 to 8 %, large words most: Apple sets their letters closer together the larger they are, and Flutter gives one spacing to all letters of a style, Latin ones too, so they stay as they are | type_rtl |
| unfold.dart | `_long` | Code: a time long past, for a menu that has not moved yet |  |
| unfold.dart | `_lag`, `_lagBack`, `_small`, `_wait`, `_back` | Apple's: a menu opens 35 ms after it is asked, from .77 x .92 of its button (a fit) | k_menu2 |
| unfold.dart | `out` | Ours: a menu picker on the page rings its words 8 points out each side |  |
| unfold.dart | `_RenderHoming`, the 3 and the 1 | Code: a blur reaches three times its width, and a point more for its edge; the words are cut there |
| upload.dart | `_gap` | Ours: the room between the two parts of a row laid side by side |  |
| upload.dart | `_wash` | Our design: the file drop of sketch sheet E3, option A; a round button on the words' colour at 7 %, 14 % in the dark |  |

## A Mac's sizes

What `GlassSizes.desktop` gives. "AppKit" is what its own controls answer by public API (`controlSize`, `fittingSize`, `cellSize`, an
`NSAlert` laid out and never shown) on macOS 27.3, 21 and 22 December 2026. "HIG" is the macOS table on the Typography page of Apple's Human
Interface Guidelines. The glass itself, its colours and its motion are the same at both sizes.

| Part | Size | Source |
| --- | --- | --- |
| Words | 13 on 16; under a title and in notes 11 on 14; a header bold; a bar's title 15 on 20 | HIG: Body, Subheadline, Headline, Title 3 |
| `GlassButton` | 24, 28 and 36 high | AppKit's regular, large and extra large |
| A bar's keys and glass, `GlassButton.round`, `GlassFab` | 36; a fab's actions 28 | AppKit's extra large and large |
| `GlassTabBar.strip` | 36, names of 13 up to 16, 14 beside a name, Show Sidebar 46 wide | AppKit's extra large; the rest ours, in proportion to an iPad's |
| A chosen key's mark in a bar | a circle of 28, the next key's 8 from it | ours: Apple's lies 30 by 28 |
| `GlassSegmentedControl` | 28, in a bar 36 | AppKit's large and extra large; 14 beside the words in a bar: ours |
| `GlassMenuPicker` | 24, on glass 28 | AppKit's pop-up button |
| `GlassSwitch` | 54 by 24 | AppKit |
| `GlassSlider`, `GlassRangeSlider` | 20 high | AppKit's large |
| `GlassStepper` | 24 high, a phone's shape | AppKit's height; its own stands upright |
| `GlassDatePicker`'s time | a field 24 high, an upright stepper 20 by 24 beside it, 4 between them | AppKit's `NSDatePicker` with hours and minutes: 87 by 24, its field 64 of them, its stepper 20 by 24 and 3 between them; the capsules and the mark on the part that is typed in: ours |
| `GlassTextField`, `GlassSearchField` | a capsule 28, in a bar 36; a bordered one 24; a plain one in a list 32 | AppKit's field is 24; the capsule stands beside buttons of 28, and the plain one is a row: ours |
| `GlassCheckCircle` | 17 across, 24 to click | ours, near AppKit's checkbox of 16 |
| `GlassListRow`, `GlassDisclosure` | 32, with a second line 40; places within places 12 further in | the sidebar's rows, as Mail's; AppKit's source list |
| `GlassTable` | a row 32, its header 24 | as a list's row |
| A list's card, `GlassCard` | 12 in, corners of 12, 20 between two | ours |
| `GlassAlert`, `GlassConfirmationDialog` | 260 wide, answers 28 high, 16 from the sides and 6 apart | AppKit; the corners and the room over the title ours |
| `GlassTour` | answers of 28, words 13 on 16; the rest three quarters of a phone's | AppKit's alert; ours |
| `GlassCalendar`, `GlassDateWheel`, `GlassPicker`, `GlassColorPicker` and their popovers | a phone's, drawn at 13 / 17 | ours: AppKit's calendar is 139 by 148, its days smaller than the 24 a click needs here |
| `GlassDatePicker` | 24 high | AppKit's field |
| `GlassPopover`, `GlassHoverCard` | corners of 20 | ours |
| `GlassCommandPalette` | rows 28, words 13, corners of 20 | ours |
| `GlassToaster` | 36 high, words 13 | ours: a Mac has none |
| `GlassChip`, `GlassTag`, `GlassKeyCap` | 24 with words of 12, 18 with words of 11, words of 11 | ours |
| `GlassPagination`, `GlassRating`, `GlassOtpField` | 24 to click, stars of 16, boxes at 13 / 17 | ours |
| `GlassStepProgress`, `GlassStat`, `GlassTimeline`, `GlassUploadRow`, `GlassChatBubble`, `GlassEmptyState` | words as above, the rest in proportion | ours |

## Known gaps

Where ours knowingly differs from Apple's.

- Words in scripts San Francisco doesn't draw: Flutter sets them in other fonts than iOS does, and spaces all of a line alike. Arabic isn't
  spaced. Chinese and Japanese come nearer Apple's widths up to 20 points and stay about 8 % too wide at 28 and more; Korean, Thai and Hindi
  are within 4 % up to 28. Hebrew, narrower to begin with, gets narrower: 65 points against Apple's 72 for the same words at 17, 68 before
  (typ_words13, typ_words17, typ_words20, typ_words28, typ_words34).
- No clear style for a whole page. Clear glass under a part's words read 1.3:1 over black by day and 1.0:1 over white by night in our tests, so `GlassKind.clear` stays a choice for single panes, as on Apple's platforms, where the Clear look dims what lies behind it.
- The styles' dyes, from .42 to .88 strong, rest on the dye law between our captures at none, half and full strength; there are no captures of them.
- `GlassPageRoute`: while a finger takes a page back, iOS rounds the leaving page's corners to the screen's (r20_splitfilm_l, r20_splitfilm_d). Ours stays square: a browser window has square corners, and no public API gives an iPhone screen's corner radius.
