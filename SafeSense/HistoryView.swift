
import SwiftUI

struct HistoryView: View {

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

    private var logs: [ActivityLog] {
        motionDataManager.activityLogs
    }

    private var samples: [MotionSample] {
        motionDataManager.samples
    }
    
    private struct ActivityCount: Identifiable {
        let name: String
        let count: Int

        var id: String { name }
    }

    private var activityCounts: [ActivityCount] {
        ["Sitting", "Walking", "Running"].map { activity in
            ActivityCount(
                name: activity,
                count: logs.filter {
                    $0.activity == activity
                }.count
            )
        }
    }
    
    var body: some View {

        ScrollView(showsIndicators: false) {

            VStack(alignment: .leading, spacing: 24) {

                // MARK: - Header

                VStack(alignment: .leading, spacing: 6) {

                    Text("YOUR ACTIVITY")
                        .font(.caption.bold())
                        .tracking(2)
                        .foregroundStyle(accentColor)

                    Text("Activity History")
                        .font(.largeTitle.bold())
                        .foregroundStyle(.white)

                    Text("Review your recorded activity")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.65))
                }

                // MARK: - Summary Cards

                HStack(spacing: 12) {

                    summaryCard(
                        title: "Activity Events",
                        value: "\(logs.count)",
                        icon: "clock"
                    )

                    summaryCard(
                        title: "Sensor Samples",
                        value: "\(samples.count)",
                        icon: "waveform.path"
                    )
                }

                // MARK: - Activity Breakdown

                VStack(alignment: .leading, spacing: 16) {

                    Text("Activity Breakdown")
                        .font(.headline.bold())
                        .foregroundStyle(.white)

                    ForEach(activityCounts) { item in

                        VStack(alignment: .leading, spacing: 8) {

                            HStack {

                                Text(item.name)
                                    .foregroundStyle(.white)

                                Spacer()

                                Text("\(item.count) events")
                                    .foregroundStyle(
                                        .white.opacity(0.65)
                                    )
                            }
                            .font(.subheadline)

                            GeometryReader { geometry in

                                ZStack(alignment: .leading) {

                                    Capsule()
                                        .fill(backgroundColor)

                                    Capsule()
                                        .fill(accentColor)
                                        .frame(
                                            width: logs.isEmpty
                                            ? 0
                                            : geometry.size.width
                                            * CGFloat(item.count)
                                            / CGFloat(logs.count)
                                        )
                                }
                            }
                            .frame(height: 8)
                        }
                    }
                }
                .padding(18)
                .background(cardColor)
                .clipShape(RoundedRectangle(cornerRadius: 18))

                // MARK: - Recent Activity Events

                VStack(alignment: .leading, spacing: 16) {

                    Text("Recent Activity Events")
                        .font(.headline.bold())
                        .foregroundStyle(.white)

                    if logs.isEmpty {

                        emptyState

                    } else {

                        ForEach(Array(logs.prefix(20))) { log in

                            HStack(spacing: 12) {

                                Image(systemName: activityIcon(log.activity))
                                    .foregroundStyle(accentColor)
                                    .frame(width: 40, height: 40)
                                    .background(backgroundColor)
                                    .clipShape(
                                        RoundedRectangle(cornerRadius: 12)
                                    )

                                VStack(alignment: .leading, spacing: 4) {

                                    Text(log.activity)
                                        .font(.subheadline.bold())
                                        .foregroundStyle(.white)

                                    Text(
                                        log.timestamp,
                                        format: .dateTime
                                            .month(.abbreviated)
                                            .day()
                                            .hour()
                                            .minute()
                                    )
                                    .font(.caption)
                                    .foregroundStyle(
                                        .white.opacity(0.6)
                                    )
                                }

                                Spacer()

                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(accentColor)
                            }

                            if log.id != logs.prefix(20).last?.id {

                                Divider()
                                    .overlay(.white.opacity(0.1))
                            }
                        }
                    }
                }
                .padding(18)
                .background(cardColor)
                .clipShape(RoundedRectangle(cornerRadius: 18))

                // MARK: - Information

                HStack(alignment: .top, spacing: 12) {

                    Image(systemName: "info.circle")
                        .foregroundStyle(accentColor)

                    Text(
                        "Activity events are saved locally on your device. Raw sensor samples are currently available only during the active app session."
                    )
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.65))
                }
                .padding(16)
                .background(cardColor)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .padding(20)
        }
        .background(backgroundColor.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }

    // MARK: - Empty State

    private var emptyState: some View {

        VStack(spacing: 14) {

            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 38))
                .foregroundStyle(accentColor)
                .frame(width: 85, height: 85)
                .background(accentColor.opacity(0.10))
                .clipShape(Circle())

            Text("No Activity Yet")
                .font(.title3.bold())
                .foregroundStyle(.white)

            Text(
                "Your activity events will appear here once monitoring detects a stable activity."
            )
            .font(.subheadline)
            .multilineTextAlignment(.center)
            .foregroundStyle(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 25)
    }

    // MARK: - Summary Card

    private func summaryCard(
        title: String,
        value: String,
        icon: String
    ) -> some View {

        VStack(alignment: .leading, spacing: 12) {

            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(accentColor)

            Text(value)
                .font(.title.bold())
                .foregroundStyle(.white)

            Text(title)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(cardColor)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    // MARK: - Activity Icon

    private func activityIcon(_ activity: String) -> String {

        switch activity {

        case "Sitting":
            return "figure.seated.side"

        case "Walking":
            return "figure.walk"

        case "Running":
            return "figure.run"

        default:
            return "waveform"
        }
    }
}
