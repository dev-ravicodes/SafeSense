//
//  MotionDataManager.swift
//  SafeSense
//
//  Created by Ravi on 04/11/26.
//

import Foundation
import CoreMotion
import Combine

struct MotionSample: Identifiable, Codable {
    var id = UUID()
    let timestamp: Date
    let accelerationX: Double
    let accelerationY: Double
    let accelerationZ: Double
    let rotationX: Double
    let rotationY: Double
    let rotationZ: Double
    let activityLabel: String
}

@MainActor
final class MotionDataManager: ObservableObject {

    // MARK: - Published Properties

    @Published var samples: [MotionSample] = []
    @Published var selectedLabel = "Unlabeled"
    @Published var isRecording = false

    @Published var accelerationX = 0.0
    @Published var accelerationY = 0.0
    @Published var accelerationZ = 0.0

    @Published var rotationX = 0.0
    @Published var rotationY = 0.0
    @Published var rotationZ = 0.0

    @Published var sensorMessage = "Ready to collect data"
    @Published var predictedActivity = "Waiting for sensor data"
    @Published var predictionMessage = ""

    @Published var exportURL: URL?
    @Published var exportMessage = ""
    @Published var fallDetectionManager = FallDetectionManager()
    
    @Published var activityLogs: [ActivityLog] = []
    @Published var historyMessage = ""

    private var candidateActivity = ""
    private var candidateCount = 0
    private let requiredStableReadings = 10

    private var lastLoggedActivity = ""
    
    // MARK: - Private Properties

    private let motionManager = CMMotionManager()
    private let activityModel = SafeSenseActivityClassifier()

    let activityLabels = [
        "Unlabeled",
        "Sitting",
        "Walking",
        "Running"
    ]
    init() {
        loadActivityLogs()
    }

    // MARK: - Start Recording

    func startRecording() {

        guard !isRecording else { return }

        guard motionManager.isDeviceMotionAvailable else {
            sensorMessage = "Device motion is unavailable"
            return
        }

        motionManager.deviceMotionUpdateInterval = 0.1

        isRecording = true
        sensorMessage = "Sensor recording started"

        motionManager.startDeviceMotionUpdates(to: .main) {
            [weak self] data, error in

            Task { @MainActor [weak self] in

                guard let self else { return }

                guard error == nil, let data else {
                    self.sensorMessage = "Unable to read device motion"
                    self.stopRecording()
                    return
                }

                // Total acceleration includes gravity.

                let ax = data.userAcceleration.x + data.gravity.x
                let ay = data.userAcceleration.y + data.gravity.y
                let az = data.userAcceleration.z + data.gravity.z

                let rx = data.rotationRate.x
                let ry = data.rotationRate.y
                let rz = data.rotationRate.z

                // Update sensor values.

                self.accelerationX = ax
                self.accelerationY = ay
                self.accelerationZ = az

                self.rotationX = rx
                self.rotationY = ry
                self.rotationZ = rz

                // Predict activity using Core ML.

                self.predictActivity(
                    ax: ax,
                    ay: ay,
                    az: az,
                    rx: rx,
                    ry: ry,
                    rz: rz
                )
                self.fallDetectionManager.processMotion(
                    userAccelerationX: data.userAcceleration.x,
                    userAccelerationY: data.userAcceleration.y,
                    userAccelerationZ: data.userAcceleration.z,
                    gravityX: data.gravity.x,
                    gravityY: data.gravity.y,
                    gravityZ: data.gravity.z
                )
                // Save samples only while recording.

                guard self.isRecording else { return }

                let sample = MotionSample(
                    timestamp: Date(),
                    accelerationX: ax,
                    accelerationY: ay,
                    accelerationZ: az,
                    rotationX: rx,
                    rotationY: ry,
                    rotationZ: rz,
                    activityLabel: self.selectedLabel
                )

                self.samples.append(sample)

                self.sensorMessage = "Recording sensor samples..."
            }
        }
    }

    // MARK: - Stop Recording

