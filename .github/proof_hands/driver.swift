import AppKit
import ApplicationServices

// Moves the pointer and presses the keys over our own test window, by CGEvent, and writes down when. Only for GitHub's Mac: it takes the
// mouse and the keyboard. Before every step it asks whether the window under the pointer is ours, and it stops at once when it is not, when
// another mouse or keyboard says anything, or when the time is up.
// The parts search, ask, rows, pages, moves and looks have a second window, with SwiftUI's controls.
// driver <menus|menukeys|over|one|bar|lists|drags|front|ring|behind|search|ask|rows|pages|moves|looks> <folder> [rehearse]
// A rehearsal goes through the same steps with the window behind all others and posts nothing: no pointer, no key. It asks at every place
// what of ours is there, and says how long the part takes.

let args = CommandLine.arguments, run = args[1], out = URL(fileURLWithPath: args[2]), rehearsing = args.count > 3
let limit = 170.0, seconds = ["search", "ask", "rows", "pages", "moves", "looks"].contains(run), home = seconds ? "Parts" : "Hands"
func now() -> Double { ProcessInfo.processInfo.systemUptime }
let began = now()

final class Window {
  let task = Process(), inp = Pipe(), outp = Pipe()
  var said: [String] = [], lock = NSLock()
  var frame = CGRect.zero, number = 0
  init(behind: Bool) throws {
    task.executableURL = URL(fileURLWithPath: args[0]).deletingLastPathComponent().appendingPathComponent("\(home).app/Contents/MacOS/\(home)")
    task.arguments = (behind ? ["--behind"] : []) + ["--out", out.path]
    task.standardInput = inp; task.standardOutput = outp
    outp.fileHandleForReading.readabilityHandler = { [self] h in
      let s = String(data: h.availableData, encoding: .utf8) ?? ""
      lock.lock(); said += s.split(separator: "\n").map(String.init); lock.unlock()
    }
    try task.run()
  }
  func tell(_ s: String) { note("tell \(s)"); try? inp.fileHandleForWriting.write(contentsOf: (s + "\n").data(using: .utf8)!) }
  func hear(_ word: String, within: Double) -> String? {
    let till = now() + within
    while now() < till && task.isRunning {
      lock.lock(); let s = said.first { $0.hasPrefix(word) }; if s != nil { said.removeAll { $0.hasPrefix(word) } }; lock.unlock()
      if let s { return s }
      usleep(5000)
    }
    return nil
  }
}

FileManager.default.createFile(atPath: out.appendingPathComponent("events.txt").path, contents: nil)
let book = try! FileHandle(forWritingTo: out.appendingPathComponent("events.txt")), bookLock = NSLock()
func note(_ s: String) { bookLock.lock(); book.write("\(now()) \(s)\n".data(using: .utf8)!); bookLock.unlock() }

var win: Window!
let source = CGEventSource(stateID: .privateState)!
var moved = 0.0, at = CGPoint.zero, held = false, start = CGPoint.zero, front: NSRunningApplication?

// The mouse and the keyboard themselves, not what we post: the state of the hardware counts only that.
let watched: [CGEventType] = [.mouseMoved, .leftMouseDragged, .leftMouseDown, .rightMouseDown, .scrollWheel, .keyDown]
func hands() -> [UInt32] { watched.map { CGEventSource.counterForEventType(.hidSystemState, eventType: $0) } }
var before = hands(), counts = true, astray = 0

func stop(_ why: String, _ code: Int32) -> Never {
  note("stop \(why)")
  if held { post(.leftMouseUp, at); held = false }
  if win != nil, win.task.isRunning { win.tell("end"); let t = now(); while win.task.isRunning && now() - t < 4 { usleep(20000) }; if win.task.isRunning { win.task.terminate() } }
  if !rehearsing && start != .zero { CGWarpMouseCursorPosition(start); front?.activate() }
  print(why); exit(code)
}
func look() {
  if now() - began > limit { stop("time is up", 6) }
  if !win.task.isRunning { stop("the window is gone", 7) }
  if rehearsing { return }
  let h = hands(), p = CGEvent(source: nil)!.location
  astray = start != .zero && hypot(p.x - at.x, p.y - at.y) > 3 && now() - moved > 1.5 ? astray + 1 : 0
  // A busy Mac brings the pointer late (.13 s seen); the user's own hand is known by the hardware's counts below.
  if astray > 4 { stop("the pointer is not where it was left: \(p), not \(at)", counts ? 3 : 5) }
  if counts, zip(h, before).enumerated().contains(where: { $0.offset < 2 ? $0.element.0 &- $0.element.1 > 5 : $0.element.0 != $0.element.1 }) { stop("the user's hand: \(zip(watched, zip(before, h)).map { "\($0.0.rawValue):\($0.1.0)>\($0.1.1)" })", 5) }
}
func wait(_ s: Double) { let till = now() + s; while now() < till { look(); usleep(UInt32(min(4000, max(100, (till - now()) * 1e6)))) } }

func post(_ t: CGEventType, _ p: CGPoint, clicks: Int64 = 1, right: Bool = false) {
  if rehearsing { at = p; moved = now(); return }
  let e = CGEvent(mouseEventSource: source, mouseType: t, mouseCursorPosition: p, mouseButton: right ? .right : .left)!
  if t != .mouseMoved { e.setIntegerValueField(.mouseEventClickState, value: clicks) }
  at = p; moved = now(); e.post(tap: .cgSessionEventTap)
}
func log(_ what: String) { note("\(what) \(at.x - win.frame.minX) \(at.y - win.frame.minY)") }

/// Whose window a click there would reach.
func owner(_ p: CGPoint) -> pid_t {
  let high = NSScreen.screens[0].frame.height, n = NSWindow.windowNumber(at: NSPoint(x: p.x, y: high - p.y), belowWindowWithWindowNumber: 0)
  let l = CGWindowListCopyWindowInfo([.optionIncludingWindow], CGWindowID(n)) as? [[String: Any]]
  return (l?.first?[kCGWindowOwnerPID as String] as? NSNumber)?.int32Value ?? 0
}
func ours(_ p: CGPoint) { if rehearsing { there(p); return }; let o = owner(p); if o != win.task.processIdentifier { stop("something else is there: \(NSRunningApplication(processIdentifier: o)?.localizedName ?? "\(o)") at \(p)", 3) } }

/// What of our window is at a place, said in a rehearsal.
func there(_ p: CGPoint) {
  var e: AXUIElement?, v: CFTypeRef?, q = CGPoint.zero, s = CGSize.zero
  let a = AXUIElementCreateApplication(win.task.processIdentifier)
  guard win.frame.contains(p), AXUIElementCopyElementAtPosition(a, Float(p.x), Float(p.y), &e) == .success, let e else { print("  NOTHING at", p.x - win.frame.minX, p.y - win.frame.minY); return }
  func one(_ k: String) -> CFTypeRef? { v = nil; return AXUIElementCopyAttributeValue(e, k as CFString, &v) == .success ? v : nil }
  if let x = one(kAXPositionAttribute) { AXValueGetValue(x as! AXValue, .cgPoint, &q) }
  if let x = one(kAXSizeAttribute) { AXValueGetValue(x as! AXValue, .cgSize, &s) }
  print("  press at", Int(p.x - win.frame.minX), Int(p.y - win.frame.minY), "is on", one(kAXRoleAttribute) as? String ?? "?", one("AXIdentifier") as? String ?? "", one(kAXTitleAttribute) as? String ?? "", Int(q.x - win.frame.minX), Int(q.y - win.frame.minY), Int(s.width), Int(s.height))
}

