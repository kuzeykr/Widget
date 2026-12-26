import Foundation

enum AppStorageStore {
    static let suiteName = "group.com.hello.aestheticwidgets"
    static var defaults: UserDefaults {
        UserDefaults(suiteName: suiteName) ?? .standard
    }

    static func registerDefaults() {
        defaults.register(defaults: [
            "quote": "Your only limit is the one you accept.",
            "taskOne": "Plan the day",
            "taskOneDone": false,
            "taskTwo": "Take a mindful break",
            "taskTwoDone": false,
            "taskThree": "Move with intention",
            "taskThreeDone": false,
            "weatherCity": "Istanbul",
            "weatherTemp": "18°",
            "weatherCondition": "Partly cloudy",
            "countdownTitle": "Next adventure",
            "countdownDate": "2030-01-01T12:00:00Z",
            "shortcutName": "Open",
            "shortcutURL": "https://www.apple.com"
        ])
    }
}
