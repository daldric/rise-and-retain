//
//  EditAlarm.swift
//  rise-and-retain
//
//  Created by Dillon Aldrich on 1/31/26.
//


import SwiftUI

struct EditAlarmView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var settings: AppSettings
    
    var body: some View {
        if let index = settings.alarms.firstIndex(where: { $0.id == settings.alarmToEdit.id }) {
            HStack {
                Button(action: {
                    dismiss()
                }) {
                    VStack {
                        Image(systemName: "arrowshape.backward.fill")
                        Text("Back")
                    }
                }
                .padding(.leading)
                
                Spacer()
                
                Text("Edit Alarm")
                    .padding(.trailing)
                
                Spacer()
                
                Button(action: {
                    print("Alarm updated")
                    settings.alarms[index] = settings.alarmToEdit
                    
                    // force a re-sort
                    settings.alarms = settings.alarms
                    dismiss()
                }) {
                    VStack {
                        Image(systemName: "checkmark")
                        Text("Update")
                    }
                }
                .padding(.trailing)
            }
            .padding(.top)
            
            Form {
                HStack {
                    Text("Label")
                        .padding(.leading)
                    Spacer()
                    TextField("Alarm", text: $settings.alarmToEdit.title)
                        .multilineTextAlignment(.trailing)
                        .padding(.trailing)
                }
                
                Section(header: Text("Time")) {
                    HStack {
                        Picker("Hour", selection: $settings.alarmToEdit.alarmTime.hour) {
                            ForEach(1..<13, id: \.self) { number in
                                Text("\(number)")
                                    .tag(number)
                            }
                        }
                        .pickerStyle(.wheel)
                        
                        Picker("Minute", selection: $settings.alarmToEdit.alarmTime.minute) {
                            ForEach(0..<60, id: \.self) { number in
                                Text("\(String(format: "%02d", number))")
                                    .tag(number)
                            }
                        }
                        .pickerStyle(.wheel)
                        
                        Picker("AM / PM", selection: $settings.alarmToEdit.alarmTime.meridiem) {
                            ForEach(Meridiem.allCases, id: \.self) { value in
                                Text(value.rawValue.uppercased())
                                    .tag(value)
                            }
                        }
                        .pickerStyle(.wheel)
                    }
                }
                
                Section(header: Text("Repeat")) {
                    List {
                        ForEach(Weekday.allCases) { day in
                            Toggle(day.fullName, isOn: Binding(
                                get: { settings.alarmToEdit.recurrence.days.contains(day) },
                                set: { isOn in
                                    if isOn {
                                        settings.alarmToEdit.recurrence.days.insert(day)
                                    } else {
                                        settings.alarmToEdit.recurrence.days.remove(day)
                                    }
                                }
                            ))
                        }
                    }
                    
                }
                
            }
            .navigationBarBackButtonHidden(true)
        }
        
        
    }
        
}

#Preview {
    AddAlarmView()
}
