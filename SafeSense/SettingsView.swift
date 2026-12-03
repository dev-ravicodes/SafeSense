//
//  SettingsView.swift
//  SafeSense
//
//  Created by Ravi on 04/11/26.
//

import SwiftUI


struct SettingsView: View {

    @ObservedObject var motionDataManager: MotionDataManager

    @State private var showClearConfirmation = false
    @State private var showClearHistoryConfirmation = false

    private let backgroundColor = Color(
        red: 0.035, green: 0.065, blue: 0.12
    )

    private let cardColor = Color(
        red: 0.075, green: 0.12, blue: 0.19
    )

    private let accentColor = Color(
        red: 0.15, green: 0.85, blue: 0.75
    )

    var body: some View {

        ScrollView(showsIndicators: false) {

            VStack(alignment: .leading, spacing: 24) {

                // Header
                VStack(alignment: .leading, spacing: 6) {

                    Text("PREFERENCES")
                        .font(.caption.bold())
                        .tracking(2)
                        .foregroundStyle(accentColor)

                    Text("Settings")
                        .font(.largeTitle.bold())
                        .foregroundStyle(.white)

                    Text("Manage your SafeSense application")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.65))
                }

                // Application Information
                VStack(alignment: .leading, spacing: 16) {

                    Label("APPLICATION", systemImage: "app")
                        .font(.caption.bold())
                        .tracking(1)
                        .foregroundStyle(accentColor)

                    HStack(spacing: 14) {

                        Image(systemName: "shield.lefthalf.filled")
                            .font(.system(size: 30))
                            .foregroundStyle(accentColor)
                            .frame(width: 60, height: 60)
                            .background(backgroundColor)
                            .clipShape(RoundedRectangle(cornerRadius: 16))

                        VStack(alignment: .leading, spacing: 5) {

                            Text("SafeSense")
                                .font(.headline)
                                .foregroundStyle(.white)

                            Text("Personal Safety Assistant")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.65))

                            Text("Version 1.0")
                                .font(.caption2)
                                .foregroundStyle(accentColor)
                        }
                    }
                }
                .padding(20)
                .background(cardColor)
                .clipShape(RoundedRectangle(cornerRadius: 20))

                // Data Management
                VStack(alignment: .leading, spacing: 16) {

                    Label("DATA MANAGEMENT", systemImage: "externaldrive")
                        .font(.caption.bold())
                        .tracking(1)
                        .foregroundStyle(accentColor)

                    // Export CSV
                    Button {
                        motionDataManager.exportCSV()
                    } label: {
                        settingsRow(
                            icon: "doc.text",
                            title: "Export Activity Data",
                            subtitle: "Export recorded sensor data as CSV"
                        )
                    }
                    .buttonStyle(.plain)
                    .disabled(
                        motionDataManager.samples.isEmpty ||
                        motionDataManager.isRecording
                    )
                    .opacity(
                        motionDataManager.samples.isEmpty ||
                        motionDataManager.isRecording ? 0.5 : 1
                    )

                    // Share exported CSV
                    if let exportURL = motionDataManager.exportURL {

                        ShareLink(item: exportURL) {
                            Label(
                                "Share CSV File",
                                systemImage: "square.and.arrow.up"
                            )
                            .font(.subheadline.bold())
                            .foregroundStyle(accentColor)
                        }
                    }

                    if !motionDataManager.exportMessage.isEmpty {
                        Text(motionDataManager.exportMessage)
                            .font(.caption)
                            .foregroundStyle(accentColor)
                    }

                    Text("\(motionDataManager.samples.count) recorded samples")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.6))

                    Divider()
                        .overlay(.white.opacity(0.12))

                    // Clear recorded data
                    Button {
                        showClearConfirmation = true
                    } label: {
                        settingsRow(
                            icon: "trash",
                            title: "Clear Recorded Data",
                            subtitle: "Delete current activity samples"
                        )
                    }
                    .buttonStyle(.plain)
                    .disabled(
                        motionDataManager.samples.isEmpty ||
                        motionDataManager.isRecording
                    )
                    .opacity(
                        motionDataManager.samples.isEmpty ||
                        motionDataManager.isRecording ? 0.5 : 1
                    )
                    Divider()
                        .overlay(.white.opacity(0.12))

                    Button {
                        showClearHistoryConfirmation = true
                    } label: {
                        settingsRow(
                            icon: "clock.badge.xmark",
                            title: "Clear Activity History",
                            subtitle: "Delete permanently saved activity events"
                        )
                    }
                    .buttonStyle(.plain)
                    .disabled(motionDataManager.activityLogs.isEmpty)
                    .opacity(
                        motionDataManager.activityLogs.isEmpty ? 0.5 : 1
                    )
                }
                .padding(20)
                .background(cardColor)
                .clipShape(RoundedRectangle(cornerRadius: 20))

                // About SafeSense
                VStack(alignment: .leading, spacing: 16) {

                    Label("ABOUT SAFESENSE", systemImage: "info.circle")
                        .font(.caption.bold())
                        .tracking(1)
                        .foregroundStyle(accentColor)

                    Text("SafeSense is an academic iOS project that explores smartphone motion sensors and machine learning for activity recognition and potential fall detection.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.7))

                    Divider()
                        .overlay(.white.opacity(0.12))

                    Text("Technology Stack")
                        .font(.headline)
                        .foregroundStyle(.white)

                    technologyRow("SwiftUI", detail: "User Interface")
                    technologyRow("Core Motion", detail: "Motion Sensors")
                    technologyRow("Core ML", detail: "Activity Classification")
                    technologyRow("Python", detail: "Model Training")
                }
                .padding(20)
                .background(cardColor)
                .clipShape(RoundedRectangle(cornerRadius: 20))

                // Disclaimer
                Text("SafeSense is a prototype and is not a certified emergency response system.")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.55))
                    .padding(.bottom, 15)
            }
            .padding(20)
        }
        .background(backgroundColor.ignoresSafeArea())
        .preferredColorScheme(.dark)

        .confirmationDialog(
            "Clear Recorded Data?",
            isPresented: $showClearConfirmation,
            titleVisibility: .visible
        ) {
            Button("Clear All Samples", role: .destructive) {
                motionDataManager.clearRecordedSamples()
            }

            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This will delete the currently recorded sensor samples.")
        }
        .confirmationDialog(
            "Clear Activity History?",
            isPresented: $showClearHistoryConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete Activity History", role: .destructive) {
                motionDataManager.clearActivityLogs()
            }

            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This will permanently delete all saved activity events.")
        }
    }

    private func settingsRow(
        icon: String,
        title: String,
        subtitle: String
    ) -> some View {

        HStack(spacing: 12) {

            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(accentColor)
                .frame(width: 42, height: 42)
                .background(backgroundColor)
                .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 4) {

                Text(title)
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)

                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.6))
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundStyle(.white.opacity(0.4))
        }
        .contentShape(Rectangle())
    }

    private func technologyRow(
        _ title: String,
        detail: String
    ) -> some View {

        HStack {

            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.white)

            Spacer()

            Text(detail)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.6))
        }
    }
        
}

#Preview {
    SettingsView(motionDataManager: MotionDataManager())
}

