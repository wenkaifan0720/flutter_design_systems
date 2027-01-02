import AppKit
import ScreenCaptureKit
import SwiftUI
import TipKit

// A second window of our own, with SwiftUI's public controls: a search with scopes, tokens and suggestions, questions, a list with actions under
// its rows, pages, a calendar, tips. It writes down what each does and takes its orders from its input, a word a line.

let args = CommandLine.arguments, behind = args.contains("--behind"), out = URL(fileURLWithPath: args[args.firstIndex(of: "--out")! + 1])
FileManager.default.createFile(atPath: out.appendingPathComponent("acts.txt").path, contents: nil)
let book = try! FileHandle(forWritingTo: out.appendingPathComponent("acts.txt"))
func act(_ s: String) { book.write("\(ProcessInfo.processInfo.systemUptime) \(s)\n".data(using: .utf8)!) }

final class KeyApp: NSApplication { override var isFullKeyboardAccessEnabled: Bool { true } }
final class Win: NSWindow { override var canBecomeKey: Bool { !behind }; override var canBecomeMain: Bool { !behind } }

// Films this app's own windows, which needs nobody's leave, and keeps no picture: of each frame only how grey it is along a few lines, a point
// apart, and the box round all that differs from the first frame.
final class Film: NSObject, SCStreamOutput {
  struct Frame { let t: Double, lines: [[UInt8]], box: (Int, Int, Int, Int)? }
  var stream: SCStream?, frames: [Frame] = [], first: [UInt8] = [], rows: [Int] = [], cols: [Int] = [], on = false
  let queue = DispatchQueue(label: "film"), k: CGFloat, size: CGSize
  let book: FileHandle
  init(_ window: NSWindow) {
    k = window.backingScaleFactor; size = window.frame.size
    let to = out.appendingPathComponent("film.txt"); FileManager.default.createFile(atPath: to.path, contents: nil); book = try! FileHandle(forWritingTo: to)
  }
  @MainActor func start(_ window: NSWindow) async {
    do {
      let content = try await SCShareableContent.currentProcess
      let id = window.screen?.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID
      guard let app = content.applications.first(where: { $0.processID == getpid() }), let screen = window.screen, let display = content.displays.first(where: { $0.displayID == id }) else { act("no film: nothing found"); return }
      let c = SCStreamConfiguration()
      c.sourceRect = CGRect(x: window.frame.minX - screen.frame.minX, y: screen.frame.maxY - window.frame.maxY, width: size.width, height: size.height)
      c.width = Int(size.width * k); c.height = Int(size.height * k); c.minimumFrameInterval = CMTime(value: 1, timescale: 60); c.queueDepth = 8
      c.pixelFormat = kCVPixelFormatType_32BGRA; c.colorSpaceName = CGColorSpace.sRGB; c.showsCursor = false; c.captureResolution = .best
      let s = SCStream(filter: SCContentFilter(display: display, including: [app], exceptingWindows: []), configuration: c, delegate: nil)
      try s.addStreamOutput(self, type: .screen, sampleHandlerQueue: queue); stream = s; try await s.startCapture(); act("films")
    } catch { act("no film: \(error.localizedDescription)") }
  }
  var last: CVPixelBuffer?
  func stream(_ s: SCStream, didOutputSampleBuffer b: CMSampleBuffer, of type: SCStreamOutputType) {
    let info = (CMSampleBufferGetSampleAttachmentsArray(b, createIfNecessary: false) as? [[SCStreamFrameInfo: Any]])?.first
    guard type == .screen, (info?[.status] as? Int).flatMap(SCFrameStatus.init(rawValue:)) == .complete, let p = CMSampleBufferGetImageBuffer(b) else { return }
    last = p; if on { take(p, CMSampleBufferGetPresentationTimeStamp(b).seconds) }
  }
  func take(_ p: CVPixelBuffer, _ t: Double) {
    CVPixelBufferLockBaseAddress(p, .readOnly); defer { CVPixelBufferUnlockBaseAddress(p, .readOnly) }
    let px = CVPixelBufferGetBaseAddress(p)!.assumingMemoryBound(to: UInt8.self), wide = CVPixelBufferGetBytesPerRow(p), W = Int(size.width), H = Int(size.height), k = Int(self.k)
    func grey(_ x: Int, _ y: Int) -> UInt8 { let i = y * k * wide + x * k * 4; return UInt8((Int(px[i]) + 2 * Int(px[i + 1]) + Int(px[i + 2])) / 4) }
    let lines = rows.map { y in (0..<W).map { grey($0, y) } } + cols.map { x in (0..<H).map { grey(x, $0) } }
    var all: [UInt8] = [], box: (Int, Int, Int, Int)?
    for y in stride(from: 0, to: H, by: 3) { for x in stride(from: 0, to: W, by: 3) { let g = grey(x, y); all.append(g); if !first.isEmpty, abs(Int(g) - Int(first[all.count - 1])) > 8 { let b = box ?? (x, y, x, y); box = (min(b.0, x), min(b.1, y), max(b.2, x + 3), max(b.3, y + 3)) } } }
    if first.isEmpty { first = all }
    frames.append(Frame(t: t, lines: lines, box: box))
  }
  func begin(_ rows: [Int], _ cols: [Int]) { queue.sync { self.rows = rows; self.cols = cols; frames = []; first = []; on = true; if let last { take(last, ProcessInfo.processInfo.systemUptime) } } }
  // A line as the stretches of one grey in it: from, to, how grey.
  func told(_ l: [UInt8]) -> String {
    var out: [String] = [], from = 0
    for i in 1...l.count where i == l.count || abs(Int(l[i]) - Int(l[i - 1])) > 2 { out.append("\(from)-\(i):\(l[(from + i - 1) / 2])"); from = i }
    return out.count > 70 ? out.prefix(70).joined(separator: " ") + " and \(out.count - 70) more" : out.joined(separator: " ")
  }
  func end(_ name: String) {
    queue.sync { on = false
      var s = "\n== \(name), \(frames.count) frames\n", before: [[UInt8]] = []
      for f in frames { if f.lines == before { continue }; s += "\(f.t) box \(f.box.map { "\($0.0) \($0.1) \($0.2) \($0.3)" } ?? "none")\n"; for (i, l) in f.lines.enumerated() where before.isEmpty || before[i] != l { s += "  \(i < rows.count ? "y\(rows[i])" : "x\(cols[i - rows.count])") \(told(l))\n" }; before = f.lines }
      book.write(s.data(using: .utf8)!) }
  }
}

