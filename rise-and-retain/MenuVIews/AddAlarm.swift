//
//  AddAlarm.swift
//  rise-and-retain
//
//  Created by Dillon Aldrich on 1/30/26.
//

import SwiftUI

struct AddAlarmView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var settings: AppSettings
    @State private var newAlarm: AlarmInstance = AlarmInstance()
    
    var body: some View {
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
            
            Text("Add Alarm")
                .padding(.trailing)
            
            Spacer()
            
            Button(action: {
                var success = true
                // actually schedule the alarm
                Task{
                    await settings.authorize()
                    success = await scheduleAlarm(alarm: newAlarm)
                    if success {
                        print("Alarm added")
                        settings.alarms.append(newAlarm)
                    } else {
                        print("Failed to add alarm")
                    }
                }
                
                
                
                dismiss()
            }) {
                VStack {
                    Image(systemName: "checkmark")
                    Text("Add")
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
                TextField("Alarm", text: $newAlarm.title)
                    .multilineTextAlignment(.trailing)
                    .padding(.trailing)
            }
            
            Section(header: Text("Time")) {
                HStack {
                    Picker("Hour", selection: $newAlarm.alarmTime.hour) {
                        ForEach(1..<13, id: \.self) { number in
                            Text("\(number)")
                                .tag(number)
                        }
                    }
                    .pickerStyle(.wheel)
                    
                    Picker("Minute", selection: $newAlarm.alarmTime.minute) {
                        ForEach(0..<60, id: \.self) { number in
                            Text("\(String(format: "%02d", number))")
                                .tag(number)
                        }
                    }
                    .pickerStyle(.wheel)
                    
                    Picker("AM / PM", selection: $newAlarm.alarmTime.meridiem) {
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
                            get: { newAlarm.recurrence.days.contains(day) },
                            set: { isOn in
                                if isOn {
                                    newAlarm.recurrence.days.insert(day)
                                } else {
                                    newAlarm.recurrence.days.remove(day)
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

#Preview {
    AddAlarmView()
}