// Where things are, from the accessibility tree's public frames.
struct Thing { let id: String, words: String, role: String, sub: String, r: CGRect }
func things() -> [Thing] {
  let a = AXUIElementCreateApplication(win.task.processIdentifier); AXUIElementSetMessagingTimeout(a, 1)
  var all: [Thing] = []
  func value(_ e: AXUIElement, _ k: String) -> CFTypeRef? { var v: CFTypeRef?; return AXUIElementCopyAttributeValue(e, k as CFString, &v) == .success ? v : nil }
  func walk(_ e: AXUIElement, _ deep: Int) {
    var p = CGPoint.zero, s = CGSize.zero
    if let v = value(e, kAXPositionAttribute) { AXValueGetValue(v as! AXValue, .cgPoint, &p) }
    if let v = value(e, kAXSizeAttribute) { AXValueGetValue(v as! AXValue, .cgSize, &s) }
    let words = [kAXTitleAttribute, kAXDescriptionAttribute, kAXValueAttribute].compactMap { value(e, $0) as? String }.filter { !$0.isEmpty }.joined(separator: "|")
    all.append(Thing(id: value(e, "AXIdentifier") as? String ?? "", words: words, role: value(e, kAXRoleAttribute) as? String ?? "", sub: value(e, kAXSubroleAttribute) as? String ?? "", r: CGRect(origin: p, size: s)))
    guard deep < 14 else { return }
    for c in value(e, kAXChildrenAttribute) as? [AXUIElement] ?? [] { if value(c, kAXRoleAttribute) as? String != "AXMenuBar" { walk(c, deep + 1) } }
  }
  walk(a, 0)
  return all
}
var known: [Thing] = []
func find(_ name: String) -> CGRect? {
  func one() -> CGRect? {
    let l = known.filter { $0.r.width > 0 }
    return (l.first { $0.id == name } ?? l.first { $0.words.split(separator: "|").contains(Substring(name)) })?.r
  }
  if let r = one() { return r }
  known = things()
  let r = one(); if r == nil { note("missing \(name)"); if rehearsing { print("  MISSING", name) } }; return r
}

/// The heading of a column: the column itself has the same name and is as high as the whole list.
func heading(_ name: String) -> CGRect? {
  fresh(); known = things()
  let r = known.first { $0.role == "AXButton" && $0.r.width > 0 && $0.words.split(separator: "|").contains(Substring(name)) }?.r
  if r == nil { note("missing heading \(name)"); if rehearsing { print("  MISSING heading", name) } }; return r
}

func jump(_ p: CGPoint) { look(); post(.mouseMoved, p) }
func glide(_ to: CGPoint, _ time: Double) {
  let from = at, n = max(1, Int(time * 120)), t0 = now()
  for i in 1...n {
    let k = Double(i) / Double(n), p = CGPoint(x: from.x + (to.x - from.x) * k, y: from.y + (to.y - from.y) * k)
    while now() < t0 + time * k { usleep(300) }
    post(held ? .leftMouseDragged : .mouseMoved, p); if held { log("drag") }
  }
  look()
}
func down(_ clicks: Int64 = 1) { ours(at); held = true; log("down"); post(.leftMouseDown, at, clicks: clicks) }
func up(_ clicks: Int64 = 1) { log("up"); post(.leftMouseUp, at, clicks: clicks); held = false }
func key(_ code: CGKeyCode, _ flags: CGEventFlags = [], hold: Double = 0.05) {
  look(); if rehearsing { wait(hold); return }
  guard frontIsOurs() else { stop("another app has the keyboard", 3) }
  for d in [true, false] {
    let e = CGEvent(keyboardEventSource: source, virtualKey: code, keyDown: d)!; e.flags = flags
    note("key \(code) \(flags.rawValue) \(d ? "down" : "up")"); e.post(tap: .cgSessionEventTap); if d { wait(hold) }
  }
}
func type(_ s: String) { if rehearsing { return }
  // As on an American keyboard.
  let codes: [String: CGKeyCode] = ["b": 11, "d": 2, "e": 14, "p": 35, "s": 1]
  if let k = codes[s] { key(k); note("typed \(s)"); return }
  for c in s.utf16 { look(); guard frontIsOurs() else { stop("another app has the keyboard", 3) }
  for d in [true, false] { let e = CGEvent(keyboardEventSource: source, virtualKey: 0, keyDown: d)!; var u = c; e.keyboardSetUnicodeString(stringLength: 1, unicodeString: &u); e.post(tap: .cgSessionEventTap); usleep(20000) } } ; note("typed \(s)") }
func frontIsOurs() -> Bool {
  var v: CFTypeRef?
  guard AXUIElementCopyAttributeValue(AXUIElementCreateSystemWide(), kAXFocusedApplicationAttribute as CFString, &v) == .success else { return false }
  var p: pid_t = 0; AXUIElementGetPid(v as! AXUIElement, &p); return p == win.task.processIdentifier
}

func spot(_ r: CGRect, _ across: Double = 0.5, _ along: Double = 0.5) -> CGPoint { CGPoint(x: r.minX + r.width * across, y: r.minY + r.height * along) }
var quiet: CGPoint { seconds ? CGPoint(x: win.frame.maxX - 30, y: win.frame.maxY - 12) : CGPoint(x: win.frame.minX + 330, y: win.frame.minY + 640) }

/// In, held, let go, out: each long enough to come to rest.
func press(_ name: String, _ across: Double = 0.5, _ along: Double = 0.5, held time: Double = 0.55, hoverOnly: Bool = false) {
  guard let r = find(name) else { return }
  let p = spot(r, across, along), edge = CGPoint(x: p.x, y: r.maxY + 9)
  note("step press \(name) \(r.minX - win.frame.minX) \(r.minY - win.frame.minY) \(r.width) \(r.height)")
  jump(edge); wait(0.2); glide(p, 0.05); log("in"); wait(0.45)
  if !hoverOnly { down(); wait(time); up(); wait(0.5) }
  glide(edge, 0.05); log("out"); wait(0.4)
}
func click(_ name: String, _ across: Double = 0.5, _ along: Double = 0.5, count: Int = 1, after: Double = 0.7) {
  guard let r = find(name) else { return }
  note("step click \(name) \(r.minX - win.frame.minX) \(r.minY - win.frame.minY) \(r.width) \(r.height)")
  jump(spot(r, across, along)); wait(0.35)
  for i in 1...count { down(Int64(i)); wait(0.08); up(Int64(i)); wait(0.08) }
  wait(after)
}
func rightClick(_ name: String, _ across: Double = 0.5, _ along: Double = 0.5) {
  guard let r = find(name) else { return }
  note("step right \(name) \(r.minX - win.frame.minX) \(r.minY - win.frame.minY) \(r.width) \(r.height)")
  jump(spot(r, across, along)); wait(0.3); ours(at)
  log("rightdown"); post(.rightMouseDown, at, right: true); wait(0.1); log("rightup"); post(.rightMouseUp, at, right: true); wait(0.8)
}
/// Held, slowly out past the edge, stayed, back, let go; or let go outside.
func slide(_ name: String, _ way: CGVector, back: Bool) {
  guard let r = find(name) else { return }
  note("step slide \(name) \(r.minX - win.frame.minX) \(r.minY - win.frame.minY) \(r.width) \(r.height)")
  let p = spot(r); jump(p); wait(0.3); down(); wait(0.35)
  glide(CGPoint(x: p.x + way.dx, y: p.y + way.dy), 1.0); wait(0.35)
  if back { glide(p, 0.7); wait(0.3) }
  up(); wait(0.6)
}
func drag(_ name: String, _ from: Double, _ to: Double, _ time: Double) {
  guard let r = find(name) else { return }
  note("step drag \(name) \(r.minX - win.frame.minX) \(r.minY - win.frame.minY) \(r.width) \(r.height)")
  jump(spot(r, from)); wait(0.3); down(); wait(0.35); glide(spot(r, to), time); wait(0.35); up(); wait(0.6)
}
func rest() { jump(quiet); wait(0.3) }

func both(_ f: (String) -> Void) { for mode in ["light", "dark"] { win.tell(mode); rest(); wait(0.5); f(mode) } }

