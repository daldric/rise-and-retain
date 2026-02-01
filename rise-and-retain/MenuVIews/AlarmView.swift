//
//  AlarmView.swift
//  rise-and-retain
//
//  Created by Dillon Aldrich on 1/30/26.
//

import SwiftUI
import AlarmKit

struct AlarmView: View {
    @EnvironmentObject var settings: AppSettings
    @State private var editing: Bool = false
    
    var body: some View {
            HStack {
                Button(action: {
                    print("Changed edit mode")
                    editing = !editing
                }) {
                    VStack {
                        if editing {
                            Image(systemName: "checkmark")
                            Text("Done")
                        } else {
                            Image(systemName: "pencil")
                            Text("Edit")
                        }
                    }
                }
                .padding(.leading)
                
                Spacer()
                
                Text("Alarms")
                    .padding()
                
                Spacer()
                
                
                Button(action: {
                    settings.showAddAlarmView = true
                }) {
                    VStack {
                        Image(systemName: "plus")
                        Text("Add")
                    }
                }
                
            }
            .padding(.trailing)
            
        List{
            ForEach(settings.sortedAlarms) { alarm in
                if let index = settings.alarms.firstIndex(where: { $0.id == alarm.id }) {
                    HStack {
                        if editing {
                            Button(action: {
                                print("Deleted alarm")
                                settings.alarms.remove(at: index)
                                do {
                                    let _ = try AlarmManager.shared.cancel(id: settings.alarms[index].id)
                                } catch {
                                    print("alarm was not scheduled")
                                }
                            }) {
                                Image(systemName: "trash.fill")
                            }
                            .buttonStyle(.borderless)
                        }
                        
                        Button(action: {
                            if editing {
                                print("Editing alarm")
                                settings.alarmToEdit = settings.alarms[index]
                                settings.showEditAlarmView = true
                            }
                        }) {
                            VStack {
                                HStack {
                                    
                                    Text(timeToString(alarmTime: alarm.alarmTime))
                                    
                                    Spacer()
                                    
                                    Toggle("", isOn: $settings.alarms[index].enabled)
                                        .labelsHidden()
                                    
                                }
                                HStack {
                                    Text(alarm.title)
                                    Spacer()
                                    Text(recurrenceToString(recurrence: alarm.recurrence))
                                }
                            }
                        }
                        .buttonStyle(.borderless)
                    }
                }
            }
        }
    }
    
}

#Preview {
    ContentView()
}
