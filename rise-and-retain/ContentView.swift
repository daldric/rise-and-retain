//
//  ContentView.swift
//  rise-and-retain
//
//  Created by Dillon Aldrich on 1/30/26.
//

import SwiftUI

struct ContentView: View {
    
    @EnvironmentObject private var settings: AppSettings
    
    var body: some View {
        
        if(!settings.alarmPermissionsGranted) {
            Image(systemName: "exclamationmark.circle.fill")
                .foregroundStyle(.red)
                .help("Alarm settings disabled and the app will not trigger alarms properly")
        }
        
        NavigationStack {
            TabView {
                Tab("Alarms", systemImage: "alarm") {
                    AlarmView()
                        .environmentObject(settings)
                }
                
                Tab("Retention", systemImage: "questionmark.app.fill"){
                    
                }
                
                Tab("Genres", systemImage: "books.vertical"){
                    
                }
                Tab("Account", systemImage: "person.fill"){
                    
                }
            }
            
            .navigationDestination(isPresented: $settings.showAddAlarmView) {
                AddAlarmView()
                    .environmentObject(settings)
            }
            
            .navigationDestination(isPresented: $settings.showEditAlarmView) {
                EditAlarmView()
                    .environmentObject(settings)
            }
        }
            
    }
}

#Preview {
    ContentView()
}