/// What came over the window since [before]: the largest thing of ours that was not there.
func opened(_ before: [Thing]) -> CGRect? {
  let old = Set(before.map { "\($0.role) \($0.r)" })
  let new = things().filter { !old.contains("\($0.role) \($0.r)") && $0.r.width > 60 && $0.r.height > 60 }
  for t in new.prefix(40) { note("new \(t.role) \(t.id) \(t.r.minX - win.frame.minX) \(t.r.minY - win.frame.minY) \(t.r.width) \(t.r.height)") }
  return new.max { $0.r.width * $0.r.height < $1.r.width * $1.r.height }?.r
}
/// Over what has opened: rested on, pressed, let go. Nothing where it is not ours.
func into(_ r: CGRect?, _ across: Double = 0.5, _ along: Double = 0.5) {
  guard let r, !rehearsing else { return }
  let p = spot(r, across, along)
  guard owner(p) == win.task.processIdentifier else { note("nothing of ours there"); return }
  glide(p, 0.25); log("in"); wait(0.4); down(); wait(0.4); up(); wait(0.6)
}
func away() { jump(quiet); down(); up(); wait(0.6); win.tell("nopanel"); wait(0.3) }

func say(_ s: String) { note("step \(s)"); if win.task.isRunning { win.tell("say " + s) }; wait(0.05) }
func who() { win.tell("who"); wait(0.08) }
func focus(_ s: String) { win.tell("focus " + s); wait(0.2) }
func fresh() { known = [] }
/// A row of an open menu; in a rehearsal nothing is open, and that is no fault.
func row(_ name: String) -> CGRect? { if rehearsing { return nil }; fresh(); let r = find(name); if r == nil { say("no row " + name) }; return r }
func tap(_ n: Int64 = 1) { for i in 1...n { down(i); wait(0.06); up(i); wait(0.06) } }
func open(_ name: String, _ time: Double = 0.5) { guard let r = find(name) else { return }; jump(spot(r)); wait(0.15); tap(); wait(time) }
func over(_ r: CGRect?, _ time: Double = 0.2) { guard let r else { wait(time); return }; glide(spot(r), time) }
func tidy() { key(53); wait(0.3); win.tell("tidy"); wait(0.35); fresh() }
func local(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: win.frame.minX + x, y: win.frame.maxY - 650 + y) }
/// A click with a key held.
func click(at p: CGPoint, _ flags: CGEventFlags = []) {
  jump(p); wait(0.15); ours(at); if rehearsing { return }
  for t in [CGEventType.leftMouseDown, .leftMouseUp] { let e = CGEvent(mouseEventSource: source, mouseType: t, mouseCursorPosition: p, mouseButton: .left)!; e.flags = flags; e.setIntegerValueField(.mouseEventClickState, value: 1); moved = now(); e.post(tap: .cgSessionEventTap); wait(0.06) }
  wait(0.35)
}
func rightDown() { ours(at); post(.rightMouseDown, at, right: true) }
func rightUp() { post(.rightMouseUp, at, right: true) }
func rightGlide(_ to: CGPoint, _ time: Double) { let from = at, n = max(1, Int(time * 60)); for i in 1...n { let k = Double(i) / Double(n); post(.rightMouseDragged, CGPoint(x: from.x + (to.x - from.x) * k, y: from.y + (to.y - from.y) * k), right: true); wait(time / Double(n)) } }
func wheel(_ y: Int32) { if rehearsing { return }; let e = CGEvent(scrollWheelEvent2Source: source, units: .pixel, wheelCount: 1, wheel1: y, wheel2: 0, wheel3: 0)!; e.post(tap: .cgSessionEventTap); wait(0.2) }

/// Menus by the mouse.
func menus() {
  let other = find("other"), own = find("pull"), area = find("area")
  say("the keyboard in a field; click opens it, a row is clicked"); focus("field"); open("popup"); over(row("Bananas")); wait(0.2); tap(); wait(0.5); who()
  say("pressed, dragged to a row, let go"); if let r = find("popup") { jump(spot(r)); wait(0.15); down(); wait(0.6); over(row("Dates"), 0.3); wait(0.2); up(); wait(0.5) }; tidy()
  say("pressed, dragged off, let go"); if let r = find("popup") { jump(spot(r)); wait(0.15); down(); wait(0.5); glide(quiet, 0.3); wait(0.2); up(); wait(0.5) }; tidy()
  say("open, a click on another button"); open("popup"); if let other { jump(spot(other)); wait(0.2); tap(); wait(0.5) }; tidy()
  say("open, a click on its own button"); open("pull"); if let own { jump(spot(own, 0.5, 0.2)); wait(0.2); tap(); wait(0.6) }; tidy()
  say("a row that is off is clicked"); open("popup"); over(row("Cherries")); wait(0.2); tap(); wait(0.5); tidy()
  say("how long a submenu waits"); open("pull"); over(row("Export"), 0.1); wait(1.0)
  say("slanting over the next row to the submenu"); over(row("Another"), 0.35); wait(0.3); tap(); wait(0.5); tidy()
  say("right click, let go, a row is clicked"); if let area { jump(spot(area)); wait(0.15); rightDown(); wait(0.08); rightUp(); wait(0.5); over(row("Copy")); wait(0.2); tap(); wait(0.5) }; tidy()
  say("right button held, dragged to a row, let go"); if let area { jump(spot(area)); wait(0.15); rightDown(); wait(0.5); let r = row("Delete"); rightGlide(r.map { spot($0) } ?? at, 0.3); wait(0.2); rightUp(); wait(0.5) }; tidy()
  say("two quick clicks"); if let r = find("popup") { jump(spot(r)); wait(0.15); tap(2); wait(0.6) }; tidy()
}

/// Menus by the keys.
func menukeys() {
  func press(_ keys: [CGKeyCode], _ gap: Double = 0.22) { for k in keys { note("step key \(k)"); key(k); wait(gap) } }
  say("Space opens; Down, Down, Up"); focus("popup"); press([49], 0.5); press([125, 125, 126])
  say("Down past the last row"); press([125, 125, 125, 125, 125, 125, 125]); say("Home"); press([115]); say("End"); press([119]); say("Page Up"); press([116]); say("Page Down"); press([121])
  say("letters: b, b, d"); for l in ["b", "b", "d"] { type(l); wait(l == "d" ? 0.4 : 1.1) }
  say("Return"); press([36], 0.5); tidy()
  say("Right into a submenu, Down, Left, Right, then Escape"); focus("pull"); press([49], 0.5); type("e"); wait(0.4); press([124, 125, 123, 124], 0.35); say("Escape in the submenu"); press([53], 0.5); say("Escape again"); press([53], 0.4); tidy()
  say("Command-Period"); focus("popup"); press([49], 0.5); key(47, .maskCommand); wait(0.5); tidy()
  say("Tab in a menu"); focus("popup"); press([49], 0.5); press([48], 0.4); tidy()
  say("Return on a closed one"); focus("popup"); press([36], 0.5); tidy(); say("Down on a closed one"); focus("popup"); press([125], 0.5); tidy()
  say("Space chooses a row"); focus("popup"); press([49], 0.5); press([125]); press([49], 0.5); tidy()
  say("combo box: Down twice, Return"); focus("combo"); press([125], 0.5); who(); press([125], 0.4); who(); press([36], 0.5); who(); say("combo box: Return once more"); press([36], 0.4); who(); tidy()
  say("combo box: b typed, Down, Return"); focus("combo"); type("b"); wait(0.3); press([125, 125], 0.4); who(); press([36], 0.5); who(); tidy()
  say("a letter on a closed one, then Down, then Return"); focus("popup"); who(); type("b"); wait(0.7); who(); press([125], 0.5); who(); press([36], 0.6); who(); tidy()
}

