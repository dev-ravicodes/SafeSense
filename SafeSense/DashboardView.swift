//
//  DashboardView.swift
//  SafeSense
//
//  Created by Ravi on 04/11/26.
//

import SwiftUI


struct DashboardView: View {

    var onOpenActivity: () -> Void = {}
    var onOpenSafety: () -> Void = {}
    var onOpenHistory: () -> Void = {}
    var onOpenSettings: () -> Void = {}

    @ObservedObject var motionDataManager: MotionDataManager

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
                HStack {

                    VStack(alignment: .leading, spacing: 5) {

                        Text("SAFESENSE")
                            .font(.caption.bold())
                            .tracking(2)
                            .foregroundStyle(accentColor)

                        Text("Hello, Welcome!")
                            .font(.title.bold())
                            .foregroundStyle(.white)

                        Text("Your personal safety companion")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.65))
                    }

                    Spacer()

                    Image(systemName: "shield.lefthalf.filled")
                        .font(.system(size: 25, weight: .semibold))
                        .foregroundStyle(accentColor)
                        .frame(width: 55, height: 55)
                        .background(cardColor)
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                }

                // Safety Status
                VStack(alignment: .leading, spacing: 16) {

                    HStack {

                        Label(
                            "SAFETY STATUS",
                            systemImage: "shield.checkered"
                        )
                        .font(.caption.bold())
                        .tracking(1)
                        .foregroundStyle(.white.opacity(0.7))

                        Spacer()

                        Circle()
                            .fill(
                                motionDataManager.isRecording
                                ? accentColor : .orange
                            )
                            .frame(width: 9, height: 9)

                        Text(
                            motionDataManager.isRecording
                            ? "Monitoring active"
                            : "Monitoring inactive"
                        )
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                    }

                    Text("Stay aware.\nStay safe.")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundStyle(.white)

                    Text(
                        motionDataManager.isRecording
                        ? "SafeSense is currently reading your motion sensors."
                        : "Start activity monitoring to view your movement status."
                    )
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.7))
                    .fixedSize(horizontal: false, vertical: true)

                    // Start / Stop Monitoring
                    Button {

                        if motionDataManager.isRecording {
                            motionDataManager.stopRecording()
                        } else {
                            motionDataManager.startRecording()
                        }

                    } label: {

                        HStack {

                            Image(
                                systemName: motionDataManager.isRecording
                                ? "stop.fill" : "play.fill"
                            )

                            Text(
                                motionDataManager.isRecording
                                ? "Stop Monitoring" : "Start Monitoring"
                            )
                            .fontWeight(.semibold)
                        }
                        .foregroundStyle(backgroundColor)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(
                            motionDataManager.isRecording
                            ? Color.orange : accentColor
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
                .padding(20)
                .background(
                    LinearGradient(
                        colors: [
                            Color(red: 0.08, green: 0.27, blue: 0.32),
                            cardColor
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 24))

                // Live Activity Overview
                VStack(alignment: .leading, spacing: 14) {

                    sectionTitle("Activity Overview")

                    HStack(spacing: 15) {

                        Image(
                            systemName: activityIcon
                        ).font(.system(size: 27))
                            .foregroundStyle(accentColor)
                            .frame(width: 55, height: 55)
                            .background(backgroundColor)
                            .clipShape(RoundedRectangle(cornerRadius: 15))

                        VStack(alignment: .leading, spacing: 5) {

                            Text("Current Activity")
                                .font(.headline)
                                .foregroundStyle(.white)

                            Text(motionDataManager.predictedActivity)
                                .font(.subheadline.bold())
                                .foregroundStyle(accentColor)
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .foregroundStyle(.white.opacity(0.6))
                    }
                    .padding(16)
                    .background(cardColor)
                    .clipShape(RoundedRectangle(cornerRadius: 18))

                    HStack {

                        VStack(alignment: .leading, spacing: 5) {
                            Text("Samples Collected")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.6))

                            Text("\(motionDataManager.samples.count)")
                                .font(.title2.bold())
                                .foregroundStyle(.white)
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 5) {
                            Text("Sensor Status")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.6))

                            Text(
                                motionDataManager.isRecording
                                ? "Connected" : "Stopped"
                            )
                            .font(.subheadline.bold())
                            .foregroundStyle(
                                motionDataManager.isRecording
                                ? accentColor : .orange
                            )
                        }
                    }
                    .padding(16)
                    .background(cardColor)
                    .clipShape(RoundedRectangle(cornerRadius: 18))

                    Button(action: onOpenActivity) {

                        HStack {
                            Text("View Live Activity")
                                .fontWeight(.semibold)

                            Spacer()

                            Image(systemName: "arrow.right")
                        }
                        .foregroundStyle(accentColor)
                        .padding(.vertical, 8)
                    }
                    .buttonStyle(.plain)
                }

                // Quick Access
                VStack(alignment: .leading, spacing: 14) {

                    sectionTitle("Quick Access")

                    HStack(spacing: 12) {

                        quickAction(
                            title: "Safety",
                            subtitle: "Alert workflow",
                            icon: "shield",
                            action: onOpenSafety
                        )

                        quickAction(
                            title: "History",
                            subtitle: "Past recordings",
                            icon: "clock.arrow.circlepath",
                            action: onOpenHistory
                        )
                    }

                    HStack(spacing: 12) {

                        quickAction(
                            title: "Settings",
                            subtitle: "App preferences",
                            icon: "gearshape",
                            action: onOpenSettings
                        )

                        quickAction(
                            title: "Monitoring",
                            subtitle: "Sensor readings",
                            icon: "waveform.path",
                            action: onOpenActivity
                        )
                    }
                }

                // Disclaimer
                HStack(alignment: .top, spacing: 10) {

                    Image(systemName: "info.circle")
                        .foregroundStyle(accentColor)

                    Text(
                        "SafeSense is a prototype personal safety assistant. It is not a certified emergency response system."
                    )
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.65))
                }
                .padding(14)
                .background(cardColor)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .padding(20)
        }
        .background(backgroundColor.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }

    private func sectionTitle(_ title: String) -> some View {

        Text(title)
            .font(.headline.bold())
            .foregroundStyle(.white)
    }
    
    private var activityIcon: String {
        switch motionDataManager.predictedActivity {
        case "Sitting":
            return "figure.seated"
        case "Walking":
            return "figure.walk"
        case "Running":
            return "figure.run"
        default:
            return "waveform"
        }
    }

    private func quickAction(
        title: String,
        subtitle: String,
        icon: String,
        action: @escaping () -> Void
    ) -> some View {

        Button(action: action) {

            VStack(alignment: .leading, spacing: 12) {

                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundStyle(accentColor)

                Text(title)
                    .font(.headline)
                    .foregroundStyle(.white)

                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.65))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(cardColor)
            .clipShape(RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(.plain)
    }
}
