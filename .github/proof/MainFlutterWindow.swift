import Cocoa
import FlutterMacOS

// The proof's window, which can open others: the system's panel, one of AppKit's own, and a second one of Flutter's.
class MainFlutterWindow: NSWindow {
  private var others: [NSWindow] = []

  override func awakeFromNib() {
    let flutter = FlutterViewController()
    contentViewController = flutter
    setFrame(NSRect(x: 40, y: 60, width: 1280, height: 748), display: true)
    RegisterGeneratedPlugins(registry: flutter)
    FlutterMethodChannel(name: "proof", binaryMessenger: flutter.engine.binaryMessenger)
      .setMethodCallHandler { [weak self] call, result in
        self?.open(call.method)
        result(nil)
      }
    super.awakeFromNib()
  }

  private func open(_ what: String) {
    if what == "panel" {
      NSOpenPanel().begin { _ in }
      return
    }
    let window = NSWindow(
      contentRect: NSRect(x: 300, y: 300, width: 480, height: 260), styleMask: [.titled], backing: .buffered,
      defer: false)
    window.isReleasedWhenClosed = false
    if what == "window" {
      window.title = "Notes"
      let field = NSTextField(frame: NSRect(x: 20, y: 120, width: 300, height: 24))
      field.setAccessibilityLabel("Subject")
      let button = NSButton(title: "Send", target: nil, action: nil)
      button.frame = NSRect(x: 20, y: 60, width: 120, height: 32)
      let secret = NSSecureTextField(frame: NSRect(x: 20, y: 180, width: 300, height: 24))
      secret.setAccessibilityLabel("Passphrase")
      for view in [secret, field, button] { window.contentView!.addSubview(view) }
      window.initialFirstResponder = secret
      secret.nextKeyView = field
      field.nextKeyView = button
    } else {
      window.title = "Second"
      let project = FlutterDartProject()
      project.dartEntrypointArguments = ["second"]
      window.contentViewController = FlutterViewController(project: project)
      window.setContentSize(NSSize(width: 480, height: 260))
    }
    others.append(window)
    window.makeKeyAndOrderFront(nil)
    DispatchQueue.main.asyncAfter(deadline: .now() + (what == "window" ? 42 : 14)) { [weak self] in
      window.orderOut(nil)
      self?.makeKeyAndOrderFront(nil)
    }
  }
}