struct Token: Identifiable, Hashable { let id: String }
struct AddTip: Tip { var title: Text { Text("Add a thing") }; var message: Text? { Text("It stands at the top of the list.") } }

@Observable final class State_ {
  var page = "search"
  var words = ""
  var tokens: [Token] = []
  var scope = "All"
  var searching = false
  var ask = false
  var askMany = false
  var first = false
  var second = false
  var one = false
  var sheet = false
  var inSheet = false
  var long = false
  var chosen: String?
  var rows = ["Apples", "Bananas", "Berries", "Dates", "Figs", "Grapes", "Kiwis", "Lemons"]
  var path: [String] = []
  var day = Date(timeIntervalSince1970: 1_800_000_000)
  var color = Color.red
  var on = false
  var opened = true
  var pop = false
  var ground = "plain"
  var low = "One"
  @ObservationIgnored let tip = AddTip()
}
let state = State_()

struct Search: View {
  @Bindable var s = state
  let all = ["Apples", "Bananas", "Berries", "Dates", "Plums", "Pears"]
  var body: some View {
    NavigationStack {
      List(all.filter { s.words.isEmpty || $0.lowercased().hasPrefix(s.words.lowercased()) }, id: \.self) { Text($0) }
        .navigationTitle("Find")
        .toolbar { Button("Plain", systemImage: "star") { act("bar plain") } }
        .searchable(text: $s.words, tokens: $s.tokens, isPresented: $s.searching) { Text($0.id) }
        .searchScopes($s.scope) { Text("All").tag("All"); Text("Mine").tag("Mine") }
        .searchSuggestions { ForEach(all.filter { !s.words.isEmpty && $0.lowercased().hasPrefix(s.words.lowercased()) }, id: \.self) { Text($0).searchCompletion($0) } }
        .onSubmit(of: .search) { act("search submitted \(s.words)") }
    }
    .onChange(of: s.words) { _, v in act("search words '\(v)'") }
    .onChange(of: s.tokens) { _, v in act("search tokens \(v.count)") }
    .onChange(of: s.scope) { _, v in act("search scope \(v)") }
    .onChange(of: s.searching) { _, v in act("search shown \(v)") }
  }
}

