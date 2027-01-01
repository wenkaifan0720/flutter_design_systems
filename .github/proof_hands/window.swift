import AppKit
import ScreenCaptureKit
import SwiftUI

// A window of our own with AppKit's public controls: menus, sheets, alerts, popovers, a bar, lists, what is dragged. It writes down what each
// does and takes its orders from its input, a word a line; the driver beside it moves the pointer and presses the keys.

let args = CommandLine.arguments, behind = args.contains("--behind"), out = URL(fileURLWithPath: args[args.firstIndex(of: "--out")! + 1])
FileManager.default.createFile(atPath: out.appendingPathComponent("acts.txt").path, contents: nil)
let book = try! FileHandle(forWritingTo: out.appendingPathComponent("acts.txt"))
func act(_ s: String) { book.write("\(ProcessInfo.processInfo.systemUptime) \(s)\n".data(using: .utf8)!) }

final class KeyApp: NSApplication { override var isFullKeyboardAccessEnabled: Bool { true } }
// In a rehearsal it can't take the keyboard, whatever happens.
final class Win: NSWindow { override var canBecomeKey: Bool { !behind }; override var canBecomeMain: Bool { !behind } }
final class Flip: NSView { override var isFlipped: Bool { true } }

final class Menus: NSObject, NSMenuDelegate {
  func menuWillOpen(_ m: NSMenu) { act("menu opens \(m.title) window \(NSApp.windows.count)") }
  func menuDidClose(_ m: NSMenu) { act("menu closes \(m.title)") }
  func menu(_ m: NSMenu, willHighlight i: NSMenuItem?) { act("lit \(m.title): \(i?.title ?? "none")") }
  @objc func chosen(_ i: NSMenuItem) { act("chosen \(i.menu?.title ?? ""): \(i.title)") }
  func make(_ title: String, _ rows: [String], sub: String? = nil) -> NSMenu {
    let m = NSMenu(title: title); m.delegate = self; m.autoenablesItems = false
    for r in rows {
      if r == "-" { m.addItem(.separator()); continue }
      let i = NSMenuItem(title: r.replacingOccurrences(of: "!", with: ""), action: #selector(chosen), keyEquivalent: ""); i.target = self; i.isEnabled = !r.hasSuffix("!"); m.addItem(i)
      if r == sub { let s = make(title + " sub", ["As text", "As a picture", "Another", "-", "Settings"]); i.submenu = s }
    }
    return m
  }
}

final class Rows: NSObject, NSTableViewDataSource, NSTableViewDelegate {
  var rows = ["Trail", "Bridge", "Meadow", "Signs", "Ferns", "Poster", "Tickets", "Sketch"].enumerated().map { [$0.element, "Folder \($0.offset % 3)"] } + (9...30).map { ["Item \($0)", "Folder \($0 % 3)"] }
  let table = NSTableView(), scroll = NSScrollView(), kind = NSPasteboard.PasteboardType("hands.row")
  init(_ menus: Menus) {
    super.init()
    for (i, n) in ["Name", "Folder"].enumerated() { let c = NSTableColumn(identifier: .init(n)); c.title = n; c.width = [190, 120][i]; c.minWidth = 60; c.sortDescriptorPrototype = NSSortDescriptor(key: n, ascending: true); table.addTableColumn(c) }
    table.dataSource = self; table.delegate = self; table.allowsMultipleSelection = true; table.setAccessibilityIdentifier("table"); table.columnAutoresizingStyle = .noColumnAutoresizing
    table.menu = menus.make("row", ["Open", "Rename", "-", "Delete"]); table.registerForDraggedTypes([kind]); table.target = self; table.doubleAction = #selector(twice)
    scroll.documentView = table; scroll.hasVerticalScroller = true; scroll.scrollerStyle = .legacy; table.reloadData()
    scroll.contentView.postsBoundsChangedNotifications = true
    NotificationCenter.default.addObserver(forName: NSView.boundsDidChangeNotification, object: scroll.contentView, queue: nil) { [scroll] _ in act("list at \(Int(scroll.contentView.bounds.minY))") }
  }
  @objc func twice() { act("double click row \(table.clickedRow)") }
  func numberOfRows(in t: NSTableView) -> Int { rows.count }
  func tableView(_ t: NSTableView, viewFor c: NSTableColumn?, row: Int) -> NSView? { let l = NSTextField(labelWithString: rows[row][c!.title == "Name" ? 0 : 1]); let v = NSTableCellView(); l.frame = NSRect(x: 2, y: 2, width: 170, height: 17); v.addSubview(l); v.textField = l; return v }
  func tableViewSelectionDidChange(_ n: Notification) { act("chosen rows \(table.selectedRowIndexes.map { rows[$0][0] })") }
  func tableView(_ t: NSTableView, sortDescriptorsDidChange old: [NSSortDescriptor]) { guard let d = t.sortDescriptors.first else { return }; act("sorted by \(d.key!) up \(d.ascending)"); let i = d.key == "Name" ? 0 : 1; rows.sort { d.ascending ? $0[i] < $1[i] : $0[i] > $1[i] }; t.reloadData() }
  func tableViewColumnDidMove(_ n: Notification) { act("column moved \(table.tableColumns.map(\.title))") }
  func tableViewColumnDidResize(_ n: Notification) { act("column widths \(table.tableColumns.map { Int($0.width) })") }
  func tableView(_ t: NSTableView, pasteboardWriterForRow row: Int) -> NSPasteboardWriting? { let i = NSPasteboardItem(); i.setString("\(row)", forType: kind); return i }
  func tableView(_ t: NSTableView, draggingSession s: NSDraggingSession, willBeginAt p: NSPoint, forRowIndexes r: IndexSet) { act("drag begins \(r.map { rows[$0][0] })") }
  func tableView(_ t: NSTableView, draggingSession s: NSDraggingSession, endedAt p: NSPoint, operation o: NSDragOperation) { act("drag ends \(o.rawValue)") }
  func tableView(_ t: NSTableView, validateDrop i: NSDraggingInfo, proposedRow r: Int, proposedDropOperation o: NSTableView.DropOperation) -> NSDragOperation { o == .above ? .move : [] }
  func tableView(_ t: NSTableView, acceptDrop i: NSDraggingInfo, row: Int, dropOperation o: NSTableView.DropOperation) -> Bool { act("dropped above \(row)"); return true }
}

// Three pages that scroll: SwiftUI's, a text that can't be changed, and a plain one of AppKit's.
struct Page: View {
  var body: some View {
    ScrollView { VStack(alignment: .leading) { ForEach(0..<60) { Text("Line \($0)") } }.frame(maxWidth: .infinity) }
      .onScrollGeometryChange(for: CGFloat.self) { $0.contentOffset.y } action: { _, y in act("page swiftui at \(Int(y))") }
  }
}
final class Still: NSView { override var isFlipped: Bool { true }; override var acceptsFirstResponder: Bool { true } }

final class Main: NSViewController, NSPopoverDelegate, NSTextFieldDelegate, NSSplitViewDelegate {
  let menus = Menus(); lazy var rows = Rows(menus)
  let field = NSTextField(string: "Words in a field"), second = NSTextField(string: "Second"), slider = NSSlider(value: 40, minValue: 0, maxValue: 100, target: nil, action: nil), split = NSSplitView(), popup = NSPopUpButton(), pull = NSPopUpButton(), combo = NSComboBox()
  let pop = NSPopover(), semi = NSPopover(); var root: Flip!, named: [String: NSView] = [:]
  func put(_ id: String, _ v: NSView, _ r: NSRect) { v.setAccessibilityIdentifier(id); v.identifier = .init(id); v.frame = r; root.addSubview(v); named[id] = v; if let c = v as? NSControl, !(v is NSTextField), !(v is NSPopUpButton) { c.target = self; c.action = #selector(pressed(_:)) } }
  func button(_ id: String, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat = 110) { put(id, NSButton(title: id, target: nil, action: nil), NSRect(x: x, y: y, width: w, height: 24)) }
  override func loadView() {
    root = Flip(frame: NSRect(x: 0, y: 0, width: 960, height: 650)); view = root
    popup.menu = menus.make("popup", ["Apples", "Bananas", "Berries", "Cherries!", "-", "Dates", "Figs", "Grapes"]); put("popup", popup, NSRect(x: 30, y: 30, width: 150, height: 24))
    pull.pullsDown = true; pull.menu = menus.make("pull", ["Pull", "New", "Open", "Export", "Other", "-", "Print"], sub: "Export"); put("pull", pull, NSRect(x: 210, y: 30, width: 110, height: 24))
    button("other", 360, 30); put("field", field, NSRect(x: 30, y: 80, width: 180, height: 22)); put("second", second, NSRect(x: 230, y: 80, width: 140, height: 22))
    combo.addItems(withObjectValues: ["Apples", "Bananas", "Berries", "Dates"]); put("combo", combo, NSRect(x: 390, y: 78, width: 150, height: 26))
    let area = NSBox(frame: .zero); area.title = "area"; area.menu = menus.make("area", ["Cut", "Copy", "Share", "-", "Delete"], sub: "Share"); put("area", area, NSRect(x: 30, y: 120, width: 340, height: 90))
    for (i, n) in ["glass", "accent", "glass accent"].enumerated() { button(n, 390, 114 + CGFloat(i) * 32); let b = named[n] as! NSButton; if n != "accent" { b.bezelStyle = .glass }; if n != "glass" { b.bezelColor = .controlAccentColor } }
    let long = NSPopUpButton(); long.pullsDown = true; long.menu = menus.make("long", (0...70).map { $0 == 0 ? "Long" : "Number \($0)" }); put("long", long, NSRect(x: 390, y: 360, width: 110, height: 24))
    for (i, n) in ["sheet", "sheet without cancel", "alert", "alert without cancel", "popover", "semitransient"].enumerated() { button(n, 30 + CGFloat(i % 3) * 170, 230 + CGFloat(i / 3) * 34, 160) }
    put("slider", slider, NSRect(x: 30, y: 320, width: 300, height: 24)); let step = NSStepper(); step.maxValue = 100; step.doubleValue = 50; put("stepper", step, NSRect(x: 350, y: 316, width: 20, height: 28))
    let seg = NSSegmentedControl(labels: ["One", "Two", "Three", "Four"], trackingMode: .selectOne, target: nil, action: nil); seg.selectedSegment = 0; put("segments", seg, NSRect(x: 30, y: 360, width: 300, height: 24))
    for (i, n) in ["check a", "check b", "check c"].enumerated() { put(n, NSButton(checkboxWithTitle: n, target: nil, action: nil), NSRect(x: 30 + CGFloat(i) * 90, y: 400, width: 80, height: 20)) }
    put("switch", NSSwitch(), NSRect(x: 320, y: 398, width: 54, height: 24))
    split.isVertical = true; split.dividerStyle = .thin; split.delegate = self; for t in ["left", "right"] { let b = NSBox(); b.title = t; split.addArrangedSubview(b) }; put("split", split, NSRect(x: 30, y: 440, width: 480, height: 200)); split.setPosition(180, ofDividerAt: 0)
    rows.scroll.frame = NSRect(x: 570, y: 30, width: 360, height: 400); root.addSubview(rows.scroll)
    for (p, b, id) in [(pop, NSPopover.Behavior.transient, "in popover"), (semi, .semitransient, "in semitransient")] { p.behavior = b; p.delegate = self; let c = NSViewController(); let v = Flip(frame: NSRect(x: 0, y: 0, width: 220, height: 90)); let f = NSTextField(string: "Name"); f.setAccessibilityIdentifier(id); f.frame = NSRect(x: 20, y: 20, width: 180, height: 22); v.addSubview(f); c.view = v; p.contentViewController = c; p.contentSize = v.frame.size }
    let words = NSTextView(frame: NSRect(x: 0, y: 0, width: 110, height: 900)), plain = Still(frame: NSRect(x: 0, y: 0, width: 110, height: 900))
    words.string = (0..<60).map { "Line \($0)" }.joined(separator: "\n"); words.isEditable = false; words.isVerticallyResizable = true
    for i in 0..<45 { let l = NSTextField(labelWithString: "Line \(i)"); l.frame = NSRect(x: 4, y: 4 + CGFloat(i) * 20, width: 100, height: 17); plain.addSubview(l) }
    for (i, v) in [words, plain].enumerated() {
      let s = NSScrollView(), id = ["page text", "page plain"][i]; s.documentView = v; s.hasVerticalScroller = true; s.contentView.postsBoundsChangedNotifications = true; put(id, s, NSRect(x: 690 + CGFloat(i) * 125, y: 450, width: 115, height: 190)); named[id] = v
      NotificationCenter.default.addObserver(forName: NSView.boundsDidChangeNotification, object: s.contentView, queue: nil) { _ in act("\(id) at \(Int(s.contentView.bounds.minY))") }
    }
    put("page swiftui", NSHostingView(rootView: Page()), NSRect(x: 565, y: 450, width: 115, height: 190))
  }
  func splitViewDidResizeSubviews(_ n: Notification) { act("divider at \(Int(split.arrangedSubviews.first?.frame.width ?? -1))") }
  func popoverDidShow(_ n: Notification) { act("popover shown") }
  func popoverDidClose(_ n: Notification) { act("popover closed"); who() }
  func who() { let w = NSApp.keyWindow, r = w?.firstResponder; if let t = r as? NSTextView, t.isFieldEditor, let d = t.delegate as? NSView { act("keyboard: field \(d.accessibilityIdentifier()) chosen \(t.selectedRange().length) from \(t.selectedRange().location) of \(t.string.count) \(t.string)") } else { act("keyboard: \(r.map { "\(type(of: $0)) \(($0 as? NSView)?.accessibilityIdentifier() ?? "")" } ?? "none")") } }
  @objc func pressed(_ s: NSControl) {
    let id = s.identifier?.rawValue ?? "?"; act("acts \(id) \(s is NSSegmentedControl ? (s as! NSSegmentedControl).selectedSegment.description : s.doubleValue.description)")
    guard !behind else { return }
    switch id {
    case "sheet", "sheet without cancel":
      let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 360, height: 150), styleMask: [.titled], backing: .buffered, defer: false), v = Flip(frame: NSRect(x: 0, y: 0, width: 360, height: 150)), f = NSTextField(string: "In a sheet"); f.setAccessibilityIdentifier("in sheet"); f.frame = NSRect(x: 20, y: 20, width: 200, height: 22); v.addSubview(f)
      let ok = NSButton(title: "OK", target: self, action: #selector(end(_:))); ok.keyEquivalent = "\r"; ok.tag = 1; ok.frame = NSRect(x: 260, y: 100, width: 80, height: 24); v.addSubview(ok)
      if id == "sheet" { let no = NSButton(title: "Cancel", target: self, action: #selector(end(_:))); no.keyEquivalent = "\u{1b}"; no.frame = NSRect(x: 170, y: 100, width: 80, height: 24); v.addSubview(no) }
      w.contentView = v; w.initialFirstResponder = f; act("sheet shown"); view.window!.beginSheet(w) { [self] r in act("sheet ends \(r.rawValue)"); who() }
    case "alert", "alert without cancel":
      let a = NSAlert(); a.messageText = "Clear the list?"; a.addButton(withTitle: "Clear"); if id == "alert" { a.addButton(withTitle: "Cancel") } else { a.addButton(withTitle: "Keep") }
      act("alert shown"); a.beginSheetModal(for: view.window!) { [self] r in act("alert ends \(r.rawValue)"); who() }
    case "popover": pop.isShown ? pop.close() : pop.show(relativeTo: s.bounds, of: s, preferredEdge: .maxY)
    case "semitransient": semi.isShown ? semi.close() : semi.show(relativeTo: s.bounds, of: s, preferredEdge: .maxY)
    default: break
    }
  }
  @objc func end(_ b: NSButton) { act("answer \(b.title)"); if let s = view.window?.attachedSheet { view.window!.endSheet(s, returnCode: .init(rawValue: b.tag)) } }
  // Whatever is still open goes, so that the next step starts from the same page.
  func tidy() { pop.close(); semi.close(); if let s = view.window?.attachedSheet { act("still there: a sheet or an alert"); view.window!.endSheet(s, returnCode: .abort) } }
}

// Writes down how the colour of a place in the window changes, as the average of its pixels: numbers alone, no picture is kept. Only this app's
// own windows are in what it sees.
final class Look: NSObject, SCStreamOutput {
  private var stream: SCStream?, places: [String: CGRect] = [:], last: [String: [Int]] = [:]
  private let queue = DispatchQueue(label: "look"), lock = NSLock()
  @MainActor func start(_ window: NSWindow) async throws {
    let all = try await SCShareableContent.currentProcess
    guard let app = all.applications.first(where: { $0.processID == getpid() }), let screen = window.screen,
          let id = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID,
          let display = all.displays.first(where: { $0.displayID == id }) else { throw NSError(domain: "no screen", code: 1) }
    let c = SCStreamConfiguration()
    c.sourceRect = CGRect(x: window.frame.minX - screen.frame.minX, y: screen.frame.maxY - window.frame.maxY, width: window.frame.width, height: window.frame.height)
    c.width = Int(window.frame.width); c.height = Int(window.frame.height)
    c.minimumFrameInterval = CMTime(value: 1, timescale: 60); c.pixelFormat = kCVPixelFormatType_32BGRA; c.colorSpaceName = CGColorSpace.sRGB; c.showsCursor = false
    let s = SCStream(filter: SCContentFilter(display: display, including: [app], exceptingWindows: []), configuration: c, delegate: nil)
    try s.addStreamOutput(self, type: .screen, sampleHandlerQueue: queue); stream = s
    try await s.startCapture()
  }
  /// "name|x|y|width|height", from the window's top left corner; nothing else is watched any more where [only].
  func watch(_ words: String, only: Bool) {
    let w = words.split(separator: "|").map(String.init), n = w.dropFirst().compactMap { Double($0) }; lock.lock()
    if only { places = [:] }; if n.count == 4 { places[w[0]] = CGRect(x: n[0], y: n[1], width: n[2], height: n[3]) }; last = [:]; lock.unlock()
  }
  func stream(_ s: SCStream, didOutputSampleBuffer b: CMSampleBuffer, of type: SCStreamOutputType) {
    guard let p = CMSampleBufferGetImageBuffer(b) else { return }
    let at = CMSampleBufferGetPresentationTimeStamp(b).seconds
    lock.lock(); let all = places; lock.unlock()
    guard !all.isEmpty, CVPixelBufferLockBaseAddress(p, .readOnly) == kCVReturnSuccess else { return }
    defer { CVPixelBufferUnlockBaseAddress(p, .readOnly) }
    let base = CVPixelBufferGetBaseAddress(p)!.assumingMemoryBound(to: UInt8.self), row = CVPixelBufferGetBytesPerRow(p), wide = CVPixelBufferGetWidth(p), high = CVPixelBufferGetHeight(p)
    for (name, r) in all.sorted(by: { $0.key < $1.key }) {
      var sum = [0, 0, 0], n = 0
      for y in max(0, Int(r.minY))..<min(high, max(Int(r.minY) + 1, Int(r.maxY))) { for x in max(0, Int(r.minX))..<min(wide, max(Int(r.minX) + 1, Int(r.maxX))) { let q = y * row + x * 4; for k in 0..<3 { sum[k] += Int(base[q + 2 - k]) }; n += 1 } }
      guard n > 0 else { continue }
      let now = sum.map { ($0 + n / 2) / n }
      lock.lock(); let was = last[name]; if was == nil || zip(was!, now).contains(where: { abs($0 - $1) > 1 }) { last[name] = now; lock.unlock(); act("look \(name) \(now[0]) \(now[1]) \(now[2]) at \(at)") } else { lock.unlock() }
    }
  }
}

final class Bar: NSObject, NSToolbarDelegate {
  let menus = Menus()
  let ids = ["one", "two", "three", "off", "alone", "both", "tinted"].map { NSToolbarItem.Identifier($0) }
  func toolbarDefaultItemIdentifiers(_ t: NSToolbar) -> [NSToolbarItem.Identifier] { [ids[0], ids[1], ids[2], .space, ids[3], .flexibleSpace, ids[5], .space, ids[6], .space, ids[4]] }
  func toolbarAllowedItemIdentifiers(_ t: NSToolbar) -> [NSToolbarItem.Identifier] { toolbarDefaultItemIdentifiers(t) }
  func toolbar(_ t: NSToolbar, itemForItemIdentifier id: NSToolbarItem.Identifier, willBeInsertedIntoToolbar f: Bool) -> NSToolbarItem? {
    let i: NSToolbarItem
    if id.rawValue == "both" { let m = NSMenuToolbarItem(itemIdentifier: id); m.menu = menus.make("both", ["First", "Second"]); m.showsIndicator = false; i = m } else { i = NSToolbarItem(itemIdentifier: id) }
    if id.rawValue == "tinted" { i.style = .prominent }
    i.label = id.rawValue; i.toolTip = "Tooltip of \(id.rawValue)"; i.isBordered = true; i.autovalidates = false; i.isEnabled = id.rawValue != "off"
    i.image = NSImage(systemSymbolName: ["one": "star", "two": "bell", "three": "tray", "off": "lock", "alone": "square.and.arrow.up", "both": "plus", "tinted": "checkmark"][id.rawValue]!, accessibilityDescription: "bar " + id.rawValue); i.target = self; i.action = #selector(go(_:)); return i }
  @objc func go(_ i: NSToolbarItem) { act("bar \(i.itemIdentifier.rawValue)") }
}

final class Delegate: NSObject, NSApplicationDelegate {
  var window: Win!, other: Win?; let main = Main(), bar = Bar(), look = Look()
  func applicationDidFinishLaunching(_ n: Notification) {
    let screen = NSScreen.screens[0].visibleFrame, size = NSSize(width: 960, height: 650)
    window = Win(contentRect: NSRect(x: screen.minX + 30, y: screen.maxY - 90 - size.height, width: size.width, height: size.height), styleMask: [.titled, .closable], backing: .buffered, defer: false)
    window.title = "A test of ours"; window.appearance = NSAppearance(named: .aqua); window.contentViewController = main; window.setContentSize(size)
    let t = NSToolbar(identifier: "hands"); t.delegate = bar; t.displayMode = .iconOnly; window.toolbar = t; window.toolbarStyle = .unified; window.layoutIfNeeded(); window.isMovable = false
    if behind { window.level = NSWindow.Level(rawValue: -1); window.orderBack(nil) } else { window.level = .floating; window.orderFrontRegardless(); window.makeKey(); NSApp.activate() }
    NotificationCenter.default.addObserver(forName: NSWindow.didBecomeKeyNotification, object: nil, queue: nil) { n in act("in front: \((n.object as? NSWindow)?.title ?? "")") }
    Task { [self] in do { try await look.start(window) } catch { act("cannot look: \(error.localizedDescription)") } }
    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [self] in
      let f = window.frame, high = NSScreen.screens[0].frame.height
      print("ready \(f.minX) \(high - f.maxY) \(f.width) \(f.height) \(window.windowNumber)"); fflush(stdout)
    }
    Thread.detachNewThread { [self] in while let line = readLine() { DispatchQueue.main.async { MainActor.assumeIsolated { self.order(line) } } }; DispatchQueue.main.async { exit(0) } }
  }
  func order(_ line: String) {
    let w = line.split(separator: " ", maxSplits: 1).map(String.init)
    switch w[0] {
    case "say": act("-- " + (w.last ?? ""))
    case "who": main.who()
    case "tidy": main.tidy()
    case "focus": window.makeFirstResponder(w[1] == "table" ? main.rows.table : w[1] == "nothing" ? nil : main.named[w[1]]); main.who()
    case "choose": main.rows.table.selectRowIndexes(IndexSet(w[1].split(separator: ",").compactMap { Int($0) }), byExtendingSelection: false)
    case "watch": look.watch(w.count > 1 ? w[1] : "", only: true)
    case "also": look.watch(w[1], only: false)
    case "caret": let n = w[1].split(separator: ",").compactMap { Int($0) }; main.field.currentEditor()?.selectedRange = NSRange(location: n[0], length: n[1]); main.who()
    case "light", "dark": for x in [window, other] { x?.appearance = NSAppearance(named: w[0] == "dark" ? .darkAqua : .aqua) }
    case "second":
      guard !behind else { return }
      if other == nil {
        let o = Win(contentRect: NSRect(x: window.frame.minX + 620, y: window.frame.minY + 20, width: 300, height: 150), styleMask: [.titled], backing: .buffered, defer: false)
        o.title = "Another"; o.level = window.level; o.isReleasedWhenClosed = false; o.appearance = window.appearance
        let f = NSTextField(string: "Elsewhere"); f.frame = NSRect(x: 20, y: 60, width: 200, height: 22); o.contentView!.addSubview(f); o.initialFirstResponder = f; other = o
      }
      other!.makeKeyAndOrderFront(nil)
    case "main": guard !behind else { return }; window.makeKeyAndOrderFront(nil); main.who()
    case "away": other?.orderOut(nil); if !behind { window.makeKey() }
    case "one": let a = NSAlert(); a.messageText = "It is done."; a.addButton(withTitle: w.count > 1 ? w[1] : "OK"); act("alert shown"); a.beginSheetModal(for: window) { r in act("alert ends \(r.rawValue)") }
    case "end": exit(0)
    default: break
    }
  }
}

let app = KeyApp.shared, delegate = Delegate()
app.delegate = delegate
app.setActivationPolicy(behind ? .accessory : .regular)
app.run()
