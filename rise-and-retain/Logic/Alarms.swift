//
//  Alarms.swift
//  rise-and-retain
//
//  Created by Dillon Aldrich on 1/30/26.
//

import SwiftUI
import AlarmKit
import ActivityKit

struct AlarmInstance: Identifiable, Codable {
    let id: UUID
    var title: String
    var enabled: Bool
    var hasTrivia: Bool
    var genre: String
    var alarmTime: AlarmTime
    var recurrence: Repeat
    var snoozeTimeMins: Int
    var sound: String // will need to be updated eventually
    
    init(
        id: UUID = UUID(),
        title: String = "",
        enabled: Bool = true,
        hasTrivia: Bool = true,
        genre: String = "ASOIAF",
        alarmTime: AlarmTime = AlarmTime(hour: 12, minute: 0, meridiem: .PM),
        recurrence: Repeat = Repeat(),
        snoozeTimeMins: Int = 0,
        sound: String = "default"
    ) {
        self.id = id
        self.title = title
        self.enabled = enabled
        self.hasTrivia = hasTrivia
        self.genre = genre
        self.alarmTime = alarmTime
        self.recurrence = recurrence
        self.snoozeTimeMins = snoozeTimeMins
        self.sound = sound
    }
    
}

// NEED TO SWAP OUT ALARMKIT FOR THE REGULAR KIT FOR NOW
// APPLE DEVELOPER ACCOUNT IS $99/YEAR

func scheduleAlarm(alarm: AlarmInstance) async -> Bool {
    let snoozeTime = Alarm.CountdownDuration(preAlert: 0, postAlert: (60 * Double(alarm.snoozeTimeMins)))
    var hour = alarm.alarmTime.hour
    if alarm.alarmTime.meridiem == .PM {
        hour += 12
    }
    let time = Alarm.Schedule.Relative.Time(hour: hour, minute: alarm.alarmTime.minute)
    
    // set the recurrence based on the configured recurrence
    var recurrenceArr: [Locale.Weekday] = []
    for weekday in alarm.recurrence.days {
        recurrenceArr.append(weekday.locale)
    }
    
    let recurrence = Alarm.Schedule.Relative.Recurrence.weekly(recurrenceArr)
    
    let schedule = Alarm.Schedule.Relative(time: time, repeats: recurrence)
    
    let alertPresentation = AlarmPresentation.Alert(
        title: "\(alarm.title)",
        secondaryButton: nil,
        secondaryButtonBehavior: nil
    )
    
    //let metadata = AppAlarmMetadata(label: "Fuck off", iconName: "checkmark")
    
    let attributes = AlarmAttributes<AppAlarmMetadata>(
        presentation: AlarmPresentation(alert: alertPresentation),
        tintColor: .green
    )
    
    
    // finalized configuration
    let configuration = AlarmManager.AlarmConfiguration(countdownDuration: snoozeTime, schedule: .relative(schedule), attributes: attributes, secondaryIntent: nil, sound: .default)
    
    do {
        let _ = try await AlarmManager.shared.schedule(id: alarm.id, configuration: configuration)
        print("Alarm scheduled")
        return true
    } catch {
        print("Failed to schedule alarm. Error: \(error)")
        return false
    }
}

func updateRealAlarms() async {
    do {
        let currentAlarms = try AlarmManager.shared.alarms
    } catch {
        
    }
    
}

// custom metadata
struct AppAlarmMetadata: AlarmMetadata {
    let label: String
    let iconName: String
}


struct AlarmTime: Codable, Comparable {
    var hour: Int
    var minute: Int
    var meridiem: Meridiem
    
    init(
        hour: Int = 1,
        minute: Int = 0,
        meridiem: Meridiem = .PM
    ) {
        self.hour = hour
        self.minute = minute
        self.meridiem = meridiem
    }
    
    static func < (lhs: AlarmTime, rhs: AlarmTime) -> Bool {
        if(lhs.meridiem == .AM && rhs.meridiem == .PM) {
            return true
        } else if((lhs.hour == 12 && rhs.hour != 12) || rhs.hour != 12 && lhs.hour < rhs.hour) {
            return true
        }
            
        return lhs.minute < rhs.minute
    }
}

func timeToString(alarmTime: AlarmTime) -> String {
    let minutes = String(format: "%02d", alarmTime.minute)
    return "\(alarmTime.hour):\(minutes) \(alarmTime.meridiem)"
}

enum Meridiem: String, Codable, CaseIterable {
    case AM
    case PM
}

struct Repeat: Codable {
    var days: Set<Weekday> = []
}

func recurrenceToString(recurrence: Repeat) -> String {
    var returnStr: String = ""
    
    var first = true
    
    for day in recurrence.days.sorted() {
        if !first {
            returnStr += ", "
        } else {
            returnStr = "Every "
        }
        returnStr += day.abbrev
        
        first = false
    }
    
    return returnStr
}

enum Weekday: Int, CaseIterable, Codable, Identifiable, Comparable {
    case monday = 1
    case tuesday
    case wednesday
    case thursday
    case friday
    case saturday
    case sunday

    var id: Int { rawValue }

    var fullName: String {
        rawValue == 1 ? "Monday" :
        rawValue == 2 ? "Tuesday" :
        rawValue == 3 ? "Wednesday" :
        rawValue == 4 ? "Thursday" :
        rawValue == 5 ? "Friday" :
        rawValue == 6 ? "Saturday" : "Sunday"
    }
    
    // for use in the actual scheduler
    var locale: Locale.Weekday {
        rawValue == 1 ? .monday :
        rawValue == 2 ? .tuesday :
        rawValue == 3 ? .wednesday :
        rawValue == 4 ? .thursday :
        rawValue == 5 ? .friday :
        rawValue == 6 ? .saturday : .sunday
    }

    var abbrev: String {
        fullName.prefix(3).capitalized
    }
    
    static func < (lhs: Weekday, rhs: Weekday) -> Bool {
        return lhs.rawValue < rhs.rawValue
    }
}