/// A sheet, an alert and a popover by the keys, and a click beside them.
func overs() {
  for (i, id) in ["sheet", "sheet without cancel", "alert", "alert without cancel"].enumerated() {
    for (word, k, f) in [("Escape", CGKeyCode(53), CGEventFlags()), ("Command-Period", 47, .maskCommand), ("Return", 36, [])] {
      say("\(id): \(word)"); focus("field"); open(id, 0.7); who()
      if word == "Escape", i != 3 { for _ in 0..<2 { key(48); wait(0.12); who() } }
      key(k, f); wait(0.6); who(); win.tell("tidy"); wait(0.4)
    }
  }
  say("sheet: a click on a button behind it"); open("sheet", 0.7); if let r = find("other") { click(at: spot(r)) }; win.tell("tidy"); wait(0.4)
  for (word, f) in [("Escape", { key(53) }), ("Command-Period", { key(47, .maskCommand) }), ("a click on another button", { if let r = find("other") { click(at: spot(r)) } }), ("a click in a field", { if let r = find("second") { click(at: spot(r)) } })] as [(String, () -> Void)] {
    for id in ["popover", "semitransient"] { say("\(id): \(word)"); focus("field"); open(id, 0.6); who(); f(); wait(0.5); who(); win.tell("tidy"); wait(0.3) }
  }
}

/// An alert with one answer alone.
func one() {
  for title in ["OK", "Understood"] { for (word, k, f) in [("Escape", CGKeyCode(53), CGEventFlags()), ("Command-Period", 47, .maskCommand), ("Return", 36, [])] { say("one answer, \(title): \(word)"); win.tell("one " + title); wait(0.9); key(k, f); wait(0.6); win.tell("tidy"); wait(0.5) } }
}

/// The buttons of a bar: rested on, gone between, held, one that is off.
func bar() {
  // The bar's buttons come a moment after the window.
  for _ in 0..<10 { known = things(); if known.contains(where: { $0.id == "bar one" || $0.words.contains("one") }) { break }; wait(0.3) }
  if rehearsing { print("  bar:", known.map { "\($0.role) \($0.id) \($0.words)" }.joined(separator: "; ").prefix(1500)) }
  let all = ["one", "two", "three", "off", "alone"].compactMap { n in find(n) ?? find("bar " + n) }
  guard let first = all.first else { say("no bar"); return }
  jump(CGPoint(x: first.midX, y: first.maxY + 60)); wait(0.3)
  say("rested on until its tooltip comes"); glide(spot(first), 0.2); wait(2.4); say("on to its neighbours"); for r in all.dropFirst() { glide(spot(r), 0.15); wait(0.7) }
  say("held for two seconds"); jump(spot(all[min(1, all.count - 1)])); wait(0.4); down(); wait(2.0); up(); wait(0.5)
  say("held and dragged to its neighbour"); jump(spot(first)); wait(0.3); down(); wait(0.3); glide(spot(all[min(1, all.count - 1)]), 0.3); wait(0.4); up(); wait(0.5)
  say("quickly over all"); jump(CGPoint(x: first.minX - 20, y: first.midY)); wait(0.3); glide(CGPoint(x: (all.last ?? first).maxX, y: first.midY), 0.5); wait(0.5)
  say("the one that is off, pressed"); if all.count > 3 { jump(spot(all[3])); wait(0.3); tap(); wait(0.4) }
  for (id, x) in [("page swiftui", 620.0), ("page text", 745.0), ("page plain", 870.0)] {
    say("\(id): Down twice, Up, Space, Shift-Space, Page Down, Command-Down, Home"); if id == "page swiftui" { click(at: local(x, 520)) } else { focus(id) }; who()
    for (k, f) in [(125, []), (125, []), (126, []), (49, []), (49, .maskShift), (121, []), (125, .maskCommand), (115, [])] as [(CGKeyCode, CGEventFlags)] { note("step key \(k) \(f.rawValue)"); key(k, f); wait(0.28) }
  }
}

/// A list by the mouse and the keys.
func lists() {
  func at(_ name: String) -> CGPoint? { find(name).map { CGPoint(x: $0.minX + 30, y: $0.midY) } }
  func keys(_ k: CGKeyCode, _ f: CGEventFlags = []) { note("step key \(k) \(f.rawValue)"); key(k, f); wait(0.2) }
  say("click, Command-click, Shift-click"); if let p = at("Bridge") { click(at: p) }; if let p = at("Signs") { click(at: p, .maskCommand) }; if let p = at("Poster") { click(at: p, .maskShift) }
  say("Down, Shift-Down twice, Shift-Up"); keys(125); keys(125, .maskShift); keys(125, .maskShift); keys(126, .maskShift)
  say("Home, End, Page Down, Page Up"); keys(115); keys(119); keys(121); keys(116); say("Option-Up, Option-Down"); keys(126, .maskAlternate); keys(125, .maskAlternate); keys(126, .maskAlternate)
  say("letters: p, then s"); type("p"); wait(1.1); type("s"); wait(0.5)
  say("right click on a row that isn't chosen"); win.tell("choose 1"); wait(0.2); if let p = at("Ferns") { jump(p); wait(0.2); rightDown(); wait(0.1); rightUp(); wait(0.7); key(53); wait(0.3) }
  say("right click on a chosen one of two"); win.tell("choose 1,2"); wait(0.2); if let p = at("Meadow") { jump(p); wait(0.2); rightDown(); wait(0.1); rightUp(); wait(0.7); key(53); wait(0.3) }
  say("a row dragged down and dropped"); if let a = at("Trail"), let b = at("Ferns") { jump(a); wait(0.2); down(); wait(0.3); glide(CGPoint(x: b.x, y: b.y + 11), 0.6); wait(0.5); up(); wait(0.8) }
  say("a row dragged, Escape, let go"); if let a = at("Bridge"), let b = at("Ferns") { jump(a); wait(0.2); down(); wait(0.3); glide(b, 0.5); wait(0.3); key(53); wait(0.5); up(); wait(0.5) }
  say("double click"); if let p = at("Meadow") { jump(p); wait(0.2); tap(2); wait(0.5) }
  say("a heading clicked twice"); if let r = heading("Name") { jump(spot(r, 0.3)); wait(0.2); tap(); wait(0.6); tap(); wait(0.6)
    say("a column made wider"); jump(CGPoint(x: r.maxX, y: r.midY)); wait(0.4); down(); wait(0.2); glide(CGPoint(x: r.maxX + 40, y: r.midY), 0.4); wait(0.2); up(); wait(0.4); fresh() }
  say("a column dragged past its neighbour"); if let r = heading("Name") { jump(spot(r, 0.4)); wait(0.2); down(); wait(0.3); glide(CGPoint(x: r.midX + 190, y: r.midY), 0.6); wait(0.3); up(); wait(0.6) }
}

