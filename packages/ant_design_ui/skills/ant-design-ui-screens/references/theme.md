# Colours, text styles, distances, icons

`theme` is `AntTheme.of(context)`.

## `AntColors`: `theme.colors.textTertiary`

- `brightness`: Whether it is light or dark.
- `isStrong`: Whether they are the stronger colours for high contrast.
- `primary`: The main colour, for the main button and what is selected.
- `success`: The colour for a success.
- `warning`: The colour for a warning.
- `error`: The colour for an error or a destructive action.
- `info`: The colour for information.
- `link`: The colour of a link.
- `text`: The text.
- `textSecondary`: Less important text.
- `textTertiary`: Notes, and the icons in a field.
- `textQuaternary`: The text in an empty field, and disabled text.
- `onSolid`: The text on a filled background.
- `fill`: The strongest grey background, for something pressed.
- `fillSecondary`: The grey background of something hovered, and of a track.
- `fillTertiary`: A grey background.
- `fillQuaternary`: The faintest grey background.
- `solid`: A black background, or a white one in dark mode.
- `solidHover`: That background when hovered.
- `solidActive`: That background when pressed.
- `onNeutral`: The text on `solid`.
- `layout`: The background of a page.
- `container`: The background of cards, fields and buttons.
- `elevated`: The background of what is above the page, such as a menu or a dialog.
- `spotlight`: The background of a tooltip.
- `border`: The border of a field or a button.
- `borderSecondary`: The border of a card, and the lines in it.
- `split`: A line between two things, on any background.
- `mask`: The layer over the page behind a dialog.
- `sider`: The background of a dark side menu, the same in light and dark mode.
- `isDark`: Whether these are the colours of dark mode.
- `strong`: These colours with stronger texts and borders, for high contrast.

## `AntTone`: `theme.colors.primary.base`

- `base`: The colour.
- `hover`: The colour when hovered.
- `active`: The colour when pressed.
- `bg`: The pale background of a selected row or a message.
- `bgHover`: The pale background when hovered.
- `bgActive`: The pale background when pressed.
- `border`: The border on a pale background.
- `borderHover`: That border when hovered.
- `outline`: The band around a focused field.

## `AntTextTheme`: `theme.textTheme.heading4`

- `typeface`: The font for text.
- `codeTypeface`: The font for code.
- `small`: Small text: 12, or 10 when compact; 13 on a phone.
- `base`: Text: 14, or 12 when compact; 15 on a phone.
- `large`: Large text, and the rows of a list on a phone: 16, or 14 when compact; 17 on a phone.
- `heading1`: The largest heading: 38, on a phone 30.
- `heading2`: A heading of 30, on a phone 24.
- `heading3`: A heading of 24, on a phone 20.
- `heading4`: A heading of 20, on a phone 18.
- `heading5`: The smallest heading, for the title of a card or a dialog: 16, on a phone 15.
- `code`: The style of code.

## `AntMetrics`: `theme.metrics.lg`

- `forTablet`: These for a tablet: a small control as high as the usual one is here, and that as high as a large one.
- `controlHeight`: The height of a control.
- `controlHeightSmall`: The height of a small control.
- `controlHeightLarge`: The height of a large control.
- `edge`: The space between the edge of a button and its text: 16, or 12 when compact.
- `xxs`: The smallest space: 4.
- `xs`: The space between an icon and its text: 8, or 4 when compact.
- `sm`: A space of 12, or 8 when compact.
- `base`: The usual space: 16, or 8 when compact.
- `md`: A space of 20, or 16 when compact.
- `lg`: The space inside a card: 24, or 16 when compact.
- `xl`: A space of 32.
- `xxl`: A space of 48.

## `AntHue`: `AntHue.purple`

- `red`: Dust red.
- `volcano`: Volcano.
- `orange`: Sunset orange.
- `gold`: Calendula gold.
- `yellow`: Sunrise yellow.
- `lime`: Lime.
- `green`: Polar green.
- `cyan`: Cyan.
- `blue`: Daybreak blue, the main colour by default.
- `geekblue`: Geek blue.
- `purple`: Golden purple.
- `magenta`: Magenta.

## `AntStatus`: `AntStatus.success`

- `neutral`: Nothing special; grey.
- `processing`: In progress, or information; blue.
- `success`: A success; green.
- `warning`: A warning; orange.
- `error`: An error; red.

## `AntIcons`: `AntIcon(AntIcons.plusOutlined)`

