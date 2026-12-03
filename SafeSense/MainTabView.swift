//
//  MainTabView.swift
//  SafeSense
//
//  Created by Ravi on 04/11/26.
//

import SwiftUI

struct MainTabView: View {
    
    @State private var selectedTab = 0
    @StateObject private var motionDataManager = MotionDataManager()
    
    var body: some View {
        TabView(selection: $selectedTab) {

            DashboardView(
                onOpenActivity: {
                    selectedTab = 1
                },
                onOpenSafety: {
                    selectedTab = 2
                },
                onOpenHistory: {
                    selectedTab = 3
                },
                onOpenSettings: {
                    selectedTab = 4
                }, motionDataManager: motionDataManager

            )
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }
            .tag(0)

            LiveActivity(motionDataManager: motionDataManager)
                .tabItem {
                    Label("Activity", systemImage: "waveform.path")
                }
                .tag(1)

            SafetyView(
                motionDataManager: motionDataManager,
                fallDetectionManager: motionDataManager.fallDetectionManager
            ).tabItem {
                    Label("Safety", systemImage: "shield.lefthalf.filled")
                }
                .tag(2)
            

            HistoryView(motionDataManager: motionDataManager)
                .tabItem {
                    Label("History", systemImage: "clock")
                }
                .tag(3)

            SettingsView(motionDataManager: motionDataManager)
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
                .tag(4)
        }
        .tint(Color(
            red: 0.15,
            green: 0.85,
            blue: 0.75
        ))
        .preferredColorScheme(.dark)
    }
}

#Preview {
    MainTabView()
}
