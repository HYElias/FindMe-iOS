import SwiftUI
import SwiftData

@main
struct FindMeApp: App {
    @UIApplicationDelegateAdaptor(FindMeAppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(for: [SearchRecord.self, SavedItem.self, ReminderRule.self])
    }
}