    func stopRecording() {

        motionManager.stopDeviceMotionUpdates()
        isRecording = false

        if !samples.isEmpty {
            sensorMessage = "Recording stopped. \(samples.count) samples collected."
        } else {
            sensorMessage = "Recording stopped. No samples collected."
        }
    }

    // MARK: - Activity Prediction
    private func predictActivity(
        ax: Double,
        ay: Double,
        az: Double,
        rx: Double,
        ry: Double,
        rz: Double
    ) {
        do {
            let prediction = try activityModel.prediction(
                acceleration_x: ax,
                acceleration_y: ay,
                acceleration_z: az,
                rotation_x: rx,
                rotation_y: ry,
                rotation_z: rz
            )

            let activity = prediction.predicted_activity

            predictedActivity = activity
            predictionMessage = "Activity predicted successfully"

            recordStableActivity(activity)

        } catch {
            predictionMessage = "Prediction failed: \(error.localizedDescription)"
        }
    }

    // MARK: - Clear Data

    func clearRecordedSamples() {

        guard !isRecording else { return }

        samples.removeAll()
        exportURL = nil
        exportMessage = ""
        sensorMessage = "Recorded samples cleared"
    }

    // MARK: - CSV Export

    func exportCSV() {

        guard !samples.isEmpty else {
            exportMessage = "No samples available to export."
            return
        }

        let header = """
        timestamp,acceleration_x,acceleration_y,acceleration_z,rotation_x,rotation_y,rotation_z,activity_label
        """

        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [
            .withInternetDateTime,
            .withFractionalSeconds
        ]

        let rows = samples.map { sample in

            let timestamp = formatter.string(from: sample.timestamp)

            return [
                timestamp,
                String(sample.accelerationX),
                String(sample.accelerationY),
                String(sample.accelerationZ),
                String(sample.rotationX),
                String(sample.rotationY),
                String(sample.rotationZ),
                csvEscape(sample.activityLabel)
            ].joined(separator: ",")
        }

        let csv = ([header] + rows).joined(separator: "\n") + "\n"

        let filename = "SafeSense-\(UUID().uuidString).csv"

        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(filename)

        do {

            try csv.write(
                to: url,
                atomically: true,
                encoding: .utf8
            )

            exportURL = url
            exportMessage = "CSV ready: \(samples.count) samples."

        } catch {

            exportURL = nil
            exportMessage = "Export failed: \(error.localizedDescription)"
        }
    }

    // MARK: - CSV Helper

    private func csvEscape(_ value: String) -> String {

        let escaped = value.replacingOccurrences(
            of: "\"",
            with: "\"\""
        )

        return "\"\(escaped)\""
    }
    
    private var activityLogsURL: URL {
        FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0].appendingPathComponent("SafeSenseActivityLogs.json")
    }

    func loadActivityLogs() {
        do {
            let data = try Data(contentsOf: activityLogsURL)
            activityLogs = try JSONDecoder().decode(
                [ActivityLog].self,
                from: data
            )

            lastLoggedActivity = activityLogs.first?.activity ?? ""

        } catch {
            activityLogs = []
        }
    }

    private func saveActivityLogs() {
        do {
            let data = try JSONEncoder().encode(activityLogs)
            try data.write(to: activityLogsURL, options: .atomic)
            historyMessage = "Activity history saved"
        } catch {
            historyMessage = "Unable to save activity history: \(error.localizedDescription)"
        }
    }

    private func recordStableActivity(_ activity: String) {

        guard ["Sitting", "Walking", "Running"].contains(activity) else {
            return
        }

        if candidateActivity == activity {
            candidateCount += 1
        } else {
            candidateActivity = activity
            candidateCount = 1
        }

        guard candidateCount >= requiredStableReadings else {
            return
        }

        guard lastLoggedActivity != activity else {
            return
        }

        let log = ActivityLog(activity: activity)

        activityLogs.insert(log, at: 0)
        lastLoggedActivity = activity

        saveActivityLogs()
    }
    
    func clearActivityLogs() {
        activityLogs.removeAll()
        lastLoggedActivity = ""
        candidateActivity = ""
        candidateCount = 0
        saveActivityLogs()
    }
    
}
