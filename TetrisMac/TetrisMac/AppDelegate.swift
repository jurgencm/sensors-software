import Cocoa

@NSApplicationMain
class AppDelegate: NSObject, NSApplicationDelegate {
    var window: NSWindow!
    var gameView: GameView!

    func applicationDidFinishLaunching(_ aNotification: Notification) {
        // Create window
        let windowWidth: CGFloat = 500
        let windowHeight: CGFloat = 600
        let screenFrame = NSScreen.main?.frame ?? .zero
        let windowFrame = NSRect(
            x: (screenFrame.width - windowWidth) / 2,
            y: (screenFrame.height - windowHeight) / 2,
            width: windowWidth,
            height: windowHeight
        )

        window = NSWindow(
            contentRect: windowFrame,
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "Tetris"
        window.isReleasedWhenClosed = false

        // Create game view
        gameView = GameView(frame: window.contentView!.bounds)
        window.contentView = gameView
        window.makeKeyAndOrderFront(nil)
        window.makeFirstResponder(gameView)

        // Activate app
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationWillTerminate(_ aNotification: Notification) {
        // Cleanup if needed
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }
}