`accountBookOutlined`, `accountBookFilled`, `aimOutlined`, `alertOutlined`, `alertFilled`, `alignCenterOutlined`, `alignLeftOutlined`, `alignRightOutlined`, `anthropicFilled`, `apartmentOutlined`, `apiOutlined`, `apiFilled`, `appstoreOutlined`, `appstoreFilled`, `appstoreAddOutlined`, `areaChartOutlined`, `arrowDownOutlined`, `arrowLeftOutlined`, `arrowRightOutlined`, `arrowUpOutlined`, `arrowsAltOutlined`, `audioOutlined`, `audioFilled`, `audioMutedOutlined`, `auditOutlined`, `backwardOutlined`, `backwardFilled`, `bankOutlined`, `bankFilled`, `barChartOutlined`, `barcodeOutlined`, `barsOutlined`, `bellOutlined`, `bellFilled`, `bgColorsOutlined`, `blockOutlined`, `boldOutlined`, `bookOutlined`, `bookFilled`, `borderOutlined`, `borderBottomOutlined`, `borderHorizontalOutlined`, `borderInnerOutlined`, `borderLeftOutlined`, `borderOuterOutlined`, `borderRightOutlined`, `borderTopOutlined`, `borderVerticleOutlined`, `borderlessTableOutlined`, `boxPlotOutlined`, `boxPlotFilled`, `branchesOutlined`, `bugOutlined`, `bugFilled`, `buildOutlined`, `buildFilled`, `bulbOutlined`, `bulbFilled`, `calculatorOutlined`, `calculatorFilled`, `calendarOutlined`, `calendarFilled`, `cameraOutlined`, `cameraFilled`, `carOutlined`, `carFilled`, `caretDownOutlined`, `caretDownFilled`, `caretLeftOutlined`, `caretLeftFilled`, `caretRightOutlined`, `caretRightFilled`, `caretUpOutlined`, `caretUpFilled`, `carryOutOutlined`, `carryOutFilled`, `checkOutlined`, `checkCircleOutlined`, `checkCircleFilled`, `checkSquareOutlined`, `checkSquareFilled`, `ciOutlined`, `ciCircleOutlined`, `ciCircleFilled`, `claudeFilled`, `clearOutlined`, `clockCircleOutlined`, `clockCircleFilled`, `closeOutlined`, `closeCircleOutlined`, `closeCircleFilled`, `closeSquareOutlined`, `closeSquareFilled`, `cloudOutlined`, `cloudFilled`, `cloudDownloadOutlined`, `cloudServerOutlined`, `cloudSyncOutlined`, `cloudUploadOutlined`, `clusterOutlined`, `codeOutlined`, `codeFilled`, `coffeeOutlined`, `columnHeightOutlined`, `columnWidthOutlined`, `commentOutlined`, `compassOutlined`, `compassFilled`, `compressOutlined`, `consoleSqlOutlined`, `contactsOutlined`, `contactsFilled`, `containerOutlined`, `containerFilled`, `controlOutlined`, `controlFilled`, `copyOutlined`, `copyFilled`, `copyrightOutlined`, `copyrightCircleOutlined`, `copyrightCircleFilled`, `creditCardOutlined`, `creditCardFilled`, `crownOutlined`, `crownFilled`, `customerServiceOutlined`, `customerServiceFilled`, `dashOutlined`, `dashboardOutlined`, `dashboardFilled`, `databaseOutlined`, `databaseFilled`, `deepSeekFilled`, `deleteOutlined`, `deleteFilled`, `deleteColumnOutlined`, `deleteRowOutlined`, `deliveredProcedureOutlined`, `deploymentUnitOutlined`, `desktopOutlined`, `diffOutlined`, `diffFilled`, `disconnectOutlined`, `dislikeOutlined`, `dislikeFilled`, `dollarOutlined`, `dollarCircleOutlined`, `dollarCircleFilled`, `dotChartOutlined`, `doubleLeftOutlined`, `doubleRightOutlined`, `downOutlined`, `downCircleOutlined`, `downCircleFilled`, `downSquareOutlined`, `downSquareFilled`, `downloadOutlined`, `dragOutlined`, `editOutlined`, `editFilled`, `elevenLabsFilled`, `ellipsisOutlined`, `enterOutlined`, `environmentOutlined`, `environmentFilled`, `euroOutlined`, `euroCircleOutlined`, `euroCircleFilled`, `exceptionOutlined`, `exclamationOutlined`, `exclamationCircleOutlined`, `exclamationCircleFilled`, `expandOutlined`, `expandAltOutlined`, `experimentOutlined`, `experimentFilled`, `exportOutlined`, `eyeOutlined`, `eyeFilled`, `eyeInvisibleOutlined`, `eyeInvisibleFilled`, `fallOutlined`, `fastBackwardOutlined`, `fastBackwardFilled`, `fastForwardOutlined`, `fastForwardFilled`, `fieldBinaryOutlined`, `fieldNumberOutlined`, `fieldStringOutlined`, `fieldTimeOutlined`, `fileOutlined`, `fileFilled`, `fileAddOutlined`, `fileAddFilled`, `fileDoneOutlined`, `fileExcelOutlined`, `fileExcelFilled`, `fileExclamationOutlined`, `fileExclamationFilled`, `fileGifOutlined`, `fileImageOutlined`, `fileImageFilled`, `fileJpgOutlined`, `fileMarkdownOutlined`, `fileMarkdownFilled`, `filePdfOutlined`, `filePdfFilled`, `filePptOutlined`, `filePptFilled`, `fileProtectOutlined`, `fileSearchOutlined`, `fileSyncOutlined`, `fileTextOutlined`, `fileTextFilled`, `fileUnknownOutlined`, `fileUnknownFilled`, `fileWordOutlined`, `fileWordFilled`, `fileZipOutlined`, `fileZipFilled`, `filterOutlined`, `filterFilled`, `fireOutlined`, `fireFilled`, `flagOutlined`, `flagFilled`, `folderOutlined`, `folderFilled`, `folderAddOutlined`, `folderAddFilled`, `folderOpenOutlined`, `folderOpenFilled`, `folderViewOutlined`, `fontColorsOutlined`, `fontSizeOutlined`, `forkOutlined`, `formOutlined`, `formatPainterOutlined`, `formatPainterFilled`, `forwardOutlined`, `forwardFilled`, `frownOutlined`, `frownFilled`, `fullscreenOutlined`, `fullscreenExitOutlined`, `functionOutlined`, `fundOutlined`, `fundFilled`, `fundProjectionScreenOutlined`, `fundViewOutlined`, `funnelPlotOutlined`, `funnelPlotFilled`, `gatewayOutlined`, `geminiFilled`, `gifOutlined`, `giftOutlined`, `giftFilled`, `globalOutlined`, `goldOutlined`, `goldFilled`, `goldenFilled`, `groupOutlined`, `hddOutlined`, `hddFilled`, `heartOutlined`, `heartFilled`, `heatMapOutlined`, `highlightOutlined`, `highlightFilled`, `historyOutlined`, `holderOutlined`, `homeOutlined`, `homeFilled`, `hourglassOutlined`, `hourglassFilled`, `huggingFaceFilled`, `idcardOutlined`, `idcardFilled`, `importOutlined`, `inboxOutlined`, `infoOutlined`, `infoCircleOutlined`, `infoCircleFilled`, `insertRowAboveOutlined`, `insertRowBelowOutlined`, `insertRowLeftOutlined`, `insertRowRightOutlined`, `insuranceOutlined`, `insuranceFilled`, `interactionOutlined`, `interactionFilled`, `issuesCloseOutlined`, `italicOutlined`, `keyOutlined`, `laptopOutlined`, `layoutOutlined`, `layoutFilled`, `leftOutlined`, `leftCircleOutlined`, `leftCircleFilled`, `leftSquareOutlined`, `leftSquareFilled`, `likeOutlined`, `likeFilled`, `lineOutlined`, `lineChartOutlined`, `lineHeightOutlined`, `linkOutlined`, `loadingOutlined`, `loading3QuartersOutlined`, `lockOutlined`, `lockFilled`, `loginOutlined`, `logoutOutlined`, `macCommandOutlined`, `macCommandFilled`, `mailOutlined`, `mailFilled`, `manOutlined`, `mastodonFilled`, `medicineBoxOutlined`, `medicineBoxFilled`, `mehOutlined`, `mehFilled`, `menuOutlined`, `menuFoldOutlined`, `menuUnfoldOutlined`, `mergeOutlined`, `mergeFilled`, `mergeCellsOutlined`, `messageOutlined`, `messageFilled`, `metaFilled`, `minusOutlined`, `minusCircleOutlined`, `minusCircleFilled`, `minusSquareOutlined`, `minusSquareFilled`, `mistralFilled`, `mobileOutlined`, `mobileFilled`, `moneyCollectOutlined`, `moneyCollectFilled`, `monitorOutlined`, `moonOutlined`, `moonFilled`, `moreOutlined`, `mutedOutlined`, `mutedFilled`, `netflixFilled`, `nodeCollapseOutlined`, `nodeExpandOutlined`, `nodeIndexOutlined`, `notificationOutlined`, `notificationFilled`, `numberOutlined`, `ollamaFilled`, `oneToOneOutlined`, `orderedListOutlined`, `paperClipOutlined`, `partitionOutlined`, `pauseOutlined`, `pauseCircleOutlined`, `pauseCircleFilled`, `payCircleOutlined`, `payCircleFilled`, `percentageOutlined`, `perplexityFilled`, `phoneOutlined`, `phoneFilled`, `picCenterOutlined`, `picLeftOutlined`, `picRightOutlined`, `pictureOutlined`, `pictureFilled`, `pieChartOutlined`, `pieChartFilled`, `playCircleOutlined`, `playCircleFilled`, `playSquareOutlined`, `playSquareFilled`, `plusOutlined`, `plusCircleOutlined`, `plusCircleFilled`, `plusSquareOutlined`, `plusSquareFilled`, `poundOutlined`, `poundCircleOutlined`, `poundCircleFilled`, `poweroffOutlined`, `printerOutlined`, `printerFilled`, `productOutlined`, `productFilled`, `profileOutlined`, `profileFilled`, `projectOutlined`, `projectFilled`, `propertySafetyOutlined`, `propertySafetyFilled`, `pullRequestOutlined`, `pushpinOutlined`, `pushpinFilled`, `qrcodeOutlined`, `questionOutlined`, `questionCircleOutlined`, `questionCircleFilled`, `qwenFilled`, `radarChartOutlined`, `radiusBottomleftOutlined`, `radiusBottomrightOutlined`, `radiusSettingOutlined`, `radiusUpleftOutlined`, `radiusUprightOutlined`, `readOutlined`, `readFilled`, `reconciliationOutlined`, `reconciliationFilled`, `redEnvelopeOutlined`, `redEnvelopeFilled`, `redoOutlined`, `reloadOutlined`, `replicateFilled`, `restOutlined`, `restFilled`, `retweetOutlined`, `rightOutlined`, `rightCircleOutlined`, `rightCircleFilled`, `rightSquareOutlined`, `rightSquareFilled`, `riseOutlined`, `robotOutlined`, `robotFilled`, `rocketOutlined`, `rocketFilled`, `rollbackOutlined`, `rotateLeftOutlined`, `rotateRightOutlined`, `safetyOutlined`, `safetyCertificateOutlined`, `safetyCertificateFilled`, `saveOutlined`, `saveFilled`, `scanOutlined`, `scheduleOutlined`, `scheduleFilled`, `scissorOutlined`, `searchOutlined`, `securityScanOutlined`, `securityScanFilled`, `selectOutlined`, `sendOutlined`, `settingOutlined`, `settingFilled`, `shakeOutlined`, `shareAltOutlined`, `shopOutlined`, `shopFilled`, `shoppingOutlined`, `shoppingFilled`, `shoppingCartOutlined`, `shrinkOutlined`, `signalFilled`, `signatureOutlined`, `signatureFilled`, `sisternodeOutlined`, `skinOutlined`, `skinFilled`, `slidersOutlined`, `slidersFilled`, `smallDashOutlined`, `smileOutlined`, `smileFilled`, `snapchatFilled`, `snippetsOutlined`, `snippetsFilled`, `solutionOutlined`, `sortAscendingOutlined`, `sortDescendingOutlined`, `soundOutlined`, `soundFilled`, `splitCellsOutlined`, `starOutlined`, `starFilled`, `stepBackwardOutlined`, `stepBackwardFilled`, `stepForwardOutlined`, `stepForwardFilled`, `stockOutlined`, `stopOutlined`, `stopFilled`, `strikethroughOutlined`, `subnodeOutlined`, `sunOutlined`, `sunFilled`, `swapOutlined`, `swapLeftOutlined`, `swapRightOutlined`, `switcherOutlined`, `switcherFilled`, `syncOutlined`, `tableOutlined`, `tabletOutlined`, `tabletFilled`, `tagOutlined`, `tagFilled`, `tagsOutlined`, `tagsFilled`, `teamOutlined`, `telegramFilled`, `threadsFilled`, `thunderboltOutlined`, `thunderboltFilled`, `toTopOutlined`, `toolOutlined`, `toolFilled`, `trademarkOutlined`, `trademarkCircleOutlined`, `trademarkCircleFilled`, `transactionOutlined`, `translationOutlined`, `trophyOutlined`, `trophyFilled`, `truckOutlined`, `truckFilled`, `underlineOutlined`, `undoOutlined`, `ungroupOutlined`, `unlockOutlined`, `unlockFilled`, `unorderedListOutlined`, `upOutlined`, `upCircleOutlined`, `upCircleFilled`, `upSquareOutlined`, `upSquareFilled`, `uploadOutlined`, `usbOutlined`, `usbFilled`, `userOutlined`, `userAddOutlined`, `userDeleteOutlined`, `userSwitchOutlined`, `usergroupAddOutlined`, `usergroupDeleteOutlined`, `verifiedOutlined`, `verticalAlignBottomOutlined`, `verticalAlignMiddleOutlined`, `verticalAlignTopOutlined`, `verticalLeftOutlined`, `verticalRightOutlined`, `videoCameraOutlined`, `videoCameraFilled`, `videoCameraAddOutlined`, `walletOutlined`, `walletFilled`, `warningOutlined`, `warningFilled`, `wifiOutlined`, `womanOutlined`, `zoomInOutlined`, `zoomOutOutlined`
