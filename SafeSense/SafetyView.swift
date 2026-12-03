
import SwiftUI

struct SafetyView: View {

    @ObservedObject var motionDataManager: MotionDataManager
    @ObservedObject var fallDetectionManager: FallDetectionManager

    @State private var remainingSeconds = 15
    @State private var countdownFinished = false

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

                    Text("PERSONAL SAFETY")
                        .font(.caption.bold())
                        .tracking(2)
                        .foregroundStyle(accentColor)

                    Text("Safety Center")
                        .font(.largeTitle.bold())
                        .foregroundStyle(.white)

                    Text("Your safety monitoring and alert center")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.65))
                }

                // Monitoring Status
                VStack(spacing: 16) {

                    Image(
                        systemName: fallDetectionManager.possibleFallDetected
                        ? "exclamationmark.shield.fill"
                        : "shield.checkered"
                    )
                    .font(.system(size: 45))
                    .foregroundStyle(
                        fallDetectionManager.possibleFallDetected
                        ? .orange : accentColor
                    )
                    .frame(width: 100, height: 100)
                    .background(
                        (fallDetectionManager.possibleFallDetected
                         ? Color.orange : accentColor).opacity(0.12)
                    )
                    .clipShape(Circle())

                    Text(
                        fallDetectionManager.possibleFallDetected
                        ? "Possible Fall Detected"
                        : motionDataManager.isRecording
                        ? "Monitoring Active"
                        : "Monitoring Inactive"
                    )
                    .font(.title2.bold())
                    .foregroundStyle(.white)

                    Text(
                        fallDetectionManager.possibleFallDetected
                        ? fallDetectionManager.detectionMessage
                        : motionDataManager.isRecording
                        ? fallDetectionManager.detectionMessage
                        : "Start monitoring from the Dashboard to analyse motion sensor data."
                    ).font(.subheadline)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white.opacity(0.65))

                    HStack(spacing: 8) {

                        Circle()
                            .fill(
                                motionDataManager.isRecording
                                ? accentColor : .orange
                            )
                            .frame(width: 8, height: 8)

                        Text(
                            motionDataManager.isRecording
                            ? "Fall analysis running"
                            : "Sensors stopped"
                        )
                        .font(.caption.bold())
                        .foregroundStyle(
                            motionDataManager.isRecording
                            ? accentColor : .orange
                        )
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(24)
                .background(cardColor)
                .clipShape(RoundedRectangle(cornerRadius: 22))

                // Possible Fall Alert
                if fallDetectionManager.possibleFallDetected {

                    VStack(alignment: .leading, spacing: 16) {

                        Label(
                            "SAFETY CONFIRMATION",
                            systemImage: "bell.badge.fill"
                        )
                        .font(.caption.bold())
                        .tracking(1)
                        .foregroundStyle(.orange)

                        Text("Are you safe?")
                            .font(.title2.bold())
                            .foregroundStyle(.white)

                        Text(
                            countdownFinished
                            ? "No confirmation was received. Please check your condition and seek assistance if needed."
                            : "SafeSense detected a possible fall-like movement. Please confirm your safety."
                        )
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.75))

                        if !countdownFinished {

                            HStack(alignment: .firstTextBaseline, spacing: 6) {

                                Text("\(remainingSeconds)")
                                    .font(.system(size: 42, weight: .bold))
                                    .foregroundStyle(.orange)
                                    .contentTransition(.numericText())

                                Text("seconds remaining")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.6))
                            }
                        }

                        Button {

                            fallDetectionManager.resetDetection()
                            remainingSeconds = 15
                            countdownFinished = false

                        } label: {

                            Label(
                                "I'm Safe",
                                systemImage: "checkmark.circle.fill"
                            )
                            .font(.headline)
                            .foregroundStyle(backgroundColor)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(accentColor)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(red: 0.25, green: 0.12, blue: 0.09))
                    .clipShape(RoundedRectangle(cornerRadius: 22))
                    .overlay {
                        RoundedRectangle(cornerRadius: 22)
                            .stroke(.orange.opacity(0.5), lineWidth: 1)
                    }
                }

                // Fall Detection Information
                VStack(alignment: .leading, spacing: 16) {

                    Label(
                        "FALL DETECTION",
                        systemImage: "figure.fall"
                    )
                    .font(.caption.bold())
                    .tracking(1)
                    .foregroundStyle(accentColor)

                    Text("How it works")
                        .font(.title3.bold())
                        .foregroundStyle(.white)

                    Text(
                        "SafeSense analyses smartphone motion sensor readings to identify movement patterns that may indicate a fall."
                    )
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.7))

                    Divider()
                        .overlay(.white.opacity(0.15))

                    infoRow(
                        icon: "waveform.path",
                        title: "Motion Analysis",
                        subtitle: "Monitor sudden acceleration changes"
                    )

                    infoRow(
                        icon: "gyroscope",
                        title: "Rotation Analysis",
                        subtitle: "Evaluate rotational movement"
                    )

                    infoRow(
                        icon: "bell.badge",
                        title: "Safety Confirmation",
                        subtitle: "Ask the user to confirm their safety"
                    )

                    Text("Implementation status: Experimental prototype")
                        .font(.caption.bold())
                        .foregroundStyle(.orange)
                        .padding(.top, 4)
                }
                .padding(20)
                .background(cardColor)
                .clipShape(RoundedRectangle(cornerRadius: 22))

                // Emergency Workflow
                VStack(alignment: .leading, spacing: 14) {

                    Label(
                        "EMERGENCY WORKFLOW",
                        systemImage: "exclamationmark.shield"
                    )
                    .font(.caption.bold())
                    .tracking(1)
                    .foregroundStyle(accentColor)

                    Text("What happens after detection?")
                        .font(.headline)
                        .foregroundStyle(.white)

                    Text(
                        "The prototype displays a possible fall warning and gives the user an opportunity to confirm their safety."
                    )
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.7))

                    Text(
                        "Automatic emergency calls and contact notifications are not implemented."
                    )
                    .font(.caption)
                    .foregroundStyle(.orange.opacity(0.9))
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(cardColor)
                .clipShape(RoundedRectangle(cornerRadius: 22))

                // Disclaimer
                HStack(alignment: .top, spacing: 10) {

                    Image(systemName: "info.circle")
                        .foregroundStyle(accentColor)

                    Text(
                        "Fall detection is experimental and may produce false alerts. SafeSense is not a certified medical or emergency response system."
                    )
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.6))
                }
                .padding(14)
                .background(cardColor)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .padding(20)
        }
        .background(backgroundColor.ignoresSafeArea())
        .preferredColorScheme(.dark)

        // Countdown
        .task(id: fallDetectionManager.possibleFallDetected) {

            guard fallDetectionManager.possibleFallDetected else {
                remainingSeconds = 15
                countdownFinished = false
                return
            }

            remainingSeconds = 15
            countdownFinished = false

            for second in stride(from: 15, through: 1, by: -1) {

                if Task.isCancelled { return }

                remainingSeconds = second

                do {
                    try await Task.sleep(nanoseconds: 1_000_000_000)
                } catch {
                    return
                }
            }

            if !Task.isCancelled {
                remainingSeconds = 0
                countdownFinished = true
            }
        }
    }

    private func infoRow(
        icon: String,
        title: String,
        subtitle: String
    ) -> some View {

        HStack(spacing: 14) {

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
        }
    }
}
