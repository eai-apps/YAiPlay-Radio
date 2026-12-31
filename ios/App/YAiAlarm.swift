import AppIntents
import Foundation
import UserNotifications
#if canImport(AlarmKit)
import AlarmKit
import SwiftUI
#endif

/// Радио-будильник. iOS не разрешает приложению само включить эфир по времени, если оно закрыто, поэтому:
///  — iOS 26 и новее: настоящий системный будильник (AlarmKit: звонит в беззвучном режиме) с кнопкой «Включить радио»;
///  — iOS 16–18: уведомление со звуком; нажатие включает станцию.
/// Станция начинает играть тихо и плавно становится громче.
enum YAiAlarm {
    static let noteId = "yai.alarm"
    static let uuid = UUID(uuidString: "6F0C6C1E-52B1-4B7E-9A0E-3F1D2C4B5A60")!

    static var data: [String: Any] { YAiStore.json("alarm") }

    /// Возвращает true, если будильник поставлен (или выключен по просьбе)
    static func set(_ d: [String: Any]) async -> Bool {
        YAiStore.setJson("alarm", d)
        await cancel()
        guard d["enabled"] as? Bool == true, let url = d["url"] as? String, !url.isEmpty else { return true }
        let hour = d["hour"] as? Int ?? 7, minute = d["minute"] as? Int ?? 30
        let days = (d["days"] as? [Any] ?? []).compactMap { ($0 as? NSNumber)?.intValue }
        let name = d["name"] as? String ?? "YAiPlay Radio"
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) {
            if await setSystem(hour, minute, days, name) { return true }
        }
        #endif
        return await setNotification(hour, minute, days, name)
    }

    private static func cancel() async {
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) { try? AlarmManager.shared.cancel(id: uuid) }
        #endif
        let c = UNUserNotificationCenter.current()
        let ids = await c.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(noteId) }
        c.removePendingNotificationRequests(withIdentifiers: ids)
    }

    /// days: 0 = вс … 6 = сб; пусто — один раз
    private static func setNotification(_ hour: Int, _ minute: Int, _ days: [Int], _ name: String) async -> Bool {
        let c = UNUserNotificationCenter.current()
        guard (try? await c.requestAuthorization(options: [.alert, .sound])) == true else { return false }
        let n = UNMutableNotificationContent()
        n.title = "⏰ Доброе утро! Будильник YAi"
        n.body = "Нажмите, чтобы включить «\(name)»"
        n.sound = UNNotificationSound(named: UNNotificationSoundName("alarm.wav"))
        n.interruptionLevel = .timeSensitive
        for d in days.isEmpty ? [-1] : days {
            var t = DateComponents()
            t.hour = hour
            t.minute = minute
            if d >= 0 { t.weekday = d + 1 }
            let r = UNNotificationRequest(identifier: "\(noteId).\(d)", content: n, trigger: UNCalendarNotificationTrigger(dateMatching: t, repeats: d >= 0))
            do { try await c.add(r) } catch { return false }
        }
        return true
    }

    /// Ближайшее срабатывание, мс (для веб-части)
    static func next() -> Double {
        let d = data
        guard d["enabled"] as? Bool == true else { return -1 }
        let days = (d["days"] as? [Any] ?? []).compactMap { ($0 as? NSNumber)?.intValue }
        let cal = Calendar.current
        for k in 0..<8 {
            guard let day = cal.date(byAdding: .day, value: k, to: Date()),
                  let at = cal.date(bySettingHour: d["hour"] as? Int ?? 7, minute: d["minute"] as? Int ?? 30, second: 0, of: day) else { continue }
            if at > Date() && (days.isEmpty || days.contains(cal.component(.weekday, from: at) - 1)) { return at.timeIntervalSince1970 * 1000 }
        }
        return -1
    }

    /// Нажали «Включить радио» или уведомление
    @MainActor static func ring() {
        let d = data
        guard let url = d["url"] as? String, !url.isEmpty else { return }
        let it = RadioItem(id: d["id"] as? String ?? "alarm", name: d["name"] as? String ?? "YAiPlay Radio", url: url)
        let fade = (d["fadeSec"] as? NSNumber)?.doubleValue ?? 20
        YAiPlayer.shared.playItem(it, fade: max(5, fade))
    }

    #if canImport(AlarmKit)
    @available(iOS 26.0, *)
    private static func setSystem(_ hour: Int, _ minute: Int, _ days: [Int], _ name: String) async -> Bool {
        let m = AlarmManager.shared
        guard (try? await m.requestAuthorization()) == .authorized else { return false }
        let radio = AlarmButton(text: "Включить радио", textColor: .white, systemImageName: "radio")
        let title = LocalizedStringResource(stringLiteral: "Будильник · \(name)")
        let alert: AlarmPresentation.Alert
        if #available(iOS 26.1, *) {
            alert = AlarmPresentation.Alert(title: title, secondaryButton: radio, secondaryButtonBehavior: .custom)
        } else {
            alert = AlarmPresentation.Alert(title: title, stopButton: AlarmButton(text: "Стоп", textColor: .white, systemImageName: "stop.fill"), secondaryButton: radio, secondaryButtonBehavior: .custom)
        }
        let week: [Locale.Weekday] = [.sunday, .monday, .tuesday, .wednesday, .thursday, .friday, .saturday]
        let repeats: Alarm.Schedule.Relative.Recurrence = days.isEmpty ? .never : .weekly(days.filter { (0..<7).contains($0) }.map { week[$0] })
        let schedule = Alarm.Schedule.relative(.init(time: .init(hour: hour, minute: minute), repeats: repeats))
        let attributes = AlarmAttributes<YAiAlarmMeta>(presentation: AlarmPresentation(alert: alert), metadata: YAiAlarmMeta(), tintColor: Color(red: 0.38, green: 0.25, blue: 0.85))
        do {
            _ = try await m.schedule(id: uuid, configuration: .alarm(schedule: schedule, attributes: attributes, secondaryIntent: YAiAlarmRadioIntent()))
            return true
        } catch {
            NSLog("[YAi] alarm: %@", "\(error)")
            return false
        }
    }
    #endif
}

#if canImport(AlarmKit)
@available(iOS 26.0, *)
nonisolated struct YAiAlarmMeta: AlarmMetadata {}

@available(iOS 26.0, *)
struct YAiAlarmRadioIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Включить радио"
    static var isDiscoverable: Bool = false
    static var openAppWhenRun: Bool = true

    init() {}

    func perform() async throws -> some IntentResult {
        try? AlarmManager.shared.stop(id: YAiAlarm.uuid)
        await YAiAlarm.ring()
        return .result()
    }
}
#endif
