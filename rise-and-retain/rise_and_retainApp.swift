//
//  rise_and_retainApp.swift
//  rise-and-retain
//
//  Created by Dillon Aldrich on 1/30/26.
//

import SwiftUI

@main
struct rise_and_retainApp: App {
    @StateObject private var settings = AppSettings()
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(settings)
                .task {
                    await settings.authorize()
                }
        }
    }
}