/// What is dragged: Escape on the way, scroll bars, a divider, check boxes.
func drags() {
  if let r = find("slider") { say("slider dragged, Escape, dragged on, let go"); jump(spot(r, 0.4)); wait(0.2); down(); wait(0.2); glide(spot(r, 0.7), 0.4); key(53); wait(0.4); glide(spot(r, 0.8), 0.2); up(); wait(0.4)
    say("slider: a click on its line"); jump(spot(r, 0.2)); wait(0.2); tap(); wait(0.4); say("the wheel over it"); wheel(-40); wheel(40) }
  if let r = find("segments") { say("segments pressed, dragged to the third, Escape, let go"); jump(spot(r, 0.35)); wait(0.2); down(); wait(0.2); glide(spot(r, 0.62), 0.3); key(53); wait(0.3); up(); wait(0.4) }
  if let a = find("check a"), let b = find("check c") { say("pressed on the first check box, dragged to the third"); jump(spot(a, 0.15)); wait(0.2); down(); wait(0.2); glide(spot(b, 0.15), 0.4); wait(0.2); up(); wait(0.4) }
  if let s = find("switch") {
    say("switch: a click"); click(at: spot(s, 0.5)); wait(0.6)
    for (n, x, y) in [("100 below", 0.0, 100.0), ("20 below", 0, 20), ("22 below", 0, 22), ("24 below", 0, 24), ("26 below", 0, 26), ("28 below", 0, 28), ("20 above", 0, -20), ("24 above", 0, -24), ("28 above", 0, -28), ("40 to the left", -40, 0), ("150 to the right", 150, 0)] { say("switch: pressed, let go \(n)"); let p = spot(s, 0.3); jump(p); wait(0.2); down(); wait(0.3); glide(CGPoint(x: p.x + x, y: p.y + y), 0.3); wait(0.2); up(); wait(0.6) }
    say("switch: dragged across and let go on it"); jump(spot(s, 0.3)); wait(0.2); down(); wait(0.2); glide(spot(s, 0.75), 0.3); up(); wait(0.6)
  }
  say("scroll bar: its knob dragged"); let knob = local(923, 70); jump(knob); wait(0.4); down(); wait(0.2); glide(CGPoint(x: knob.x, y: knob.y + 90), 0.4); wait(0.2); up(); wait(0.4)
  wheel(400); wait(0.4); let low = local(923, 350)
  say("scroll bar: a click below the knob"); jump(low); wait(0.3); tap(); wait(0.6); wheel(400); say("scroll bar: held below the knob"); jump(low); wait(0.2); down(); wait(1.0); up(); wait(0.4)
  say("the wheel over the list"); jump(local(750, 250)); for _ in 0..<6 { wheel(30) }
  if let r = find("split") { let x = r.minX + 180.5; say("divider dragged"); jump(CGPoint(x: x, y: r.midY)); wait(0.4); down(); wait(0.2); glide(CGPoint(x: x + 90, y: r.midY), 0.4); wait(0.2); up(); wait(0.4); say("divider dragged back, Escape on the way"); jump(CGPoint(x: x + 90, y: r.midY)); wait(0.3); down(); wait(0.2); glide(CGPoint(x: x, y: r.midY), 0.4); key(53); wait(0.3); up(); wait(0.4) }
  if let f = find("field") { say("words chosen by a drag, dragged on past the field's end"); jump(spot(f, 0.1)); wait(0.2); down(); wait(0.1); glide(spot(f, 0.45), 0.3); glide(CGPoint(x: f.maxX + 60, y: f.midY + 40), 0.3); wait(0.2); up(); who(); say("Shift-click in it"); click(at: spot(f, 0.2), .maskShift); who() }
}

/// Two fingers on a trackpad, as the system tells an app of them: laid on, moved, lifted, and thrown on where [thrown].
func fingers(_ x: Double, _ y: Double, _ time: Double, thrown: Bool = false) {
  func one(_ dx: Double, _ dy: Double, _ phase: Int64, _ on: Int64) {
    look(); ours(at); if rehearsing { return }
    let e = CGEvent(scrollWheelEvent2Source: source, units: .pixel, wheelCount: 2, wheel1: Int32(dy.rounded()), wheel2: Int32(dx.rounded()), wheel3: 0)!
    e.setIntegerValueField(.scrollWheelEventIsContinuous, value: 1); e.setIntegerValueField(CGEventField(rawValue: 99)!, value: phase); e.setIntegerValueField(CGEventField(rawValue: 123)!, value: on)
    e.post(tap: .cgSessionEventTap); usleep(16000)
  }
  let n = max(2, Int(time * 60)); note("fingers \(x) \(y)")
  one(0, 0, 1, 0); for _ in 0..<n { one(x / Double(n), y / Double(n), 2, 0) }; one(0, 0, 4, 0)
  if thrown { var v = (x / Double(n), y / Double(n)); one(v.0, v.1, 0, 1); for _ in 0..<40 { v = (v.0 * 0.92, v.1 * 0.92); one(v.0, v.1, 0, 2) }; one(0, 0, 0, 3) }
  note("fingers up")
}
/// Where things of the window are now, those that [pick] takes.
func places(_ pick: (Thing) -> Bool) {
  known = things()
  for t in known where t.r.width > 0 && pick(t) { note("place \(t.role) \(t.sub) '\(t.words.prefix(40))' at \(Int(t.r.minX - win.frame.minX)) \(Int(t.r.minY - win.frame.minY)) size \(Int(t.r.width)) \(Int(t.r.height))") }
}

/// SwiftUI's search in a bar.
func searchPart() {
  func field() -> CGRect? { known.first { $0.sub == "AXSearchField" && $0.r.width > 0 }?.r }
  func see() { places { $0.sub == "AXSearchField" || ["All", "Mine"].contains($0.words) || $0.words == "Red" || $0.role == "AXMenuItem" || $0.sub == "AXToolbarButton" } ; who() }
  say("at rest"); wait(0.5); see()
  guard field() != nil || rehearsing else { places { _ in true }; return }
  func into() { if let r = field() { jump(spot(r)); wait(0.2); tap(); wait(0.8) } }
  say("a click on it"); into(); see()
  say("p typed"); type("p"); wait(1); see()
  say("Down, Return"); key(125); wait(0.4); who(); key(36); wait(0.7); see()
  say("Escape"); key(53); wait(0.6); see(); say("Escape again"); key(53); wait(0.6); see()
  say("empty, a click elsewhere"); into(); who(); jump(quiet); wait(0.2); tap(); wait(0.8); see()
  say("a token, Backspace twice"); win.tell("token"); wait(0.5); into(); key(124); wait(0.2); see(); key(51); wait(0.5); see(); key(51); wait(0.5); see(); key(53); wait(0.3); key(53); wait(0.4)
  say("Command-F"); jump(quiet); tap(); wait(0.4); key(3, .maskCommand); wait(0.7); see(); key(53); wait(0.4)
  say("a narrow window"); win.tell("wide 380"); wait(1); win.frame.size.width = 380; see(); places { $0.role == "AXButton" }; say("its search, clicked"); if let r = known.first(where: { $0.role == "AXButton" && $0.words.lowercased().contains("search") })?.r ?? field() { jump(spot(r)); wait(0.2); tap(); wait(0.9) }; see()
}

/// SwiftUI's questions: an action's list, alerts one after the other and over a sheet.
func asks() {
  func close() { win.tell("tidy"); wait(0.7); fresh() }
  func see() { places { $0.role == "AXSheet" || $0.role == "AXPopover" || ($0.role == "AXButton" && $0.r.width > 200) }; who() }
  say("an alert over a sheet: Escape, then Escape again"); open("sheet", 1); fresh(); open("alert here", 1); see(); key(53); wait(0.8); who(); key(53); wait(0.8); see(); close()
  say("another window comes while it asks"); open("ask", 0.9); win.tell("second"); wait(0.8); known = things(); see(); win.tell("main"); wait(0.8); see(); key(53); wait(0.6); close()
  say("ask: the arrows, then Return"); open("ask", 0.9); key(125); wait(0.2); key(125); wait(0.2); key(36); wait(0.7); close()
  say("ask: Tab, Tab, Space"); open("ask", 0.9); key(48); wait(0.2); key(48); wait(0.2); key(49); wait(0.7); close()
  say("ask: pressed on one answer, let go on the next"); open("ask", 0.9); fresh(); if let a = find("Archive"), let b = find("Delete") { jump(spot(a)); wait(0.2); down(); wait(0.3); glide(spot(b), 0.3); wait(0.2); up(); wait(0.7) }; close()
  say("ask: a right click on an answer"); open("ask", 0.9); fresh(); if let a = find("Archive") { jump(spot(a)); wait(0.2); rightDown(); wait(0.1); rightUp(); wait(0.5) }; close()
}

