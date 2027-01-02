import Cocoa
import FlutterMacOS

// A line in the file that the run is read from.
private func note(_ line: String) {
  guard let path = ProcessInfo.processInfo.environment["MAC_APP_LOG"], let file = FileHandle(forWritingAtPath: path)
  else { return }
  file.seekToEndOfFile()
  file.write((line + "\n").data(using: .utf8)!)
  file.closeFile()
}

// The window of the test app. Dart says what is to happen, and asks what AppKit answers, as VoiceOver would.
class MainFlutterWindow: NSWindow {
  private var others: [NSWindow] = []
  private var voice = false

  override func awakeFromNib() {
    let flutter = FlutterViewController()
    contentViewController = flutter
    isReleasedWhenClosed = false
    setFrame(NSRect(x: 40, y: 60, width: 700, height: 600), display: true)
    RegisterGeneratedPlugins(registry: flutter)
    FlutterMethodChannel(name: "mac_app", binaryMessenger: flutter.engine.binaryMessenger)
      .setMethodCallHandler { [weak self] call, result in
        result(self?.run(call.method, call.arguments))
      }
    super.awakeFromNib()
  }

  private func run(_ what: String, _ with: Any?) -> Any? {
    switch what {
    case "system":
      let on = ProcessInfo.processInfo.operatingSystemVersion
      return "\(on.majorVersion).\(on.minorVersion)"
    case "semantics":
      // As AppKit tells Flutter that a screen reader or another program asks for the app's elements.
      NotificationCenter.default.post(
        name: Notification.Name("NSApplicationDidChangeAccessibilityEnhancedUserInterfaceNotification"), object: NSApp,
        userInfo: ["AXEnhancedUserInterface": with as! Bool])
    case "voice":
      voice = with as! Bool
      let asked = #selector(getter: NSWorkspace.isVoiceOverEnabled)
      let says: @convention(block) (AnyObject) -> Bool = { [weak self] _ in self?.voice ?? false }
      method_setImplementation(class_getInstanceMethod(NSWorkspace.self, asked)!, imp_implementationWithBlock(says))
    case "elements":
      let window = with as? String == "second" ? others.last : self
      return window?.contentView.map { elements(in: $0, depth: 0) } ?? []
    case "focused":
      return focused()
    case "state":
      return [
        "isActive": NSApp.isActive, "key": NSApp.keyWindow?.title ?? "none",
        "responder": NSApp.keyWindow?.firstResponder.map { String(describing: type(of: $0)) } ?? "none",
        "typed": typed(),
      ]
    case "watch": watch(milliseconds: with as! Int)
    case "menu": open(milliseconds: with as! Int)
    case "panel":
      let panel = NSOpenPanel()
      panel.begin { _ in }
      DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(with as! Int)) { panel.cancel(nil) }
    case "window", "second": another(what, milliseconds: with as! Int)
    case "behind":
      NSWorkspace.shared.openApplication(
        at: URL(fileURLWithPath: "/System/Applications/Calculator.app"), configuration: .init())
    case "front":
      NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.calculator").forEach { $0.terminate() }
      NSApp.activate(ignoringOtherApps: true)
      makeKeyAndOrderFront(nil)
    case "close": close()
    case "open": makeKeyAndOrderFront(nil)
    case "crash": abort()
    default: return FlutterMethodNotImplemented
    }
    return nil
  }

  // What the app was given as the answer to the question of what has the keyboard, and what its window says by itself, which is the answer
  // as long as the app has none.
  private func focused() -> [String: String] {
    let own = NSApp.keyWindow?.accessibilityFocusedUIElement ?? NSApp.mainWindow?.accessibilityFocusedUIElement
    let given = NSApp.accessibilityApplicationFocusedUIElement()
    guard let on = (given ?? own) as AnyObject? else { return [:] }
    var it = told(on)
    it["isGiven"] = given == nil ? "no" : "yes"
    it["the window says"] = own.map { brief($0 as AnyObject) } ?? "nothing"
    return it
  }

  private func brief(_ one: AnyObject) -> String {
    let it = told(one)
    return "\(it["class"] ?? "") \(it["label"] ?? it["value"] ?? "")"
  }

  // The field that what is typed goes into, for AppKit.
  private func typed() -> String {
    guard let editor = firstResponder as? NSTextView, let field = editor.delegate as? NSControl, let cell = field.cell
    else { return "none" }
    return "\(brief(cell)), an element: \(editor.isAccessibilityElement())"
  }

  // Writes down what the app answers while something else has the loop.
  private func watch(milliseconds: Int) {
    let end = Date().addingTimeInterval(Double(milliseconds) / 1000)
    let timer = Timer(timeInterval: 0.25, repeats: true) { [weak self] timer in
      guard let self, Date() < end else { return timer.invalidate() }
      let mode = RunLoop.current.currentMode?.rawValue ?? "none"
      let bar = NSApp.mainMenu?.highlightedItem?.title ?? "none"
      note("  \(mode), in the menu bar \(bar), active \(NSApp.isActive), the app answers \(self.focused())")
    }
    RunLoop.main.add(timer, forMode: .common)
  }

  private func told(_ one: AnyObject) -> [String: String] {
    var told = ["class": String(describing: type(of: one))]
    guard let it = one as? NSAccessibilityProtocol else { return told }
    told["role"] = it.accessibilityRole()?.rawValue
    told["label"] = [it.accessibilityLabel(), it.accessibilityTitle()].compactMap { $0 }.first { !$0.isEmpty }
    told["value"] = it.accessibilityValue() as? String
    return told
  }

  private func elements(in one: Any, depth: Int) -> [[String: String]] {
    guard depth < 40, let it = one as? NSAccessibilityProtocol else { return [] }
    let parts = it.accessibilityChildren() ?? []
    return [told(one as AnyObject)] + parts.flatMap { elements(in: $0, depth: depth + 1) }
  }

  // A menu has a loop of its own. What the app answers meanwhile is written down from here.
  private func open(milliseconds: Int) {
    let menu = NSMenu(title: "Fruit")
    let more = NSMenuItem(title: "More", action: nil, keyEquivalent: "")
    more.submenu = NSMenu(title: "More")
    more.submenu!.addItem(withTitle: "Quince", action: nil, keyEquivalent: "")
    menu.autoenablesItems = false
    menu.addItem(withTitle: "Fig", action: nil, keyEquivalent: "")
    menu.addItem(withTitle: "Plum", action: nil, keyEquivalent: "")
    menu.addItem(more)
    let down = NSEvent.keyEvent(
      with: .keyDown, location: .zero, modifierFlags: [], timestamp: 0, windowNumber: windowNumber, context: nil,
      characters: "\u{F701}", charactersIgnoringModifiers: "\u{F701}", isARepeat: false, keyCode: 125)!
    let began = Date()
    var steps = 0
    let timer = Timer(timeInterval: 0.25, repeats: true) { [weak self] timer in
      guard let self else { return }
      note("  menu: highlighted \(menu.highlightedItem?.title ?? "none"), the app answers \(self.focused())")
      if steps < 2 { NSApp.postEvent(down, atStart: false) }
      steps += 1
      if Date().timeIntervalSince(began) * 1000 > Double(milliseconds) {
        menu.cancelTracking()
        timer.invalidate()
      }
    }
    RunLoop.main.add(timer, forMode: .common)
    DispatchQueue.main.async { menu.popUp(positioning: nil, at: NSPoint(x: 80, y: 300), in: self.contentView) }
  }

  private func another(_ what: String, milliseconds: Int) {
    let window = NSWindow(
      contentRect: NSRect(x: 300, y: 300, width: 480, height: 260), styleMask: [.titled], backing: .buffered,
      defer: false)
    window.isReleasedWhenClosed = false
    if what == "window" {
      window.title = "Notes"
      let field = NSTextField(frame: NSRect(x: 20, y: 120, width: 300, height: 24))
      field.setAccessibilityLabel("Subject")
      window.contentView!.addSubview(field)
      window.initialFirstResponder = field
    } else {
      window.title = "Second"
      let project = FlutterDartProject()
      project.dartEntrypointArguments = ["second"]
      window.contentViewController = FlutterViewController(project: project)
      window.setContentSize(NSSize(width: 480, height: 260))
    }
    others.append(window)
    window.makeKeyAndOrderFront(nil)
    DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(milliseconds)) { [weak self] in
      window.close()
      self?.makeKeyAndOrderFront(nil)
    }
  }
}
