import Foundation
import UserNotifications
import UIKit

// 기기의 알림 허용 여부에 따라 예약 및 테스트를 수행합니다.
enum ReminderService {
    static func identifier(for rule: ReminderRule) -> String {
        "findme.daily.\(rule.id.uuidString)"
    }

    static func ensurePermission() async throws -> Bool {
        let center = UNUserNotificationCenter.current()
        let current = await center.notificationSettings()
        switch current.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .denied:
            return false
        default:
            return try await center.requestAuthorization(options: [.alert, .sound, .badge])
        }
    }

    static func schedule(_ rule: ReminderRule) async throws -> Bool {
        let center = UNUserNotificationCenter.current()
        let id = identifier(for: rule)
        center.removePendingNotificationRequests(withIdentifiers: [id])
        if !rule.isEnabled { return true }
        guard try await ensurePermission() else { return false }
        let content = UNMutableNotificationContent()
        content.title = "FindMe 소지품 확인"
        content.body = "외출 전에 \(rule.itemName)을(를) 챙겼는지 확인해 보세요."
        content.sound = .default
        var components = DateComponents()
        components.hour = rule.hour
        components.minute = rule.minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        try await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
        return true
    }

    static func remove(_ rule: ReminderRule) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: [identifier(for: rule)])
    }

    static func test() async throws -> Bool {
        guard try await ensurePermission() else { return false }
        let content = UNMutableNotificationContent()
        content.title = "FindMe 알림 테스트"
        content.body = "예방 알림이 정상적으로 등록됐어요."
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)
        try await UNUserNotificationCenter.current().add(
            UNNotificationRequest(identifier: "findme.test", content: content, trigger: trigger))
        return true
    }
}

final class FindMeAppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound, .list])
    }
}