/// SwiftUI's list under a mouse and two fingers.
func rowsPart() {
  win.tell("page rows"); wait(0.8); fresh()
  func see() { places { $0.role == "AXButton" && !$0.words.isEmpty } }
  func at(_ n: String) { if let r = find(n) { jump(spot(r)); wait(0.3) } }
  say("pressed on a row, let go on another"); at("Apples"); down(); wait(0.3); if let b = find("Dates") { glide(spot(b), 0.4) }; wait(0.2); up(); wait(0.5)
  say("a click on a row"); at("Bananas"); tap(); wait(0.5); who(); say("Delete"); key(51); wait(0.4)
  for way in [-1.0, 1.0] {
    let n = way < 0 ? "the one way" : "the other way"
    for far in [30.0, 60, 90, 130, 180] { say("two fingers \(n), \(Int(far))"); fresh(); at("Berries"); fingers(way * far, 0, 0.35); wait(0.9); see(); at("Figs"); tap(); wait(0.7) }
    say("\(n), 130, then a click on another row"); at("Berries"); fingers(way * 130, 0, 0.35); wait(0.8); at("Figs"); tap(); wait(0.8); see(); who()
    say("\(n), 130, then another row by two fingers"); at("Berries"); fingers(way * 130, 0, 0.35); wait(0.8); at("Dates"); fingers(way * 130, 0, 0.35); wait(0.9); see(); say("the list scrolled"); fingers(0, -80, 0.3); wait(0.8); see(); fingers(0, 200, 0.3); wait(0.6)
    say("\(n), 130, then Escape"); fresh(); at("Berries"); fingers(way * 130, 0, 0.35); wait(0.8); key(53); wait(0.6); see(); at("Figs"); tap(); wait(0.6)
    say("\(n), 800"); fresh(); at("Berries"); fingers(way * 800, 0, 0.6); wait(1); see(); at("Figs"); tap(); wait(0.6)
  }
  say("pulled past the top by two fingers"); fingers(0, 160, 0.5); wait(1); say("a wheel past the top"); wheel(60); wait(0.8); say("thrown down"); fingers(0, -200, 0.2, thrown: true); wait(1.2); say("thrown to the top"); fingers(0, 600, 0.2, thrown: true); wait(1.2)
  for high in [30.0, 18] { say("a row dragged and held \(Int(high)) above the foot"); fresh(); at("Apples"); down(); wait(0.3); glide(CGPoint(x: win.frame.minX + 200, y: win.frame.maxY - high), 0.5); wait(1); key(53); wait(0.4); up(); wait(0.5); fingers(0, 900, 0.3); wait(0.8) }
}

/// SwiftUI's pages, a tip, a switch's words, a link, a calendar under two fingers.
func pagesPart() {
  win.tell("page pages"); wait(1.5); fresh()
  func see(_ n: [String]) { places { t in n.contains { t.words.contains($0) } } }
  say("the tip as it stands"); see(["Add a thing", "Close", "Add"]); say("a click beside it"); click("Beside"); wait(0.5); see(["Add a thing"]); say("a click on the part it points at"); click("Add"); wait(0.5); see(["Add a thing"])
  say("a switch's words"); click("A switch's words", 0.2); say("a box's words"); click("A box's words", 0.6); say("a section's words"); click("A section", 0.6)
  say("a link, rested on, clicked"); fresh(); if let r = known.first(where: { $0.role == "AXLink" })?.r ?? find("our page") { jump(spot(r)); wait(2); tap(); wait(0.6) }; places { $0.role == "AXLink" }
  say("two fingers to the side over a calendar"); known = things(); if let d = known.first(where: { $0.role == "AXDateTimeArea" || $0.sub == "AXCalendar" || $0.role == "AXDateField" })?.r { jump(spot(d)); wait(0.3); places { $0.r.minY >= d.minY && $0.role == "AXStaticText" }; fingers(-200, 0, 0.3); wait(1); places { $0.r.minY >= d.minY && $0.role == "AXStaticText" }; tap(); wait(0.5); for k in [124, 125, 116] as [CGKeyCode] { key(k); wait(0.4) } } else { places { _ in true } }
  say("the colour"); fresh(); if let r = find("Colour") { jump(CGPoint(x: r.maxX + 24, y: r.midY)); wait(0.3); tap(); wait(1.5) }; places { $0.role == "AXWindow" || $0.role == "AXButton" && $0.r.width < 60 }; win.tell("tidy"); wait(0.5); fresh()
  say("a page"); click("Open One"); wait(0.6); fresh(); say("a page further"); click("Deeper"); wait(0.6); fresh(); see(["Back", "Page"]); say("three quick clicks on Back"); if let b = known.first(where: { $0.role == "AXButton" && $0.words.contains("Back") })?.r { jump(spot(b)); wait(0.3); for _ in 0..<3 { tap(); wait(0.05) }; wait(1) } else { places { $0.role == "AXButton" } }
  win.tell("tidy"); wait(0.6); fresh(); say("a page, and a click while it still comes"); if let r = find("Open Two") { jump(spot(r)); wait(0.3); tap(); wait(0.05); tap(); wait(1) }; say("two fingers to the right"); jump(CGPoint(x: win.frame.midX, y: win.frame.midY)); fingers(300, 0, 0.3, thrown: true); wait(1.2)
}

/// Whether every part is there that the steps look for; nothing is moved or pressed.
func check() {
  let names = ["popup", "pull", "other", "field", "second", "combo", "area", "sheet", "alert", "popover", "semitransient", "slider", "stepper", "segments", "check a", "switch", "table"], bar = ["one", "two", "three", "off", "alone"]
  var gone: [String] = []
  for _ in 0..<12 {
    known = things()
    func there(_ n: String) -> Bool { known.contains { $0.r.width > 0 && ($0.id == n || $0.words.split(separator: "|").contains(Substring(n))) } }
    gone = names.filter { !there($0) } + bar.filter { !there($0) && !there("bar " + $0) }
    if gone.isEmpty { return }
    wait(0.5)
  }
  stop(gone.count > 20 ? "no part of the window can be found, as while the screen is locked" : "not found: " + gone.joined(separator: ", "), 4)
}

/// What needs a window in front, and another one of ours beside it.
func inFront() {
  // The bar's buttons come a moment after the window.
  for _ in 0..<8 { known = things(); if known.contains(where: { $0.words.split(separator: "|").contains("both") }) { break }; wait(0.3) }
  func first(_ what: String, _ f: () -> Void) { say("the other window is in front; " + what); win.tell("second"); wait(0.8); f(); wait(0.6); who() }
  first("a click on a button of the page") { click("other") }
  first("a click on a button of the bar") { click("one") }
  first("a click on a row of the list") { click("Meadow") }
  first("a click on the switch") { click("switch") }
  say("a field with three letters chosen, away and back"); win.tell("main"); win.tell("focus field"); win.tell("caret 3,4"); wait(0.3); win.tell("second"); wait(0.8); who(); win.tell("main"); wait(0.5); who()
  say("the same with the caret alone"); win.tell("caret 5,0"); wait(0.3); win.tell("second"); wait(0.8); win.tell("main"); wait(0.5); who(); win.tell("away"); wait(0.3)
  say("Control-Command-Space in a field"); win.tell("focus field"); wait(0.3); key(49, [.maskControl, .maskCommand]); wait(2); who(); key(53); wait(0.8); who()
  if let r = find("both") { for t in [0.08, 0.2, 0.3, 0.4, 0.5, 0.8] { say("a button of the bar with an action and a menu, held \(t)"); jump(spot(r)); wait(0.4); down(); wait(t); up(); wait(0.7); key(53); wait(0.4) } }
  for n in ["popup", "pull", "other", "both", "one"] { say("right click on \(n)"); if let r = find(n) { jump(spot(r)); wait(0.3); rightDown(); wait(0.1); rightUp(); wait(0.7); key(53); wait(0.5) } }
  if let r = find("pull") {
    for i in 1...3 { say("how long a submenu waits, \(i)"); jump(spot(r)); wait(0.2); tap(); wait(0.6); if let e = find("Export"), let n = find("New") { jump(spot(n)); wait(0.5); jump(spot(e)); wait(0.9); jump(spot(n)); wait(0.9) }; key(53); key(53); wait(0.5); fresh() }
    say("pressed on a row, let go outside"); jump(spot(r)); wait(0.2); tap(); wait(0.6); if let e = find("Open") { jump(spot(e)); wait(0.3); down(); wait(0.3); glide(quiet, 0.4); wait(0.2); up(); wait(0.7) }; key(53); wait(0.5); fresh()
    say("two quick clicks on a pull-down button"); jump(spot(r)); wait(0.3); tap(); wait(0.07); tap(); wait(0.9); key(53); wait(0.5)
    say("the wheel over the page while a menu is open"); jump(spot(r)); wait(0.2); tap(); wait(0.6); if let p = find("page text") { jump(spot(p)); wait(0.3); for _ in 0..<4 { wheel(-30) }; wait(0.6) }; key(53); wait(0.5)
  }
  if let r = find("long") {
    say("a long menu: what fits"); let before = things(); jump(spot(r)); wait(0.2); tap(); wait(0.9); let m = opened(before)
    if let m { say("the pointer at its lower edge"); jump(CGPoint(x: m.midX, y: m.midY)); wait(0.3); glide(CGPoint(x: m.midX, y: m.maxY - 5), 0.3); wait(1.6); say("the pointer at its upper edge"); glide(CGPoint(x: m.midX, y: m.minY + 5), 0.3); wait(1.6); say("the wheel over it"); jump(CGPoint(x: m.midX, y: m.midY)); wait(0.3); for _ in 0..<4 { wheel(-30) }; wait(0.5) }
    say("its keys: End, Up, Home, Down"); for k in [119, 126, 115, 125] as [CGKeyCode] { key(k); wait(0.4) }; key(53); wait(0.5)
  }
  say("a context menu, then a click on a button beside it"); if let a = find("area"), let o = find("other") { jump(spot(a)); wait(0.2); rightDown(); wait(0.1); rightUp(); wait(0.7); jump(spot(o)); wait(0.2); tap(); wait(0.8); key(53); wait(0.5) }
}

