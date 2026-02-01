//
//  GlobalVars.swift
//  rise-and-retain
//
//  Created by Dillon Aldrich on 1/30/26.
//

import Foundation
import Combine
import AlarmKit
import SwiftUI

class AppSettings: ObservableObject {
    @Published var showAddAlarmView: Bool = false // global boolean
    
    @Published var showEditAlarmView: Bool = false
    
    @Published var alarmPermissionsGranted: Bool = false
    
    @Published var alarmToEdit: AlarmInstance = AlarmInstance()
    
    @Published var alarms: [AlarmInstance] = [] {
        didSet {
            // save the alarms on changes to any of the alarms (including adds/deletes and edits)
            saveAlarms()
        }
    }
    
    var sortedAlarms: [AlarmInstance] {
        alarms.sorted { $0.alarmTime < $1.alarmTime }
    }
    
    init() {
        loadAlarms()
    }

    private func loadAlarms() {
        if let data = UserDefaults.standard.data(forKey: "alarms"),
            let decoded = try? JSONDecoder().decode([AlarmInstance].self, from: data) {
            alarms = decoded
        }
    }
    
    private func saveAlarms() {
        let data = try? JSONEncoder().encode(alarms)
        UserDefaults.standard.set(data, forKey: "alarms")
        print("saved alarms")
    }
    
    func authorize() async {
        switch AlarmManager.shared.authorizationState {
        case .notDetermined:
            do {
                let manager = AlarmManager.shared
                let success = try await manager.requestAuthorization()
                alarmPermissionsGranted = success == .authorized
            } catch {
                alarmPermissionsGranted = false
            }
        case .denied:
            alarmPermissionsGranted = false
        case .authorized:
            alarmPermissionsGranted = true
        @unknown default:
            fatalError()
        }
        
        
    }
    
}