struct Ask: View {
  @Bindable var s = state
  func button(_ name: String, _ f: @escaping () -> Void) -> some View { Button(name) { act("acts \(name)"); f() } }
  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      TextField("Name", text: .constant("Words in a field")).frame(width: 200)
      button("ask") { s.ask = true }
        .confirmationDialog("Delete this list?", isPresented: $s.ask) {
          Button("Archive") { act("answer Archive") }; Button("Delete", role: .destructive) { act("answer Delete") }
        } message: { Text("It can't be taken back.") }
      button("ask many") { s.askMany = true }
        .confirmationDialog("Where to?", isPresented: $s.askMany) { ForEach(1..<14) { n in Button("Place \(n)") { act("answer Place \(n)") } } }
      button("one answer") { s.one = true }.alert("It is done.", isPresented: $s.one) { Button("OK") { act("answer OK") } }
      button("two alerts") { s.first = true }.alert("The first", isPresented: $s.first) { Button("Go on") { act("answer Go on"); s.second = true }; Button("Stop", role: .cancel) { act("answer Stop") } }
      button("long words") { s.long = true }.alert("Long", isPresented: $s.long) { Button("OK") { act("answer OK") } } message: { Text(String(repeating: "Many words that go on and on. ", count: 120)) }
      button("sheet") { s.sheet = true }
        .sheet(isPresented: $s.sheet) {
          VStack { TextField("In it", text: .constant("In a sheet")); Button("alert here") { s.inSheet = true }.alert("Over a sheet", isPresented: $s.inSheet) { Button("Yes") { act("answer Yes") }; Button("No", role: .cancel) { act("answer No") } }; Button("Done") { s.sheet = false } }.padding(40).frame(width: 360, height: 200)
        }
      button("other") {}
      Spacer()
    }.alert("The second", isPresented: $s.second) { Button("Fine") { act("answer Fine") } }
    .padding(40).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    .onChange(of: s.ask) { _, v in act("ask \(v)") }.onChange(of: s.askMany) { _, v in act("ask many \(v)") }.onChange(of: s.one) { _, v in act("one answer \(v)") }
    .onChange(of: s.first) { _, v in act("first \(v)") }.onChange(of: s.second) { _, v in act("second \(v)") }.onChange(of: s.sheet) { _, v in act("sheet \(v)") }.onChange(of: s.long) { _, v in act("long \(v)") }
  }
}

struct Rows: View {
  @Bindable var s = state
  var body: some View {
    List(selection: $s.chosen) {
      ForEach(s.rows, id: \.self) { row in
        Text(row).frame(height: 24)
          .swipeActions(edge: .trailing) { Button("Delete", role: .destructive) { act("swipe Delete \(row)") }; Button("Flag") { act("swipe Flag \(row)") } }
          .swipeActions(edge: .leading) { Button("Pin") { act("swipe Pin \(row)") } }
      }
      .onMove { from, to in act("moved \(Array(from)) to \(to)") }
      ForEach(0..<40) { Text("More \($0)").tag("More \($0)") }
    }
    .onDeleteCommand { act("delete told") }
    .onScrollGeometryChange(for: CGFloat.self) { $0.contentOffset.y } action: { _, y in act("list at \(Int(y))") }
    .onChange(of: s.chosen) { _, v in act("chosen \(v ?? "none")") }
  }
}