/// The mark of a row under a right click, and what the keys do in a menu at its ends.
func ring() {
  say("a right click on a row that isn't chosen, and on one that is"); win.tell("choose 1,2"); wait(0.3)
  for has in ["field", "table"] { for n in ["Ferns", "Meadow"] { win.tell("focus " + has); if let c = find(n), let t = find("table") { let y = c.midY - win.frame.minY, x = t.minX - win.frame.minX
    // Line by line across the row's upper edge, and across its leading one.
    win.tell("watch")
    for d in stride(from: -14.0, through: -7, by: 1) { win.tell("also over \(Int(d))|\(x + 30)|\(y + d)|40|1") }
    for d in stride(from: 0.0, through: 14, by: 1) { win.tell("also side \(Int(d))|\(x + d)|\(y - 4)|1|8") }
    wait(0.4); jump(spot(c)); wait(0.2); say("right click on \(n), the \(has) has the keyboard"); rightDown(); wait(0.1); rightUp(); wait(0.8); say("and closed"); key(53); wait(0.6) } } }
  win.tell("watch")
  say("Up past the first row"); focus("popup"); key(49); wait(0.5); key(115); wait(0.3); key(126); wait(0.3); key(126); wait(0.3); key(53); wait(0.5)
  say("Up at once in a menu with no row lit"); focus("pull"); key(49); wait(0.5); key(126); wait(0.4); key(53); wait(0.5)
  say("Tab four times in a menu with parts"); focus("pull"); key(49); wait(0.5); for _ in 0..<4 { key(48); wait(0.3) }; say("Shift-Tab"); key(48, .maskShift); wait(0.3); key(53); wait(0.5)
  if let r = find("long") { for t in [1.0, 2.0, 3.0] { say("a long menu, \(t) s at its lower edge"); let was = things(); jump(spot(r)); wait(0.2); tap(); wait(0.9); if let m = opened(was) { jump(CGPoint(x: m.midX, y: m.maxY - 40)); wait(0.3); jump(CGPoint(x: m.midX, y: m.maxY - 5)); wait(t); jump(CGPoint(x: m.midX, y: m.maxY - 40)); wait(0.4) }; key(53); wait(0.5) } }
  say("bb at once"); focus("popup"); key(49); wait(0.5); key(115); wait(0.3); type("b"); type("b"); wait(0.5); key(53); wait(0.5)
  win.tell("watch")
}

/// What goes grey in a window that isn't in front, and how fast: another window of ours takes its place, and back.
func left() {
  for mode in ["light", "dark"] {
    win.tell(mode); win.tell("choose 2"); win.tell("focus table"); rest(); wait(0.5); win.tell("watch")
    for n in ["glass", "accent", "glass accent", "other", "switch", "slider", "one", "tinted", "popup", "segments", "check a", "Meadow"] {
      guard let r = find(n) else { continue }; let i = r.insetBy(dx: min(8, r.width / 5), dy: r.height / 4)
      win.tell("also \(n)|\(i.minX - win.frame.minX)|\(i.minY - win.frame.minY)|\(i.width)|\(i.height)") }
    if let t = find("table"), let m = find("Meadow") { win.tell("also row|\(t.minX - win.frame.minX + 200)|\(m.midY - win.frame.minY - 5)|60|10") }
    click("switch"); rest(); wait(0.6)
    say("\(mode): the list has the keyboard; the other window comes"); win.tell("second"); wait(1.4); say("\(mode): back"); win.tell("main"); wait(1.4)
    if let f = find("field") {
      say("\(mode): a field has the keyboard"); win.tell("watch ring|\(f.minX - win.frame.minX + 20)|\(f.minY - win.frame.minY - 3)|100|2"); win.tell("also words|\(f.minX - win.frame.minX + 4)|\(f.minY - win.frame.minY + 4)|60|14"); win.tell("focus field"); wait(1.2)
      say("\(mode): the other window comes"); win.tell("second"); wait(1.4); say("\(mode): back"); win.tell("main"); wait(1.4) }
    win.tell("away"); wait(0.3); click("switch")
  }
}

/// Our window films itself meanwhile and keeps numbers alone: how grey it is along the lines at these heights and these distances from its left.
func filmed(_ name: String, _ rows: [Double], _ cols: [Double], _ time: Double = 0.9, _ f: () -> Void) {
  func told(_ l: [Double], _ most: Double) -> String { l.map { String(Int(max(0, min(most - 1, $0)))) }.joined(separator: ",") }
  win.tell("film \(told(rows, win.frame.height))|\(told(cols, win.frame.width))"); wait(0.2); say(name); f(); wait(time); win.tell("film_end \(name)"); wait(0.2)
}
func inWindow(_ r: CGRect) -> CGRect { r.offsetBy(dx: -win.frame.minX, dy: -win.frame.minY) }
func begins() { win.tell("page moves"); wait(0.8); win.tell("settings"); win.tell("films"); wait(1.5); fresh() }

