import UserNotifications

final class ReplayEngine {
    static let shared = ReplayEngine()
    private init() {}

    func requestPermission() {
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .badge, .sound]) { _, _ in }
    }

    func schedule(_ d: Decision) {
        guard d.reflection == nil else { return }
        let content = UNMutableNotificationContent()
        content.title = "Time to Reflect"
        content.body  = #"Your decision "\#(d.title)" is ready for review."#
        content.sound = .default
        let comps = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute], from: d.reviewAt)
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        let req = UNNotificationRequest(identifier: d.id.uuidString, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(req)
    }

    func cancel(_ id: UUID) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [id.uuidString])
    }

    func scheduleYearEnd(_ year: Int) {
        var comps = DateComponents()
        comps.year = year; comps.month = 12; comps.day = 31
        comps.hour = 20;   comps.minute = 0
        let content = UNMutableNotificationContent()
        content.title = "\(year) Annual Report Ready"
        content.body  = "See how your decisions shaped your year."
        content.sound = .default
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        let req = UNNotificationRequest(identifier: "yr_\(year)", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(req)
    }
}