struct Pages: View {
  @Bindable var s = state
  var body: some View {
    NavigationStack(path: $s.path) {
      VStack(alignment: .leading, spacing: 12) {
        ForEach(["One", "Two"], id: \.self) { NavigationLink("Open \($0)", value: $0) }
        Toggle("A switch's words", isOn: $s.on).toggleStyle(.switch)
        Toggle("A box's words", isOn: $s.on).toggleStyle(.checkbox)
        HStack { Button("Add") { act("acts Add") }.popoverTip(s.tip); Button("Beside") { act("acts Beside") } }
        ColorPicker("Colour", selection: $s.color)
        DisclosureGroup("A section", isExpanded: $s.opened) { Text("In it") }
        Text("See [our page](https://example.com/page) on 3 March 2027 at 10:30.").textSelection(.enabled)
        DatePicker("Day", selection: $s.day, displayedComponents: .date).datePickerStyle(.graphical).labelsHidden()
        Spacer()
      }.padding(40).frame(maxWidth: .infinity, alignment: .leading).navigationTitle("Start")
      .navigationDestination(for: String.self) { n in VStack { Text("Page \(n)"); NavigationLink("Deeper", value: n + " in") }.navigationTitle(n) }
    }
    .environment(\.openURL, OpenURLAction { act("link \($0.absoluteString)"); return .handled })
    .onChange(of: s.path) { _, v in act("pages \(v)") }.onChange(of: s.on) { _, v in act("switch \(v)") }.onChange(of: s.opened) { _, v in act("section \(v)") }
    .onChange(of: s.day) { _, v in act("day \(Int(v.timeIntervalSince1970 / 86400))") }.onChange(of: s.color) { _, _ in act("colour") }
  }
}

// What opens and how it moves, over a plain page or a striped one.
struct Moves: View {
  @Bindable var s = state
  var body: some View {
    NavigationStack(path: $s.path) {
      ZStack(alignment: .topLeading) {
        Group {
          if s.ground == "stripes" { HStack(spacing: 0) { ForEach(0..<30, id: \.self) { Color(white: $0 % 2 == 0 ? 0 : 1).frame(width: 30) } } }
          else { ZStack(alignment: .topLeading) { s.ground == "black" ? Color.black : s.ground == "white" ? Color.white : Color(white: 0.8); Color(white: s.ground == "plain" ? 0 : 0.5).frame(width: 40, height: 40).offset(x: 300, y: 500) } }
        }.ignoresSafeArea()
        VStack(alignment: .leading, spacing: 14) {
          NavigationLink("Go", value: "on")
          Button("Sheet") { s.sheet = true }.sheet(isPresented: $s.sheet) { VStack { Text("In the sheet"); Button("Done") { act("acts Done"); s.sheet = false } }.frame(width: 320, height: 180) }
          Button("Pop") { s.pop = true }.popover(isPresented: $s.pop, arrowEdge: .trailing) { VStack { Text("In the popover"); Button("Fine") { act("acts Fine") } }.frame(width: 220, height: 140) }
          Menu("Menu") { Button("First") { act("menu First") }; Button("Second") { act("menu Second") }; Button("Third") { act("menu Third") } }.fixedSize()
          Button("Glass") { act("acts Glass") }.buttonStyle(.glass)
          Spacer()
          Picker("Low", selection: $s.low) { ForEach(["One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight"], id: \.self) { Text($0).tag($0) } }.fixedSize()
        }.padding(.horizontal, 40).padding(.vertical, 16)
      }
      .navigationTitle("Start").toolbar { Button("Star", systemImage: "star") { act("bar Star") } }
      .navigationDestination(for: String.self) { _ in ZStack(alignment: .topLeading) { Color(white: 0.35); Color.white.frame(width: 40, height: 40).offset(x: 300, y: 500) }.ignoresSafeArea().navigationTitle("Next") }
    }
    .onChange(of: s.path) { _, v in act("pages \(v.count)") }.onChange(of: s.sheet) { _, v in act("sheet \(v)") }.onChange(of: s.pop) { _, v in act("popover \(v)") }.onChange(of: s.low) { _, v in act("low \(v)") }
  }
}

struct All: View {
  var s = state
  var body: some View { switch s.page { case "ask": Ask(); case "rows": Rows(); case "pages": Pages(); case "moves": Moves(); default: Search() } }
}

