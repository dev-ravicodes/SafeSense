//
//  LiveActivity.swift
//  SafeSense
//
//  Created by Ravi on 04/11/26.
//

import SwiftUI


struct LiveActivity: View {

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
                VStack(alignment: .leading, spacing: 6) {

                    Text("LIVE MONITORING")
                        .font(.caption.bold())
                        .tracking(2)
                        .foregroundStyle(accentColor)

                    Text("Live Activity")
                        .font(.largeTitle.bold())
                        .foregroundStyle(.white)

                    Text("Monitor your movement using AI")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.65))
                }

                // AI Activity Prediction
                VStack(alignment: .leading, spacing: 16) {

                    Label(
                        "AI ACTIVITY PREDICTION",
                        systemImage: "brain.head.profile"
                    )
                    .font(.caption.bold())
                    .tracking(1)
                    .foregroundStyle(.white.opacity(0.7))

                    HStack(spacing: 15) {

                        Image(systemName: activityIcon)
                            .font(.system(size: 35))
                            .foregroundStyle(accentColor)
                            .frame(width: 65, height: 65)
                            .background(backgroundColor)
                            .clipShape(
                                RoundedRectangle(cornerRadius: 18)
                            )

                        VStack(alignment: .leading, spacing: 5) {

                            Text(motionDataManager.predictedActivity)
                                .font(.title2.bold())
                                .foregroundStyle(.white)

                            Text(motionDataManager.predictionMessage.isEmpty
                                 ? "Waiting for sensor data"
                                 : motionDataManager.predictionMessage)
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.65))
                        }
                    }
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(cardColor)
                .clipShape(RoundedRectangle(cornerRadius: 22))

                // Accelerometer
                sensorCard(
                    title: "Accelerometer",
                    subtitle: "Device acceleration (g)",
                    icon: "move.3d",
                    values: [
                        "X: \(format(motionDataManager.accelerationX))",
                        "Y: \(format(motionDataManager.accelerationY))",
                        "Z: \(format(motionDataManager.accelerationZ))"
                    ]
                )

                // Gyroscope
                sensorCard(
                    title: "Gyroscope",
                    subtitle: "Device rotation (rad/s)",
                    icon: "gyroscope",
                    values: [
                        "X: \(format(motionDataManager.rotationX))",
                        "Y: \(format(motionDataManager.rotationY))",
                        "Z: \(format(motionDataManager.rotationZ))"
                    ]
                )

                // Monitoring Session
                VStack(alignment: .leading, spacing: 14) {

                    Label(
                        "MONITORING SESSION",
                        systemImage: "waveform.path"
                    )
                    .font(.caption.bold())
                    .tracking(1)
                    .foregroundStyle(.white.opacity(0.7))

                    HStack {

                        VStack(alignment: .leading, spacing: 5) {

                            Text("Status")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.6))

                            Text(
                                motionDataManager.isRecording
                                ? "Monitoring Active"
                                : "Monitoring Inactive"
                            )
                            .font(.headline)
                            .foregroundStyle(
                                motionDataManager.isRecording
                                ? accentColor
                                : .orange
                            )
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 5) {

                            Text("Samples")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.6))

                            Text("\(motionDataManager.samples.count)")
                                .font(.headline)
                                .foregroundStyle(.white)
                        }
                    }

                    Button {

                        if motionDataManager.isRecording {
                            motionDataManager.stopRecording()
                        } else {
                            motionDataManager.startRecording()
                        }

                    } label: {

                        Label(
                            motionDataManager.isRecording
                            ? "Stop Monitoring"
                            : "Start Monitoring",
                            systemImage: motionDataManager.isRecording
                            ? "stop.fill"
                            : "play.fill"
                        )
                        .fontWeight(.semibold)
                        .foregroundStyle(backgroundColor)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(
                            motionDataManager.isRecording
                            ? Color.orange
                            : accentColor
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }

                    Text(motionDataManager.sensorMessage)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.65))
                }
                .padding(20)
                .background(cardColor)
                .clipShape(RoundedRectangle(cornerRadius: 22))

                // Disclaimer
                Text(
                    "Activity predictions are experimental and should not be relied upon for emergency decisions."
                )
                .font(.caption)
                .foregroundStyle(.white.opacity(0.55))
                .padding(.bottom, 15)
            }
            .padding(20)
        }
        .background(backgroundColor.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }

    private var activityIcon: String {

        switch motionDataManager.predictedActivity.lowercased() {
        case "walking":
            return "figure.walk"
        case "running":
            return "figure.run"
        case "sitting":
            return "figure.seated.side"
        default:
            return "waveform"
        }
    }

    private func format(_ value: Double) -> String {
        String(format: "%.3f", value)
    }

    private func sensorCard(
        title: String,
        subtitle: String,
        icon: String,
        values: [String]
    ) -> some View {

        VStack(alignment: .leading, spacing: 15) {

            HStack(spacing: 12) {

                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(accentColor)

                VStack(alignment: .leading, spacing: 4) {

                    Text(title)
                        .font(.headline)
                        .foregroundStyle(.white)

                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.6))
                }
            }

            HStack(spacing: 10) {

                ForEach(values, id: \.self) { value in

                    Text(value)
                        .font(.subheadline.monospaced())
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(backgroundColor)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
        }
        .padding(18)
        .background(cardColor)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}