/// How a page, a sheet, a popover and a menu come and go, a click while a sheet still comes, and the system that turns dark meanwhile.
func movesPart() {
  begins()
  filmed("a page set by the app", [520], []) { win.tell("path on") }; filmed("and taken away", [520], []) { win.tell("path") }; fresh()
  filmed("a page by a click on a link", [26, 520], []) { click("Go", after: 0) }; fresh(); filmed("Back by a click", [26, 520], []) { click("Back", after: 0) }; fresh()
  let before = things()
  filmed("a sheet", [120, 200, 300], [450]) { click("Sheet", after: 0) }; _ = opened(before); fresh(); let done = find("Done"); if let done { note("step place Done \(inWindow(done))") }
  filmed("a sheet goes by Escape", [120, 200, 300], [450]) { key(53) }; fresh()
  if let sheet = find("Sheet") {
    let beside = CGPoint(x: win.frame.maxX - 40, y: win.frame.minY + 420)
    say("a click beside a sheet .06 s after it was asked for"); jump(spot(sheet)); wait(0.3); tap(); wait(0.06); jump(beside); tap(); wait(0.9); say("is it there?"); win.tell("settings"); key(53); wait(0.6)
    if let done { say("a click on its button .1 s after it was asked for"); jump(spot(sheet)); wait(0.3); tap(); wait(0.1); jump(spot(done)); tap(); wait(0.9); say("is it there?"); key(53); wait(0.6) }
    fresh()
  }
  if let pop = find("Pop").map(inWindow) {
    filmed("a popover", [pop.midY], [pop.maxX + 60, pop.maxX + 120]) { click("Pop", after: 0) }; fresh()
    filmed("a popover goes by a click beside it", [pop.midY], [pop.maxX + 60, pop.maxX + 120]) { jump(quiet); wait(0.2); down(); up() }; win.tell("tidy"); wait(0.4); fresh()
  }
  if let menu = find("Menu").map(inWindow) {
    filmed("a menu", [menu.maxY + 30], [menu.midX]) { click("Menu", after: 0) }; filmed("a menu goes by Escape", [menu.maxY + 30], [menu.midX]) { key(53) }; fresh()
    filmed("a row of a menu is chosen", [menu.maxY + 30], [menu.midX], 1.2) { click("Menu", after: 0.4); over(row("Second"), 0.1); wait(0.3); tap() }; key(53); wait(0.4); fresh()
  }
  if let glass = find("Glass").map(inWindow) { filmed("a glass button held, and let go", [glass.midY], [glass.midX], 0.4) { press("Glass") } }
  if find("Low") != nil {
    say("a menu from below"); click("Low", after: 0.6)
    for one in things() where one.role == "AXMenuItem" { note("row \(one.words) \(inWindow(one.r))") }
    key(53); wait(0.5); fresh()
  }
  if rehearsing { return }
  win.tell("system"); wait(0.5)
  for (name, on) in [("the system turns dark with a popover open", "true"), ("and light again", "false")] {
    if on == "true" { click("Pop", after: 0.8) }
    filmed(name, [26, 120, 200, 520], [200, 450], 2.5) {
      let p = Process(); p.executableURL = URL(fileURLWithPath: "/usr/bin/osascript"); p.arguments = ["-e", "tell application \"System Events\" to tell appearance preferences to set dark mode to \(on)"]; try? p.run()
    }
    win.tell("settings")
  }
}

/// How much of a striped page the glass of a bar, a popover, a menu, a sheet and a button lets through, and the bar over white and black.
func looksPart() {
  begins()
  for ground in ["white", "black", "white"] { filmed("the bar as the page turns \(ground)", [14, 26, 38, 60], [450, 860], 1.2) { win.tell("ground \(ground)") } }
  win.tell("ground stripes"); wait(0.6)
  filmed("the bar over stripes", [6, 14, 26, 38, 46, 60], [450, 465], 0.3) {}
  if let glass = find("Glass").map(inWindow) { filmed("a glass button over stripes", [glass.minY + 4, glass.midY, glass.maxY - 4], [glass.midX, glass.minX + 6], 0.3) {} }
  if let pop = find("Pop").map(inWindow) { click("Pop"); rest(); filmed("a popover over stripes", [pop.midY - 40, pop.midY, pop.midY + 40], [pop.maxX + 60, pop.maxX + 75], 0.3) {}; win.tell("tidy"); wait(0.5); fresh() }
  if let menu = find("Menu").map(inWindow) { click("Menu"); filmed("a menu over stripes", [menu.maxY + 10, menu.maxY + 30, menu.maxY + 50], [menu.midX, menu.midX + 15], 0.3) {}; key(53); wait(0.5); fresh() }
  click("Sheet", after: 1); filmed("a sheet over stripes", [120, 200, 300], [450, 465], 0.3) {}; key(53); wait(0.6); fresh()
}

func play() { switch run { case "one": one(); case "front": inFront(); case "ring": ring(); case "search": searchPart(); case "ask": asks(); case "rows": rowsPart(); case "pages": pagesPart(); case "moves": movesPart(); case "looks": looksPart(); case "behind": left(); case "check": check(); case "menus": menus(); case "menukeys": menukeys(); case "over": overs(); case "bar": bar(); case "lists": lists(); case "drags": drags(); default: stop("no such part", 9) } }

/// Notes each window as it comes and goes: a menu, a tooltip, a sheet. Of other programs only that one came, and whose.
func notice() {
  Thread.detachNewThread {
    var known: [Int: String] = [:]
    while true {
      let all = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]] ?? []
      var now: [Int: String] = [:]
      for w in all {
        guard let id = w[kCGWindowNumber as String] as? Int, let b = w[kCGWindowBounds as String] as? [String: Double], win != nil else { continue }
        let mine = (w[kCGWindowOwnerPID as String] as? Int32) == win.task.processIdentifier, x = (b["X"] ?? 0) - win.frame.minX, y = (b["Y"] ?? 0) - win.frame.minY
        now[id] = mine ? "window layer \(w[kCGWindowLayer as String] ?? 0) at \(x) \(y) size \(b["Width"] ?? 0) \(b["Height"] ?? 0)" : "another program's window, \(w[kCGWindowOwnerName as String] as? String ?? "?"), size \(b["Width"] ?? 0) \(b["Height"] ?? 0)"
      }
      for (id, s) in now { if known[id] == nil { note("comes \(id) \(s)") } else if known[id] != s { note("becomes \(id) \(s)") } }
      for (id, _) in known where now[id] == nil { note("goes \(id)") }
      known = now; usleep(8000)
    }
  }
}

func main() {
    signal(SIGTERM) { _ in if held { post(.leftMouseUp, at) }; win?.task.terminate(); _exit(143) }
    signal(SIGINT) { _ in if held { post(.leftMouseUp, at) }; win?.task.terminate(); _exit(130) }
    // Nowhere else, whoever starts it.
    let said = ProcessInfo.processInfo.environment
    guard rehearsing || said["GITHUB_ACTIONS"] == "true" && said["RUNNER_ENVIRONMENT"] == "github-hosted" else { print("only on GitHub's machine, or as a rehearsal"); exit(9) }
    _ = NSApplication.shared
    front = NSWorkspace.shared.frontmostApplication
    let may = CGPreflightPostEventAccess() && AXIsProcessTrusted()
    print("may post events:", CGPreflightPostEventAccess(), "may read windows:", AXIsProcessTrusted(), "screen", NSScreen.screens[0].frame.size)
    if !rehearsing, !may { exit(8) }
    do { win = try Window(behind: rehearsing) } catch { print("no window: \(error)"); exit(2) }
    guard let r = win.hear("ready", within: 12) else { stop("the window did not come: \(win.said)", 2) }
    note(r); let n = r.split(separator: " ").compactMap { Double($0) }
    win.frame = CGRect(x: n[0], y: n[1], width: n[2], height: n[3]); win.number = Int(n[4])
    start = CGEvent(source: nil)!.location; before = hands()
    if rehearsing {
      known = things(); at = quiet
      print("ways on the screen:", win.frame, "screen", NSScreen.screens[0].frame.size, "posts nothing")
      there(quiet); play()
      let left = CGEvent(source: nil)!.location
      stop("rehearsed \(run) in \(Int((now() - began).rounded(.up))) s; pointer \(left == start ? "where it was" : "moved by its user")", 0)
    }
    if run == "ask" { win.tell("page ask"); usleep(900000) }
    // Ours in front, and the first click on an empty place of it.
    let asked = now()
    while owner(quiet) != win.task.processIdentifier && now() - asked < 3 { usleep(50000) }
    guard owner(quiet) == win.task.processIdentifier else { stop("not in front: \(NSRunningApplication(processIdentifier: owner(quiet))?.localizedName ?? "?")", 3) }
    note("start \(run)"); at = start; counts = false; let h0 = hands()
    jump(quiet); wait(0.1); down(); up(); wait(0.5)
    // Our own moves should not count as the mouse's; if they do, only the pointer's place tells of the user's hand.
    let h1 = hands(); counts = h1[2] == h0[2] && h1[0] &- h0[0] < 3; before = h1; note("hardware counts apart: \(counts) \(h0) \(h1)")
    guard frontIsOurs() else { stop("the window did not take the keyboard", 3) }
    known = things(); notice()
    play()
    stop("done in \(Int(now() - began)) s", 0)
}
main()
