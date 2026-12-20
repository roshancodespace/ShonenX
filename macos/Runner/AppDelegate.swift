import Cocoa
import FlutterMacOS
import app_links

@main
class AppDelegate: FlutterAppDelegate {
  override func application(_ application: NSApplication, open urls: [URL]) {
    let isThemeFile: (URL) -> Bool = {
      $0.isFileURL && $0.pathExtension.lowercased() == "sxtheme"
    }
    let otherURLs = urls.filter { !isThemeFile($0) }
    if !otherURLs.isEmpty {
      super.application(application, open: otherURLs)
    }
    if let theme = urls.first(where: isThemeFile) {
      AppLinks.shared.handleLink(link: theme.absoluteString)
    }
  }

  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }
}
