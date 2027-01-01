import AppKit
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

struct All: View {
  var s = state
  var body: some View { switch s.page { case "ask": Ask(); case "rows": Rows(); case "pages": Pages(); default: Search() } }
}

final class Delegate: NSObject, NSApplicationDelegate {
  var window: Win!, other: Win?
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
    case "token": state.tokens = [Token(id: "Red")]
    case "rows": state.chosen = nil
    case "tidy": state.ask = false; state.askMany = false; state.first = false; state.second = false; state.one = false; state.inSheet = false; state.sheet = false; state.long = false; state.path = []; NSColorPanel.shared.orderOut(nil)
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