final class Delegate: NSObject, NSApplicationDelegate {
  var window: Win!, other: Win?, film: Film?
  func applicationDidFinishLaunching(_ n: Notification) {
    try? Tips.resetDatastore(); try? Tips.configure([.displayFrequency(.immediate)])
    let screen = NSScreen.screens[0].visibleFrame
    window = Win(contentRect: NSRect(x: screen.minX + 30, y: screen.maxY - 90 - 600, width: 900, height: 600), styleMask: [.titled, .closable, .resizable, .fullSizeContentView], backing: .buffered, defer: false)
    window.title = "Parts of ours"; window.appearance = NSAppearance(named: .aqua); window.isMovable = false; window.isReleasedWhenClosed = false
    let host = NSHostingController(rootView: All()); host.sceneBridgingOptions = [.toolbars, .title]; host.sizingOptions = []; window.contentViewController = host; window.setContentSize(NSSize(width: 900, height: 600))
    if behind { window.level = NSWindow.Level(rawValue: -1); window.orderBack(nil) } else { window.level = .floating; window.orderFrontRegardless(); window.makeKey(); NSApp.activate() }
    NotificationCenter.default.addObserver(forName: NSWindow.didBecomeKeyNotification, object: nil, queue: nil) { n in act("in front: \((n.object as? NSWindow)?.title ?? "")") }
    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [self] in
      let f = window.frame, high = NSScreen.screens[0].frame.height
      print("ready \(f.minX) \(high - f.maxY) \(f.width) \(f.height) \(window.windowNumber)"); fflush(stdout)
    }
    Thread.detachNewThread { [self] in while let line = readLine() { DispatchQueue.main.async { MainActor.assumeIsolated { self.order(line) } } }; DispatchQueue.main.async { exit(0) } }
  }
  func order(_ line: String) {
    let w = line.split(separator: " ", maxSplits: 1).map(String.init)
    switch w[0] {
    case "say": act("-- " + (w.last ?? ""))
    case "who": let r = NSApp.keyWindow?.firstResponder; if let t = r as? NSTextView { act("keyboard: text '\(t.string)' chosen \(t.selectedRange().length) from \(t.selectedRange().location)") } else { act("keyboard: \(r.map { String(describing: type(of: $0)).prefix(40) } ?? "none") in \(NSApp.keyWindow?.title ?? "none")") }
    case "page": state.page = w[1]
    case "settings": let n = NSWorkspace.shared; act("settings: less motion \(n.accessibilityDisplayShouldReduceMotion), less transparency \(n.accessibilityDisplayShouldReduceTransparency), more contrast \(n.accessibilityDisplayShouldIncreaseContrast), \(NSApp.effectiveAppearance.name.rawValue)")
    case "films": film = Film(window); Task { @MainActor in await film!.start(window) }
    // film rows|cols, and film_end a name.
    case "film": let p = w[1].split(separator: "|", omittingEmptySubsequences: false).map { $0.split(separator: ",").compactMap { Int($0) } }; film?.begin(p[0], p[1])
    case "film_end": film?.end(w[1])
    case "ground": state.ground = w[1]
    case "path": state.path = w.count > 1 ? [w[1]] : []
    case "system": window.appearance = nil
    case "token": state.tokens = [Token(id: "Red")]
    case "rows": state.chosen = nil
    case "tidy": state.ask = false; state.askMany = false; state.first = false; state.second = false; state.one = false; state.inSheet = false; state.sheet = false; state.long = false; state.pop = false; state.path = []; NSColorPanel.shared.orderOut(nil)
    case "wide": window.setContentSize(NSSize(width: Double(w[1])!, height: 600))
    case "two": let a = NSAlert(), b = NSAlert(); a.messageText = "One"; b.messageText = "Another"; for x in [a, b] { x.addButton(withTitle: "OK"); x.beginSheetModal(for: window) { _ in act("answer to \(x.messageText)") } }
    case "second":
      guard !behind else { return }
      if other == nil { let o = Win(contentRect: NSRect(x: window.frame.minX + 560, y: window.frame.minY + 20, width: 300, height: 120), styleMask: [.titled], backing: .buffered, defer: false); o.title = "Another"; o.level = .floating; o.isReleasedWhenClosed = false; other = o }
      other!.makeKeyAndOrderFront(nil)
    case "main": guard !behind else { return }; other?.orderOut(nil); window.makeKeyAndOrderFront(nil)
    case "end": exit(0)
    default: break
    }
  }
}

let app = KeyApp.shared, delegate = Delegate()
app.delegate = delegate
app.setActivationPolicy(behind ? .accessory : .regular)
app.run()
